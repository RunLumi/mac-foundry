# StageCue release evidence

Build/commit: local source `77f9806a9e320f6d821db9573610f8ecb4ce85d1`, ad-hoc Debug only
OS, hardware and distribution: Apple Silicon, macOS 27.2.1 (26B131), Xcode 27.2 (27B52); no distribution build
Evidence author/date: Codex, 2026-12-08; independent and domain review remain open

Earlier header from the App Store checkpoint branch (`codex/portfolio-execution-checkpoint`), kept for history:
> Build: unsigned Debug build recorded below; worktree source ref 59939487a8e6644620f3292930eeed9d422df205
> OS, hardware and distribution: macOS 27.2.1 / arm64; unsigned Debug only.
> Reviewer/date: automated build record 2026-12-07; no human UI/domain review.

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

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 7080acd7d522857f4d72e904b77e11340eb6db3d577acd02d8a15cd92eebccdf.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build StageCue (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.stagecue version 0.1.0 (1); executable SHA-256 99ecd8ca2a53c9532908ecfdab16c5b74a572becf03b8dadcc262438683a46ab; app bundle tree SHA-256 bfe26911c0931e08165bffed336232b65b104369037b3f3c13877b80bd4967c5.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `7080acd7d522857f4d72e904b77e11340eb6db3d577acd02d8a15cd92eebccdf`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build StageCue` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.stagecue` version `0.1.0 (1)`; executable SHA-256 `99ecd8ca2a53c9532908ecfdab16c5b74a572becf03b8dadcc262438683a46ab`; app-tree SHA-256 `9c4c1236bfb1b8276b77c4564921e1aeda3593479c4f5f33a40138620047c7d9`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/StageCue/project.yml` SHA-256 `61f4147291dd55d2318c9da00e8dda0cf4ef5908e8ec7c8269591682ae602b6d`. App icon assets were untracked local inputs; package SHA-256 identifies the exact candidate.
- Product: `com.runlumi.stagecue` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry com.runlumi.stagecue App Store 6XHCFMB9N9`, UUID `312aefd2-64e8-46fc-859f-61fc17625a93`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/StageCue-export/StageCue.pkg`, 593822 bytes; SHA-256 `5c4ab53678c8f5c44ac687679d5fb8285522b6d5941d82a1430120f0fa4195a2`; MD5 `00284e2c2c2871086a028e5428432b6e`.
- App Store Connect API readback: version `0.1.0` (`0f64f6fd-844c-427e-98a5-224730d5bb5c`) is `PREPARE_FOR_SUBMISSION` with build `1` `31cb8053-8428-4ff1-bbe6-fd9d6b52ef92`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime, accessibility, privacy, performance, visual and applicable G01–G15 evidence remain open; release remains blocked.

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

## mac-improve 20261216-0150 — local evidence (2026-12-16 +07)

Source base: `588da52` (origin/main) plus the StageCue improvement edits in this PR. Environment: Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.3 (27C47), Swift 6.4.2. Builds stayed on `/Volumes/SSD/mac-foundry-build/improve/StageCue-20261216`.

- **Unit tests:** `xcodebuild build-for-testing` succeeded, but the console reported `CGSSessionScreenIsLocked = true`, so the `xcodebuild test` host was not used. The instrumented Debug app plus `StageCueTests.xctest` was launched directly with Xcode's test-injection environment: **32 executed, 0 failures** (Localization 4, ShowLogic 21, ShowState 3, StageCuePresentation 4). Includes offscreen SwiftUI render checks and timer/reorder/CSV logic tests; no skips. This is real XCTest-host execution but not an `xcodebuild test` launcher result.
- **Coverage:** instrumented Debug build (`-enableCodeCoverage YES`), `llvm-profdata` + `llvm-cov export`: StageCue app sources **721/794 lines, 90.8%**. Per file: `ShowLogic.swift` 52/52 (100%), `StageCuePresentation.swift` 116/128 (90.6%), `App.swift` 553/614 (90.1%). New command state/text helpers are covered; remaining uncovered lines are SwiftUI body closures and error/alert branches.
- **Shared suite:** not rerun in this app pass because no shared module changed; the earlier Reclaim-pass shared run exited 0 (61 XCTest cases + Swift Testing runs 27, 45, 29, 41, 16, 62). Strategy/QA/discovery files unchanged.
- **Release build:** `xcodebuild build -project StageCue.xcodeproj -scheme StageCue -configuration Release -destination platform=macOS -derivedDataPath /Volumes/SSD/mac-foundry-build/improve/StageCue-20261216/release-dd CODE_SIGNING_ALLOWED=NO` — **BUILD SUCCEEDED**. Host executable SHA-256 `c06a64d989c4294254b6595368cc60f0761247dc0a435545c0c10cc0ee5442fb`. Nine `.lproj` directories ship (`de, es, fr, it, ja, ko, pt-BR, vi, zh-Hans`) with `CFBundleDevelopmentRegion=en`; 46 catalog keys compile with no missing/extra keys.
- **Localization:** 46 host keys × nine languages, including Show menu labels, cue editor, monitor labels, VoiceOver cue/clock sentences and plural/format placeholders; compiled tables and placeholder parity tested. Default sample cues, CSV headers, shared `ShowCSVError`/clock formatting and `UtilityJob` status remain English.
- **Static network check:** `grep -rnE "URLSession|NWConnection|https?://" Apps/StageCue/Sources` found no matches. Entitlements unchanged; no network or telemetry.
- **UI tests / visual review:** **not run**. `CGSSessionScreenIsLocked = true`; the updated window-targeted ⌘↩/⌘E walkthrough and three accessibility audits exist in source for an unlocked run. No new screenshot, light/dark, Increase Contrast, VoiceOver, minimum-size localized layout, external-display routing, AV output, signed sandbox run or independent review was obtained.
- **Unverified:** external-display connection, NDI/OBS integration (not implemented), live event hardware, sleep/wake/two-hour timer behavior, actual full-screen monitor presentation, signed clean-Mac runtime, native-speaker review, physical-device QA and independent review. G01–G15 remain unknown; no gate is promoted.

## Telemetry

2026-12-19: TelemetryKit added (on by default, Settings switch, network.client entitlement). The evidence above predates it; the next build must re-run the G10 privacy gate.
