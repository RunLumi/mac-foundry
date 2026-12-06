# PhotoTidy release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `7f91be69cfd60cd22672b7f335d883dcc506b37249f6f666620ed32e6bff40c6` at `/private/tmp/mac-foundry-pr5-derived/PhotoTidy/Build/Products/Debug/PhotoTidy.app/Contents/MacOS/PhotoTidy`. Three PhotoSimilarityTests passed; threshold 6 missed the resize fixture, while threshold 10 matched it. Rotation and real-world accuracy remain unknown.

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

Primary acceptance: Exact duplicates and bounded dHash visual-candidate pairs are tested separately. Synthetic tests verify exact copy, JPEG re-encode, EXIF-restored orientation, corrupt input, pair cap and unchanged source hashes. At threshold 6, the resized fixture did not match; it matched at threshold 10. Raw quarter-turn and horizontal-stripe fixtures did not match at either threshold. These synthetic findings are not precision/recall evidence for real photo libraries.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

## Current revision
Exact byte duplicates plus separate, bounded dHash visual candidate pairs with in-memory thumbnails (up to 1,000 images, 500 displayed pairs). Similarity is heuristic, not a deletion recommendation. No Photos library changes or automated deletion.
Required evidence: Test exact and perceptual candidates on a labeled image corpus, measure false matches, skipped files and source hashes; review thumbnail orientation and accessibility.
No exact-build gate is upgraded by this source change.

## Hosted CI — 2026-12-06

Hosted run [47646624649](https://github.com/RunLumi/mac-foundry/actions/runs/47646624649) passed on PR test merge ref `9cdb05707abbb6b9be96e039c70ed47edb52085c` for head `6fea3c46558d041c6c543939d6a698d8bdab6135` (macOS 15 / Xcode 16.4), including shared tests, scaffold, all app builds and app-specific XCTest. This is engineering validation only; release gates remain unknown.
## Synthetic visual-scan checks

On source commit `5253fd4a5db2c74d8b823b244b3aa23a829b30d0`, focused scan tests passed 3/3 and the full shared suite passed 32/32. Tests use small synthetic patterns for exact copies, JPEG re-encoding, a 2× resize, EXIF orientation restoration, a raw quarter-turn, horizontal stripes and corrupt bytes. The exact/re-encoded/orientation-restored variants paired at threshold 6. The resize did not pair at 6 but did at 10; the raw quarter-turn and stripe pattern did not pair at either threshold. Corrupt bytes were skipped; 33 identical images yielded 500 pairs with truncation reported; file hashes were unchanged. This is synthetic behavior evidence only, not a labeled real-world corpus or a false-positive/recall estimate. All release gates remain unknown.

## Current local PR-head verification — 2026-12-06

Source commit: `6df2b60a11957bb5915a38b78a1864803e09782b` on local `codex/pr5-share-ready`; remote PR head `6fea3c46558d041c6c543939d6a698d8bdab6135` includes this name-alignment/evidence update. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled. The generated Info.plist display name is `PhotoTidy for Mac`, matching the App Store record.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- PhotoSimilarityTests passed 3/3. Synthetic results show resizing only matched at Broad and rotation misses; no representative labeled corpus or precision/recall estimate exists.
- Unsigned app build: passed. Executable SHA-256: `3147fc2c1a95f0d1de3caed155b0a98b15ef5344db39e0ac5724d62b4d7b8d09`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-6df2b60/PhotoTidy/Build/Products/Debug/PhotoTidy.app/Contents/MacOS/PhotoTidy`.

This is compile and synthetic unit-test evidence only. No hard release gate is passed by this checkpoint. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.

## Local App Store icon build — source `349761e603e110749a8ab71679b49b7d17428643`

Source commit: `349761e603e110749a8ab71679b49b7d17428643` on `codex/pr5-share-ready`; remote PR head `3660667b84fd2cebb8abd4c1bd46c791d67119be` does not include it yet. Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), unsigned Debug.

- Project generation: `xcodegen generate --spec project.yml` completed.
- Command: `env TMPDIR=/private/tmp/mac-foundry-pr5/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-pr5/ClangModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-pr5/ClangModuleCache xcodebuild -project PhotoTidy.xcodeproj -scheme PhotoTidy -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-pr5/DerivedData/PhotoTidy -packageCachePath /private/tmp/mac-foundry-pr5/PackageCache -clonedSourcePackagesDirPath /private/tmp/mac-foundry-pr5/SourcePackages CODE_SIGNING_ALLOWED=NO build` — passed.
- `CFBundleIconName=AppIcon`; `assetutil` reports ten AppIcon renditions at 16, 32, 64, 128, 256, 512 and 1024 px. `Contents.json` references exactly ten PNGs. The extracted 256 px `AppIcon.icns` was visually inspected.
- Main executable SHA-256: `2ed593a051187ed3d621e5cb27f03561fc7ca477afa72f551c0cfa5aa2a6ceeb`; artifact: `/private/tmp/mac-foundry-pr5/DerivedData/PhotoTidy/Build/Products/Debug/PhotoTidy.app/Contents/MacOS/PhotoTidy`.

This is an unsigned build and raster review only. Finder/Dock/system appearance review, independent design review, signed sandbox validation and all release gates remain open. No tests were rerun because application logic did not change.

## User-confirmed exact-duplicate Trash cleanup — source `d2ce9c9435237c9f07691cfb0a97f11ac320f50c` (2026-12-06)

The Exact duplicates tab now offers a per-file “Move to Trash…” action. It requires explicit dialog confirmation, at least two exact matches in the reviewed group, a regular image file, and a fresh byte-size/SHA-256 check under `NSFileCoordinator` before calling `FileManager.trashItem`. Similarity candidates still have no cleanup action. After a successful move, the stale scan result is cleared. PhotoTidy never permanently deletes the file; the UI tells users it is in Finder Trash and must be restored before the Trash is emptied.

`PhotoTidyTests` adds six synthetic tests with an injected trash mover: no move without confirmation, changed same-size content rejected, exactly the chosen path sent to the mover, the last group member refused, symlink refusal, and mover failure leaves source bytes unchanged. Tests never invoke the system Trash and use no customer files.

Tests and build were not run in this worker because the lead is serializing Xcode builds. Exact-build evidence remains pending. Finder Trash behavior, restore behavior, accessibility, live UI and all release gates remain unverified.

## Selected-folder scope hardening — source `fd93b162bc39023239f251b1bd9973e193771c56` (2026-12-06)

Cleanup now keeps the user's selected folder security scope active through verification and the Finder Trash move. It rejects a candidate outside that folder after resolving symlinks, checks the path is a regular image, rechecks byte size and SHA-256 while coordinated for moving, and calls the system Trash API only after the user confirms. The scan result is cleared after success so stale candidates cannot be acted on again. The Trash mover is injectable.

`PhotoTidyCleanupTests` contains eight synthetic tests: cancellation, same-size changed bytes, exactly the chosen file delegated to the mover, mover failure preserving bytes, refusing the last group member, rejecting an out-of-folder candidate, rejecting a parent-directory symlink escape, and rejecting a final symlink. Tests inject a fake mover and do not touch the real Trash.

No XcodeGen, app test or app build was run in this worker; the lead is scheduling Xcode builds serially. A read-only Ruby YAML parse confirmed the PhotoTidy test target is present, and `git diff --check` passed. Finder Trash behavior, restore behavior, live UI/accessibility and all release gates remain unverified.

## Deterministic file-coordination test seam — source `a56e21d1261cd002a943dc9432fc40c8e6d06797` (2026-12-06)

The lead's integrated Xcode result log showed the confirmed-candidate test start without a result after the preceding guard tests passed. That test's fake Trash mover only records the path; it does not move the file. The code path used `NSFileCoordinator` with `.forMoving`, which may wait for a real move. No stack trace confirmed the cause.

`PhotoTidyMoveCoordinating` now isolates that boundary. Production still defaults to `SystemPhotoTidyMoveCoordinator`, which calls `NSFileCoordinator` with `.forMoving` around verification and the injected system Trash mover. The eight synthetic PhotoTidy tests use an inline coordinator and fake Trash mover, so they never invoke system coordination or the real Trash.

This is a testability change, not proof the hang is fixed. No test or build was rerun here because the lead is using the serial Xcode slot. The next exact `PhotoTidyTests` run must confirm the previously hanging case completes; actual Finder Trash behavior, restore behavior, UI, accessibility and all release gates remain unverified.
