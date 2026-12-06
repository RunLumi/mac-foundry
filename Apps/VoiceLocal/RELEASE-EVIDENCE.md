# VoiceLocal release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `dd0ff9ce920375802b44d49d708b53a1988fd7ec8e086cc62715de27dd4c1e8b` at `/private/tmp/mac-foundry-pr5-derived/VoiceLocal/Build/Products/Debug/VoiceLocal.app/Contents/MacOS/VoiceLocal`. Three playback-state tests passed; actual AVAudioPlayer output and scope release remain untested on a device. Hosted run `47632027411` passed on remote PR head `fb28bf7` (macOS 15 / Xcode 16.4). It predates local source `55fdbcfd`; it does not validate the changes recorded here. Fresh hosted CI is pending.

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

Hosted run `47632027411` passed on remote PR head `fb28bf7` (macOS 15 / Xcode 16.4). It predates local source `55fdbcfd`; it does not validate the changes recorded here. Fresh hosted CI is pending.

## Current local PR-head verification — 2026-12-06

Source commit: `6df2b60a11957bb5915a38b78a1864803e09782b` on local `codex/pr5-share-ready`; remote PR head `bed9c37b4bd60abfe469fe0dacb3f5acda984308` has not received this name-alignment/evidence update. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled. The generated Info.plist display name is `VoiceLocal`, matching the App Store record.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- PlaybackLifecycleTests passed 3/3. Speech accuracy, on-device service availability and supported-language coverage remain unverified.
- Unsigned app build: passed. Executable SHA-256: `d51ef570a854e39fb623b918bec9a1c100143e47d8a5a6130dbd378ea8247e9e`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-6df2b60/VoiceLocal/Build/Products/Debug/VoiceLocal.app/Contents/MacOS/VoiceLocal`.

This is compile and synthetic unit-test evidence only. No hard release gate is passed by this checkpoint. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.
