# Foundry QA

Canonical checklist: [rubric.json](rubric.json) and [master rubric](../docs/QA-RUBRIC.md). All 14 commercial apps have individual required cases; Reference and the four Stage C demos (Redline, Form Merge, Billable and Typecase) are smoke-only, as are the Issue Sheet and Traverse engineering previews. The demos are not release-ready or commercial candidates. This directory does not ship in app bundles.

## Framework selection (verified December 6, 2026)

- Maestro officially supports Android, iOS and web, not native AppKit/SwiftUI macOS desktop targets: https://docs.maestro.dev/get-started/supported-platform
- Native Mac UI automation: XCTest + XCUIAutomation (https://developer.apple.com/documentation/xcuiautomation), XcodeGen UI-test target overlays (https://github.com/yonaskolb/XcodeGen/blob/master/Docs/ProjectSpec.md).
- Maestro web Chromium support is beta: https://docs.maestro.dev/get-started/supported-platform/web-browser . Use it for the local QA report and future real web/mobile surfaces, not for native release claims. No fake mobile harness.
- Maestro MCP for Codex: https://github.com/mobile-dev-inc/maestro-docs/blob/main/introduction/get-started/maestro-mcp.md .

## Local commands

```sh
python3 -m unittest discover -s qa/tests -v
python3 scripts/qa.py catalog
python3 scripts/qa.py native ArchiveFlow --action build-for-testing
python3 scripts/qa.py native ArchiveFlow --action test
python3 scripts/qa.py native all --action test
```

Native tests use a separate generated XcodeGen project that includes the app's existing spec, without changing production entitlements. Test-only configurations are ad hoc signed by default (never production credentials). A logged-in interactive macOS test environment with Xcode and XcodeGen is required to actually run UI tests; hosted macOS runners may be unsuitable for GUI/permission tests. Run serially on a disposable QA user/Mac, not a developer's personal session. Do not pregrant Accessibility, screen capture or microphone permissions. No live customer data. Report logs and .xcresult bundles under a fresh output directory; failed tests are failures, not N/A. Build-for-testing is compilation only.

Initial smoke suite checks actual first-launch controls, disabled preconditions and cancel from standard open panels where applicable. Two synthetic-folder UI test paths additionally exercise Reclaim and PhotoTidy, assert scan results and independently check source bytes. Other app-specific functional flows remain to be implemented; explicit XCTSkip for inapplicable cases is not a release pass. These tests are deliberately not called end-to-end product verification; extend each app with synthetic input-to-output UI cases using stable accessibility identifiers. Baseline labels are English until explicit locale-independent identifiers are added; reconcile selector changes on PR integration instead of weakening assertions. Do not mark Q07 pass on smoke alone.

## Maestro

Install official Maestro CLI (review/pin a version using official installation instructions; Java 17+), then optionally register on Codex:

```sh
maestro --version
codex mcp add maestro -- maestro mcp
python3 scripts/qa.py maestro-smoke
```

The launcher creates an intentionally blocked synthetic QA report, serves only a temporary directory on loopback, runs a real Maestro YAML Chromium flow and removes the server. It checks that unresolved release evidence is visibly blocked, cannot display a score, and can be filtered for blockers. It does not test any native macOS app. No cloud upload or paid service. Record the exact Maestro version and outcome. The integration is unverified until an actual run succeeds. For real future iOS/Android/web targets, add target-specific flows only once those surfaces exist; native evidence remains mandatory.

## Review

```sh
python3 scripts/qa.py template ArchiveFlow --commit "$(git rev-parse HEAD)" --artifact /path/to/release.zip --version 1.0 --build 1 --out /tmp/archiveflow.json
# Populate actual observed results, never invent pass.
python3 scripts/qa.py check /tmp/archiveflow.json --commit "$(git rev-parse HEAD)" --artifact /path/to/release.zip
python3 scripts/qa.py report /tmp/archiveflow.json --commit "$(git rev-parse HEAD)" --artifact /path/to/release.zip --out /tmp/archiveflow.html
```

Archive/installer bytes must be the exact candidate, and source commit must be the candidate's provenance commit, not necessarily current main. Check fails unless identity matches and all required evidence/score/defect/QA review fields are valid. A pass means the checklist declarations are structurally complete; independent review still has to substantiate them. No automatic publishing.

## CI

A dedicated QA workflow runs portable schema/validator tests on changes and provides explicit manual native build-for-testing and test dispatches plus an optional Maestro report smoke. Existing shared Swift/build workflow stays intact. Tests must not silently skip unavailable tools or turn a build-only job into runtime evidence. Store results and logs, review failures, and update the exact candidate's release evidence.
