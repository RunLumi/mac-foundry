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

## Immediate cleanup and notice for interrupted previews — source 4e1934bfcd112678a3af3512f82a77c07761fbec (2026-12-07)

On launch, recovery now removes a marked preview as soon as its recorded owner process is inactive. It still requires the recognized UUID directory, owned 0700 permissions, matching marker/job/device/inode, a non-future marker time, a dead PID, and only known regular attempt files. Active-owner jobs and malformed, unknown, symlinked, copied-marker, and swapped-directory contents remain protected. The 24-hour age gate is removed.

The app stores the number of removed jobs in UserDefaults and shows a dismissible workspace notice: the temporary preview was removed, source video is unchanged, and the user can compress again. This is code and notice-copy evidence only; the running UI and UserDefaults update were not visually/runtime exercised.

On arm64 macOS 27.2.1 (26B131), Xcode 27.2 (27B52), the ShareReady Xcode suite passed 18/18 with no skips. The lifecycle suite passed 15/15, including immediate cleanup of a fresh inactive job, preservation of an active current PID, preservation of unknown/symlinked content, directory-swap resistance, and notice-copy assertions. Result bundle: /private/tmp/mac-foundry-share-recovery-run/ShareReadyTests-current.xcresult.

The shared Swift suite passed 34/34. The standalone Debug app build passed with strict local ad-hoc signature verification. Main executable SHA-256: 3bdc43cb4e1096094c30575d89da362e09b0321400fabe312aec8dfc057948c4. Build log: /private/tmp/mac-foundry-share-recovery-run/ShareReady-build-current.log. Shared test log: /private/tmp/mac-foundry-share-recovery-run/shared-swift-test-current.log.

No app process was actually force-quit or relaunched, and no native UI or visual review ran. G03 and all other release gates remain unknown. The same-user AVFoundation file-URL write race remains open.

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
