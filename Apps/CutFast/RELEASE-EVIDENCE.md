# CutFast release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `fa375e4d6d0184020b125091224192ae26636379335ba486dbcc08007d22abcd` at `/private/tmp/mac-foundry-pr5-derived/CutFast/Build/Products/Debug/CutFast.app/Contents/MacOS/CutFast`. Eight TempRecoveryTests passed, including directory-swap/symlink defense; no actual force-quit/relaunch or media-output workflow was run. Hosted run `47632027411` passed on remote PR head `fb28bf7` (macOS 15 / Xcode 16.4). It predates local source `55fdbcfd`; it does not validate the changes recorded here. Fresh hosted CI is pending.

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

Primary acceptance: Use synthetic MOV with audio/video tracks, trim a known interval, independently check streams, timestamps, duration, playable output and unchanged input. Test incompatible codecs, cancellation, disk exhaustion and existing destination. Do not claim frame accuracy or universal losslessness.

## Local recovery implementation evidence

Source commit: `75988c24e0e1ec23321d5289312388389a6f3601`. Environment: Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52). Builds were unsigned.

- `python3 scripts/foundry.py build CutFast` — passed.
- `xcodebuild -quiet -project Apps/CutFast/CutFast.xcodeproj -scheme CutFast -configuration Debug -destination platform=macOS -derivedDataPath /private/tmp/mac-foundry-cutfast-race-tests CODE_SIGNING_ALLOWED=NO test` — 8 tests passed, 0 failed.
- `swift test --cache-path /private/tmp/mac-foundry-cutfast-swiftpm --scratch-path /private/tmp/mac-foundry-cutfast-swift-build` — 30 tests passed, 0 failed.
- Synthetic filesystem tests cover stale cleanup, the 24-hour freshness boundary, active-process retention, malformed/unrelated names, unknown contents, symlinked job folders, symlinked outputs, unchanged source bytes, and a deterministic directory swap to a symlink between validation and deletion. Cleanup uses open directory descriptors plus `openat`, `fstatat(AT_SYMLINK_NOFOLLOW)`, and `unlinkat`; it never deletes target files through a swapped link.

These tests do not force-quit a real AVFoundation export or relaunch the app. G03 remains **unknown**; no runtime recovery, signed-sandbox, or secure-deletion claim is made.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

## Hosted CI — 2026-12-06

Hosted run `47632027411` passed on remote PR head `fb28bf7` (macOS 15 / Xcode 16.4). It predates local source `55fdbcfd`; it does not validate the changes recorded here. Fresh hosted CI is pending.
## Local integrated PR-head verification — 2026-12-06

Source commit: `55fdbcfd8838341870c7f19ae2f56ac554f27670` on local `codex/pr5-share-ready`; remote PR head `fb28bf7` has not yet received these changes. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). The app was built in Debug with code signing disabled.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- App-specific TempRecoveryTests passed 8/8. These are filesystem tests; force-quit during a real AVFoundation export and relaunch recovery remain unverified.
- Unsigned app build: passed. Executable SHA-256: `e3f451b12cfd6789e69c25a769df21c771b0c73a41ab9928f11dba2c9a64086a`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-55fdb/CutFast/Build/Products/Debug/CutFast.app/Contents/MacOS/CutFast`.

This checkpoint records build and synthetic unit-test evidence only. It does not pass any release hard gate. Signed sandbox behavior, runtime UX, manual accessibility, performance and customer acceptance remain unverified where applicable.

## Exact local PR-head verification — 2026-12-06

Source commit: `55fdbcfd8838341870c7f19ae2f56ac554f27670` on local `codex/pr5-share-ready`; remote PR head `fb28bf7fec65fcb30e7ebd1c287365c8bc42287b` has not yet received these commits. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- TempRecoveryTests passed 8/8. They exercise filesystem recovery and symlink/race cases, not force-quit during a real AVFoundation export.
- Unsigned app build: passed. Executable SHA-256: `e3f451b12cfd6789e69c25a769df21c771b0c73a41ab9928f11dba2c9a64086a`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-55fdb/CutFast/Build/Products/Debug/CutFast.app/Contents/MacOS/CutFast`.

This records compile and synthetic-test results only. It does not pass a release hard gate. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.
