# Reclaim release evidence

Local source commit `2b6d411ce0481113b59c5da2529bdf9b561ca08a`; Apple Silicon Mac mini, macOS 27.2.1, Xcode 27.2 (27B52), unsigned Debug. `swift test` passed 30 tests, including four `UtilityFilesTests`; all 15 app targets built. No real-volume scan, signed runtime, screenshot or visual review is recorded.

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

Primary acceptance: Synthetic tests cover hidden/package/symlink exclusions, bounded scan, type/name/minimum-size filters, logical-byte totals and CSV quoting of commas, quotes, newlines and formula-like basenames. CSV keeps absolute paths unchanged. These checks do not establish full-volume accuracy, physical allocated bytes or recoverable space; no real-volume, cancellation UI or visual review was performed. Keep G08/G09/G11 unknown.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

## Current revision
Local package and app-build evidence is recorded above. Release gates remain unknown; synthetic coverage does not establish real disk accounting.

## Hosted CI — 2026-12-06

[Run 47630445194](https://github.com/RunLumi/mac-foundry/actions/runs/47630445194) passed on PR #5 head `9fd7f147b37aa37c1bcb3777c2a9d3d85f7a1d8f`, using macOS 15 / Xcode 16.4. It passed shared package tests, the scaffold build, all 15 app builds, and 14 app-specific tests across ClipFlow (5), ScreenText (2), VoiceLocal (3) and WorkspaceFlow (4). Builds were unsigned. This CI result does not establish release gates, signed runtime behavior, accessibility, visual review or customer acceptance.

## Local integrated PR-head verification — 2026-12-06

Source commit: `55fdbcfd8838341870c7f19ae2f56ac554f27670` on local `codex/pr5-share-ready`; remote PR head `fb28bf7` has not yet received these changes. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). The app was built in Debug with code signing disabled.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- No separate app XCTest target. Shared UtilityFilesTests passed 4/4; real-folder measurement, allocated-space accuracy and safe recovery remain unverified.
- Unsigned app build: passed. Executable SHA-256: `81b1122a8830cc3dd110614918a487ee2fc5a4f856400401ea44c8dc9bc4df53`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-55fdb/Reclaim/Build/Products/Debug/Reclaim.app/Contents/MacOS/Reclaim`.

This checkpoint records build and synthetic unit-test evidence only. It does not pass any release hard gate. Signed sandbox behavior, runtime UX, manual accessibility, performance and customer acceptance remain unverified where applicable.

## Exact local PR-head verification — 2026-12-06

Source commit: `55fdbcfd8838341870c7f19ae2f56ac554f27670` on local `codex/pr5-share-ready`; remote PR head `fb28bf7fec65fcb30e7ebd1c287365c8bc42287b` has not yet received these commits. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- No app-specific XCTest target; shared UtilityFilesTests passed 4/4, including logical-size filtering and CSV output. Real-folder measurement and recovery remain unverified.
- Unsigned app build: passed. Executable SHA-256: `81b1122a8830cc3dd110614918a487ee2fc5a4f856400401ea44c8dc9bc4df53`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-55fdb/Reclaim/Build/Products/Debug/Reclaim.app/Contents/MacOS/Reclaim`.

This records compile and synthetic-test results only. It does not pass a release hard gate. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.
