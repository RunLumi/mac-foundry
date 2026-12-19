# ArchiveFlow release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `e2e655e98553bcc907878c8319f57f057779501d8f812c263a05e48a0520bd8e` at `/private/tmp/mac-foundry-pr5-derived/ArchiveFlow/Build/Products/Debug/ArchiveFlow.app/Contents/MacOS/ArchiveFlow`. Nine ZIPPayloadTests passed, covering external ZIP interoperability and malformed/special/oversized entries.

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

Primary acceptance: Tests include a system-produced deflated ZIP and independently run `unzip -t` on writer output. Synthetic adversarial cases cover CRC mismatch, symlink/FIFO metadata, case/Unicode collisions, local/central mismatch, invalid offsets, overlapping records and declared expanded-size limit; rejected archives leave the output directory empty. This corpus does not prove safety for every ZIP feature or archive bomb, and no extraction UI workflow, cancellation/runtime, signed build or visual review was tested. Keep G08/G11 unknown.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: d820024b6ee1eee56c42b2beea76f45608a52ee5c516f90592bebb20f124814b.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build ArchiveFlow (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.archiveflow version 0.1.0 (1); executable SHA-256 5f16bdfcfd9a4dce1f7a4231a79ca27a68f130aa64e0e90584a3eb3c15de0639; app bundle tree SHA-256 1864c6e6597d262c4260d78b3f6cbd4257f0c3d4257b18ef7dff8f0cda96f35c.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `d820024b6ee1eee56c42b2beea76f45608a52ee5c516f90592bebb20f124814b`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build ArchiveFlow` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.archiveflow` version `0.1.0 (1)`; executable SHA-256 `5f16bdfcfd9a4dce1f7a4231a79ca27a68f130aa64e0e90584a3eb3c15de0639`; app-tree SHA-256 `900e6a16c9ad6345deb13e7ac88f62a5603dc1e00acba1e2ee84bb1fc4de6c15`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/ArchiveFlow/project.yml` SHA-256 `4c5d8754ba94499289a7a54ec8781febd9ec702453c3921ade5067d44f31ac8d`.
- Product: `com.runlumi.archiveflow` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry com.runlumi.archiveflow App Store 6XHCFMB9N9`, UUID `3a28ac42-b763-4cda-b7e3-a6d79a6b1685`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/ArchiveFlow-export/ArchiveFlow.pkg`, 432,492 bytes; SHA-256 `9d759cc571a2f439f75978307fe489060481c40b188e3196a1baab91ee0803c4`; MD5 `e3369a72a0ca9c53ed13d0b63f3c6a22`.
- App Store Connect API readback: version `0.1.0` (`10f520d3-df9a-44dd-a61e-6dcd2d5db0fc`) is `PREPARE_FOR_SUBMISSION` with build `1` `9825d585-ece6-46f7-ae3f-ee0eaadd365b`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime and applicable G01–G15 evidence remain open; release remains blocked.

## mac-improve 20261213-1038 — source evidence (no store build)
- Base `origin/main` 66f4ea8 plus this run's branch; Mac mini M4, macOS 27.2.1, Xcode 27.2. Unsigned Debug/Release, `CODE_SIGNING_ALLOWED=NO`.
- `swift test` (repo root): exit 0, 111 XCTest + 220 Swift Testing tests, 0 failures. App unit tests: 78 executed, 0 failures (`-skip-testing:ArchiveFlowUITests`). Release build: BUILD SUCCEEDED. Built app holds de, es, fr, it, ja, ko, pt-BR, vi, zh-Hans `.lproj`.
- New unit evidence: preflight/writer parity (accepted plans build, refused names/duplicates/folders/links throw), 500-file and 64 MiB limits, drop routing, append/remove/clear invalidating the manifest, menu availability flags, compiled-table completeness in nine languages.
- Not run: UI walkthrough, manual VoiceOver / Full Keyboard Access, contrast and layout capture in the new languages, physical-device QA and independent review (not run, founder waiver 2026-12-12). No gate status changes; G01–G15 stay unknown.

## mac-improve 20261216-1638 — source evidence (no store build)
- Base `origin/main` 2ce76cb plus this run's branch; Mac mini M4, macOS 27.2.1, Xcode 27.2. Unsigned Debug/Release, `CODE_SIGNING_ALLOWED=NO`.
- `swift test` (repo root): exit 0, 111 XCTest + 220 Swift Testing tests, 0 failures. App unit tests: 122 executed, 0 failures (`-skip-testing:ArchiveFlowUITests`). App coverage 86.18% (767/890), baseline 84.08% (634/754) on 2ce76cb. Release build: BUILD SUCCEEDED; 15 `.lproj` in the built app.
- New unit evidence: suggested Save name rules; read-back of the saved file (match, changed bytes, CRC failure, missing file; file never changed by the app); Quick Look/Show in Finder intents in list order; Create help text in every state; 15-language compiled-table completeness.
- Not run: UI walkthrough and accessibility audit (Mac in use: `idle-guard.sh` BUSY), manual VoiceOver / Full Keyboard Access, physical-device QA and independent review (not run, founder waiver 2026-12-12). No gate status changes; G01–G15 stay unknown.

## Current revision
Local package and app-build evidence is recorded above. Release gates remain unknown; no exact-build gate is upgraded by these synthetic tests.

## Hosted CI — 2026-12-06

Hosted run [47646624649](https://github.com/RunLumi/mac-foundry/actions/runs/47646624649) passed on PR test merge ref `9cdb05707abbb6b9be96e039c70ed47edb52085c` for head `6fea3c46558d041c6c543939d6a698d8bdab6135` (macOS 15 / Xcode 16.4), including shared tests, scaffold, all app builds and app-specific XCTest. This is engineering validation only; release gates remain unknown.

## Current local PR-head verification — 2026-12-06

Source commit: `6df2b60a11957bb5915a38b78a1864803e09782b` on local `codex/pr5-share-ready`; remote PR head `6fea3c46558d041c6c543939d6a698d8bdab6135` includes this name-alignment/evidence update. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled. The generated Info.plist display name is `ArchiveFlow for Mac`, matching the App Store record.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- No separate app XCTest target; shared ZIPPayloadTests passed 9/9 and UtilityFilesTests 4/4.
- Unsigned app build: passed. Executable SHA-256: `2222dc1d9d8be5b3d717a69a8996f0fded921270a40b15aad0dadf41447628a4`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-6df2b60/ArchiveFlow/Build/Products/Debug/ArchiveFlow.app/Contents/MacOS/ArchiveFlow`.

This is compile and synthetic unit-test evidence only. No hard release gate is passed by this checkpoint. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.

## Current local icon build — 2026-12-06

Source commit: `347d445b7ea9bde528dc1d0aff7743f01376752b` on local `codex/pr5-share-ready`; remote PR head `8bd605a624567725fe0809237aeede43addb31f4` does not yet include it. Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), unsigned Debug.

- Command: `xcodebuild -project ArchiveFlow.xcodeproj -scheme ArchiveFlow -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-pr5/DerivedData/ArchiveFlow -packageCachePath /private/tmp/mac-foundry-pr5/PackageCache -clonedSourcePackagesDirPath /private/tmp/mac-foundry-pr5/SourcePackages CODE_SIGNING_ALLOWED=NO build` (with worktree-local TMPDIR and Swift/Clang module caches).
- Result: build passed. `CFBundleIconName` is `AppIcon`; Xcode emitted `Contents/Resources/AppIcon.icns` and `Assets.car`. `assetutil` found 10 AppIcon renditions at 16, 32, 64, 128, 256, 512 and 1024 pixels. The asset set contains exactly 10 referenced PNGs and no orphan image files.
- Main executable SHA-256: `19bfd0f7021787e171845922261ba664b736c93d6f045902c1fffaf69255e845`; artifact: `/private/tmp/mac-foundry-pr5/DerivedData/ArchiveFlow/Build/Products/Debug/ArchiveFlow.app/Contents/MacOS/ArchiveFlow`.
- The selected 1024 px master, 16–1024 px review board and extracted 256 px `AppIcon.icns` were visually inspected. This is an unsigned build plus raster review; Finder/Dock/system appearance review, independent design review and every applicable release gate remain open. No tests were rerun because application logic did not change.

## Shared icon exporter build — source `349761e603e110749a8ab71679b49b7d17428643`

Source commit: `349761e603e110749a8ab71679b49b7d17428643` on `codex/pr5-share-ready`; remote PR head `3660667b84fd2cebb8abd4c1bd46c791d67119be` does not include it yet. Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), unsigned Debug.

- Command: `env TMPDIR=/private/tmp/mac-foundry-pr5/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-pr5/ClangModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-pr5/ClangModuleCache xcodebuild -project ArchiveFlow.xcodeproj -scheme ArchiveFlow -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-pr5/DerivedData/ArchiveFlow -packageCachePath /private/tmp/mac-foundry-pr5/PackageCache -clonedSourcePackagesDirPath /private/tmp/mac-foundry-pr5/SourcePackages CODE_SIGNING_ALLOWED=NO build` — passed.
- `CFBundleIconName=AppIcon`; `assetutil` reports ten AppIcon renditions from 16 × 16 through 1024 × 1024. The shared exporter changed PNG encoding only; image pixels match the previously reviewed master.
- Main executable SHA-256 remains `19bfd0f7021787e171845922261ba664b736c93d6f045902c1fffaf69255e845`; artifact: `/private/tmp/mac-foundry-pr5/DerivedData/ArchiveFlow/Build/Products/Debug/ArchiveFlow.app/Contents/MacOS/ArchiveFlow`.

This is compile and asset-catalog evidence only. No tests were rerun because application logic did not change. Finder/Dock/system appearance and all release gates remain open.

## Latest hosted build/test validation — 2026-12-07

Mac Foundry CI run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) on PR head `b6dcd3af002d67b593b15f4c56f0f7393cf98caf` passed shared package tests, the smoke build, all 15 app builds and the workflow's app-specific unit-test step. This app's target is included. This is compile and synthetic unit-test evidence only; it does not pass any product-specific hard release gate. Signed runtime, accessibility, privacy, recovery, domain assurance, localization, listing readiness and independent review remain open as applicable.

## ZIP writer/extractor filename parity — source `dd4fe89a045c6fb20dab02a745d2ba2f7472768e` (2026-12-07)

A shared filename validator now governs both ZIP creation and flat extraction: single-component UTF-8 names only, no leading-dot names, colon, control characters, path separators, names over 255 UTF-8 bytes, or case/Unicode-normalized collisions. ZIP creation preserves the accepted source spelling, while collision keys use the same NFC/case-folded comparison as extraction. A 255-byte filename round-trips; writer tests reject hidden names and the validator tests cover colon/control/path/length cases and NFC/NFD collisions.

The full Swift package suite passed 34 tests with no failures (`FoundryCoreTests` 19, FoundryDocuments 8, FoundryUI 7). Command: `CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-utility-fixes-module-cache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-utility-fixes-module-cache swift test --disable-sandbox --manifest-cache=local --scratch-path /private/tmp/mac-foundry-utility-fixes-swift-scratch-2`. Log: `/private/tmp/mac-foundry-utility-fixes-swift-test-2.log`.

On arm64 macOS 27.2.1 (26B131), Xcode 27.2 (27B52), the Debug ArchiveFlow app built with local ad-hoc signing. `codesign --verify --deep --strict` passed. Main executable SHA-256: `116ae43d7ae3000784c35c815be5f2cf7f29a9ccf84e537348560655aa86c4b7`. Artifact: `/private/tmp/mac-foundry-archiveflow-derived/Build/Products/Debug/ArchiveFlow.app/Contents/MacOS/ArchiveFlow`. Build log: `/private/tmp/mac-foundry-archiveflow-xcodebuild.log`.

XcodeGen used a temporary spec based on `Apps/ArchiveFlow/project.yml` with absolute local package and entitlement paths; no project configuration changed. Existing `unzip -t`, external ZIP, CRC, traversal and metadata tests remain in the passing suite. This does not establish safety for every ZIP feature or archive bomb, nor does it pass any release gate. UI, accessibility, cancellation/runtime, signed distribution and visual review remain open.

## Hosted CI — exact source b6dcd3a (2026-12-06)

- Source SHA: b6dcd3af002d67b593b15f4c56f0f7393cf98caf; PR test merge ref: c8e38b59204e7f101b4ce1bf1a90d54fb8110d31. Current PR head before this evidence-only update was c74344ebde3e1540a5cfbef7a63be4586af43583. The comparison contains documentation/listing/icon-source-note/upload-tool changes only; app source and project settings are unchanged from the tested source.
- [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404): macOS 15.8.2 arm64, Xcode 16.4, Swift 6.1.2. The shared Swift package tests, smoke build, all committed app builds, and app-specific unit-test steps passed. The full workflow run is the evidence for this app’s build/test target; it is not signed App Store distribution evidence.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed QA validator tests and catalog checks; Native UI and Maestro were skipped. No candidate-specific QA JSON, signed package, manual accessibility review, or clean-Mac distribution check is established here.
- This is engineering CI evidence only. **No G01–G15 hard gate is passed by this CI result; all statuses above remain unchanged.**

## Local Native UI attempt — 2026-12-07

- PR checkout/source: `9ac0193dff269d7219c75b8c2e7cac09c7f0d15b`; ArchiveFlow app code is unchanged from tested source `b6dcd3a`. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2. `scripts/qa.py native ArchiveFlow --action test` built the Debug app and XCTest runner with ad-hoc signing. Main executable SHA-256: `2c647764fcdd120ccb52297aa31a8cd4da1c62dec769b411d8fc8a0473ce9d0a`.
- XCTest started, then failed before any test case because it timed out enabling automation mode. No ArchiveFlow UI assertion ran; this is a host automation failure, not an app pass or an observed app defect. Keep all G01–G15 statuses unknown. Raw log and `.xcresult` remain in the local temporary QA directory; no artifact was committed.


## App Store provisioning profile — 2026-12-07

- App Store Connect API readback confirms an ACTIVE `MAC_APP_STORE` profile for bundle ID `com.runlumi.archiveflow`, expiring 2027-09-21 and linked to the existing team `MAC_APP_DISTRIBUTION` certificate. existing profile verified Profile backup is local at `key-backup/profiles/com.runlumi.archiveflow.provisionprofile` with owner-only permissions; the folder is Git-ignored.
- The matching private signing identity is not installed in this Mac's Keychain. **No G01–G15 hard gate is passed by profile creation; the app remains unsigned and unsubmitted.**

## Native UI test overlay build-for-testing - source `256a5a88171beec67b43056fb00e4d2c2c049761`

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-local-20261208-0429` passed for all 15 app targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. The ArchiveFlow overlay log and result bundle are under `/private/tmp/mac-foundry-native-ui-local-20261208-0429/ArchiveFlow/` (`xcodebuild.log`, `Tests.xcresult`). Xcode used ad-hoc test signing (`CODE_SIGN_IDENTITY=-`); no production identity was used.

This action compiles the app and XCTest overlay only. **No test case ran.** It does not validate the running UI, accessibility, permissions, recovery or any G01-G15 gate.
