# PhotoTidy release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `7f91be69cfd60cd22672b7f335d883dcc506b37249f6f666620ed32e6bff40c6` at `/private/tmp/mac-foundry-pr5-derived/PhotoTidy/Build/Products/Debug/PhotoTidy.app/Contents/MacOS/PhotoTidy`. Three PhotoSimilarityTests passed; threshold 6 missed the resize fixture, while threshold 10 matched it. Rotation and real-world accuracy remain unknown.

Earlier header from the App Store checkpoint branch (`codex/portfolio-execution-checkpoint`), kept for history:
> Unsigned Debug and signed App Store Connect build evidence are recorded below. The signed build passed Apple's processing, but macOS runtime and UI review remain unverified.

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

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 40f0227eea803a1b50a768d16def6a1ccc96a32bd9640652ad219f240c8a3fb8.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build PhotoTidy (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.phototidy version 0.1.0 (1); executable SHA-256 619c4f4a7dc53f0c0c22f08987fd0d8b084aaa853964f2804dd4252470eb906d; app bundle tree SHA-256 014fb8bd101f08a0a0dba1493f25c404454bc2f5d8e65240b46150217f1296cb.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `40f0227eea803a1b50a768d16def6a1ccc96a32bd9640652ad219f240c8a3fb8`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build PhotoTidy` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.phototidy` version `0.1.0 (1)`; executable SHA-256 `619c4f4a7dc53f0c0c22f08987fd0d8b084aaa853964f2804dd4252470eb906d`; app-tree SHA-256 `4a7e7d664394792c44427516c95d3e66147ee0f7e4b10ece7866e46909d2e4c3`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store build — 2026-12-08
- Source ref: `41e246de54aec8ba353985f902b3d307260918a9` plus the then-current shared worktree. `Apps/PhotoTidy/project.yml` SHA-256: `d4cf7d8fe85b6f38ab0df132dce540e8fe138f63c52c9be2aa0011d2bfdf803e`; `Sources/FoundryCore/UtilityFiles.swift` SHA-256: `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`.
- Product: `com.runlumi.phototidy`, version `0.1.0 (2)`, universal `x86_64 arm64`. Archived executable SHA-256: `68eb1d6129fde6c2f562db50bbea5958b819c10ca26ddde7a91f8e1fe3f3eb23`.
- App signing: Team ID `7MBXZKYSY4`, Mac App Distribution identity; embedded App Store profile `Mac Foundry com.runlumi.phototidy App Store 6XHCFMB9N9`, UUID `9914e1ba-cc76-431a-9197-dde082f17988`, expiration `2027-12-07`.
- Installer signing: `3rd Party Mac Developer Installer: CLOUDJET SOLUTIONS PTE. LTD. (7MBXZKYSY4)`. `codesign --verify --deep --strict` and `pkgutil --check-signature` both passed for this candidate on macOS 27.2.1 arm64 / Xcode 27.2 (27B52).
- Package: `/private/tmp/mac-foundry-signed-candidates/PhotoTidy-export2/PhotoTidy.pkg`, 453,813 bytes; SHA-256 `3a6be17edbe63d058597f3519af9424b9c14c321fcd6af08945f9ea8df44d128`; MD5 `9af4bc80e23e46aaa19e1fb7b0892601`. App Store Connect's uploaded-file record reports the same MD5 and size.
- App Store Connect: app record `6843599211`; version `d2f01a7a-c092-45b1-a072-faa25989b051`; build upload `665dc4ad-e15e-4f52-b507-ff54b3c0f835`; uploaded file `c810b5e0-37af-49f7-94ac-d46f10a24bcd`. Fresh API readback: upload `COMPLETE`, build `VALID`, build number `2`, attached to the `0.1.0` `MAC_OS` version in `PREPARE_FOR_SUBMISSION`.
- Limits: no App Review submission or public release. The exact candidate has not been launched or tested on a clean Mac; runtime, accessibility, privacy, performance, screenshots and all applicable G01–G15 product gates remain unknown. Release remains blocked.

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

## Exact-duplicate system Trash and restore integration — source 24d8ee06fa72fc9822012c48803fb7ca7b3a896d (2026-12-07)

Environment: arm64 Apple Silicon, macOS 27.2.1 (26B131), Xcode 27.2 (27B52). The XcodeGen spec was copied to /private/tmp/mac-foundry-phototidy-trash-run/project.yml with absolute local package and entitlement paths; repository project files were not changed.

Commands run from /private/tmp/mac-foundry-evidence-clean. The XcodeGen spec and generated project live under /private/tmp; the absolute package and entitlement paths do not modify the checked-in project configuration.

```sh
xcodegen generate --spec /private/tmp/mac-foundry-phototidy-trash-run/project.yml \
  --project /private/tmp/mac-foundry-phototidy-trash-run/project \
  --project-root /private/tmp/mac-foundry-evidence-clean/Apps/PhotoTidy

CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-phototidy-trash-run/modules \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-phototidy-trash-run/modules \
xcodebuild test \
  -project /private/tmp/mac-foundry-phototidy-trash-run/project/PhotoTidy.xcodeproj \
  -scheme PhotoTidy -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath /private/tmp/mac-foundry-phototidy-trash-run/derived \
  -resultBundlePath /private/tmp/mac-foundry-phototidy-trash-run/PhotoTidyTests-default-final.xcresult \
  -packageCachePath /private/tmp/mac-foundry-phototidy-trash-run/package-cache \
  -clonedSourcePackagesDirPath /private/tmp/mac-foundry-phototidy-trash-run/source-packages \
  -parallel-testing-enabled NO \
  CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=-

CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-phototidy-trash-run/modules \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-phototidy-trash-run/modules \
xcodebuild test \
  -project /private/tmp/mac-foundry-phototidy-trash-run/project/PhotoTidy.xcodeproj \
  -scheme PhotoTidy -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath /private/tmp/mac-foundry-phototidy-trash-run/derived \
  -resultBundlePath /private/tmp/mac-foundry-phototidy-trash-run/PhotoTidyTests-system-trash-final2.xcresult \
  -packageCachePath /private/tmp/mac-foundry-phototidy-trash-run/package-cache \
  -clonedSourcePackagesDirPath /private/tmp/mac-foundry-phototidy-trash-run/source-packages \
  -parallel-testing-enabled NO \
  'SWIFT_ACTIVE_COMPILATION_CONDITIONS=DEBUG PHOTOTIDY_REAL_TRASH_TEST' \
  CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=-

CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-phototidy-trash-run/modules \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-phototidy-trash-run/modules \
xcodebuild build \
  -project /private/tmp/mac-foundry-phototidy-trash-run/project/PhotoTidy.xcodeproj \
  -scheme PhotoTidy -configuration Debug -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath /private/tmp/mac-foundry-phototidy-trash-run/derived \
  -packageCachePath /private/tmp/mac-foundry-phototidy-trash-run/package-cache \
  -clonedSourcePackagesDirPath /private/tmp/mac-foundry-phototidy-trash-run/source-packages \
  CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=-

CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-phototidy-trash-run/modules \
SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-phototidy-trash-run/modules \
swift test --disable-sandbox --manifest-cache=local \
  --scratch-path /private/tmp/mac-foundry-phototidy-trash-run/shared-swift-scratch
```


- The ordinary PhotoTidy XCTest suite passed 11/11 with no skips. Result bundle: /private/tmp/mac-foundry-phototidy-trash-run/PhotoTidyTests-default-final.xcresult.
- A compile-time opt-in integration case (SWIFT_ACTIVE_COMPILATION_CONDITIONS=DEBUG PHOTOTIDY_REAL_TRASH_TEST) passed with the entire suite: 12/12, 0 failures, 0 skips. Result bundle: /private/tmp/mac-foundry-phototidy-trash-run/PhotoTidyTests-system-trash-final2.xcresult.
- The case creates two identical UUID-named valid 1x1 PNGs under a temporary directory, scans them with UtilityFiles.exactImageDuplicates, and calls PhotoTidyCleanup.moveToTrash with the production SystemPhotoTidyMoveCoordinator. A test-only capturing mover invokes the same FileManager.trashItem(at:resultingItemURL:) call and retains only its returned URL for restoration. Assertions verify that only the selected file leaves the source folder, the sibling hash remains unchanged, the returned Trash item contains the expected bytes, restoration returns it to the selected path, the returned URL is gone, and both restored/source hashes match.
- The test never lists or empties Trash and does not touch existing items; it uses only its generated file and restores it before deleting the temporary fixture directory. The ordinary suite does not include the opt-in test.
- Shared swift test --disable-sandbox --manifest-cache=local --scratch-path /private/tmp/mac-foundry-phototidy-trash-run/shared-swift-scratch passed 34/34 under the Xcode runner's host access. A restricted CLI attempt failed only the image-type fixtures because its UTType lookup returned dynamic types; an elevated probe returned public.png conforming to public.image. No shared source was changed.
- The standalone Debug app build passed. Main executable SHA-256: ced97e647feddbdfc5d0ae288601feed68838fa5234a50b14eff9bcecb30684f. codesign --verify --deep --strict passed with local ad-hoc signing only.

Build log: /private/tmp/mac-foundry-phototidy-trash-run/PhotoTidy-build-committed.log. App artifact: /private/tmp/mac-foundry-phototidy-trash-run/derived/Build/Products/Debug/PhotoTidy.app/Contents/MacOS/PhotoTidy. Integration-test log: /private/tmp/mac-foundry-phototidy-trash-run/PhotoTidyTests-system-trash-final2.log. Shared test log: /private/tmp/mac-foundry-phototidy-trash-run/shared-swift-test-final.log.

This validates the cleanup service and system Trash API for synthetic data. It does not validate the confirmation/cancel interface, Finder's Restore UI, a signed sandbox build, accessibility, or any release gate. G01–G15 remain unknown.

## Image classification regression — source `4e56314` (2026-12-08)

The exact merged PR source `f3f9400` exposed a shared image-type bug: on this host, `UTType(filenameExtension:)` produced a dynamic type without image conformance, so visual similarity and exact-duplicate scans filtered out images. Both paths now validate image data through ImageIO. Synthetic fixtures write valid PNGs and reject corrupt files named `.png`.

On Apple Silicon, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), Swift 6.4.2, source `4e56314db4186827ff2d60afadfab587ec98807a` passed 38 shared tests and unsigned Debug builds for all 15 app targets. This is synthetic test/compile evidence only and does not replace the separate actual Trash/restore test above or verify real-image precision/recall. No signed app, upload or submission is recorded.

## App Store provisioning and archive attempt — 2026-12-07 to 2026-12-08

- The 2026-12-07 App Store Connect readback confirmed an ACTIVE `MAC_APP_STORE` profile for `com.runlumi.phototidy`, expiring 2027-09-21 and linked to the team `MAC_APP_DISTRIBUTION` certificate. Its ignored backup is owner-only. At that checkpoint the matching private identity was not installed.
- A later remote handoff records that the profile and installed identity matched, but a local archive attempt first failed when the app profile was also applied to Swift package targets. A temporary app-target-only signing spec reached `codesign`, then waited for a macOS SecurityAgent approval. The handoff did not verify a completed archive or app signature.
- This checkout did not approve or use the private signing key, and did not inspect the pending process. No signed PhotoTidy app, upload or submission is established. G01–G15 remain unknown.

## App-specific cleanup tests — source `eb35766` (2026-12-08)

- The fetched PR handoff records `PhotoTidyCleanupTests` passing 11/11 in unsigned Xcode 27.2 Debug and nine app-specific test targets passing 61 tests total. The fixture correction replaces text bytes named `.png` with generated 8×8 PNG data from CoreGraphics/ImageIO; it changes tests only.
- Source commit `1addb19` replaces the cleanup validator's `UTType` conformance check with ImageIO content detection. It checks the scanned SHA-256 before classifying the current bytes, so a changed file returns `changedSinceScan` even when its new contents are not an image.
- The task-local SwiftPM harness compiled the exact cleanup service and test source. Before the source fix, 4/11 failed because valid PNGs were treated as unsupported. After the fix, 10/11 passed; the sole failure was `NSFileCoordinator` reporting Cocoa error 256 while opening a sibling file in the standalone SwiftPM test host. Rerunning with only that coordinator test excluded passed 10/10. The configured Xcode test command still cannot reach compilation because the shared manifest cache is not writable. The fetched Xcode 11/11 run was on the test-only `eb35766` source before this fix.
- The local harness did not define `PHOTOTIDY_REAL_TRASH_TEST` and did not invoke Finder Trash. It used only generated PNGs and test-directory/injected movers. No native UI, customer photo, signed sandbox or release gate was validated.

## Native UI test overlay build-for-testing - source `256a5a88171beec67b43056fb00e4d2c2c049761`

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-local-20261208-0429` passed for all 15 app targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. The PhotoTidy overlay log and result bundle are under `/private/tmp/mac-foundry-native-ui-local-20261208-0429/PhotoTidy/` (`xcodebuild.log`, `Tests.xcresult`). Xcode used ad-hoc test signing (`CODE_SIGN_IDENTITY=-`); no production identity was used.

This action compiles the app and XCTest overlay only. **No test case ran.** It does not validate the running UI, accessibility, permissions, recovery or any G01-G15 gate.

## Cleanup fix exact-source Xcode unit verification — source `95fb1978e00a5334da420206e1713a3778934582` (2026-12-08)

- Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). `xcodegen generate --spec project.yml --cache-path /private/tmp/mac-foundry-phototidy-xcodegen-cache-local-20261208` generated the ignored project in `Apps/PhotoTidy`; it was removed after the run.
- `xcodebuild -project PhotoTidy.xcodeproj -scheme PhotoTidy -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-phototidy-unit-run-20261208/DerivedData -clonedSourcePackagesDirPath /private/tmp/mac-foundry-phototidy-unit-run-20261208/SourcePackages -resultBundlePath /private/tmp/mac-foundry-phototidy-unit-run-20261208/PhotoTidyTests-privileged.xcresult -parallel-testing-enabled NO CODE_SIGN_IDENTITY=- CODE_SIGNING_ALLOWED=YES test -only-testing:PhotoTidyTests` passed **11/11 tests**, including `testSystemCoordinatorMovesOnlyChosenSyntheticFileIntoTestTrash`. App executable SHA-256: `37ca219f5eecd022bde8c957ec3ab4a7c7b69977a35b385870660f017e1fa0e6`.
- The first attempt stopped before compilation because the sandbox denied writes to host Swift/SwiftPM caches. The same unit-only command was then run with temporary elevated cache access and ad-hoc test signing. `PHOTOTIDY_REAL_TRASH_TEST` was not set; the suite used generated fixtures and a test-directory mover. It did not touch Finder Trash, customer photos or the general clipboard.
- The XCTest host launched the app process. Its log says existing saved state would not be touched and a new state would be written under the app container; that state was not inspected or removed. This is not UI or manual runtime validation. `xcresulttool get test-results summary` could not save its `TestReport` into the result bundle, so the test count is taken from the raw Xcode log. The log and `.xcresult` are retained under `/private/tmp/mac-foundry-phototidy-unit-run-20261208/`.

This verifies the cleanup unit suite for the local ImageIO fix and resolves the prior standalone-coordinator test failure. The opt-in system Trash integration on source `24d8ee0` is separate evidence. Native confirmation/restore UI, signed sandbox behavior, accessibility and all G01–G15 gates remain open.

## mac-improve source changes — 2026-12-14 22:37 (branch `feat/mac-improve-PhotoTidy-20261214-2237`, base `b9c2108`)
- Added: Review menu (⌘1/⌘2), Rescan (⌘R), drop one folder to scan, closeness words and pixel-size facts on the Similar bench, VoiceOver sentences, String Catalog (63 keys, nine languages). See `docs/mac-improve-runs/20261214-2237-PhotoTidy.md`.
- Unit tests (`xcodebuild test … -skip-testing:PhotoTidyUITests CODE_SIGNING_ALLOWED=NO`, DerivedData in `$TMPDIR`, macOS 27.2.1, Xcode 27.2): **Executed 40 tests, with 0 failures** (11 before this run).
- Release build (`-configuration Release CODE_SIGNING_ALLOWED=NO`): BUILD SUCCEEDED, no PhotoTidy warnings; the app ships de, en, es, fr, it, ja, ko, pt-BR, vi and zh-Hans `.lproj` folders. Catalog keys equal the keys extracted with `SWIFT_EMIT_LOC_STRINGS=YES` (63/63).
- Not run: UI walkthrough, accessibility audit and screenshots (Mac in use: idle-guard BUSY); manual VoiceOver and Full Keyboard Access; folder drop in the signed sandboxed build; native-speaker review. Physical-device QA and independent review: not run (founder waiver 2026-12-12).
- No store build was made: 0.1.0 (3) is WAITING_FOR_REVIEW. No gate is marked passed.

## mac-improve source changes — 2026-12-18 16:38 (branch `feat/mac-improve-PhotoTidy-20261218-1638`, base `b7510d0`)
- Added: plural-correct scan summaries, creation date and "Oldest copy" date label per exact copy, results kept after a Trash move (pruned groups also feed the Trash recheck), pair stepping (⌘[ / ⌘]) and Reveal Both in Finder (⇧⌘R), six more languages (76 keys × 15). See `docs/mac-improve-runs/20261218-1638-PhotoTidy.md`.
- Unit tests (`xcodebuild test … -skip-testing:PhotoTidyUITests -enableCodeCoverage YES CODE_SIGNING_ALLOWED=NO`, DerivedData in `$TMPDIR`, macOS 27.2, Xcode 27.2): **Executed 96 tests, with 0 failures** (40 at base). App source coverage 60.32% (874/1449); base 54.55% (659/1208).
- Release build (`-configuration Release CODE_SIGNING_ALLOWED=NO`): BUILD SUCCEEDED, no PhotoTidy warnings, 16 `.lproj` folders. Catalog keys equal extracted keys (76/76).
- Accessibility audit (`scripts/run_accessibility_audits.sh`, unsandboxed test build): 3/3 passed, empty state only (no demo input).
- Not run: walkthrough and screenshots; manual VoiceOver and Full Keyboard Access; signed sandboxed build behaviour for dates and repeated Trash moves; native-speaker review. Physical-device QA and independent review: not run (founder waiver 2026-12-12).
- No store build was made: 0.1.0 (3) is WAITING_FOR_REVIEW. No gate is marked passed.
