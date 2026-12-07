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

## Integrated coordinator-seam verification — source `987837d64376be224f94062d6c6116121b916f64` (2026-12-06)

On Apple Silicon, macOS 27.2.1 (26B131), Xcode 27.2, `xcodegen generate --spec Apps/PhotoTidy/project.yml` passed. The unsigned Debug app and test target built. Main executable SHA-256: `e4d878d4fbb213f2a431fcac24e3ac16d98c45f7f884515b71e2ec103c43cfc5`.

The focused `PhotoTidyTests` run started. `testCandidateOutsideSelectedFolderIsRejected` and `testChangedSourceIsRejectedBeforeTrashMoverRuns` passed. `testConfirmedCandidateCallsOnlyTheInjectedMoverAndLeavesFixtureUntouched` started but produced no result. A read-only process sample captured the test host in XCTest's `assertInvalidObjectsDeallocatedAfterScope` / CoreSymbolication file-open path; this does not prove the application code is the cause. After 256.681 seconds, Xcode failed while collecting its log archive with `No space left on device` on the system volume and exited 75. The result bundle is corrupt and could not provide a complete test summary.

No suite pass is claimed. The eight test cases use a fake coordinator and fake mover; the actual Finder Trash path was not exercised. Retry after the system volume has adequate free space, then inspect the remaining results. Restore behavior, live UI, accessibility, and all release gates remain unverified.

## Corrected URL assertion and CLI suite — source `43e25269720400adaa5905caf7e85e58ecdb75c2` (2026-12-07)

A temporary SwiftPM harness copied `PhotoTidyCleanup.swift` and `PhotoTidyCleanupTests.swift` from the integrated tree and depended on the local `MacFoundry` package. Its first run reproduced the confirmed-candidate assertion mismatch: `standardizedFileURL` returned `/var/...`, while the fixture's original URL used `/private/var/...`. The test now compares the service's standardized URL. An unused local was also removed.

`swift test --disable-sandbox --manifest-cache=local --scratch-path /Volumes/SANDISK-Data/mac-foundry/.build/phototidy-cli-build` passed all 8 cleanup tests after the fix. This is synthetic logic validation in a command-line harness, not an Xcode-host suite result. The actual Xcode host was not rerun because the system volume had 124 MiB free.

`xcodebuild -quiet -project Apps/PhotoTidy/PhotoTidy.xcodeproj -scheme PhotoTidy -configuration Debug -destination 'platform=macOS' -derivedDataPath /Volumes/SANDISK-Data/mac-foundry/.build/phototidy-trash-390169/derived -clonedSourcePackagesDirPath /Volumes/SANDISK-Data/mac-foundry/.build/phototidy-trash-390169/packages CODE_SIGNING_ALLOWED=NO build` passed on the same source. Main executable SHA-256 remains `e4d878d4fbb213f2a431fcac24e3ac16d98c45f7f884515b71e2ec103c43cfc5`.

All fixtures use an injected coordinator and fake mover. No actual Finder Trash move, restore, live UI, accessibility, or release gate is verified.

## Retained-copy and path-race hardening — source `c8e0c4aa11c68755664396dfc03675eeae9aace3` (2026-12-07)

Cleanup now receives the scan group, validates that the selected file belongs to it, and refuses cleanup unless a second path still has the exact group SHA-256. Production coordination keeps that sibling read-coordinated while coordinating the selected file for moving. The service resolves both coordinated URLs against the selected root inside the accessor and checks containment again immediately before invoking the mover. This prevents stale scan counts from authorizing removal of the last unchanged copy and blocks the tested parent-directory symlink swap.

`PhotoTidyTests` passed 11/11 in Xcode 27.2 on Apple Silicon/macOS 27.2.1 (26B131). The suite includes changed sibling rejection, a path swap during coordination, and the production `NSFileCoordinator` with a mover that relocates a synthetic file into a temporary test folder. A separate command-line harness also passed 11/11. No test called `FileManager.trashItem`.

`xcodegen generate --spec Apps/PhotoTidy/project.yml` and the unsigned Debug app/test build passed. Main executable SHA-256: `e4d878d4fbb213f2a431fcac24e3ac16d98c45f7f884515b71e2ec103c43cfc5`; `PhotoTidy.debug.dylib` SHA-256: `1159fab02f74c0ddaacc4dc4a293f34e51adab0a784ca0df10cc21af15f813a4`. Result bundle: `/Volumes/SANDISK-Data/mac-foundry/.build/phototidy-resume/PhotoTidyFullTests.xcresult`.

The actual Finder Trash API, restore behavior, Finder presentation, accessibility and all release gates remain unverified.

## Latest hosted build/test validation — 2026-12-07

Mac Foundry CI run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) on PR head `b6dcd3af002d67b593b15f4c56f0f7393cf98caf` passed shared package tests, the smoke build, all 15 app builds and the workflow's app-specific unit-test step. This app's target is included. This is compile and synthetic unit-test evidence only; it does not pass any product-specific hard release gate. Signed runtime, accessibility, privacy, recovery, domain assurance, localization, listing readiness and independent review remain open as applicable.


## Hosted CI — exact source b6dcd3a (2026-12-06)

- Source SHA: b6dcd3af002d67b593b15f4c56f0f7393cf98caf; PR test merge ref: c8e38b59204e7f101b4ce1bf1a90d54fb8110d31. Current PR head before this evidence-only update was c74344ebde3e1540a5cfbef7a63be4586af43583. The comparison contains documentation/listing/icon-source-note/upload-tool changes only; app source and project settings are unchanged from the tested source.
- [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404): macOS 15.8.2 arm64, Xcode 16.4, Swift 6.1.2. The shared Swift package tests, smoke build, all committed app builds, and app-specific unit-test steps passed. The full workflow run is the evidence for this app’s build/test target; it is not signed App Store distribution evidence.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed QA validator tests and catalog checks; Native UI and Maestro were skipped. No candidate-specific QA JSON, signed package, manual accessibility review, or clean-Mac distribution check is established here.
- This is engineering CI evidence only. **No G01–G15 hard gate is passed by this CI result; all statuses above remain unchanged.**

## App Store provisioning profile — 2026-12-07

- App Store Connect API readback confirms an ACTIVE `MAC_APP_STORE` profile for bundle ID `com.runlumi.phototidy`, expiring 2027-09-21 and linked to the existing team `MAC_APP_DISTRIBUTION` certificate. profile created Profile backup is local at `key-backup/profiles/com.runlumi.phototidy.provisionprofile` with owner-only permissions; the folder is Git-ignored.
- At that 2026-12-07 checkpoint, the matching private signing identity was not installed in this Mac's Keychain. **No G01–G15 hard gate was passed by profile creation; the app remained unsigned and unsubmitted.**

## Image classification regression — source `4e56314` (2026-12-08)

The exact merged PR source `f3f9400` exposed a shared image-type bug: `UTType(filenameExtension:)` produced a dynamic type that did not report image conformance on this Mac, so `PhotoSimilarity` filtered out every image. The same check also made exact image duplicate scanning unreliable. Both paths now validate image data through ImageIO. The regression fixture writes real synthetic PNGs and confirms that corrupt files named `.png` are not treated as images.

On Apple Silicon, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), Swift 6.4.2, `swift test` on source `4e56314db4186827ff2d60afadfab587ec98807a` passed all 38 shared tests: 17 FoundryCore XCTest, 14 FoundryDocuments tests and 7 FoundryCommerce tests. All 15 apps built unsigned in Debug from this source. Build logs and DerivedData are under `/private/tmp/mac-foundry-f3f9400-xcode-logs/` and `/private/tmp/mac-foundry-f3f9400-xcode-caches/`.

This is synthetic shared-unit-test and compile evidence only. At this checkpoint, PhotoTidy app-specific tests, native UI, real-image corpus precision/recall, signed runtime, accessibility and all G01–G15 gates remained unverified. No app was signed, uploaded or submitted.

## Local App Store archive attempt — pending confirmation (2026-12-08)

The active PhotoTidy profile matches `com.runlumi.phototidy`, its bundled certificate matches an installed Mac App Distribution identity, and its UUID is installed locally. The first archive command incorrectly applied the app profile to Swift package targets and failed before signing. A retry with a temporary app-target-only signing spec reached `codesign` using the expected identity and profile, then waited in macOS SecurityAgent. No archive or app signature is claimed until that process completes and the resulting artifact is verified. The local archive is under `/private/tmp`; it has not been uploaded or submitted.

## PhotoTidy cleanup unit tests — source `eb35766` (2026-12-08)

`xcodebuild test` on the unsigned Debug scheme passed all 11 `PhotoTidyCleanupTests`. The tests use valid synthetic PNG fixtures, injected or test-directory movers, and temporary folders; they do not invoke Finder Trash. The initial run failed 11/11 because the old fixture labeled arbitrary text bytes as `.png`; the fixture correction is test-only.

Across the nine app-specific unit-test targets in this checkout, 61 tests passed: ClipFlow 5, CutFast 8, PhotoTidy 11, QuietWeb 2, Reclaim 7, ScreenText 7, ShareReady 7, VoiceLocal 10, WorkspaceFlow 4. Six apps have no app-specific unit-test target. Native UI automation, real customer-like fixtures, signed runtime and every G01–G15 release gate remain unverified.


## Native UI test overlay build — source `c340e260` (2026-12-08)

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-build-20261208` completed successfully for all 15 targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. Per-app logs and `.xcresult` bundles are under `/private/tmp/mac-foundry-native-ui-build-20261208/<App>/`.

This compiled the test-only XCTest overlays; **no UI test case ran**. It does not establish native runtime behavior, accessibility, permissions, recovery or any G01–G15 gate. No production signing, upload or submission occurred.
