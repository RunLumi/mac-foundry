# ShareReady release evidence

Earlier portfolio validation on local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `2f93ceb8e6103d0c4961928c4ee346eb746ddb99ee19999d37f3f69c959d0ef1` at `/private/tmp/mac-foundry-pr5-derived/ShareReady/Build/Products/Debug/ShareReady.app/Contents/MacOS/ShareReady`. Two ShareReadyTests passed for image-only PDF reopen, page count/geometry, byte ceiling and source hash. The local video-preview and synthetic media validation are recorded below; a broad codec corpus and perceptual fidelity review remain open.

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

Primary acceptance: Use synthetic image, PDF and video fixtures. Independently check image decoding/orientation; every PDF page's appearance against the source and geometry; video playback, audio and duration; exact byte budgets; and unchanged source hashes. Test alpha, malformed and oversized inputs, cancellation, crash recovery and existing-destination refusal. The PDF preview plus synthetic structural checks do not establish page-render fidelity. The synthetic video/audio fixture checks one output decode and track/sample presence, not perceptual fidelity, broad codecs, live AVPlayer use or force-quit recovery. Keep all hard gates unknown, including G03, G08 and G11.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: d6db973b3962ea81439d110636bccb6a33ff01d9897ba4fd1dc9626aefde3f88.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build ShareReady (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.shareready version 0.1.0 (1); executable SHA-256 ca0d004b13c00a6b6f436573d0869028942dbe9789a7b6adaa678a99d6b63e03; app bundle tree SHA-256 f42b048ba2c5ba2e9815e1b3205f47bb54e64c4c25b5e68a06967e7dac204a8f.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `d6db973b3962ea81439d110636bccb6a33ff01d9897ba4fd1dc9626aefde3f88`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build ShareReady` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.shareready` version `0.1.0 (1)`; executable SHA-256 `ca0d004b13c00a6b6f436573d0869028942dbe9789a7b6adaa678a99d6b63e03`; app-tree SHA-256 `73fd1488dd8a72edfe1e1f3f31416f64754ba0e7c2567a34dd5270b124ad9ef1`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/ShareReady/project.yml` SHA-256 `3f12431f88fd825c7ea6d7143068b029f97d44ad0b4b5d1057f97a5d251140fa`. App icon assets were untracked local inputs; package SHA-256 identifies the exact candidate.
- Product: `com.runlumi.shareready` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry com.runlumi.shareready App Store 6XHCFMB9N9`, UUID `8f56a320-f8e4-477f-a2c2-34fc4f868e84`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/ShareReady-export/ShareReady.pkg`, 445918 bytes; SHA-256 `de92b907698ca7d3197b801244d02772457c211265d3cbd28bca420091ebb782`; MD5 `5c3ac4a945c3b77419eb8b3bfc02bad2`.
- App Store Connect API readback: version `0.1.0` (`f7027a71-b956-40eb-a013-2b32f1a0e5d7`) is `PREPARE_FOR_SUBMISSION` with build `1` `1da0f0aa-6e4e-46c2-a9b2-cd7b7c919c12`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime, accessibility, privacy, performance, visual and applicable G01–G15 evidence remain open; release remains blocked.

## Current revision
Image-to-JPEG, image-only PDF (up to 30 pages) and lossy short MP4 (up to five minutes) compression with actual output byte limit and basic readback. Video output has a native AVKit review player backed by a 0700 temporary directory, removed on source/budget reset or window close. On the next launch, ShareReady removes marked preview jobs only when the recorded owner process is inactive and the folder, marker, and regular output files pass allowlist checks. The app shows a dismissible notice that the temporary preview was discarded and the source is unchanged. Active jobs and malformed, unknown, or symlinked entries remain. Actual force-quit/relaunch remains unverified. Output readback checks that a source audio track remains. A synthetic H.264/MOV plus WAV fixture verifies output byte limit, duration, video frame decoding, audio sample decoding and unchanged source hash. This does not establish perceptual picture/audio fidelity or broad codec coverage. PDF loses interactive/text structures; not redaction.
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

## Stale video-preview recovery — source `0948ca8c24973b34edbf5401d469afaabd4dab1e` (2026-12-07)

ShareReady preview directories now contain a mode-0600 owner marker inside a mode-0700 `ShareReady-<UUID>` directory. On launch, recovery removes only jobs older than 24 hours whose recorded process is inactive, whose marker matches the directory ID, and whose entries are limited to known regular MP4 attempt files. Descriptor-relative `openat`/`fstatat(AT_SYMLINK_NOFOLLOW)`/`unlinkat` checks reject symlink and directory-swap targets. Cleanup is not secure deletion.

The ShareReady Xcode 27.2 XCTest suite passed 11/11 with no skips. Four new lifecycle cases cover removal of an old inactive job, retention of fresh/active jobs, retention of unknown/symlink contents, and a deterministic directory swap to a symlink. Existing lease and synthetic video/PDF tests also pass. Full Swift package tests passed 34/34. The standalone Debug app build passed and the app passes strict code-signature verification with local ad-hoc signing only. Main executable SHA-256: `5f68823b06314826a6037fe85114834d3ccf002e702573002fadad7522148d35`. Result bundle: `/private/tmp/mac-foundry-shareready-tests-fixed.xcresult`. Build log: `/private/tmp/mac-foundry-shareready-build.log`; test log: `/private/tmp/mac-foundry-shareready-xcodebuild-fixed.log`.

These fixtures test the recovery function without killing and relaunching the actual app. No force-quit/relaunch test, live AVPlayer review, perceptual media review, codec matrix or visual/accessibility review is claimed. All release gates, including G03, remain unknown.

Commands (the temporary XcodeGen spec used absolute local package and entitlement paths):

```sh
xcodegen generate --spec /private/tmp/mac-foundry-shareready-project.yml \
  --project /private/tmp/mac-foundry-shareready-project \
  --project-root /private/tmp/mac-foundry-evidence-clean/Apps/ShareReady

CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-shareready-module-cache \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-shareready-module-cache \
xcodebuild test -project /private/tmp/mac-foundry-shareready-project/ShareReady.xcodeproj \
  -scheme ShareReady -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath /private/tmp/mac-foundry-shareready-derived \
  -resultBundlePath /private/tmp/mac-foundry-shareready-tests-fixed.xcresult \
  -packageCachePath /private/tmp/mac-foundry-shareready-package-cache \
  -clonedSourcePackagesDirPath /private/tmp/mac-foundry-shareready-source-packages \
  -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=-

CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-shareready-module-cache \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-shareready-module-cache \
xcodebuild build -project /private/tmp/mac-foundry-shareready-project/ShareReady.xcodeproj \
  -scheme ShareReady -configuration Debug -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath /private/tmp/mac-foundry-shareready-derived \
  -packageCachePath /private/tmp/mac-foundry-shareready-package-cache \
  -clonedSourcePackagesDirPath /private/tmp/mac-foundry-shareready-source-packages \
  CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=-
```

## Failed-export cleanup race closure — source `0e2139ea75c1fa1e2c068c7cd3d21f707a49c37` (2026-12-07)

A second review found that export failure paths still deleted attempt/root URLs directly. The exporter now removes a failed attempt through an opened job-directory descriptor; it stops instead of trying another preset if cleanup cannot verify ownership. It verifies the marked private job directory before each export attempt and removes failed jobs through the same descriptor-relative path. The owner marker now binds the job ID to the directory's device/inode, and cleanup checks that identity, marker, PID, permissions, allowlisted names and regular-file types before unlinking. Missing attempt files are accepted only after the directory/marker identity is rechecked.

ShareReady Xcode 27.2 XCTest passed 16/16 with no skips. Thirteen lifecycle tests now cover stale removal, active/fresh retention, unknown/symlink content, directory swaps before/after validation, copied markers, active attempts and missing-attempt races. PDF and synthetic video tests passed. Full Swift tests passed 34/34; standalone Debug build passed. The app passes strict signature verification with local ad-hoc signing; no production identity was used. Main executable SHA-256: `4cf7951859bce1a76bcac05f7e7368c63e1ec302c67ea09f84291cd3e355edcc`.

Result bundle: `/private/tmp/mac-foundry-shareready-pathsafe-tests.xcresult`. Build log: `/private/tmp/mac-foundry-shareready-build-pathsafe.log`; test log: `/private/tmp/mac-foundry-shareready-pathsafe-xcodebuild.log`; shared test log: `/private/tmp/mac-foundry-shareready-swift-test-pathsafe.log`.

The tests exercise recovery and cleanup seams with synthetic files; no actual force-quit/relaunch has occurred. G03 remains unknown. No real media, AVPlayer perception, codec breadth, visual/accessibility review or release gate is claimed.

## Final failed-export path checks — app source `f2c424c36f82ff63fa954888bc310cc1e831e41f`, test extension `8864ebb` (2026-12-07)

The final source revalidates the marked job directory before each AVAsset export attempt and after export, before readback or preview publication. Failed and invalid attempts are removed by file name through an open job-directory descriptor; if cleanup cannot verify the marker, inode, ownership, file type or allowlisted name, compression stops rather than trying another preset. If the output file is absent, cleanup still rechecks the directory identity and marker. Directory owner markers bind the UUID to the directory device/inode; tests reject copied markers on replacement directories.

Xcode 27.2 arm64 XCTest passed 17/17 with no skips (14 lifecycle, 2 PDF and 1 video test). New cases cover a live owner PID versus an inactive PID, active and failed attempt cleanup, path swaps, copied markers, and the missing-output cleanup race. Full Swift tests passed 34/34. Standalone Debug build and strict ad-hoc app signature verification passed. Main executable SHA-256: `c6aa729987a3166a39834f277e7b1b8da306e715cbadaf92cd74180f936cf428`. Test executable SHA-256: `b1c9c7b218716bfbe3bdb32d120f3ce728aba12679cf2873786e9758f10c1366`. Result bundle: `/private/tmp/mac-foundry-shareready-tests-final2.xcresult`; standalone build log: `/private/tmp/mac-foundry-shareready-build-final2.log`.

One residual same-user race remains: `AVAssetExportSession` accepts a file URL, so a same-user process may replace the job path between the pre-export check and AVFoundation opening the output. A post-export check rejects changed jobs before readback or publication, and cleanup remains descriptor-anchored; the file-URL write itself cannot be bound to the already-open directory descriptor in this implementation. No such race was reproduced. Do not claim same-user path-swap immunity.

The suite uses synthetic media and filesystem fixtures. It does not actually force-quit and relaunch the app, inspect AVPlayer fidelity, survey real codecs, or provide visual/accessibility acceptance. G03 and all other release gates remain unknown.

## Hosted CI — exact source b6dcd3a (2026-12-06)

- Source SHA: b6dcd3af002d67b593b15f4c56f0f7393cf98caf; PR test merge ref: c8e38b59204e7f101b4ce1bf1a90d54fb8110d31. Current PR head before this evidence-only update was c74344ebde3e1540a5cfbef7a63be4586af43583. The comparison contains documentation/listing/icon-source-note/upload-tool changes only; app source and project settings are unchanged from the tested source.
- [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404): macOS 15.8.2 arm64, Xcode 16.4, Swift 6.1.2. The shared Swift package tests, smoke build, all committed app builds, and app-specific unit-test steps passed. The full workflow run is the evidence for this app’s build/test target; it is not signed App Store distribution evidence.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed QA validator tests and catalog checks; Native UI and Maestro were skipped. No candidate-specific QA JSON, signed package, manual accessibility review, or clean-Mac distribution check is established here.
- This is engineering CI evidence only. **No G01–G15 hard gate is passed by this CI result; all statuses above remain unchanged.**

## Immediate interrupted-preview cleanup and notice — source 4e1934bfcd112678a3af3512f82a77c07761fbec (2026-12-07)

Environment: arm64 Apple Silicon, macOS 27.2.1 (26B131), Xcode 27.2 (27B52). XcodeGen used a temporary spec with absolute local package and entitlement paths; checked-in project settings were not changed.

- On launch, ShareReady removes a marked preview only when the owner PID is inactive and the directory, marker, inode, permissions and allowlisted regular files still match. Active-owner, malformed, unknown, symlinked and swapped directories remain.
- Startup stores the number of removed previews and shows a dismissible notice. It says the temporary preview was discarded, source video is unchanged, and compression can be run again. Notice copy has unit coverage; AppStorage persistence and the displayed view were not runtime-tested.
- Xcode XCTest passed 18/18 with no skips; VideoPreviewLifecycleTests passed 15/15. New cases verify fresh inactive cleanup, preservation of a live owner PID, and the recovery notice copy. Result bundle: /private/tmp/mac-foundry-share-recovery-run/ShareReadyTests-current.xcresult.
- Shared Swift tests passed 34/34. The standalone Debug build passed and codesign --verify --deep --strict passed with local ad-hoc signing only. Main executable SHA-256: 3bdc43cb4e1096094c30575d89da362e09b0321400fabe312aec8dfc057948c4. Build log: /private/tmp/mac-foundry-share-recovery-run/ShareReady-build-current.log.

Commands run from /private/tmp/mac-foundry-evidence-clean:

```sh
xcodegen generate --spec /private/tmp/mac-foundry-share-recovery-run/project.yml \
  --project /private/tmp/mac-foundry-share-recovery-run/project \
  --project-root /private/tmp/mac-foundry-evidence-clean/Apps/ShareReady

CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-share-recovery-run/modules \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-share-recovery-run/modules \
xcodebuild test \
  -project /private/tmp/mac-foundry-share-recovery-run/project/ShareReady.xcodeproj \
  -scheme ShareReady -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath /private/tmp/mac-foundry-share-recovery-run/derived \
  -resultBundlePath /private/tmp/mac-foundry-share-recovery-run/ShareReadyTests-current.xcresult \
  -packageCachePath /private/tmp/mac-foundry-share-recovery-run/package-cache \
  -clonedSourcePackagesDirPath /private/tmp/mac-foundry-share-recovery-run/source-packages \
  -parallel-testing-enabled NO \
  CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=-

CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-share-recovery-run/modules \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-share-recovery-run/modules \
xcodebuild build \
  -project /private/tmp/mac-foundry-share-recovery-run/project/ShareReady.xcodeproj \
  -scheme ShareReady -configuration Debug -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath /private/tmp/mac-foundry-share-recovery-run/derived \
  -packageCachePath /private/tmp/mac-foundry-share-recovery-run/package-cache \
  -clonedSourcePackagesDirPath /private/tmp/mac-foundry-share-recovery-run/source-packages \
  CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=-

CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-share-recovery-run/modules \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-share-recovery-run/modules \
swift test --disable-sandbox --manifest-cache=local \
  --scratch-path /private/tmp/mac-foundry-share-recovery-run/shared-swift-scratch

codesign --verify --deep --strict /private/tmp/mac-foundry-share-recovery-run/derived/Build/Products/Debug/ShareReady.app
```

No app process was actually force-quit/relaunched, and the notice was not viewed in a native UI. G03 and all other release gates remain unknown. The same-user AVFoundation file-URL write race remains open.

## App Store provisioning profile — 2026-12-07

- App Store Connect API readback confirms an ACTIVE `MAC_APP_STORE` profile for bundle ID `com.runlumi.shareready`, expiring 2027-09-21 and linked to the existing team `MAC_APP_DISTRIBUTION` certificate. Profile backup is stored locally at `key-backup/profiles/com.runlumi.shareready.provisionprofile` with owner-only permissions; the folder is Git-ignored.
- The matching private signing identity is not installed in this Mac's Keychain. **No G01–G15 hard gate is passed by profile creation; the app remains unsigned and unsubmitted.**

## Native UI test overlay build-for-testing - source `256a5a88171beec67b43056fb00e4d2c2c049761`

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-local-20261208-0429` passed for all 15 app targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. The ShareReady overlay log and result bundle are under `/private/tmp/mac-foundry-native-ui-local-20261208-0429/ShareReady/` (`xcodebuild.log`, `Tests.xcresult`). Xcode used ad-hoc test signing (`CODE_SIGN_IDENTITY=-`); no production identity was used.

This action compiles the app and XCTest overlay only. **No test case ran.** It does not validate the running UI, accessibility, permissions, recovery or any G01-G15 gate.

## mac-improve 20261216-0140 — local evidence (2026-12-16 +07)

Source base: `65a939a` (origin/main) plus the ShareReady improvement edits in this PR. Environment: Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.3 (27C47), Swift 6.4.2. Builds stayed on `/Volumes/SSD/mac-foundry-build/improve/ShareReady-20261216`.

- **Unit tests:** `xcodebuild build-for-testing` succeeded, but the console reported `CGSSessionScreenIsLocked = true`, so the `xcodebuild test` host was not used. The same instrumented Debug app plus `ShareReadyTests.xctest` was launched directly with Xcode's test-injection environment: **27 executed, 0 failures** (Localization 4, PDFBudget 3, PreviewLink 1, ShareReadyPresentation 3, VideoBudget 1, VideoPreviewLifecycle 15). Includes synthetic PDF, video/AudioToolbox and recovery tests; no skips. This is real XCTest-host execution but not an `xcodebuild test` launcher result.
- **Coverage:** instrumented Debug build (`-enableCodeCoverage YES`), `llvm-profdata` + `llvm-cov export`: ShareReady app sources **1009/1496 lines, 67.4%**. Per file: `ShareReadyPresentation.swift` 43/43 (100%), `ShareReadyTempRecovery.swift` 454/496 (91.5%), `ShareReadyCommands.swift` 10/11 (90.9%), `App.swift` 265/356 (74.4%), `VideoBudgetDesk.swift` 177/311 (56.9%), `PDFDesk.swift` 60/257 (23.3%, mostly SwiftUI view body and PDFKit representable), `PDFOutputPreview.swift` 0/22 (NSViewRepresentable glue). Engine/recovery logic is covered by the existing synthetic tests; new models are covered.
- **Shared suite:** not rerun in this app pass because no shared module changed; the earlier Reclaim-pass shared run exited 0 (61 XCTest cases + Swift Testing runs 27, 45, 29, 41, 16, 62). Strategy/QA/discovery files unchanged.
- **Release build:** `xcodebuild build -project ShareReady.xcodeproj -scheme ShareReady -configuration Release -destination platform=macOS -derivedDataPath /Volumes/SSD/mac-foundry-build/improve/ShareReady-20261216/release-dd CODE_SIGNING_ALLOWED=NO` — **BUILD SUCCEEDED**. Host executable SHA-256 `87e7b898580107cfcca8cdafe8eb96afbe43033f4c7adefe3d7f2d2e8031fac9`. Nine `.lproj` directories ship (`de, es, fr, it, ja, ko, pt-BR, vi, zh-Hans`) with `CFBundleDevelopmentRegion=en`; 63 catalog keys compile with no missing/extra keys.
- **Localization:** 63 host keys × nine languages, including plural-aware recovery notice text (`%lld`), readback summaries (`%lld`, `%@`) and review-gate copy; compiled tables and placeholder parity tested. Shared `UtilityJob` status strings and engine `UtilityError` messages remain English.
- **Static network check:** `grep -rnE "URLSession|NWConnection|https?://" Apps/ShareReady/Sources` found no matches. Entitlements unchanged; no screen recording, network or telemetry.
- **UI tests / visual review:** **not run**. `CGSSessionScreenIsLocked = true`; the updated window-targeted ⌘2 PDF-tab walkthrough and three accessibility audits exist in source for an unlocked run. No new screenshot, dark mode, Increase Contrast, VoiceOver, minimum-size localized layout, actual AVPlayer playback/audio perception, Finder/Dock icon, signed sandbox run or independent review was obtained.
- **Unverified:** real-world image/PDF/video fidelity and codec breadth, actual force-quit/relaunch recovery, same-user AVFoundation path race, signed clean-Mac runtime, native-speaker review, physical-device QA and independent review. G01–G15 remain unknown; no gate is promoted.

## Telemetry

2026-12-19: TelemetryKit added (on by default, Settings switch, network.client entitlement). The evidence above predates it; the next build must re-run the G10 privacy gate.

## mac-improve 20261220-1039 (branch `feat/mac-improve-ShareReady-20261220-1039`, from `origin/main` 381b5b5)

Mac mini, macOS 27.2, Xcode 27.3. Build output under `/Volumes/SSD/mac-foundry-build/improve/ShareReady/20261220-1039`.

- **Unit tests:** `xcodegen generate && xcodebuild test -project ShareReady.xcodeproj -scheme ShareReady -destination platform=macOS -derivedDataPath …/dd -enableCodeCoverage YES -skip-testing:ShareReadyUITests CODE_SIGNING_ALLOWED=NO` → **60 tests, 0 failures, TEST SUCCEEDED** (main: 27). New: ShareReadyInputTests 19, ImageStationPartsTests 9, ShareReadyPresentationTests +5. LocalizationTests now check 13 languages.
- **Coverage (xccov, same command on both trees):** ShareReady.app **70.66 %** (1233/1745) vs `origin/main` 381b5b5 **67.64 %** (1024/1514). `ShareReadyInput.swift` and `ImageStationParts.swift` 100 %, `ShareReadyPresentation.swift` 100 %, `App.swift` 73.72 %.
- **Release build:** `xcodebuild build … -configuration Release CODE_SIGNING_ALLOWED=NO` → BUILD SUCCEEDED, no warnings from ShareReady sources; 13 `.lproj` folders ship.
- **Root `swift test`:** exit 0 (61 XCTest + 62 Swift Testing in the main bundle, 0 failures).
- **Catalog:** 72 keys × 13 languages; format specifiers (`%lld`, `%@`, `%%`) match English for every key and language (script check). nl, pl, sv, tr and the 9 new keys are machine-drafted, not native-reviewed.
- **Not run:** ShareReadyUITests, walkthrough and accessibility audits (`CGSSessionScreenIsLocked = true`); drag and drop, the custom-size field and the keyboard shortcuts on screen; light/dark/Increase Contrast and VoiceOver; minimum-size layouts in the longer languages; a signed sandboxed build. The telemetry/App Privacy gate (G10) is still open for any build from main.
