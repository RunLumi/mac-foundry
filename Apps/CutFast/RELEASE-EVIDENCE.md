# CutFast release evidence

Build, OS, hardware, reviewer: unknown. Source implementation only; no macOS runtime, signed build or UI review evidence yet.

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

[Run 47630445194](https://github.com/RunLumi/mac-foundry/actions/runs/47630445194) passed on PR #5 head `9fd7f147b37aa37c1bcb3777c2a9d3d85f7a1d8f`, using macOS 15 / Xcode 16.4. It passed shared package tests, the scaffold build, all 15 app builds, and 14 app-specific tests across ClipFlow (5), ScreenText (2), VoiceLocal (3) and WorkspaceFlow (4). Builds were unsigned. This CI result does not establish release gates, signed runtime behavior, accessibility, visual review or customer acceptance.
