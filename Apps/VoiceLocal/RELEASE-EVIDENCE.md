# VoiceLocal release evidence

Local source commit `2b6d411ce0481113b59c5da2529bdf9b561ca08a`; Apple Silicon Mac mini, macOS 27.2.1, Xcode 27.2 (27B52), unsigned Debug. The VoiceLocal XCTest target passed 3 lifecycle-state tests and the app built. These tests do not exercise real AVAudioPlayer device output. No signed offline/network inspection or visual review is recorded.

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

Primary acceptance: State tests cover natural playback finish, replay, manual stop and stale completion callbacks. They do not observe actual security-scoped resource release or hardware audio output; verify both at runtime. Test known synthetic speech, denial, local-recognition unavailability, timeout, cancellation and final review/export. Verify signed offline behavior and no network fallback. Original audio remains unchanged. G03/G09/G10/G15 remain unknown.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

## Hosted CI — 2026-12-06

[Run 47630445194](https://github.com/RunLumi/mac-foundry/actions/runs/47630445194) passed on PR #5 head `9fd7f147b37aa37c1bcb3777c2a9d3d85f7a1d8f`, using macOS 15 / Xcode 16.4. It passed shared package tests, the scaffold build, all 15 app builds, and 14 app-specific tests across ClipFlow (5), ScreenText (2), VoiceLocal (3) and WorkspaceFlow (4). Builds were unsigned. This CI result does not establish release gates, signed runtime behavior, accessibility, visual review or customer acceptance.

## Local integrated PR-head verification — 2026-12-06

Source commit: `55fdbcfd8838341870c7f19ae2f56ac554f27670` on local `codex/pr5-share-ready`; remote PR head `fb28bf7` has not yet received these changes. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). The app was built in Debug with code signing disabled.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- App-specific PlaybackLifecycleTests passed 3/3. Actual speech accuracy, offline-service availability, language coverage and long-recording limits remain unverified.
- Unsigned app build: passed. Executable SHA-256: `d51ef570a854e39fb623b918bec9a1c100143e47d8a5a6130dbd378ea8247e9e`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-55fdb/VoiceLocal/Build/Products/Debug/VoiceLocal.app/Contents/MacOS/VoiceLocal`.

This checkpoint records build and synthetic unit-test evidence only. It does not pass any release hard gate. Signed sandbox behavior, runtime UX, manual accessibility, performance and customer acceptance remain unverified where applicable.

## Exact local PR-head verification — 2026-12-06

Source commit: `55fdbcfd8838341870c7f19ae2f56ac554f27670` on local `codex/pr5-share-ready`; remote PR head `fb28bf7fec65fcb30e7ebd1c287365c8bc42287b` has not yet received these commits. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- PlaybackLifecycleTests passed 3/3. Speech accuracy, on-device service availability and supported-language coverage remain unverified.
- Unsigned app build: passed. Executable SHA-256: `d51ef570a854e39fb623b918bec9a1c100143e47d8a5a6130dbd378ea8247e9e`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-55fdb/VoiceLocal/Build/Products/Debug/VoiceLocal.app/Contents/MacOS/VoiceLocal`.

This records compile and synthetic-test results only. It does not pass a release hard gate. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.
