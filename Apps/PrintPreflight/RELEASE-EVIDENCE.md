# PrintPreflight release evidence

Current local source commit `f49f399bcd42263b65d845e6e48bfd2c7e4c4333`; Apple Silicon, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), local ad-hoc Debug only.
Shared Swift tests: 37/37; PrintPreflight XCTest: 1/1, zero skips, zero runtime warnings. No production-signed build or printer-domain review is recorded.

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

## Explicit geometry profile and review report — source `f49f399bcd42263b65d845e6e48bfd2c7e4c4333` (2026-12-08)

- Added synthetic PDFs with explicit media/trim/bleed boxes. `PreflightEngine.inspect` tests a passing 3 mm bleed and exact 500 × 700 pt trim profile, an insufficient bleed, a trim-size mismatch, missing box declarations, invalid profile input and unchanged source bytes. These are geometry tests; they do not inspect artwork pixels or printer requirements.
- Extracted the report composer so the app path and its test use the same code. XCTest reopens the report PDF and verifies the client/job reference, criteria, findings, `NOT CHECKED` coverage and the explicit no-certification warning. XcodeGen generated the project; the app target passed **1/1** with no skips and zero runtime warnings. The test host initially warned that `checkmark.magnifyingglass` was unavailable; it is now `doc.text.magnifyingglass`.
- Shared `swift test` passed **37/37**. Standalone Debug build passed with local ad-hoc signing; strict signature verification passed. Main executable SHA-256: `d4dbd07e548525579df1be83fdafa33742d107063b1842d9922efb1a7434a18f`; artifact: `/private/tmp/mac-foundry-printpreflight-derived/Build/Products/Debug/PrintPreflight.app/Contents/MacOS/PrintPreflight`.
- A matching generated review report was rendered and visually inspected: title, job, selected criteria, warning, coverage limits and final page marker are visible without clipping. The separate `pdfinfo` check reported one letter-size page. This does not inspect the app's live window, save panel, keyboard behavior or accessibility.
- Commands:
  - `xcodegen generate --spec project.yml`
  - `env TMPDIR=/private/tmp/mac-foundry-printpreflight-derived/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-printpreflight-derived/ModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-printpreflight-derived/ModuleCache swift test --disable-sandbox --manifest-cache=local --scratch-path /private/tmp/mac-foundry-printpreflight-results/shared-swift-scratch` (repository root)
  - `env TMPDIR=/private/tmp/mac-foundry-printpreflight-derived/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-printpreflight-derived/ModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-printpreflight-derived/ModuleCache xcodebuild -quiet -project PrintPreflight.xcodeproj -scheme PrintPreflight -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-printpreflight-derived -packageCachePath /private/tmp/mac-foundry-printpreflight-derived/PackageCache -clonedSourcePackagesDirPath /private/tmp/mac-foundry-printpreflight-derived/SourcePackages -resultBundlePath /private/tmp/mac-foundry-printpreflight-results/PrintPreflight-fixed.xcresult CODE_SIGN_IDENTITY=- test`
  - `env TMPDIR=/private/tmp/mac-foundry-printpreflight-derived/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-printpreflight-derived/ModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-printpreflight-derived/ModuleCache xcodebuild -quiet -project PrintPreflight.xcodeproj -scheme PrintPreflight -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-printpreflight-derived -packageCachePath /private/tmp/mac-foundry-printpreflight-derived/PackageCache -clonedSourcePackagesDirPath /private/tmp/mac-foundry-printpreflight-derived/SourcePackages CODE_SIGN_IDENTITY=- build`
  - `xcrun xcresulttool get test-results summary --path /private/tmp/mac-foundry-printpreflight-results/PrintPreflight-fixed.xcresult`
  - `codesign --verify --deep --strict --verbose=2 /private/tmp/mac-foundry-printpreflight-derived/Build/Products/Debug/PrintPreflight.app`
  - `/Users/james/.cache/codex-runtimes/codex-primary-runtime/dependencies/bin/override/pdfinfo /private/tmp/mac-foundry-legalbinder-debug/output/print-preflight-report.pdf`
- Test result bundle: `/private/tmp/mac-foundry-printpreflight-results/PrintPreflight-fixed.xcresult`. All build/test caches are task-scoped under `/private/tmp`.
- No real print job, artwork analysis, printer profile, PDF/X, color, font, DPI, ink, external monitor, printer-specialist or customer test was used. No hosted CI result exists for this local source. G01–G15 remain unknown.

## Primary workflow
Synthetic fixture, expected artifact, independent verification, actual time/error observations:

## User validation
Sample, target segment, unassisted completion, baseline comparator, repeated jobs, paid conversion, retention, refunds/support (record actual observations only):

## Score
Not scored until hard gates pass.

## Release decision
BLOCKED pending applicable evidence. Do not store customer data here.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 843eef6f565f9ca3220dce357c2369b63e2f94786bbf912eddf6273ad7b5dabf.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build PrintPreflight (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.printpreflight version 0.1.0 (1); executable SHA-256 383293795c5d29b526eafad69623faf1ff177954cc2f7aee8afbc5f92044ff41; app bundle tree SHA-256 addfc3c5fc7e2bb98713c8f29ca31759ca8914f8e9dcacbff51d165360600a5f.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `843eef6f565f9ca3220dce357c2369b63e2f94786bbf912eddf6273ad7b5dabf`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build PrintPreflight` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.printpreflight` version `0.1.0 (1)`; executable SHA-256 `383293795c5d29b526eafad69623faf1ff177954cc2f7aee8afbc5f92044ff41`; app-tree SHA-256 `c88b8cddec6e82399763d146d510fe4b40abf11198e78eec359a37a23cc32389`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/PrintPreflight/project.yml` SHA-256 `3b02b3515146aa2d909bda0c8c14c31f91e9ab93397b0f5dd6e00ac2adbd1274`. App icon assets were untracked local inputs; package SHA-256 identifies the exact candidate.
- Product: `com.runlumi.printpreflight` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry com.runlumi.printpreflight App Store 6XHCFMB9N9`, UUID `2d5f3cce-2e11-449f-af92-69a5d3ff716a`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/PrintPreflight-export/PrintPreflight.pkg`, 591072 bytes; SHA-256 `e98d1f905331f70e8ca67b0f08958a948d6d465a8aafe574a13f927e54055dba`; MD5 `7e691348d930499a1a317efd4cc794d3`.
- App Store Connect API readback: version `0.1.0` (`f13c36eb-3537-4669-9151-1fb608324799`) is `PREPARE_FOR_SUBMISSION` with build `1` `3fd27b22-fc14-40a7-945a-74ee5a6a9e9f`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime, accessibility, privacy, performance, visual and applicable G01–G15 evidence remain open; release remains blocked.

## App icon slice — 2026-12-06

Source commit: c184f06ce0afbac143f86b405fbb39bc7d3f049c. Three editable icon concepts were rendered with Pillow 12.3.0. The selected registration-page master is RGB, 1024 × 1024 and text-free. A manifest check confirmed all 10 AppIcon images exist at their declared pixel sizes. xcodegen generate --spec Apps/PrintPreflight/project.yml passed; the target names AppIcon in its XcodeGen settings.

A local app build was not run: only 349 MiB remained on the data volume, and the earlier ScreenText build stopped before compilation because shared Swift caches were not writable. Hosted Mac Foundry CI run 47673843359 passed shared tests, all 15 app builds and app-specific unit tests on PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c, including this icon source. This is compile and unit-test evidence only; native runtime and hard release gates remain open. The icon does not imply completed checks or PDF/X validation. Finder/Dock/system appearance and independent review remain open.

## Hosted build validation — 2026-12-07

Icon source commit: c184f06ce0afbac143f86b405fbb39bc7d3f049c. Hosted Mac Foundry CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359) passed on PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c: shared tests, smoke build, all 15 app builds and app-specific unit tests. This includes the AppIcon catalog and target setting. It is engineering build/test evidence only; no hard release gate passed. Native UI, signed distribution, system appearance and independent icon review remain unverified.

## Latest hosted build/test validation — 2026-12-07

Mac Foundry CI run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) on PR head `b6dcd3af002d67b593b15f4c56f0f7393cf98caf` passed shared package tests, the smoke build, all 15 app builds and the workflow's app-specific unit-test step. This app's target is included. This is compile and synthetic unit-test evidence only; it does not pass any product-specific hard release gate. Signed runtime, accessibility, privacy, recovery, domain assurance, localization, listing readiness and independent review remain open as applicable.


## Hosted CI — exact source b6dcd3a (2026-12-06)

- Source SHA: b6dcd3af002d67b593b15f4c56f0f7393cf98caf; PR test merge ref: c8e38b59204e7f101b4ce1bf1a90d54fb8110d31. Current PR head before this evidence-only update was c74344ebde3e1540a5cfbef7a63be4586af43583. The comparison contains documentation/listing/icon-source-note/upload-tool changes only; app source and project settings are unchanged from the tested source.
- [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404): macOS 15.8.2 arm64, Xcode 16.4, Swift 6.1.2. The shared Swift package tests, smoke build, all committed app builds, and app-specific unit-test steps passed. The full workflow run is the evidence for this app’s build/test target; it is not signed App Store distribution evidence.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed QA validator tests and catalog checks; Native UI and Maestro were skipped. No candidate-specific QA JSON, signed package, manual accessibility review, or clean-Mac distribution check is established here.
- This is engineering CI evidence only. **No G01–G15 hard gate is passed by this CI result; all statuses above remain unchanged.**

## App Store provisioning profile — 2026-12-07

- App Store Connect API readback confirms an ACTIVE `MAC_APP_STORE` profile for bundle ID `com.runlumi.printpreflight`, expiring 2027-09-21 and linked to the existing team `MAC_APP_DISTRIBUTION` certificate. Profile backup is stored locally at `key-backup/profiles/com.runlumi.printpreflight.provisionprofile` with owner-only permissions; the folder is Git-ignored.
- The matching private signing identity is not installed in this Mac's Keychain. **No G01–G15 hard gate is passed by profile creation; the app remains unsigned and unsubmitted.**

## Native UI test overlay build-for-testing - source `256a5a88171beec67b43056fb00e4d2c2c049761`

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-local-20261208-0429` passed for all 15 app targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. The PrintPreflight overlay log and result bundle are under `/private/tmp/mac-foundry-native-ui-local-20261208-0429/PrintPreflight/` (`xcodebuild.log`, `Tests.xcresult`). Xcode used ad-hoc test signing (`CODE_SIGN_IDENTITY=-`); no production identity was used.

This action compiles the app and XCTest overlay only. **No test case ran.** It does not validate the running UI, accessibility, permissions, recovery or any G01-G15 gate.

### mac-improve 20261215-0439 — source on branch `feat/mac-improve-PrintPreflight-20261215-0439` (base `324d87a`)
- Scope: Proof menu, Finder drop, trim presets and profile check, findings grouped by file, report count line, nine-language catalog (53 keys). Shared modules unchanged.
- `xcodebuild test … -skip-testing:PrintPreflightUITests CODE_SIGNING_ALLOWED=NO`: **34 tests, 0 failures** (baseline 1). Repo-root `swift test`: exit 0. Release build (`CODE_SIGNING_ALLOWED=NO`): BUILD SUCCEEDED, no PrintPreflight warnings, nine `.lproj`.
- Catalog: 53 extracted keys = 53 catalog keys; translations not native-reviewed.
- UI tests: not run effectively. The screen was locked; all 4 UI tests failed with "Failed to activate application (Running Background)". No audit or screenshots.
- Not a release candidate: no build number, archive, signature or upload for this source. Physical-device QA and independent review: not run (founder waiver 2026-12-12). Printer-domain review: not run. G01–G15 unchanged (unknown).

### mac-improve 20261218-2238 — source on branch `feat/mac-improve-PrintPreflight-20261218-2238` (base `fc105b0`)
- Scope: page-box inspector with per-edge bleed (app-side `PageGeometry`), warning stepping and copy, review PDF criteria/date/file name, 15-language catalog (75 keys). Shared modules unchanged.
- `xcodebuild test … -skip-testing:PrintPreflightUITests -enableCodeCoverage YES CODE_SIGNING_ALLOWED=NO`: **96 tests, 0 failures** (base 34); app coverage 75.59% (base 68.15%). Repo-root `swift test`: exit 0. Release build (`CODE_SIGNING_ALLOWED=NO`): BUILD SUCCEEDED, 15 `.lproj`.
- Catalog: 75 extracted keys = 75 catalog keys; translations not native-reviewed.
- UI tests, audit and screenshots: not run (Mac in use; idle guard BUSY).
- Not a release candidate: no build number, archive, signature or upload for this source. Physical-device QA and independent review: not run (founder waiver 2026-12-12). Printer-domain review: not run. G01–G15 unchanged (unknown).
