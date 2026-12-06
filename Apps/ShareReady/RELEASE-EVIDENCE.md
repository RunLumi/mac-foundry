# ShareReady release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `2f93ceb8e6103d0c4961928c4ee346eb746ddb99ee19999d37f3f69c959d0ef1` at `/private/tmp/mac-foundry-pr5-derived/ShareReady/Build/Products/Debug/ShareReady.app/Contents/MacOS/ShareReady`. Two ShareReadyTests passed for image-only PDF reopen, page count/geometry, byte ceiling and source hash. The local video-preview and synthetic media validation are recorded below; a broad codec corpus and perceptual fidelity review remain open.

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
Image-to-JPEG, image-only PDF (up to 30 pages) and lossy short MP4 (up to 5 minutes) compression with actual output byte limit and basic readback. Video output has a native AVKit review player backed by a 0700 temporary directory, removed on source/budget reset or window close; force-quit cleanup remains unverified. PDF loses interactive/text structures; not redaction. Video presets may fail to meet the limit; no partial output is accepted based on duration alone.
Required evidence: Verify image quality/orientation, PDF page appearance/geometry and video playback/audio/duration independently; exact byte budget and unchanged source for each; test permission, disk and cancellation. No video media fixture, codec/audio playback test or force-quit test was run.
The exact local app test/build evidence is below; no release gate is passed.

## Exact local video/audio validation — source `9b8a5cfd827e44f275d903c106ee38956dd5d626`

Apple Silicon, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. XcodeGen generated the ShareReady project with display name `ShareReady for Mac`. The app-specific XCTest target passed 7/7: two PDF tests, four temporary-preview lifecycle tests, and one synthetic media test. `VideoBudgetTests` builds a one-second H.264/MOV video plus a generated sine-wave WAV track, exports it through the compressor, then checks the 2 MB byte ceiling, duration, a video track, a decoded frame, a decoded PCM audio sample and unchanged source hash. The unsigned app build passed. Main executable SHA-256: `2a6a6d3776baa864d18f8ef32a6aee6eb459bb4abd3e96e5dae4136a7f8db54d` at `/private/tmp/mac-foundry-share-ready-final-build/Build/Products/Debug/ShareReady.app/Contents/MacOS/ShareReady`.

The shared `swift test` run was not clean on this host: the normal invocation stopped before compilation with `sandbox_apply: Operation not permitted`. Retrying with `--disable-sandbox --manifest-cache=local` built the package and ran 32 tests, but 13 scan assertions failed in unchanged `PhotoSimilarityTests` and `UtilityFilesTests` because scans returned zero files. The other 19 shared tests passed. Hosted run `47651104168` passed on remote head `771ecb7`, but predates source `9b8a5cf`; fresh CI is pending.

No live AVPlayer interaction, perceptual picture/audio fidelity, broad codec matrix, visual review or force-quit cleanup was tested. All release gates remain unknown.

## Hosted CI — 2026-12-06

Hosted run [47651104168](https://github.com/RunLumi/mac-foundry/actions/runs/47651104168) passed on remote PR head `771ecb7` (macOS 15 / Xcode 16.4), including shared tests, scaffold, all app builds and app-specific XCTest. It predates local source `a164cce`; fresh CI is pending.

## Current local PR-head verification — 2026-12-06

Source commit: `6df2b60a11957bb5915a38b78a1864803e09782b` on local `codex/pr5-share-ready`; remote PR head `6fea3c46558d041c6c543939d6a698d8bdab6135` includes this name-alignment/evidence update. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled. The generated Info.plist display name is `ShareReady for Mac`, matching the App Store record.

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
