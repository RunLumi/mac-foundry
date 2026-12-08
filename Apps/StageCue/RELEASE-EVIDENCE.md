# StageCue release evidence

Build/commit: local source `77f9806a9e320f6d821db9573610f8ecb4ce85d1`, ad-hoc Debug only
OS, hardware and distribution: Apple Silicon, macOS 27.2.1 (26B131), Xcode 27.2 (27B52); no distribution build
Evidence author/date: Codex, 2026-12-08; independent and domain review remain open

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

Source commit: 4bc3aa6f83adcab2ae13b9e3c2ded6273d22d67b. Three editable icon concepts were rendered with Pillow 12.3.0. The selected Aperture and time arc master is RGB, 1024 × 1024 and text-free. A manifest check confirmed all 10 AppIcon images exist at their declared pixel sizes. xcodegen generate --spec Apps/StageCue/project.yml passed; the target names AppIcon in its XcodeGen settings.

A local app build was not run with 355 MiB available on the data volume and the shared Swift cache issue still unresolved. Hosted Mac Foundry CI run 47673843359 passed shared tests, all 15 app builds and app-specific unit tests on PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c, including this icon source. This is compile and unit-test evidence only; native runtime and hard release gates remain open. Finder/Dock/system appearance and independent review remain open.

## Hosted build validation — 2026-12-07

Icon source commit: 4bc3aa6f83adcab2ae13b9e3c2ded6273d22d67b. Hosted Mac Foundry CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359) passed on PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c: shared tests, smoke build, all 15 app builds and app-specific unit tests. This includes the AppIcon catalog and target setting. It is engineering build/test evidence only; no hard release gate passed. Native UI, signed distribution, system appearance and independent icon review remain unverified.

## Latest hosted build/test validation — 2026-12-07

Mac Foundry CI run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) on PR head `b6dcd3af002d67b593b15f4c56f0f7393cf98caf` passed shared package tests, the smoke build, all 15 app builds and the workflow's app-specific unit-test step. This app's target is included. This is compile and synthetic unit-test evidence only; it does not pass any product-specific hard release gate. Signed runtime, accessibility, privacy, recovery, domain assurance, localization, listing readiness and independent review remain open as applicable.


## Hosted CI — exact source b6dcd3a (2026-12-06)

- Source SHA: b6dcd3af002d67b593b15f4c56f0f7393cf98caf; PR test merge ref: c8e38b59204e7f101b4ce1bf1a90d54fb8110d31. Current PR head before this evidence-only update was c74344ebde3e1540a5cfbef7a63be4586af43583. The comparison contains documentation/listing/icon-source-note/upload-tool changes only; app source and project settings are unchanged from the tested source.
- [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404): macOS 15.8.2 arm64, Xcode 16.4, Swift 6.1.2. The shared Swift package tests, smoke build, all committed app builds, and app-specific unit-test steps passed. The full workflow run is the evidence for this app’s build/test target; it is not signed App Store distribution evidence.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed QA validator tests and catalog checks; Native UI and Maestro were skipped. No candidate-specific QA JSON, signed package, manual accessibility review, or clean-Mac distribution check is established here.
- This is engineering CI evidence only. **No G01–G15 hard gate is passed by this CI result; all statuses above remain unchanged.**

## App Store provisioning profile — 2026-12-07

- App Store Connect API readback confirms an ACTIVE `MAC_APP_STORE` profile for bundle ID `com.runlumi.stagecue`, expiring 2027-09-21 and linked to the existing team `MAC_APP_DISTRIBUTION` certificate. Profile backup is stored locally at `key-backup/profiles/com.runlumi.stagecue.provisionprofile` with owner-only permissions; the folder is Git-ignored.
- The matching private signing identity is not installed in this Mac's Keychain. **No G01–G15 hard gate is passed by profile creation; the app remains unsigned and unsubmitted.**

## Selected-cue reorder and deterministic timer state — source `77f9806a9e320f6d821db9573610f8ecb4ce85d1` (2026-12-08)

- Added explicit Move up/Move down controls for the selected cue. The model preserves selection through reordering and rejects moves while the timer runs. Time adjustments clamp safely even when integer arithmetic overflows. The product price hypothesis now matches the portfolio brief: US $9.99 lifetime; this is not a sale or validated willingness-to-pay result.
- XcodeGen `xcodegen generate --spec project.yml` passed. The StageCue XCTest suite passed **3/3, zero failures, no skips** using generated cues and injected `ContinuousClock.Instant` values. The tests cover elapsed time, pause/resume/reset, overtime, adjustment bounds, selection after movement and reorder refusal while running. Result bundle: `/private/tmp/mac-foundry-stagecue-results/StageCue.xcresult`.
- Shared `swift test --disable-sandbox --manifest-cache=local` passed **34/34**. Standalone Debug build passed with local ad-hoc signing (`CODE_SIGN_IDENTITY=-`). Strict bundle verification passed. Main executable SHA-256: `5b684c0cacc91ac3e9f70daf147c5579c27e92868cc801f52e5c6a64fbfc46bd`; artifact: `/private/tmp/mac-foundry-stagecue-derived/Build/Products/Debug/StageCue.app/Contents/MacOS/StageCue`.
- Commands, run from `Apps/StageCue` where noted:
  - `xcodegen generate --spec project.yml`
  - `env TMPDIR=/private/tmp/mac-foundry-stagecue-derived/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-stagecue-derived/ModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-stagecue-derived/ModuleCache xcodebuild -project StageCue.xcodeproj -scheme StageCue -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-stagecue-derived -packageCachePath /private/tmp/mac-foundry-stagecue-derived/PackageCache -clonedSourcePackagesDirPath /private/tmp/mac-foundry-stagecue-derived/SourcePackages -resultBundlePath /private/tmp/mac-foundry-stagecue-results/StageCue.xcresult CODE_SIGN_IDENTITY=- test`
  - `env TMPDIR=/private/tmp/mac-foundry-stagecue-derived/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-stagecue-derived/ModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-stagecue-derived/ModuleCache xcodebuild -quiet -project StageCue.xcodeproj -scheme StageCue -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-stagecue-derived -packageCachePath /private/tmp/mac-foundry-stagecue-derived/PackageCache -clonedSourcePackagesDirPath /private/tmp/mac-foundry-stagecue-derived/SourcePackages CODE_SIGN_IDENTITY=- build`
  - `env TMPDIR=/private/tmp/mac-foundry-stagecue-derived/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-stagecue-derived/ModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-stagecue-derived/ModuleCache swift test --disable-sandbox --manifest-cache=local --scratch-path /private/tmp/mac-foundry-stagecue-results/shared-swift-scratch` (run from the repository root)
- Test caches and result bundle are task-scoped under `/private/tmp`.
- The test host logged a connection failure for `com.apple.linkd.autoShortcut`; all test assertions passed. No external display, live event, two-hour run, sleep/wake, focus conflict, native visual or accessibility check was performed. No hosted CI or independent/domain review exists for this local source. All G01–G15 gates remain unknown.

## Native UI test overlay build-for-testing - source `256a5a88171beec67b43056fb00e4d2c2c049761`

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-local-20261208-0429` passed for all 15 app targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. The StageCue overlay log and result bundle are under `/private/tmp/mac-foundry-native-ui-local-20261208-0429/StageCue/` (`xcodebuild.log`, `Tests.xcresult`). Xcode used ad-hoc test signing (`CODE_SIGN_IDENTITY=-`); no production identity was used.

This action compiles the app and XCTest overlay only. **No test case ran.** It does not validate the running UI, accessibility, permissions, recovery or any G01-G15 gate.
