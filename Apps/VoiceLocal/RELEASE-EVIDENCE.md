# VoiceLocal release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `dd0ff9ce920375802b44d49d708b53a1988fd7ec8e086cc62715de27dd4c1e8b` at `/private/tmp/mac-foundry-pr5-derived/VoiceLocal/Build/Products/Debug/VoiceLocal.app/Contents/MacOS/VoiceLocal`. Three playback-state tests passed; actual AVAudioPlayer output and scope release remain untested on a device.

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

Hosted run [47646624649](https://github.com/RunLumi/mac-foundry/actions/runs/47646624649) passed on PR test merge ref `9cdb05707abbb6b9be96e039c70ed47edb52085c` for head `6fea3c46558d041c6c543939d6a698d8bdab6135` (macOS 15 / Xcode 16.4), including shared tests, scaffold, all app builds and app-specific XCTest. This is engineering validation only; release gates remain unknown.

## Current local PR-head verification — 2026-12-06

Source commit: `6df2b60a11957bb5915a38b78a1864803e09782b` on local `codex/pr5-share-ready`; remote PR head `6fea3c46558d041c6c543939d6a698d8bdab6135` includes this name-alignment/evidence update. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled. The generated Info.plist display name is `VoiceLocal`, matching the App Store record.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- PlaybackLifecycleTests passed 3/3. Speech accuracy, on-device service availability and supported-language coverage remain unverified.
- Unsigned app build: passed. Executable SHA-256: `d51ef570a854e39fb623b918bec9a1c100143e47d8a5a6130dbd378ea8247e9e`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-6df2b60/VoiceLocal/Build/Products/Debug/VoiceLocal.app/Contents/MacOS/VoiceLocal`.

This is compile and synthetic unit-test evidence only. No hard release gate is passed by this checkpoint. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.

## App icon slice — 2026-12-06

Source commit: 99ac7055a603276516b6429a138268c0cd5a459d. Three editable icon concepts were rendered with Pillow 12.3.0. The selected Wave to lines master is RGB, 1024 × 1024 and text-free. A manifest check confirmed all 10 AppIcon images exist at their declared pixel sizes. xcodegen generate --spec Apps/VoiceLocal/project.yml passed; the target names AppIcon in its XcodeGen settings.

A local app build was not run: only 339 MiB remained on the data volume, and the earlier ScreenText build stopped before compilation because shared Swift caches were not writable. The latest hosted checks predate this VoiceLocal source. No VoiceLocal build, runtime, or hard-gate pass is claimed until CI covers this commit. Finder/Dock/system appearance and independent review remain open.

## Bounded long-recording transcription slice — source `278827d44fa104f34203cc6d048bafca74b6700d` (2026-12-06)

- Added a two-hour/512 MiB source cap, sequential 55-second recognition segments, temporary M4A export/readback, a 64 MiB per-segment limit, source fingerprint recheck and 0700 per-session temp workspace.
- 55 seconds stays below Apple's [SFSpeechRecognizer guidance](https://developer.apple.com/documentation/speech/sfspeechrecognizer) to plan for a one-minute request limit. Recognition still requires a supported on-device locale; the app has no cloud fallback.
- Completed segment transcripts and absolute word times remain in memory while the window stays open. Pause/resume continues at the next segment; cancelling retries the current unfinished segment. No checkpoint is persisted across app restart. Segment boundaries and temporary AAC conversion may affect recognition; review against source. Source playback remains limited to 64 MiB because the current preview uses AVAudioPlayer.
- Added seven synthetic tests for bounded chunk coverage, invalid limits, checkpoint resume/order/timestamps, source identity and symlink rejection, private temp cleanup, and M4A chunk duration/audio-track/size readback with unchanged source hash.
- Focused tests and the unsigned build were **not run in this worker** because the lead is serializing Xcode runs while several app slices integrate. No test or build pass is claimed for `278827d`; exact-build evidence remains pending. Signed offline behavior, speech accuracy/locale coverage, live audio output, force-quit recovery, UI/accessibility and all release gates remain unknown.

## Integrated long-recording slice validation — source tree `c1974d8108da3c5ac70f040da4d9d97e1c993520` (2026-12-07)

Xcode exposed and the integration fixed two source-build errors in `TranscriptSession`: the catch binding shadowed the session's `error` property, and `releasePlaybackScope()` was called but missing. The missing method now stops and clears the playback security scope. `AudioSourceFingerprint.read` also clears cached URL resource values before rechecking the source; the synthetic test had shown a same-URL size change returning stale metadata. The test target now imports its `FoundryCore` dependency explicitly and indexes `floatChannelData` as a pointer.

`xcodebuild build-for-testing` passed for the VoiceLocal app and test targets. The unsigned Debug app executable SHA-256 is `3dc4e848fb7a7e45f269ac62d8fda4e02d4083cc9d6c3694d55f6a15469ba3f7`; `VoiceLocal.debug.dylib` SHA-256 is `20cc161ff3bdd0910d091106467414000c1e77a36d066231eae92aa302b43c80`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/.build/voicelocal-xcode/DerivedData/Build/Products/Debug/VoiceLocal.app`.

A temporary SwiftPM harness copied the integrated chunking/export source and tests and linked local `MacFoundry`; all 7 tests passed. This covers segment planning/checkpoints, source mutation and symlink checks, private temp cleanup, M4A audio-track/duration/size readback, and unchanged source hash. The Xcode-host run did not reach XCTest: two read-only process samples showed the app in dyld `open` before test code loaded. I stopped that run; it has no test result. Recognition accuracy, supported device locales, actual speech-service availability, hardware playback, force-quit recovery, UI/accessibility and all release gates remain unverified.

## Hosted Swift 6.1 compatibility fix — source `b7c8307c04f2dd935d3065e4e4575d64e2a1b399` (2026-12-07)

Hosted smoke run [47680135375](https://github.com/RunLumi/mac-foundry/actions/runs/47680135375) on PR head `464f71e` passed shared tests and the scaffold app, then failed while building all apps. Xcode 16.4 / Swift 6.1.2 reported that `AVAsset.loadTracks(withMediaType:)` returned non-Sendable `[AVAssetTrack]` across the main actor at the source-audio and exported-segment checks.

The merged `AudioTrackInspector` now keeps AVAssetTrack values inside AVFoundation's callback and returns only `Bool`. Hosted smoke run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) at head `b6dcd3a` passed shared tests, the scaffold, all 15 app builds and all 9 app-specific Xcode test commands (10 XCTest suites). The VoiceLocal tests passed 10/10. The evidence validator passed; Native UI and Maestro were skipped. This validates the Xcode 16.4 compatibility fix before the later resume/playback hardening below.

## Source integrity, playback cleanup and segment alignment — local source tree `58f7412b612f007795b63dba4ecaafe65c65abe5` (2026-12-07)

The source fingerprint now streams SHA-256 in 1 MiB chunks at transcription start and resume, with cancellation and a 512 MiB input cap. It also requires at least one stable filesystem identity field and verifies metadata before and after hashing. Per-segment checks compare fresh size, modification date and file identifier without rereading the entire source. The selected-file security scope is opened before hashing, which runs off the main actor. This adds one bounded full-file read at start and each resume; throughput on a 512 MiB recording has not been measured.

Playback now releases the selected audio's security scope after decode failure and before system sleep, in addition to normal finish and explicit stop. Apple documents [`NSWorkspace.willSleepNotification`](https://developer.apple.com/documentation/appkit/nsworkspace/willsleepnotification) as a notification posted before device sleep; the observer uses the workspace's notification center. The segment test now uses tone markers at each 55-second boundary and checks frequency near the exported segment start and end, alongside duration, audio track, size cap and unchanged-source hash.

The temporary CLI harness passed all 9 VoiceLocal tests, including same-size content changes with preserved timestamp/resource ID, tone-coded segment boundaries, decode-error forwarding and stale callbacks. Xcode 27.2 `build-for-testing` passed for the app and test targets. Main executable SHA-256: `3dc4e848fb7a7e45f269ac62d8fda4e02d4083cc9d6c3694d55f6a15469ba3f7`; `VoiceLocal.debug.dylib` SHA-256: `667f6f77b1d0ea267f5abdc9a9cb5887020bbdc42c2182377ec48c258aebdeb0`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/.build/voicelocal-xcode/DerivedData/Build/Products/Debug/VoiceLocal.app`.

Hosted smoke `47682942404` passed the callback-based Xcode 16.4 track-inspection fix and the prior VoiceLocal 10/10 Xcode suite on `b6dcd3a`; it predates the source-hash, playback cleanup and tone-boundary changes. Those P2 changes have local CLI/build evidence but still need exact-head hosted validation. The local app-host XCTest runner remains stuck in dyld before XCTest begins.

No recognition engine was run against user audio. Speech accuracy, locale/device availability, actual hardware playback and system-sleep interruption behavior remain unverified. Full source SHA-256 is recomputed on resume; partial transcripts remain in memory and do not survive force quit. Release gates remain unknown.
