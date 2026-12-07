# PrivateScribe release evidence

Current local source commit `50c2939d02a535cde47d177dc186a4ec75b7b387`; Apple Silicon, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), local ad-hoc Debug only.
Shared Swift tests: 37/37; PrivateScribe XCTest: 4/4, zero skips and zero runtime warnings. No production-signed build, real microphone run or domain review is recorded.

Record a link or reproducible command and observed outcome for each gate in [release gates](../../docs/RELEASE-GATES.md). Unknown blocks commercial release.

| Gate | Status | Evidence / limitation |
|---|---|---|
| G01 | unknown | Not validated |
| G02 | unknown | Not validated |
| G03 | unknown | Not validated |
| G04 | unknown | Not validated |
| G05 | unknown | Not validated |
| G06 | unknown | Not validated |
| G07 | unknown | Not validated |
| G08 | unknown | Not validated |
| G09 | unknown | Not validated |
| G10 | unknown | Not validated |
| G11 | unknown | Not validated |
| G12 | unknown | Not validated |
| G13 | unknown | Not validated |
| G14 | unknown | Not validated |
| G15 | unknown | Not validated |

## Primary workflow
Synthetic fixture, expected artifact, independent verification, actual time/error observations:

## User validation
Sample, target segment, unassisted completion, baseline comparator, repeated jobs, paid conversion, retention, refunds/support (record actual observations only):

## Score
Not scored until hard gates pass.

## Release decision
BLOCKED pending applicable evidence. Do not store customer data here.

## App icon slice — 2026-12-06

Source commit: a871ebcbcad7b1e468adb840bac19b7f5beae267. Three editable icon concepts were rendered with Pillow 12.3.0. The selected Trace to note marks master is RGB, 1024 × 1024 and text-free. A manifest check confirmed all 10 AppIcon images exist at their declared pixel sizes. xcodegen generate --spec Apps/PrivateScribe/project.yml passed; the target names AppIcon in its XcodeGen settings.

A local app build was not run: only 333 MiB remained on the data volume, and the earlier ScreenText build stopped before compilation because shared Swift caches were not writable. Hosted Mac Foundry CI run 47673843359 passed shared tests, all 15 app builds and app-specific unit tests on PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c, including this icon source. This is compile and unit-test evidence only; native runtime and hard release gates remain open. The icon does not imply diagnosis, compliance, source alignment or transcription accuracy. Finder/Dock/system appearance and independent review remain open.

## Hosted build validation — 2026-12-07

Icon source commit: a871ebcbcad7b1e468adb840bac19b7f5beae267. Hosted Mac Foundry CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359) passed on PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c: shared tests, smoke build, all 15 app builds and app-specific unit tests. This includes the AppIcon catalog and target setting. It is engineering build/test evidence only; no hard release gate passed. Native UI, signed distribution, system appearance and independent icon review remain unverified.

## Latest hosted build/test validation — 2026-12-07

Mac Foundry CI run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) on PR head `b6dcd3af002d67b593b15f4c56f0f7393cf98caf` passed shared package tests, the smoke build, all 15 app builds and the workflow's app-specific unit-test step. This app's target is included. This is compile and synthetic unit-test evidence only; it does not pass any product-specific hard release gate. Signed runtime, accessibility, privacy, recovery, domain assurance, localization, listing readiness and independent review remain open as applicable.


## Hosted CI — exact source b6dcd3a (2026-12-06)

- Source SHA: b6dcd3af002d67b593b15f4c56f0f7393cf98caf; PR test merge ref: c8e38b59204e7f101b4ce1bf1a90d54fb8110d31. Current PR head before this evidence-only update was c74344ebde3e1540a5cfbef7a63be4586af43583. The comparison contains documentation/listing/icon-source-note/upload-tool changes only; app source and project settings are unchanged from the tested source.
- [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404): macOS 15.8.2 arm64, Xcode 16.4, Swift 6.1.2. The shared Swift package tests, smoke build, all committed app builds, and app-specific unit-test steps passed. The full workflow run is the evidence for this app’s build/test target; it is not signed App Store distribution evidence.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed QA validator tests and catalog checks; Native UI and Maestro were skipped. No candidate-specific QA JSON, signed package, manual accessibility review, or clean-Mac distribution check is established here.
- This is engineering CI evidence only. **No G01–G15 hard gate is passed by this CI result; all statuses above remain unchanged.**

## App Store provisioning profile — 2026-12-07

- App Store Connect API readback confirms an ACTIVE `MAC_APP_STORE` profile for bundle ID `com.runlumi.privatescribe`, expiring 2027-09-21 and linked to the existing team `MAC_APP_DISTRIBUTION` certificate. Profile backup is stored locally at `key-backup/profiles/com.runlumi.privatescribe.provisionprofile` with owner-only permissions; the folder is Git-ignored.
- The matching private signing identity is not installed in this Mac's Keychain. **No G01–G15 hard gate is passed by profile creation; the app remains unsigned and unsubmitted.**

## App-created recording retention and recovery — source `50c2939d02a535cde47d177dc186a4ec75b7b387` (2026-12-08)

- The session model now belongs to the app rather than the window view. Closing a window stops recording and cancels transcription without deleting the app-created audio. A single pending recording is stored as `pending.m4a` in the app's sandboxed Application Support directory; session initialization loads only a regular, non-symlink file and leaves consent off. Notes and transcript remain in memory and are not saved. After export, deletion is opt-in and defaults off. A failed storage setup disables microphone recording; an existing pending path is never replaced.
- The new PrivateScribe Xcode suite passed **4/4, zero failures, no skips, zero runtime warnings**. Synthetic tests cover window-close preservation, reinitialization recovery with consent reset, explicit deletion while an unrelated imported-source fixture remains unchanged, and unavailable-storage refusal. They do not invoke AVAudioRecorder, microphone access, Speech, or any recognition model. Result bundle: `/private/tmp/mac-foundry-privatescribe-results/PrivateScribe-final2.xcresult`.
- Shared `swift test --disable-sandbox --manifest-cache=local` passed **37/37**. Standalone Debug build passed with local ad-hoc signing. Strict signature verification passed. Main executable SHA-256: `5cc297ab608d6d323476dbee841560de1325e4d21dc2ece95f1978f30dadd72e`; artifact: `/private/tmp/mac-foundry-privatescribe-derived/Build/Products/Debug/PrivateScribe.app/Contents/MacOS/PrivateScribe`.
- The test host created an empty owner-only Application Support `PrivateScribe/Recordings` directory in its app container; it left no recording file there. No user audio, transcript, microphone permission or customer data was accessed.
- Real window closure, force-quit recovery, audio-file playability, microphone permission, Speech accuracy, long sessions, VoiceOver, clinical/domain review and independent privacy review remain unverified. Transcript and notes do not recover after process restart. All G01–G15 gates remain unknown.

Commands, run from `Apps/PrivateScribe` unless noted:

- `xcodegen generate --spec project.yml`
- `env TMPDIR=/private/tmp/mac-foundry-privatescribe-derived/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-privatescribe-derived/ModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-privatescribe-derived/ModuleCache xcodebuild -quiet -project PrivateScribe.xcodeproj -scheme PrivateScribe -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-privatescribe-derived -packageCachePath /private/tmp/mac-foundry-privatescribe-derived/PackageCache -clonedSourcePackagesDirPath /private/tmp/mac-foundry-privatescribe-derived/SourcePackages -resultBundlePath /private/tmp/mac-foundry-privatescribe-results/PrivateScribe-final2.xcresult CODE_SIGN_IDENTITY=- test`
- `env TMPDIR=/private/tmp/mac-foundry-privatescribe-derived/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-privatescribe-derived/ModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-privatescribe-derived/ModuleCache xcodebuild -quiet -project PrivateScribe.xcodeproj -scheme PrivateScribe -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-privatescribe-derived -packageCachePath /private/tmp/mac-foundry-privatescribe-derived/PackageCache -clonedSourcePackagesDirPath /private/tmp/mac-foundry-privatescribe-derived/SourcePackages CODE_SIGN_IDENTITY=- build`
- `env TMPDIR=/private/tmp/mac-foundry-privatescribe-derived/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-privatescribe-derived/ModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-privatescribe-derived/ModuleCache swift test --disable-sandbox --manifest-cache=local --scratch-path /private/tmp/mac-foundry-privatescribe-results/shared-swift-scratch` (repository root)
- `xcrun xcresulttool get test-results summary --path /private/tmp/mac-foundry-privatescribe-results/PrivateScribe-final2.xcresult`
- `codesign --verify --deep --strict --verbose=2 /private/tmp/mac-foundry-privatescribe-derived/Build/Products/Debug/PrivateScribe.app`

This is local engineering evidence only. The Xcode test host's empty Application Support directory is the only host-side artifact; it contains no audio. The app's behavior under microphone permission changes, actual recording interruption, real process restart and speech recognition is still unknown.

## Native UI test overlay build-for-testing - source `256a5a88171beec67b43056fb00e4d2c2c049761`

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-local-20261208-0429` passed for all 15 app targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. The PrivateScribe overlay log and result bundle are under `/private/tmp/mac-foundry-native-ui-local-20261208-0429/PrivateScribe/` (`xcodebuild.log`, `Tests.xcresult`). Xcode used ad-hoc test signing (`CODE_SIGN_IDENTITY=-`); no production identity was used.

This action compiles the app and XCTest overlay only. **No test case ran.** It does not validate the running UI, accessibility, permissions, recovery or any G01-G15 gate.
