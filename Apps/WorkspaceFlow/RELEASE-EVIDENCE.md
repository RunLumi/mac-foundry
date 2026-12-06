# WorkspaceFlow release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `7491efb4ac8c04442c16de2bd8f1f5ca7d915f89062d23fa1dbddaddf71ee8eb` at `/private/tmp/mac-foundry-pr5-derived/WorkspaceFlow/Build/Products/Debug/WorkspaceFlow.app/Contents/MacOS/WorkspaceFlow`. Four frame-validation tests passed; actual Accessibility-driven multi-display restore remains untested. Hosted run `47632027411` passed on remote PR head `fb28bf7` (macOS 15 / Xcode 16.4). It predates local source `55fdbcfd`; it does not validate the changes recorded here. Fresh hosted CI is pending.

| Gate | Status | Evidence |
|---|---|---|
| G01 | unknown | Pending exact-build validation |
| G02 | unknown | Pending exact-build validation |
| G03 | unknown | Pending exact-build validation |
| G04 | unknown | Pending exact-build validation |
| G05 | unknown | Pending exact-build validation |
| G06 | unknown | Pending exact-build validation |
| G07 | unknown | Pending exact-build validation |
| G08 | unknown | Pending exact-build validation |
| G09 | unknown | Pending exact-build validation |
| G10 | unknown | Pending exact-build validation |
| G11 | unknown | Pending exact-build validation |
| G12 | unknown | Pending exact-build validation |
| G13 | unknown | Pending exact-build validation |
| G14 | unknown | Pending exact-build validation |
| G15 | unknown | Pending exact-build validation |

Primary acceptance: Pure tests reject fully off-screen/invalid frames and allow ordinary/partially visible edge frames before Accessibility calls. On a signed development Mac, explicitly allow Accessibility; capture two regular app windows, move them, restore and independently measure frames. Deny/revoke permission, change display geometry, close/reopen windows, use duplicate titles, and test unsupported apps. Report partial outcomes without claiming all restored. G06/G07/G10/G15 remain unknown.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

## Hosted CI — 2026-12-06

Hosted run `47632027411` passed on remote PR head `fb28bf7` (macOS 15 / Xcode 16.4). It predates local source `55fdbcfd`; it does not validate the changes recorded here. Fresh hosted CI is pending.

## Current local PR-head verification — 2026-12-06

Source commit: `6df2b60a11957bb5915a38b78a1864803e09782b` on local `codex/pr5-share-ready`; remote PR head `bed9c37b4bd60abfe469fe0dacb3f5acda984308` has not received this name-alignment/evidence update. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled. The generated Info.plist display name is `WorkspaceFlow`, matching the App Store record.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- DisplayFrameValidationTests passed 4/4. Real Accessibility restore is untested; App Store eligibility remains unestablished with App Sandbox disabled.
- Unsigned app build: passed. Executable SHA-256: `bc357b4a4854740b21ecd649872be11813a9973e690e214956b1a1811edd9ad9`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-6df2b60/WorkspaceFlow/Build/Products/Debug/WorkspaceFlow.app/Contents/MacOS/WorkspaceFlow`.

This is compile and synthetic unit-test evidence only. No hard release gate is passed by this checkpoint. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.
