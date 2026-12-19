# Current change: offline model engineering preview — 2026-12-10

Source-only implementation; no actual Xcode build, signing, native tests, coverage, benchmark, offline device run, screenshots or model asset packaging executed. Verify Swift 6 concurrency and binary linkage, generated resources, download cancellation, model integrity, audio decode and timestamp accuracy, existing chunk lifecycle, accessibility and license attribution. The prior evidence below applies to older source only and cannot certify this candidate. Production strategy gate unvalidated; keep draft.

---

# VoiceLocal release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `dd0ff9ce920375802b44d49d708b53a1988fd7ec8e086cc62715de27dd4c1e8b` at `/private/tmp/mac-foundry-pr5-derived/VoiceLocal/Build/Products/Debug/VoiceLocal.app/Contents/MacOS/VoiceLocal`. Three playback-state tests passed; actual AVAudioPlayer output and scope release remain untested on a device.

Earlier header from the App Store checkpoint branch (`codex/portfolio-execution-checkpoint`), kept for history:
> Unsigned Debug and signed App Store candidate evidence are recorded below. Runtime, UI and release-gate acceptance remain unverified.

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

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 650b057127f21abb4a511e214b60ceb048ca5f2823606ec5c5fed6b0132033ca.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build VoiceLocal (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.voicelocal version 0.1.0 (1); executable SHA-256 d645462f83d2993b05289d6df5dedb76b127cfd134fe8335ced3aa7e5d2419ff; app bundle tree SHA-256 196b52be6d1627f36d7f076f811bad201d72cd0ccd91c83f3fff107381f7131b.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `650b057127f21abb4a511e214b60ceb048ca5f2823606ec5c5fed6b0132033ca`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build VoiceLocal` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.voicelocal` version `0.1.0 (1)`; executable SHA-256 `d645462f83d2993b05289d6df5dedb76b127cfd134fe8335ced3aa7e5d2419ff`; app-tree SHA-256 `eb85b51134ce1378550d9ff61c8815917297a8849c9cdcb5fba68dec65a7b7f1`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/VoiceLocal/project.yml` SHA-256 `1a04dfdbf2ef878a68f349fb0ed2f0c9a433d146b9fcd7096406455df319d13d`. App icon assets were untracked local inputs; package SHA-256 identifies the exact candidate.
- Product: `com.runlumi.voicelocal` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry com.runlumi.voicelocal App Store 6XHCFMB9N9`, UUID `805ceb19-c892-4676-9e0e-11360e2d37fc`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/VoiceLocal-export/VoiceLocal.pkg`, 452864 bytes; SHA-256 `95665e43c6f9280fcb27febf62151ae702c273cdf1a0e86975469e1fed5c3627`; MD5 `d6d0f120b5a8eabf1a732c15445aab5a`.
- App Store Connect API readback: version `0.1.0` (`5b74511f-0657-45d6-9efe-e55c9b062c15`) is `PREPARE_FOR_SUBMISSION` with build `1` `211ff5d0-c634-4d4c-ae6b-c9997e7450d4`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime, accessibility, privacy, performance, visual and applicable G01–G15 evidence remain open; release remains blocked.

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

## VoiceLocal Swift 6 track inspection and exact-head CI — 2026-12-07

Mac Foundry run [47681241468](https://github.com/RunLumi/mac-foundry/actions/runs/47681241468) on prior head `05995a5` failed VoiceLocal compilation because async `loadTracks` returned non-Sendable `[AVAssetTrack]` at two call sites. Commit `b6dcd3a` adds a main-actor track inspector that checks audio-track presence inside AVFoundation's callback and returns only `Bool` across the async boundary. The app and synthetic export test use the helper.

On Apple Silicon with Xcode 27.2 / macOS 27.2 SDK, the unsigned Debug app build passed and VoiceLocal XCTest passed 10/10 with no skips. Main executable SHA-256: `e6ea5da6a71aafa24e0f76f140a82a35239c835b75e4aac5221d945122a4c434`. Result bundle: `/private/tmp/mac-foundry-pr5-voicelocal-derived/Logs/Test/Test-VoiceLocal-2026.12.07_01-02-53-+0700.xcresult`. The test used a temporary XcodeGen project with local package and entitlement paths; no production project file was changed.

The fix is covered by current hosted run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) on exact PR head `b6dcd3a`, which passed all 15 app builds and app-specific unit tests. This does not establish speech accuracy, real-device service availability, long-recording UX, offline/network behavior or any release hard gate.

## Resume identity, playback cleanup and segment alignment — local source tree `58f7412b612f007795b63dba4ecaafe65c65abe5` (2026-12-07)

The source fingerprint streams SHA-256 in 1 MiB chunks at transcription start and resume, with cancellation and a 512 MiB input cap. It requires stable identity metadata, checks it before and after hashing, and uses fresh size/date/file-identifier metadata between segments. The selected-file security scope opens before hashing; the full source read runs off the main actor. This adds one bounded full-file read at start and each resume; throughput at the 512 MiB cap has not been measured.

Playback releases its security scope after decode failure and before system sleep, in addition to normal finish and explicit stop. The observer uses Apple's documented [`NSWorkspace.willSleepNotification`](https://developer.apple.com/documentation/appkit/nsworkspace/willsleepnotification). Synthetic audio now uses tone markers at each 55-second boundary and verifies frequency near segment start/end, duration, audio track, size cap and unchanged-source hash.

The temporary CLI harness passed all 9 tests, including same-size content changes with preserved timestamp/file identifier, tone-coded segment boundaries, decode-error forwarding and stale playback callbacks. Xcode 27.2 `build-for-testing` passed for the app and test targets. Main executable SHA-256: `3dc4e848fb7a7e45f269ac62d8fda4e02d4083cc9d6c3694d55f6a15469ba3f7`; `VoiceLocal.debug.dylib` SHA-256: `667f6f77b1d0ea267f5abdc9a9cb5887020bbdc42c2182377ec48c258aebdeb0`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/.build/voicelocal-xcode/DerivedData/Build/Products/Debug/VoiceLocal.app`.

Hosted smoke `47682942404` passed Xcode 16.4 builds and the earlier VoiceLocal 10/10 suite at `b6dcd3a`, before this P2 hardening. Exact-head hosted validation of this source tree is pending. No recognition engine was run on user audio. Locale availability, speech accuracy, real playback and sleep interruption behavior remain unverified; partial results remain in memory and do not survive force quit.

## VoiceLocal P2 ad-hoc XCTest — source `e53821ac65ca80f76d1e1f1c15a3f0ef3b8a45a5` (2026-12-07)

Environment: Mac mini, arm64, macOS 27.2.1 (26B131), Xcode 27.2 (27B52). A temporary XcodeGen project was generated from `Apps/VoiceLocal/project.yml`; its local `MacFoundry` package and `App.entitlements` paths were made absolute in the temporary spec under `/private/tmp`. No repository project configuration was changed.

`xcodebuild test` completed with `12 passed, 0 failed, 0 skipped`. `xcresulttool get test-results summary` reports `Passed`, 12 tests and no runtime warnings. Coverage includes source fingerprint mutation/symlink checks, 55-second chunk planning, tone-coded segment alignment, unchanged source, private workspace cleanup, decode-error forwarding and playback lifecycle transitions. The app executable SHA-256 is `c16bc2c9ba767c8cdcfb044a8b267b081aad89621733e63533028423acb3d4b9`; test executable SHA-256 is `026067d2625e4177c6eb1e6ae0462a8503517c2eb251c8976ea04dc2c170dda6`. `codesign --verify --deep --strict` passed for the app and test bundle. Signing was local ad-hoc (`Sign to Run Locally`), not a production identity.

Result bundle: `/private/tmp/mac-foundry-voice-p2-adhoctest-tests.xcresult`. Build log: `/private/tmp/mac-foundry-voice-p2-adhoctest-xcodebuild.log`.

A runtime window was listed as 882 × 608, but the screenshot helper failed for both window-ID and window-region capture (`could not create image from window/rect`), even with Screen Recording permission granted and the tool escalated. No visual acceptance is claimed. The suite uses synthetic audio only; real speech accuracy, supported locale coverage, actual playback quality, sleep interruption and force-quit recovery remain unverified. Hosted CI on `b6dcd3a` predates this P2 source.

Command (temporary paths abbreviated only by line wrapping):

```sh
CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-voice-p2-signed-module-cache \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-voice-p2-signed-module-cache \
xcodebuild test \
  -project /private/tmp/mac-foundry-voice-p2-project/VoiceLocal.xcodeproj \
  -scheme VoiceLocal \
  -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath /private/tmp/mac-foundry-voice-p2-adhoctest-derived \
  -resultBundlePath /private/tmp/mac-foundry-voice-p2-adhoctest-tests.xcresult \
  -packageCachePath /private/tmp/mac-foundry-voice-p2-signed-package-cache \
  -clonedSourcePackagesDirPath /private/tmp/mac-foundry-voice-p2-signed-source-packages \
  -parallel-testing-enabled NO \
  CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=-
```

## Hosted CI — exact source b6dcd3a (2026-12-06)

- Source SHA: b6dcd3af002d67b593b15f4c56f0f7393cf98caf; PR test merge ref: c8e38b59204e7f101b4ce1bf1a90d54fb8110d31. Current PR head before this evidence-only update was c74344ebde3e1540a5cfbef7a63be4586af43583. The comparison contains documentation/listing/icon-source-note/upload-tool changes only; app source and project settings are unchanged from the tested source.
- [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404): macOS 15.8.2 arm64, Xcode 16.4, Swift 6.1.2. The shared Swift package tests, smoke build, all committed app builds, and app-specific unit-test steps passed. The full workflow run is the evidence for this app’s build/test target; it is not signed App Store distribution evidence.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed QA validator tests and catalog checks; Native UI and Maestro were skipped. No candidate-specific QA JSON, signed package, manual accessibility review, or clean-Mac distribution check is established here.
- This is engineering CI evidence only. **No G01–G15 hard gate is passed by this CI result; all statuses above remain unchanged.**

## App Store provisioning profile — 2026-12-07

- App Store Connect API readback confirms an ACTIVE `MAC_APP_STORE` profile for bundle ID `com.runlumi.voicelocal`, expiring 2027-09-21 and linked to the existing team `MAC_APP_DISTRIBUTION` certificate. Profile backup is stored locally at `key-backup/profiles/com.runlumi.voicelocal.provisionprofile` with owner-only permissions; the folder is Git-ignored.
- The matching private signing identity is not installed in this Mac's Keychain. **No G01–G15 hard gate is passed by profile creation; the app remains unsigned and unsubmitted.**

## Shared clipboard copy confirmation — source `eb478ee` (2026-12-08)

- The reviewed-transcript copy button now reports success only when `UtilityPicker.copy` verifies the text by reading it back. A failed write displays an error while leaving the transcript in the editor.
- Shared `swift test` at helper source `282d8cf` passed 52/52, including three FoundryUI tests for failed-write recovery and concurrent-owner preservation. The tests use a fake pasteboard; they do not touch `NSPasteboard.general`.
- A temporary SwiftPM executable target compiled the VoiceLocal sources. Its Mach-O executable SHA-256 is `05836f598485c7f1e775bc27cca6879a8731d604bbb9a734133a789c18576246`; this is not a packaged app, signed build or UI validation.
- An earlier configured Xcode attempt stopped before package resolution because the host's shared SwiftPM manifest cache was unwritable. The later QA-only Xcode run below passed the app test target. Real clipboard behavior, copy feedback in a running window, accessibility and all G01–G15 gates remain unverified.

## Native UI test overlay build-for-testing - source `256a5a88171beec67b43056fb00e4d2c2c049761`

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-local-20261208-0429` passed for all 15 app targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. The VoiceLocal overlay log and result bundle are under `/private/tmp/mac-foundry-native-ui-local-20261208-0429/VoiceLocal/` (`xcodebuild.log`, `Tests.xcresult`). Xcode used ad-hoc test signing (`CODE_SIGN_IDENTITY=-`); no production identity was used.

This action compiles the app and XCTest overlay only. **No test case ran.** It does not validate the running UI, accessibility, permissions, recovery or any G01-G15 gate.

## App XCTest after copy-feedback change — source tree `bb32a50406ed499dd47e6e0e37c4ab9dbf624487` (2026-12-08)

- Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). A temporary XcodeGen overlay used app/test bundle IDs `com.runlumi.qa.voicelocal` and `com.runlumi.qa.voicelocal.tests`; generated project/spec files were removed after testing.
- The `VoiceLocalTests` target passed **12/12** with ad-hoc test signing: nine audio-recognition chunk/export cases and three playback-lifecycle cases. The app executable SHA-256 is `ac92116dca7dd379c1c206f5080b92466c3b0bb209565f2fa7e8da15432b07c5`.
- The generated audio export case logged CoreMedia asset-creation/export permission messages plus URLAsset/AudioQueue diagnostics; its source-preservation and bounded-segment assertions passed. The suite did not request microphone permission or invoke a speech recognizer. The app host reported new saved state under the QA-only container; existing state was not touched.
- Logs and `.xcresult` are under `/private/tmp/mac-foundry-voicelocal-unit-run-20261208/`. This is app XCTest evidence only; copy feedback in a running window, real transcription/playback, accessibility, microphone permissions and all G01–G15 gates remain unverified.

## mac-improve 20261216-0230 — local evidence (2026-12-16 +07)

Source base: `5ea39b0` (origin/main) plus VoiceLocal improvement edits in this PR. Environment: Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.3 (27C47), Swift 6.4.2; builds on `/Volumes/SSD/mac-foundry-build/improve/VoiceLocal-20261216` using the cached Whisper XCFramework without downloading model weights.

- **Unit tests:** `xcodebuild build-for-testing` succeeded; `CGSSessionScreenIsLocked = true` blocked the normal `xcodebuild test` host, so the instrumented Debug app + `VoiceLocalTests.xctest` was launched with Xcode's test-injection environment: **23 executed, 0 failures** (AudioRecognitionChunk 9, PlaybackLifecycle 3, SpeechModelPolicy 3, Localization 3, VoiceLocalPresentation 5). Synthetic audio tests ran; no skips. Real XCTest-host execution, not an `xcodebuild test` launcher result.
- **Coverage:** instrumented Debug + `llvm-cov`: app sources **841/1902 lines (44.2%)**. AudioRecognitionChunks 317/340 (93.2%), PlaybackSupport 27/34 (79.4%), SpeechModels 68/171 (39.8%), TranscriptSession 25/593 (4.2%), WhisperLocalEngine 0/149 (0%), App.swift 338/544 (62.1%), VoiceLocalPresentation 66/71 (93.0%). Existing synthetic tests cover chunking/playback/model policy; recognition/engine paths require real models and are not unit-tested here.
- **Release build:** `xcodebuild build ... -configuration Release ... CODE_SIGNING_ALLOWED=NO` — **BUILD SUCCEEDED**. Host executable SHA-256 `681053fddcee09a1b62d40f74600e1edeec0eca1ebb1f00b4f6c16a975301758`; nine `.lproj` directories ship with `CFBundleDevelopmentRegion=en`; 54 catalog keys compile with no missing/extra.
- **Localization:** 54 host keys × nine languages. `TranscriptSession` statuses/errors, model labels/sizes, `SpeechModels`/`WhisperLocalEngine` errors and downloaded-model file names remain English.
- **Static check:** `URLSession` exists only in SpeechModels for explicit verified model downloads (existing feature); no audio upload/network code added. Strategy/QA/discovery files unchanged.
- **UI tests / visual review:** **not run** (screen locked). No new screenshots, dark mode, Increase Contrast, VoiceOver, minimum-size localized layout, microphone permission, real Whisper transcription, playback quality, signed offline first launch or independent review.
- **Unverified:** recognition accuracy/locale coverage, silence/hallucination behavior, playback/sleep interruption, force-quit recovery, signed runtime, native-speaker review and independent review. G01–G15 remain unknown; no gate promoted.

## Telemetry

2026-12-19: TelemetryKit added (on by default, Settings switch; it uses the existing network.client entitlement). The evidence above predates it; the next build must re-run the G10 privacy gate.
