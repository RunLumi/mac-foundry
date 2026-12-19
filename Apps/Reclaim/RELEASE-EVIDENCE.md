# Reclaim release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `a5aba7ba2ad326c339058507b148f52759cd8e0383f88efb64a7830b0101ae7f` at `/private/tmp/mac-foundry-pr5-derived/Reclaim/Build/Products/Debug/Reclaim.app/Contents/MacOS/Reclaim`. Four UtilityFilesTests passed for scan bounds, exclusions, filters, logical totals and CSV quoting; no real-volume scan was performed.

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

Primary acceptance: Synthetic tests cover hidden/package/symlink exclusions, bounded scan, type/name/minimum-size filters, logical-byte totals and CSV quoting of commas, quotes, newlines and formula-like basenames. CSV keeps absolute paths unchanged. These checks do not establish full-volume accuracy, physical allocated bytes or recoverable space; no real-volume, cancellation UI or visual review was performed. Keep G08/G09/G11 unknown.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 059717e228b9b2d6d38892b31711dfd93bed08be94c8d29fcdabe93a0eb9acbe.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build Reclaim (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.reclaim version 0.1.0 (1); executable SHA-256 d4fa1a7e942d5d4b86b610fc034922556d3cfdab3930c225fa356a90d543f78e; app bundle tree SHA-256 995ecc871c4e52e2a423f7207d44239f1e314fa7d4b30ab23ffc1f06aaff4a9e.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `059717e228b9b2d6d38892b31711dfd93bed08be94c8d29fcdabe93a0eb9acbe`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build Reclaim` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.reclaim` version `0.1.0 (1)`; executable SHA-256 `d4fa1a7e942d5d4b86b610fc034922556d3cfdab3930c225fa356a90d543f78e`; app-tree SHA-256 `7d1032724cb675e00772c4f06a1e8b75a1cc4b8500e3b7c60aac5fea54438680`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/Reclaim/project.yml` SHA-256 `0fda7444e8dba5226807f929ca1fe33bde3e43d65a690071f7d55646565da018`. App icon assets were untracked local inputs; package SHA-256 identifies the exact candidate.
- Product: `com.runlumi.reclaim` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry com.runlumi.reclaim App Store 6XHCFMB9N9`, UUID `a0272ba7-5367-4f52-ba33-46479628ba89`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/Reclaim-export/Reclaim.pkg`, 468227 bytes; SHA-256 `0e3b2de99200f559e95458896b6438723268ecfa397bf17c58284cefe8c0c206`; MD5 `0071d3e7c2a93a3d598990875862f658`.
- App Store Connect API readback: version `0.1.0` (`585ae77a-e770-401e-810b-69a2b48746f0`) is `PREPARE_FOR_SUBMISSION` with build `1` `48311af7-7474-447d-998c-63b347ef2e13`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime, accessibility, privacy, performance, visual and applicable G01–G15 evidence remain open; release remains blocked.

## Current revision
Local package and app-build evidence is recorded above. Release gates remain unknown; synthetic coverage does not establish real disk accounting.

## Hosted CI — 2026-12-06

Hosted run [47646624649](https://github.com/RunLumi/mac-foundry/actions/runs/47646624649) passed on PR test merge ref `9cdb05707abbb6b9be96e039c70ed47edb52085c` for head `6fea3c46558d041c6c543939d6a698d8bdab6135` (macOS 15 / Xcode 16.4), including shared tests, scaffold, all app builds and app-specific XCTest. This is engineering validation only; release gates remain unknown.

## Current local PR-head verification — 2026-12-06

Source commit: `6df2b60a11957bb5915a38b78a1864803e09782b` on local `codex/pr5-share-ready`; remote PR head `6fea3c46558d041c6c543939d6a698d8bdab6135` includes this name-alignment/evidence update. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled. The generated Info.plist display name is `Reclaim for Mac`, matching the App Store record.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- No separate app XCTest target; shared UtilityFilesTests passed 4/4, including logical-size filtering and CSV output. Real-folder measurement and recovery remain unverified.
- Unsigned app build: passed. Executable SHA-256: `81b1122a8830cc3dd110614918a487ee2fc5a4f856400401ea44c8dc9bc4df53`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-6df2b60/Reclaim/Build/Products/Debug/Reclaim.app/Contents/MacOS/Reclaim`.

This is compile and synthetic unit-test evidence only. No hard release gate is passed by this checkpoint. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.

## Local App Store icon build — source `1ff9d40cccb81677e1b8085d9d164558332175d5`

Source commit: `1ff9d40cccb81677e1b8085d9d164558332175d5` on local `codex/pr5-share-ready`; remote PR head `3660667b84fd2cebb8abd4c1bd46c791d67119be` does not include it yet. Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), unsigned Debug.

- `xcodegen generate --spec project.yml` completed.
- Command: `env TMPDIR=/private/tmp/mac-foundry-pr5/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-pr5/ClangModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-pr5/ClangModuleCache xcodebuild -project Reclaim.xcodeproj -scheme Reclaim -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-pr5/DerivedData/Reclaim -packageCachePath /private/tmp/mac-foundry-pr5/PackageCache -clonedSourcePackagesDirPath /private/tmp/mac-foundry-pr5/SourcePackages CODE_SIGNING_ALLOWED=NO build` — passed.
- `CFBundleIconName=AppIcon`; `assetutil` reports ten AppIcon renditions at 16, 32, 64, 128, 256, 512 and 1024 px. `Contents.json` references exactly ten PNGs. The extracted 256 px `AppIcon.icns` was visually inspected.
- Main executable SHA-256: `bf3966e616261b982b7a86748ef00ad4eb280da8e77008d250fbe13fa273080c`; artifact: `/private/tmp/mac-foundry-pr5/DerivedData/Reclaim/Build/Products/Debug/Reclaim.app/Contents/MacOS/Reclaim`.

This is an unsigned build and raster review only. Finder/Dock/system appearance review, independent design review, signed sandbox validation and every release gate remain open. No tests were rerun because application logic did not change.

## Logical versus allocated size slice — source `d87797a9213ad248cbb37f30e4f26c8c4a9ea0cd`

Reclaim now keeps scanned logical bytes separate from Foundation's optional `fileAllocatedSize` per-file value. It also records the filesystem's sparse-file and possible APFS-clone-sharing flags. The aggregate is omitted if any per-file allocation value is unavailable or the sum overflows. CSV has separate logical, allocated, allocation-status, shared-content and sparse columns; it contains no recoverable-space field. The UI states that cloned files may share blocks and that this measurement does not predict space freed by deletion. Apple documents [`fileAllocatedSize`](https://developer.apple.com/documentation/foundation/urlresourcevalues/fileallocatedsize) as the total on-disk allocated blocks for a regular file and [`mayShareFileContent`](https://developer.apple.com/documentation/foundation/urlresourcevalues/maysharefilecontent) as an indicator that cloned files may share data blocks.

Added a Reclaim XCTest target with seven synthetic tests: regular-file logical/allocation separation, sparse-file reporting (skipped if the filesystem exposes neither sparse nor allocation metadata), unavailable-value handling, negative/overflow rejection, CSV field/path disclosure, and source-size change detection. These tests and the unsigned app build were not run in this checkpoint; the integration lead is serializing builds. No release gate is passed by this implementation record.

## Integrated allocation slice validation — source tree `c1974d8108da3c5ac70f040da4d9d97e1c993520` (2026-12-07)

The CSV path assertion now compares against the scanner's returned URL, which may standardize `/private/var/...` to `/var/...` on this host. A temporary SwiftPM harness copied `ReclaimMeasurement.swift` and `ReclaimMeasurementTests.swift`, linked the local `MacFoundry` package, and passed all 7 tests. The current APFS temp volume reported sparse/allocation metadata, so the sparse-file assertion ran rather than skipping.

`xcodegen generate --spec Apps/Reclaim/project.yml` and the unsigned Debug Xcode app build passed. Main executable SHA-256: `02d04efe271d5cc9ee44d80361d01b54de849342380cbda9028ff4b885ff2236`; `Reclaim.debug.dylib` SHA-256: `9c02813515a75a2956affbc380fcd7ad548cb9d1b608e6470723496a11062ae8`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/.build/reclaim-xcode/DerivedData/Build/Products/Debug/Reclaim.app`.

The Xcode test operation built and launched `Reclaim.app`, but its host stayed in dyld's `open` path before XCTest loaded. I stopped it after repeat samples; the run ended with exit 143 and has no test result. The command-line harness is logic validation only, not Xcode-host evidence. Real-volume scan accuracy, live UI, allocation totals across clones, cancellation behavior and all release gates remain unverified.

## Latest hosted build/test validation — 2026-12-07

Mac Foundry CI run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) on PR head `b6dcd3af002d67b593b15f4c56f0f7393cf98caf` passed shared package tests, the smoke build, all 15 app builds and the workflow's app-specific unit-test step. This app's target is included. This is compile and synthetic unit-test evidence only; it does not pass any product-specific hard release gate. Signed runtime, accessibility, privacy, recovery, domain assurance, localization, listing readiness and independent review remain open as applicable.


## Hosted CI — exact source b6dcd3a (2026-12-06)

- Source SHA: b6dcd3af002d67b593b15f4c56f0f7393cf98caf; PR test merge ref: c8e38b59204e7f101b4ce1bf1a90d54fb8110d31. Current PR head before this evidence-only update was c74344ebde3e1540a5cfbef7a63be4586af43583. The comparison contains documentation/listing/icon-source-note/upload-tool changes only; app source and project settings are unchanged from the tested source.
- [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404): macOS 15.8.2 arm64, Xcode 16.4, Swift 6.1.2. The shared Swift package tests, smoke build, all committed app builds, and app-specific unit-test steps passed. The full workflow run is the evidence for this app’s build/test target; it is not signed App Store distribution evidence.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed QA validator tests and catalog checks; Native UI and Maestro were skipped. No candidate-specific QA JSON, signed package, manual accessibility review, or clean-Mac distribution check is established here.
- This is engineering CI evidence only. **No G01–G15 hard gate is passed by this CI result; all statuses above remain unchanged.**

## App Store provisioning profile — 2026-12-07

- App Store Connect API readback confirms an ACTIVE `MAC_APP_STORE` profile for bundle ID `com.runlumi.reclaim`, expiring 2027-09-21 and linked to the existing team `MAC_APP_DISTRIBUTION` certificate. Profile backup is stored locally at `key-backup/profiles/com.runlumi.reclaim.provisionprofile` with owner-only permissions; the folder is Git-ignored.
- The matching private signing identity is not installed in this Mac's Keychain. **No G01–G15 hard gate is passed by profile creation; the app remains unsigned and unsubmitted.**

## Native UI test overlay build-for-testing - source `256a5a88171beec67b43056fb00e4d2c2c049761`

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-local-20261208-0429` passed for all 15 app targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. The Reclaim overlay log and result bundle are under `/private/tmp/mac-foundry-native-ui-local-20261208-0429/Reclaim/` (`xcodebuild.log`, `Tests.xcresult`). Xcode used ad-hoc test signing (`CODE_SIGN_IDENTITY=-`); no production identity was used.

This action compiles the app and XCTest overlay only. **No test case ran.** It does not validate the running UI, accessibility, permissions, recovery or any G01-G15 gate.

## mac-improve 20261216-0035 — local evidence (2026-12-16 +07)

Source base: `f0d9ba5` (origin/main) plus the Reclaim improvement edits in this PR. Environment: Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.3 (27C47), Swift 6.4.2. Builds stayed on `/Volumes/SSD/mac-foundry-build/improve/Reclaim-20261216-0035`.

- **Unit tests:** `xcodebuild test` built all targets, but the hosted test process stopped in `dyld4::open` on the external-volume app bundle while the console reported `CGSSessionScreenIsLocked = true`; repeated attempts were stopped. The same instrumented Debug app and `ReclaimTests.xctest` bundle were then launched with Xcode's test-injection environment directly: **33 executed, 0 failures** (Localization 4, ReclaimCommands 5, ReclaimFolderDrop 9, ReclaimMeasurement 8, ReclaimPresentation 7). This is real XCTest-host execution, but it is not an `xcodebuild test` launcher result; see the run log.
- **Coverage:** instrumented Debug build (`-enableCodeCoverage YES`), `llvm-profdata` + `llvm-cov export`: app sources **560/918 lines, 61.0%** overall. Per file: `ReclaimFolderDrop.swift` 31/31 (100%), `ReclaimPresentation.swift` 57/58 (98.3%), `ReclaimCommands.swift` 41/47 (87.2%), `ReclaimMeasurement.swift` 94/120 (78.3%), `App.swift` 337/662 (50.9%, SwiftUI view bodies and closures). New model logic is covered; SwiftUI bodies account for most uncovered lines.
- **Shared suite:** `swift test --scratch-path /Volumes/SSD/mac-foundry-build/improve/Reclaim-20261216-0035/spm` — exit 0; 61 XCTest cases passed plus Swift Testing runs (27, 45, 29, 41, 16, 62 tests).
- **Release build:** `xcodebuild build -project Reclaim.xcodeproj -scheme Reclaim -configuration Release -destination platform=macOS -derivedDataPath /Volumes/SSD/mac-foundry-build/improve/Reclaim-20261216-0035/release-dd CODE_SIGNING_ALLOWED=NO` — **BUILD SUCCEEDED**. Host executable SHA-256 `7a1a4148b6fbea966d9347e383e98f3ca7a3432652800c173328e36872b4633f`. Nine `.lproj` directories ship (`de, es, fr, it, ja, ko, pt-BR, vi, zh-Hans`) with `CFBundleDevelopmentRegion=en`; the catalog has 52 keys per language.
- **Debug snapshot review:** a pre-layout-fix light snapshot at 940 × 620 populated with synthetic fixture files showed the ranked table cramped to two partially clipped rows. Fixed with a vertical scroll view, a 240 pt minimum table height and a 940 × 680 default size. The post-fix runtime capture could not be obtained because the console screen was locked; no dark, minimum-size German/French, or post-fix screenshot is claimed.
- **UI tests:** **not run**. `scripts/run_accessibility_audits.sh ... Reclaim` stalled at `Launch com.runlumi.reclaim` while the screen was locked (`CGSSessionScreenIsLocked = true`); no accessibility audit, walkthrough or store screenshot was produced. The updated keyboard walkthrough exists in source for a future unlocked run.
- **Static network check:** `grep -rnE "URLSession|NWConnection|https?://" Apps/Reclaim/Sources` found no matches. Entitlements remain app sandbox only; no network or telemetry. `python3 scripts/strategy.py check`, `scripts/discovery.py`, strategy tests (36) and QA tests (10) passed: structure only, not release authorization.
- **Unverified:** signed/sandboxed runtime, full-volume accuracy, unique APFS allocation, cancellation UI, VoiceOver, Full Keyboard Access, Increase Contrast, dark mode, localized layouts at minimum size, native-speaker review, physical-device QA and independent review. G01–G15 remain unknown; no gate is promoted.

## Telemetry

2026-12-19: TelemetryKit added (on by default, Settings switch, network.client entitlement). The evidence above predates it; the next build must re-run the G10 privacy gate.

2026-12-19: Dutch (nl), Polish (pl) and Turkish (tr) strings and STORE-LISTING drafts were machine-drafted and are not native-reviewed.

## mac-improve 20261219-1639 (finished by the 22:45 run; source = this branch merged with `origin/main` 9865d39)

- `xcodebuild test -project Reclaim.xcodeproj -scheme Reclaim -destination platform=macOS -derivedDataPath /Volumes/SSD/mac-foundry-build/improve/Reclaim/20261219-2200/dd -skip-testing:ReclaimUITests CODE_SIGNING_ALLOWED=NO -enableCodeCoverage YES`: **67 tests, 0 failures** (main: 33).
- App source coverage (`xcrun xccov view --report`, Apps/Reclaim/Sources): **854/1321 (64.65 %)**; same measurement on `origin/main` 9865d39: 572/933 (61.31 %). ReclaimSort 100 %, ReclaimFolderDrop 100 %, ReclaimRefineViews 98.9 %, ReclaimPresentation 98.6 %, ReclaimFolders 97.6 %, ReclaimCommands 86.2 %, ReclaimMeasurement 82.3 %, App.swift 48.5 % (SwiftUI body, menu and context-menu closures).
- `xcodebuild build -configuration Release … CODE_SIGNING_ALLOWED=NO`: BUILD SUCCEEDED; 12 `.lproj` folders.
- `swift test --scratch-path …/improve/Reclaim/20261219-2200/spm` at the repo root: exit 0, no failures.
- **Not run:** ReclaimUITests and the accessibility audit (idle-guard BUSY, Mac in use); Quick Look, context menu, sort indicators and the folder token on screen; Quick Look in a signed sandboxed build; physical-device QA and independent review (founder waiver 2026-12-12). No store upload: 0.1.0 (2) is still WAITING_FOR_REVIEW, and builds from main now carry telemetry that the "Data Not Collected" App Privacy answer does not cover.
