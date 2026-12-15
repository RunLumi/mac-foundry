#!/bin/bash
# Runs the accessibility audit UI tests (light, dark, empty state) for the store apps and exports
# each audited screenshot. Needs Automation Mode. See docs/APP-STORE-SUBMISSION.md.
# usage: scripts/run_accessibility_audits.sh <output dir> [App ...]   (default: the five store apps)
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd -P)
# Build products go on the external SSD, not the internal disk (AGENTS.md). Override with FOUNDRY_BUILD_ROOT.
BUILD_ROOT=${FOUNDRY_BUILD_ROOT:-/Volumes/SSD/mac-foundry-build}
[ -d "$(dirname "$BUILD_ROOT")" ] || { echo "Build volume $(dirname "$BUILD_ROOT") is not mounted; set FOUNDRY_BUILD_ROOT." >&2; exit 2; }
mkdir -p "$BUILD_ROOT"
OUT=${1:?output directory}; shift
APPS=("$@"); [ ${#APPS[@]} -eq 0 ] && APPS=(LegalBinder Redline FormMerge Billable Typecase)
D="$ROOT/build/demo-inputs"
mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd -P)
STORE=$(mktemp -d)
status=0
for app in "${APPS[@]}"; do
  case $app in
    LegalBinder) demo=(TEST_RUNNER_FOUNDRY_DEMO_INPUT="$D/legal-binder") ;;
    Redline) demo=(TEST_RUNNER_FOUNDRY_DEMO_ORIGINAL="$D/redline/original.pdf" TEST_RUNNER_FOUNDRY_DEMO_REVISED="$D/redline/revised.docx") ;;
    FormMerge) demo=(TEST_RUNNER_FOUNDRY_DEMO_TEMPLATE="$D/form-merge/template.pdf" TEST_RUNNER_FOUNDRY_DEMO_CSV="$D/form-merge/rows.csv") ;;
    Billable) demo=(TEST_RUNNER_FOUNDRY_DEMO_INPUT="$D/billable/time.csv" TEST_RUNNER_FOUNDRY_DEMO_ACCEPT=1) ;;
    Typecase) demo=(TEST_RUNNER_FOUNDRY_DEMO_INPUT="$D/typecase") ;;
    *) demo=() ;;
  esac
  derived="$BUILD_ROOT/$app-Audit"
  (cd "$ROOT/Apps/$app" && env ${demo[@]+"${demo[@]}"} TEST_RUNNER_FOUNDRY_STORE_DIR="$STORE/$app" \
    xcodebuild test -project "$app.xcodeproj" -scheme "$app" -destination platform=macOS \
      -only-testing:"${app}UITests/AccessibilityAuditTests" -derivedDataPath "$derived" \
      -resultBundlePath "$OUT/$app.xcresult" -allowProvisioningUpdates \
      ${DEVELOPMENT_TEAM:+DEVELOPMENT_TEAM=$DEVELOPMENT_TEAM} ENABLE_APP_SANDBOX=NO CODE_SIGN_ENTITLEMENTS= \
      > "$OUT/$app.log" 2>&1) || status=1
  xcrun xcresulttool export attachments --path "$OUT/$app.xcresult" --output-path "$OUT/$app-att" >/dev/null 2>&1
  [ -f "$OUT/$app-att/manifest.json" ] && python3 - "$OUT/$app-att" "$OUT" "$app" <<'PY'
import json, os, shutil, sys
att, out, app = sys.argv[1:]
for t in json.load(open(os.path.join(att, "manifest.json"))):
    for a in t["attachments"]:
        name = a.get("suggestedHumanReadableName", "")
        if name.startswith("audited-window-"):
            shutil.copy(os.path.join(att, a["exportedFileName"]), os.path.join(out, f"{app}-{name.split('_')[0][15:]}.png"))
PY
  rm -rf "${OUT:?}/$app.xcresult" "${OUT:?}/$app-att" "${derived:?}"
  echo "$app: $(grep -E '\*\* TEST (SUCCEEDED|FAILED)' "$OUT/$app.log" | tail -1)"
done
rm -rf "${STORE:?}"
exit $status
