# ShareReady release evidence

Earlier portfolio validation on local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `2f93ceb8e6103d0c4961928c4ee346eb746ddb99ee19999d37f3f69c959d0ef1` at `/private/tmp/mac-foundry-pr5-derived/ShareReady/Build/Products/Debug/ShareReady.app/Contents/MacOS/ShareReady`. Two ShareReadyTests passed for image-only PDF reopen, page count/geometry, byte ceiling and source hash. The local video-preview and synthetic media validation are recorded below; a broad codec corpus and perceptual fidelity review remain open.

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

Primary acceptance: Use synthetic image, PDF and video fixtures. Independently check image decoding/orientation; every PDF page's appearance against the source and geometry; video playback, audio and duration; exact byte budgets; and unchanged source hashes. Test alpha, malformed and oversized inputs, cancellation, crash recovery and existing-destination refusal. The PDF preview plus synthetic structural checks do not establish page-render fidelity. The synthetic video/audio fixture checks one output decode and track/sample presence, not perceptual fidelity, broad codecs, live AVPlayer use or force-quit recovery. Keep all hard gates unknown, including G03, G08 and G11.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

## Current revision
Image-to-JPEG, image-only PDF (up to 30 pages) and lossy short MP4 (up to five minutes) compression with actual output byte limit and basic readback. Video output has a native AVKit review player backed by a 0700 temporary directory, removed on source/budget reset or window close; force-quit cleanup remains unverified. Output readback checks that a source audio track remains. A synthetic H.264/MOV plus WAV fixture verifies output byte limit, duration, video frame decoding, audio sample decoding and unchanged source hash. This does not establish perceptual picture/audio fidelity or broad codec coverage. PDF loses interactive/text structures; not redaction.
Required evidence: Verify image quality/orientation, PDF page appearance/geometry and video playback/audio/duration independently; exact byte budget and unchanged source for each; test permission, disk, cancellation and crash recovery. No live AVPlayer playback, perceptual media review or force-quit test was run.
The exact local app test/build evidence is below; no release gate is passed.

## Exact local video/audio validation — source `a1d5100fbd6a9f071dcabe1c7d9ad4d167ba58fc`

Apple Silicon, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. The generated Info.plist display name is `ShareReady for Mac`. XcodeGen generated the project. The app-specific XCTest target passed 7/7: PDFBudgetTests 2, VideoBudgetTests 1, VideoPreviewLifecycleTests 4. The media test writes 24 H.264 frames and a sine-wave WAV track, composes a one-second MOV source, compresses to MP4, then checks the 2 MB ceiling, duration, video track, decoded frame, decoded PCM audio sample and unchanged source hash. The unsigned app build passed. Main executable SHA-256: `8184f5ef39180f8eb9f6ea3b0b0040d5a5d25e14201442e41e5784e58dba5da8` at `/private/tmp/mac-foundry-share-ready-current-build/Build/Products/Debug/ShareReady.app/Contents/MacOS/ShareReady`.

The shared `swift test` run was not clean on this host: the normal invocation stopped before compilation with `sandbox_apply: Operation not permitted`. Retrying with `--disable-sandbox --manifest-cache=local` built and ran 32 tests, but 13 scan assertions failed in unchanged `PhotoSimilarityTests` and `UtilityFilesTests` because scans returned zero files; the other 19 passed. Hosted run `47651104168` passed on remote head `771ecb7`, but predates this source.

No live AVPlayer interaction, perceptual picture/audio fidelity, broad codec matrix, visual review or force-quit cleanup was tested. All release gates remain unknown.

## Hosted CI — 2026-12-06

Hosted run [47651104168](https://github.com/RunLumi/mac-foundry/actions/runs/47651104168) passed on remote PR head `771ecb7` (macOS 15 / Xcode 16.4), including shared tests, scaffold, all app builds and app-specific XCTest. It predates local source `a1d5100`; fresh CI for the media fixture is pending.

## App Store display-name build check — source `6df2b60` (2026-12-06)

Source commit: `6df2b60a11957bb5915a38b78a1864803e09782b` on local `codex/pr5-share-ready`; remote PR history at `02cdc70` includes this name-alignment/evidence update. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled. The generated Info.plist display name is `ShareReady for Mac`, matching the App Store record.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- PDFBudgetTests passed 2/2. They check reopen, page count, page geometry, byte ceiling and unchanged source hash; visual fidelity and runtime page review remain unverified.
- Unsigned app build: passed. Executable SHA-256: `edc3277a831f38d24a92badd5bd2387a14ba97da1a5d7f68a0da45bd9367d768`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-6df2b60/ShareReady/Build/Products/Debug/ShareReady.app/Contents/MacOS/ShareReady`.

This is compile and synthetic unit-test evidence only. No hard release gate is passed by this checkpoint. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.

## Local App Store icon build — source `153c1e8fd6f33bf33760395a8ae5086a2730159f`

Source commit: `153c1e8fd6f33bf33760395a8ae5086a2730159f` on local `codex/pr5-share-ready`; remote PR head `02cdc708aee5fc48b9858942b3db33f58ba1d3dc` does not include it yet. Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), unsigned Debug.

- `xcodegen generate --spec project.yml` completed.
- Command: `env TMPDIR=/private/tmp/mac-foundry-pr5/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-pr5/ClangModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-pr5/ClangModuleCache xcodebuild -project ShareReady.xcodeproj -scheme ShareReady -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-pr5/DerivedData/ShareReady -packageCachePath /private/tmp/mac-foundry-pr5/PackageCache -clonedSourcePackagesDirPath /private/tmp/mac-foundry-pr5/SourcePackages CODE_SIGNING_ALLOWED=NO build` — passed.
- `CFBundleIconName=AppIcon`; `assetutil` reports ten AppIcon renditions at 16, 32, 64, 128, 256, 512 and 1024 px. The extracted 256 px `AppIcon.icns` was visually inspected.
- Main executable SHA-256: `c1457ed4af1b490c3244c5f005b0a1044fb525ffd5595b6caf7d1aae02ea7eda`; artifact: `/private/tmp/mac-foundry-pr5/DerivedData/ShareReady/Build/Products/Debug/ShareReady.app/Contents/MacOS/ShareReady`.

This is an unsigned build and raster review only. The media-fixture/playback/audio, native UI, Finder/Dock/system appearance, signed sandbox and hard release gates remain open. No app tests were rerun because application logic did not change; the preview tests from source `03b4af8` passed 4/4 earlier.

## Latest exact-build verification — source `1b64d567fa3e1b2b8f94daa812ae3f26f7a1e547` (2026-12-06)

Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Debug, `CODE_SIGNING_ALLOWED=NO`. `xcodegen generate --spec project.yml` succeeded. `xcodebuild test` passed 7/7: PDFBudgetTests 2, VideoBudgetTests 1, VideoPreviewLifecycleTests 4. The H.264/MOV plus WAV fixture verified a decoded output frame and audio sample, duration, the 2 MB cap and the unchanged source hash. The unsigned Debug `xcodebuild build` also passed. `CFBundleDisplayName` reads `ShareReady for Mac`.

- Executable SHA-256: `110490b1cffdad29c7c0b4bf36e2216572dcf993722256a48da7d863fde90f2e`.
- Build artifact: `/Volumes/SANDISK-Data/mac-foundry/.build/share-ready-1b64d56/derived/Build/Products/Debug/ShareReady.app/Contents/MacOS/ShareReady`.
- Result bundle: `/Volumes/SANDISK-Data/mac-foundry/.build/share-ready-1b64d56/tests.xcresult`.
- The new QA validator suite passed 10/10 with `python3 -m unittest discover -s qa/tests -v`.
- The shared `swift test --disable-sandbox --manifest-cache=local` run executed 32 tests: 13 scan assertions failed (10 in PhotoSimilarityTests and 3 in UtilityFilesTests) because scan results were empty; 19 passed. A later retry using a workspace scratch path stopped before tests because `mkdtemp` in the host's Darwin temp folder reported no space. The shared suite is not green on this host.

This verifies a local unsigned build and synthetic tests only. No live AVPlayer/audio listening, perceptual media review, broad codec coverage, force-quit cleanup, native UI review or release gate passed. All applicable release gates remain unknown.

## Audio review copy cleanup — source `43dafd83eca763e51551e96b71e7deed4228c98f` (2026-12-06)

Removed the duplicate audio-track-retained sentence from the output review. The remaining copy says to play and listen before sharing. No compression or lifecycle logic changed.

Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Debug, `CODE_SIGNING_ALLOWED=NO`. XcodeGen succeeded; app XCTest passed 7/7 and the unsigned Debug build passed. The QA validator suite passed 10/10 on this source.

- `CFBundleDisplayName`: `ShareReady for Mac`.
- Main executable SHA-256: `be96579050476444d2c6e8b566215d492518c971630388ee96f6256ca1e8ac1a`.
- `ShareReady.debug.dylib` SHA-256: `c13b217e85196d5ed39b4b1cb327448474dc0c93662cf62095c657ec8cf7f090`.
- App artifact: `/Volumes/SANDISK-Data/mac-foundry/.build/share-ready-43dafd8/derived/Build/Products/Debug/ShareReady.app`.
- Test result bundle: `/Volumes/SANDISK-Data/mac-foundry/.build/share-ready-43dafd8/tests.xcresult`.

The shared `swift test` suite was not rerun after this UI-copy-only change. Its last run on parent source `1b64d56` had 13 scan failures and 19 passes; see the prior exact-build record. No live AVPlayer/audio review, perceptual media check, force-quit cleanup, native UI review or release gate passed.

## Hosted PR validation — 2026-12-06

- PR head `64d7808a68f98ac57aeda992b2dd3f10d34bfd6b` contains app source `43dafd83eca763e51551e96b71e7deed4228c98f` plus documentation. Mac Foundry CI [run 47660201111](https://github.com/RunLumi/mac-foundry/actions/runs/47660201111) passed shared tests, smoke build, all 15 app builds and app-specific tests.
- Foundry Release QA [run 47660201276](https://github.com/RunLumi/mac-foundry/actions/runs/47660201276) passed its evidence-validator tests and catalog check. Native UI and Maestro jobs were skipped; this does not verify candidate UI or product acceptance.
- These hosted checks do not establish live AVPlayer/audio use, visual/accessibility review, crash recovery or any release gate.

## Hosted CI after ClipFlow and QuietWeb integration — PR head `518e82f` (2026-12-06)

- Mac Foundry CI [run 47662387237](https://github.com/RunLumi/mac-foundry/actions/runs/47662387237) passed shared tests, smoke build, all 15 app builds and app-specific tests. It covered the unchanged ShareReady app source `43dafd83eca763e51551e96b71e7deed4228c98f` plus the later icon/documentation integration.
- Foundry Release QA [run 47662387295](https://github.com/RunLumi/mac-foundry/actions/runs/47662387295) passed validator/catalog checks; native UI and Maestro jobs were skipped.
- No live AVPlayer/audio use, visual/accessibility review, crash recovery or release gate was verified by these runs.

## Latest hosted build/test validation — 2026-12-07

Mac Foundry CI run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) on PR head `b6dcd3af002d67b593b15f4c56f0f7393cf98caf` passed shared package tests, the smoke build, all 15 app builds and the workflow's app-specific unit-test step. This app's target is included. This is compile and synthetic unit-test evidence only; it does not pass any product-specific hard release gate. Signed runtime, accessibility, privacy, recovery, domain assurance, localization, listing readiness and independent review remain open as applicable.


## Hosted CI — exact source b6dcd3a (2026-12-06)

- Source SHA: b6dcd3af002d67b593b15f4c56f0f7393cf98caf; PR test merge ref: c8e38b59204e7f101b4ce1bf1a90d54fb8110d31. Current PR head before this evidence-only update was c74344ebde3e1540a5cfbef7a63be4586af43583. The comparison contains documentation/listing/icon-source-note/upload-tool changes only; app source and project settings are unchanged from the tested source.
- [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404): macOS 15.8.2 arm64, Xcode 16.4, Swift 6.1.2. The shared Swift package tests, smoke build, all committed app builds, and app-specific unit-test steps passed. The full workflow run is the evidence for this app’s build/test target; it is not signed App Store distribution evidence.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed QA validator tests and catalog checks; Native UI and Maestro were skipped. No candidate-specific QA JSON, signed package, manual accessibility review, or clean-Mac distribution check is established here.
- This is engineering CI evidence only. **No G01–G15 hard gate is passed by this CI result; all statuses above remain unchanged.**

## App Store provisioning profile — 2026-12-07

- App Store Connect API readback confirms an ACTIVE `MAC_APP_STORE` profile for bundle ID `com.runlumi.shareready`, expiring 2027-09-21 and linked to the existing team `MAC_APP_DISTRIBUTION` certificate. profile created Profile backup is local at `key-backup/profiles/com.runlumi.shareready.provisionprofile` with owner-only permissions; the folder is Git-ignored.
- The matching private signing identity is not installed in this Mac's Keychain. **No G01–G15 hard gate is passed by profile creation; the app remains unsigned and unsubmitted.**

## Native UI test overlay build — source `c340e260` (2026-12-08)

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-build-20261208` completed successfully for all 15 targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. Per-app logs and `.xcresult` bundles are under `/private/tmp/mac-foundry-native-ui-build-20261208/<App>/`.

This compiled the test-only XCTest overlays; **no UI test case ran**. It does not establish native runtime behavior, accessibility, permissions, recovery or any G01–G15 gate. No production signing, upload or submission occurred.
