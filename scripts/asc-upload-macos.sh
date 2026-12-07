#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
app=""
package=""
qa_evidence=""
source_commit=""
upload=false

usage() {
  cat <<'USAGE'
Usage:
  bash scripts/asc-upload-macos.sh --app APP --package FILE.pkg \
    --source-commit SHA --qa-evidence FILE.json [--upload]

Preflights one exact Mac App Store candidate. Without --upload, no network
request is made. With --upload, Apple Transporter uploads the signed .pkg
using App Store Connect API-key authentication. This command does not submit
the app for App Review.

Required environment for --upload:
  ASC_API_KEY_ID       App Store Connect API key ID
  ASC_API_ISSUER_ID    App Store Connect Issuer ID

The matching AuthKey_<key-id>.p8 file may be in the repository's ignored
key-backup directory or a standard Transporter private_keys directory. Never commit
the key or paste its contents into chat.
USAGE
}

fail() {
  printf 'ERROR: %s\n' "$1" >&2
  exit 2
}

while (($#)); do
  case "$1" in
    --app)
      (($# >= 2)) || fail "--app needs a value"
      app="$2"
      shift 2
      ;;
    --package)
      (($# >= 2)) || fail "--package needs a value"
      package="$2"
      shift 2
      ;;
    --qa-evidence)
      (($# >= 2)) || fail "--qa-evidence needs a value"
      qa_evidence="$2"
      shift 2
      ;;
    --source-commit)
      (($# >= 2)) || fail "--source-commit needs a value"
      source_commit="$2"
      shift 2
      ;;
    --upload)
      upload=true
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      fail "unknown option: $1"
      ;;
  esac
done

[[ -n "$app" ]] || fail "--app is required"
[[ -n "$package" ]] || fail "--package is required"
[[ -n "$qa_evidence" ]] || fail "--qa-evidence is required"
[[ "$source_commit" =~ ^[0-9a-f]{40}$ ]] || fail "--source-commit must be a full lowercase commit SHA"

case "$app" in
  ArchiveFlow|PhotoTidy|Reclaim|ShareReady|ClipFlow|QuietWeb|ScreenText|WorkspaceFlow|VoiceLocal|CutFast|PrintPreflight|LegalBinder|PrivateScribe|StageCue)
    ;;
  *)
    fail "unknown or noncommercial app: $app"
    ;;
esac

app_dir="$repo_root/Apps/$app"
listing="$app_dir/STORE-LISTING.md"
[[ -f "$app_dir/project.yml" ]] || fail "missing app project: $app"
[[ -f "$listing" ]] || fail "missing App Store listing draft: $listing"
grep -Fq '**Status:** Approved for submission.' "$listing" || \
  fail "App Store listing is still a draft or lacks submission approval"
[[ -f "$package" ]] || fail "package file does not exist"
[[ "${package##*.}" == "pkg" ]] || fail "Mac App Store upload requires an exported .pkg package"
[[ -f "$qa_evidence" ]] || fail "candidate QA evidence file does not exist"

git -C "$repo_root" cat-file -e "$source_commit^{commit}" 2>/dev/null || \
  fail "source commit is not present in this checkout"

qa_app="$(python3 - "$qa_evidence" <<'PY'
import json
import sys
from pathlib import Path

try:
    data = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
except Exception:
    raise SystemExit("Could not read candidate QA JSON")
print(data.get("app", ""))
PY
)"
[[ "$qa_app" == "$app" ]] || fail "QA evidence is for '$qa_app', not '$app'"

python3 "$repo_root/scripts/qa.py" check "$qa_evidence" \
  --commit "$source_commit" --artifact "$package" || \
  fail "candidate QA evidence is incomplete, stale, or blocked"

command -v pkgutil >/dev/null 2>&1 || fail "pkgutil is required on macOS"
pkgutil --check-signature "$package" >/dev/null 2>&1 || \
  fail "package signature verification failed"

transporter=()
if [[ -n "${ASC_TRANSPORTER_BIN:-}" ]]; then
  [[ -x "$ASC_TRANSPORTER_BIN" ]] || fail "ASC_TRANSPORTER_BIN is not executable"
  transporter=("$ASC_TRANSPORTER_BIN")
elif command -v iTMSTransporter >/dev/null 2>&1; then
  transporter=("$(command -v iTMSTransporter)")
elif [[ -x "/Applications/Transporter.app/Contents/itms/bin/iTMSTransporter" ]]; then
  transporter=("/Applications/Transporter.app/Contents/itms/bin/iTMSTransporter")
elif command -v xcrun >/dev/null 2>&1 && xcrun --find iTMSTransporter >/dev/null 2>&1; then
  transporter=(xcrun iTMSTransporter)
else
  fail "Apple Transporter was not found"
fi

if [[ "$upload" != true ]]; then
  printf 'Preflight passed for %s. No upload was attempted.\n' "$app"
  printf 'Add --upload only after the exact candidate passes release QA and credentials are ready.\n'
  exit 0
fi

api_key_id="${ASC_API_KEY_ID:-}"
api_issuer_id="${ASC_API_ISSUER_ID:-}"
[[ "$api_key_id" =~ ^[A-Z0-9]{10}$ ]] || fail "ASC_API_KEY_ID is missing or malformed"
[[ "$api_issuer_id" =~ ^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$ ]] || \
  fail "ASC_API_ISSUER_ID is missing or malformed"

key_dirs=("$repo_root/key-backup" "$PWD/private_keys")
if [[ -n "${HOME:-}" ]]; then
  key_dirs+=("$HOME/private_keys" "$HOME/.private_keys" "$HOME/.appstoreconnect/private_keys")
fi
key_file=""
for key_dir in "${key_dirs[@]}"; do
  candidate="$key_dir/AuthKey_${api_key_id}.p8"
  if [[ -r "$candidate" ]]; then
    key_file="$candidate"
    break
  fi
done
[[ -n "$key_file" ]] || fail "matching API key file is not in key-backup or a standard Transporter private_keys directory"

key_mode="$(stat -f '%Lp' "$key_file")"
if [[ "$key_mode" =~ ^[0-7]+$ ]] && (( (8#$key_mode & 077) != 0 )); then
  fail "API private-key permissions allow group/other access; restrict the file before upload"
fi

printf 'Uploading signed package for %s through Apple Transporter using API-key auth.\n' "$app"
if [[ "$key_file" == "$repo_root/key-backup/AuthKey_${api_key_id}.p8" ]]; then
  temp_root="$(mktemp -d "${TMPDIR:-/tmp}/asc-transporter.XXXXXX")"
  trap 'rm -rf "$temp_root"' EXIT
  mkdir "$temp_root/private_keys"
  ln -s "$key_file" "$temp_root/private_keys/AuthKey_${api_key_id}.p8"
  (cd "$temp_root" && "${transporter[@]}" -m upload -apiKey "$api_key_id" -apiIssuer "$api_issuer_id" \
    -assetFile "$package" -v informational)
else
  "${transporter[@]}" -m upload -apiKey "$api_key_id" -apiIssuer "$api_issuer_id" \
    -assetFile "$package" -v informational
fi
