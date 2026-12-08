#!/bin/bash
# Measures unit test line coverage: shared SPM modules (swift test) and each app's unit test target
# (xcodebuild). Writes <out>/coverage.tsv (scope, target, covered lines, executable lines, percent).
# Usage: DEVELOPMENT_TEAM=<team> scripts/measure_coverage.sh <out dir> [App ...]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# Build products go on the external SSD, not the internal disk (AGENTS.md). Override with FOUNDRY_BUILD_ROOT.
BUILD_ROOT=${FOUNDRY_BUILD_ROOT:-/Volumes/SSD/mac-foundry-build}
[ -d "$(dirname "$BUILD_ROOT")" ] || { echo "Build volume $(dirname "$BUILD_ROOT") is not mounted; set FOUNDRY_BUILD_ROOT." >&2; exit 2; }
mkdir -p "$BUILD_ROOT"
OUT="${1:?usage: measure_coverage.sh <out dir> [App ...]}"; shift || true
mkdir -p "$OUT"
TSV="$OUT/coverage.tsv"
printf "scope\ttarget\tcovered\texecutable\tpercent\n" > "$TSV"

# Shared modules.
cd "$ROOT"
swift test --enable-code-coverage > "$OUT/spm.log" 2>&1 || echo "swift test failed; see $OUT/spm.log"
# The build system makes one test bundle per module; export coverage across all of them.
BIN="$(swift build --show-bin-path)"
objects=()
for bundle in "$BIN"/*Tests.xctest; do objects+=(-object "$bundle/Contents/MacOS/$(basename "$bundle" .xctest)"); done
xcrun llvm-cov export -summary-only -instr-profile "$BIN/codecov/default.profdata" "${objects[@]}" > "$OUT/spm-coverage.json"
python3 - "$OUT/spm-coverage.json" "$ROOT" >> "$TSV" <<'EOF'
import json, sys, collections, os
data = json.load(open(sys.argv[1])); root = os.path.realpath(sys.argv[2]) + "/Sources/"
mods = collections.defaultdict(lambda: [0, 0])
for f in data["data"][0]["files"]:
    name = os.path.realpath(f["filename"])
    if not name.startswith(root): continue
    mod = name[len(root):].split("/")[0]
    lines = f["summary"]["lines"]
    mods[mod][0] += lines["covered"]; mods[mod][1] += lines["count"]
for mod, (c, n) in sorted(mods.items()):
    print(f"package\t{mod}\t{c}\t{n}\t{100*c/n if n else 0:.1f}")
EOF

# App targets with a unit test bundle.
apps=("$@")
if [ ${#apps[@]} -eq 0 ]; then
    for f in "$ROOT"/Apps/*/project.yml; do grep -q "bundle.unit-test" "$f" && apps+=("$(basename "$(dirname "$f")")"); done
fi
for app in "${apps[@]}"; do
    dir="$ROOT/Apps/$app"; dd="$BUILD_ROOT/$app-Coverage"; xcr="$OUT/$app.xcresult"
    rm -rf "$xcr"
    ( cd "$dir" && xcodebuild test -project "$app.xcodeproj" -scheme "$app" -destination platform=macOS \
        -only-testing:"${app}Tests" -enableCodeCoverage YES -derivedDataPath "$dd" -resultBundlePath "$xcr" \
        -allowProvisioningUpdates DEVELOPMENT_TEAM="${DEVELOPMENT_TEAM:-}" ENABLE_APP_SANDBOX=NO CODE_SIGN_ENTITLEMENTS= \
        > "$OUT/$app.log" 2>&1 ) && status=passed || status=FAILED
    echo "$app: tests $status"
    xcrun xccov view --report --json "$xcr" 2>/dev/null | python3 -c '
import json, sys
app = sys.argv[1]
try: report = json.load(sys.stdin)
except Exception: print(f"app\t{app}\t0\t0\tno report"); sys.exit()
for t in report.get("targets", []):
    if t["name"] == app + ".app":
        c, n, pct = t["coveredLines"], t["executableLines"], 100 * t["lineCoverage"]
        print(f"app\t{app}\t{c}\t{n}\t{pct:.1f}")
' "$app" >> "$TSV" || true
    rm -rf "$dd" "$xcr"
done
cat "$TSV"
