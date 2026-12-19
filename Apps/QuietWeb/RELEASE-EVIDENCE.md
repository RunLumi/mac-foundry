# QuietWeb release evidence

Build and Safari runtime evidence are recorded separately. A source build or JSON test is not proof that Safari compiled or applied either rule list.

## Current evidence

- Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `26641820457bf0b76345b869e3220a55607e09647e21e8f9babaf0100d4e8854` at `/private/tmp/mac-foundry-pr5-derived/QuietWeb/Build/Products/Debug/QuietWeb.app/Contents/MacOS/QuietWeb`. Extension executable SHA-256: QuietWebBlocker `45549a35c2959bb47a3c5a0fc34a5df7fa0d24c3ff9af79be86bf63c21b912b4`; QuietWebSocialBlocker `fc249a53dac4dc5da3b184cd2b34584882f8bfbc251ae95245799abf9142a391`. Two static QuietWebRuleTests passed. Safari rule compilation and selector behavior remain unknown.
- Hosted run [47646624649](https://github.com/RunLumi/mac-foundry/actions/runs/47646624649) passed on PR test merge ref `9cdb05707abbb6b9be96e039c70ed47edb52085c` for head `6fea3c46558d041c6c543939d6a698d8bdab6135` (macOS 15 / Xcode 16.4), including shared tests, scaffold, all app builds and app-specific XCTest. This is engineering validation only; release gates remain unknown.

- Source contains two embedded Safari content-blocker targets with distinct bundle identifiers and static rule files.
- Source commit `52163f1a62411ad2bd4adbd497e6badbbccd8f3e` built on macOS 27.2.1 (26B131), Xcode 27.2 (27B52), arm64 Mac mini.
- Unsigned host-plus-extension build passed with `xcodebuild -quiet -project QuietWeb.xcodeproj -scheme QuietWeb -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-quietweb-derived/Build CODE_SIGNING_ALLOWED=NO build`.
- Static XCTest command `xcodebuild -quiet -project QuietWeb.xcodeproj -scheme QuietWeb -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-quietweb-derived/Tests CODE_SIGNING_ALLOWED=NO test` passed `testBothRuleListsAreScopedStaticCSSHidingRules` and `testHostIdentifiersManifestsAndEntitlementsMatchTheTwoPacks`: 2 passed, 0 failed, 0 skipped.
- Local signing check used `xcodebuild -quiet -project QuietWeb.xcodeproj -scheme QuietWeb -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-quietweb-derived/AdHoc CODE_SIGN_IDENTITY=- CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=NO build`, then `codesign --verify --deep --strict`. The build signature is `adhoc` with no Team ID. This is packaging evidence only, not a production or distribution signature.
- The ad-hoc build was not installed or enabled in Safari; no Safari settings were changed and no site pages were inspected. No Safari rule compilation result, selector match, page-behavior check, or VoiceOver review is recorded. Next action: run the controlled Safari enable/reload/disable workflow on a clean Mac, with each rule pack enabled by the tester.
- The host status API reports only whether Safari says an extension is enabled. It does not report selector effectiveness.

## Release gates

Every release gate remains unknown until its gate-specific evidence is recorded. The local build, ad-hoc signature, and static tests below do not establish Safari enforcement or release readiness.

Earlier header from the App Store checkpoint branch (`codex/portfolio-execution-checkpoint`), kept for history:
> QuietWeb’s corrected signed package is `VALID` and attached. Safari runtime behavior remains unverified.

| Gate | Status | Evidence |
|---|---|---|
| G01 | unknown | No source transformation; Safari behavior not inspected |
| G02 | unknown | Host distinguishes reported state from selector behavior in copy; runtime review pending |
| G03 | unknown | No long-running job; first-release rationale and app recovery review pending |
| G04 | unknown | No long-running job; cancellation applicability review pending |
| G05 | unknown | Keyboard-only review pending |
| G06 | unknown | Automated and manual accessibility review pending |
| G07 | unknown | Window/appearance review pending |
| G08 | unknown | Safari/site-change and disconnected-state recovery not tested |
| G09 | unknown | No measured runtime workload |
| G10 | unknown | Static entitlements show sandbox only; runtime network/filesystem inspection pending |
| G11 | unknown | No exported artifact |
| G12 | unknown | First release; migration rationale not reviewed |
| G13 | unknown | Safari error/recovery and supportability review pending |
| G14 | unknown | Rule behavior and selector safety need Safari review |
| G15 | unknown | Ad-hoc signature verified locally; no clean-Mac Safari installation or distribution signature tested |

## Primary acceptance

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: ced5afd3a1d2e25ed5a4ff77b1e56343eb2bdd86f51d4baba93210eb1a6d9720.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build QuietWeb (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.quietweb version 0.1.0 (1); executable SHA-256 e73e325858bb4c59ce3460841e27f9829b0233e977707a343a688f98e3bf52c3; app bundle tree SHA-256 0058efecb6410a62059ab2de82824499e7248ed39d49689d0b772237b21c7e4c.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `ced5afd3a1d2e25ed5a4ff77b1e56343eb2bdd86f51d4baba93210eb1a6d9720`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build QuietWeb` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.quietweb` version `0.1.0 (1)`; executable SHA-256 `e73e325858bb4c59ce3460841e27f9829b0233e977707a343a688f98e3bf52c3`; app-tree SHA-256 `77ba73ea8c0693620cb5b71d2adc3b0c10012ac412176bc478ae86c52be8e19c`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Initial signed candidate: `com.runlumi.quietweb` version `0.1.0 (1)`, host profile UUID `2d8db055-b88c-4c66-9e3f-1f6b2ffa56b0`, extension profile UUID `b4ce1e5f-2b19-4bcc-8008-63768b4855b7`, both Team ID `7MBXZKYSY4`. Local nested app signature and installer signature checks passed.
- Initial package: `/private/tmp/mac-foundry-signed-candidates/QuietWeb-export/QuietWeb.pkg`, 418,924 bytes; SHA-256 `b7ab23f0e1686870a671f1abf7c01feb31db574712c64f0d86dc011236556fb0`; MD5 `1a9be157cc9dc115e81fd3b1ebbc86eb`.
- Apple Transporter rejected reservation `6d10d493-654c-45cb-aa3d-2969e12069b8`: Safari extension is missing `NSHumanReadableDescription` in its Info.plist.
- Source correction: added a description limited to QuietWeb's existing selected YouTube homepage, Shorts and related-video rules. `plutil -lint Apps/QuietWeb/Blocker/Info.plist` passed. The corrected candidate `/private/tmp/mac-foundry-signed-candidates/QuietWeb-corrected-export/QuietWeb.pkg` is 419,078 bytes, SHA-256 `562255e5ce7d3e5ac3b76f4c5375c1b395b2a3e117eae5e2a1cd092bd73c9022`, MD5 `b924db108579469a95983bb715aea856`; host profile `2d8db055-b88c-4c66-9e3f-1f6b2ffa56b0`, extension profile `b4ce1e5f-2b19-4bcc-8008-63768b4855b7`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- App Store Connect API readback: upload `6d10d493-654c-45cb-aa3d-2969e12069b8` is `COMPLETE`; build `1` is `VALID`, audience `APP_STORE_ELIGIBLE`, attached to version ID `31f78d73-73c7-4b83-926b-e0329cd9cfb6` (`0.1.0`, `PREPARE_FOR_SUBMISSION`). The earlier missing-description rejection was corrected before this upload.
- Limits: no review submission or public release. Safari enable/disable, rule loading, and the primary browsing workflow remain unverified; applicable G01–G15 gates remain open.

1. **Pass for local build only:** host and both embedded extension targets build. Project identifiers are distinct and match the host selector IDs.
2. **Pass for static validation only:** both JSON lists parse; tests verify scoped domains, rule fields, CSS-only actions, extension manifests, and sandbox entitlements.
3. **Open:** on a clean Mac, install a signed test build, enable each pack separately in Safari, check reported status, request reload, and inspect representative pages. Confirm search, video playback, and ordinary navigation remain usable. Disable each pack and confirm recovery.
4. **Open:** record Safari version, sites/pages checked, expected and observed effects, and any selectors that failed.

Static tests establish item 2 only. Local unsigned/ad-hoc builds do not establish Safari enforcement or release readiness. Items 3 and 4 remain blockers.

## Current local PR-head verification — 2026-12-06

Source commit: `6df2b60a11957bb5915a38b78a1864803e09782b` on local `codex/pr5-share-ready`; remote PR head `6fea3c46558d041c6c543939d6a698d8bdab6135` includes this name-alignment/evidence update. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled. The generated Info.plist display name is `QuietWeb for Mac`, matching the App Store record.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- QuietWebRuleTests passed 2/2 for static packs and entitlement manifests. Safari extension enable/disable and live-site enforcement remain unverified.
- Unsigned app build: passed. Executable SHA-256: `71f6bc26696fe1592f3bef3cbd39d0d81cec038b03c3ae0d527f7bee541b72c3`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-6df2b60/QuietWeb/Build/Products/Debug/QuietWeb.app/Contents/MacOS/QuietWeb`.

This is compile and synthetic unit-test evidence only. No hard release gate is passed by this checkpoint. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.

## Local App Store icon build — source `4b5070b9ac6a571a6b34c0f63cb603696a6858a6`

Source commit: `4b5070b9ac6a571a6b34c0f63cb603696a6858a6` on local `codex/pr5-share-ready`; remote PR head `02cdc708aee5fc48b9858942b3db33f58ba1d3dc` does not include it yet. Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), unsigned Debug.

- `xcodegen generate --spec project.yml` completed.
- Command: `env TMPDIR=/private/tmp/mac-foundry-pr5/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-pr5/ClangModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-pr5/ClangModuleCache xcodebuild -project QuietWeb.xcodeproj -scheme QuietWeb -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-pr5/DerivedData/QuietWeb -packageCachePath /private/tmp/mac-foundry-pr5/PackageCache -clonedSourcePackagesDirPath /private/tmp/mac-foundry-pr5/SourcePackages CODE_SIGNING_ALLOWED=NO build` — passed.
- `CFBundleIconName=AppIcon`; `assetutil` reports ten AppIcon renditions at 16, 32, 64, 128, 256, 512 and 1024 px. Both embedded Safari extension bundles were present in the unsigned app. The extracted 256 px `AppIcon.icns` was visually inspected.
- Main executable SHA-256: `7b8dffe5c64d9e3be227954b323122b241bc8091030e0ed0954d6f4002cab119`; artifact: `/private/tmp/mac-foundry-pr5/DerivedData/QuietWeb/Build/Products/Debug/QuietWeb.app/Contents/MacOS/QuietWeb`.

This proves unsigned compile and asset packaging only. Signed Safari extension enforcement, selector effectiveness, Finder/Dock/system appearance review and all hard release gates remain open. No tests were rerun because app logic did not change.

## Latest hosted build/test validation — 2026-12-07

Mac Foundry CI run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) on PR head `b6dcd3af002d67b593b15f4c56f0f7393cf98caf` passed shared package tests, the smoke build, all 15 app builds and the workflow's app-specific unit-test step. This app's target is included. This is compile and synthetic unit-test evidence only; it does not pass any product-specific hard release gate. Signed runtime, accessibility, privacy, recovery, domain assurance, localization, listing readiness and independent review remain open as applicable.


## Hosted CI — exact source b6dcd3a (2026-12-06)

- Source SHA: b6dcd3af002d67b593b15f4c56f0f7393cf98caf; PR test merge ref: c8e38b59204e7f101b4ce1bf1a90d54fb8110d31. Current PR head before this evidence-only update was c74344ebde3e1540a5cfbef7a63be4586af43583. The comparison contains documentation/listing/icon-source-note/upload-tool changes only; app source and project settings are unchanged from the tested source.
- [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404): macOS 15.8.2 arm64, Xcode 16.4, Swift 6.1.2. The shared Swift package tests, smoke build, all committed app builds, and app-specific unit-test steps passed. The full workflow run is the evidence for this app’s build/test target; it is not signed App Store distribution evidence.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed QA validator tests and catalog checks; Native UI and Maestro were skipped. No candidate-specific QA JSON, signed package, manual accessibility review, or clean-Mac distribution check is established here.
- This is engineering CI evidence only. **No G01–G15 hard gate is passed by this CI result; all statuses above remain unchanged.**

## App Store provisioning profile — 2026-12-07

- App Store Connect API readback confirms an ACTIVE `MAC_APP_STORE` profile for bundle ID `com.runlumi.quietweb`, expiring 2027-09-21 and linked to the existing team `MAC_APP_DISTRIBUTION` certificate. Profile backup is stored locally at `key-backup/profiles/com.runlumi.quietweb.provisionprofile` with owner-only permissions; the folder is Git-ignored.
- The matching private signing identity is not installed in this Mac's Keychain. **No G01–G15 hard gate is passed by profile creation; the app remains unsigned and unsubmitted.**

## Native UI test overlay build-for-testing - source `256a5a88171beec67b43056fb00e4d2c2c049761`

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-local-20261208-0429` passed for all 15 app targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. The QuietWeb overlay log and result bundle are under `/private/tmp/mac-foundry-native-ui-local-20261208-0429/QuietWeb/` (`xcodebuild.log`, `Tests.xcresult`). Xcode used ad-hoc test signing (`CODE_SIGN_IDENTITY=-`); no production identity was used.

This action compiles the app and XCTest overlay only. **No test case ran.** It does not validate the running UI, accessibility, permissions, recovery or any G01-G15 gate.
## mac-improve 20261215-QuietWeb — local evidence (2026-12-16 +07)

Source base: `9a0942c` (origin/main) plus the QuietWeb improvement edits in this PR. Environment: Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), Swift 6.4.2. Builds stayed on `/Volumes/SSD/mac-foundry-build/improve/QuietWeb-20261215-2330`.

- **Unit tests:** `xcodebuild test -project QuietWeb.xcodeproj -scheme QuietWeb -destination platform=macOS -derivedDataPath /Volumes/SSD/mac-foundry-build/improve/QuietWeb-20261215-2330/dd -skip-testing:QuietWebUITests CODE_SIGNING_ALLOWED=NO ENABLE_APP_SANDBOX=NO CODE_SIGN_ENTITLEMENTS=`. Result: **21 executed, 0 failures** (4 LocalizationTests, 2 QuietWebRuleTests, 3 RulePackCommandsTests, 6 RulePackTests, 6 SafariStatusMessageTests). The external-volume test read was slow on the first run (791 s); the rerun passed in 114.6 s. These are synthetic unit tests, not Safari runtime evidence.
- **Shared suite and coverage:** `scripts/measure_coverage.sh /Volumes/SSD/mac-foundry-build/improve/QuietWeb-20261215-2330/coverage QuietWeb` exited 0; shared `swift test` passed (61 XCTest cases plus the Swift Testing runs), and the app target measured **460/507 executable lines, 90.7%** in `coverage.tsv`. The uncovered lines are primarily SwiftUI view bodies (including the new `QuietDesk` body); new model logic (RulePack, RulePackCommandState, SafariStatusMessage) is covered by unit tests. The coverage run preceded the final one-line `WindowGroup("QuietWeb for Mac")` title/accessibility fix; that line is in a SwiftUI view body and no measured model logic changed. A second coverage attempt stalled on the external-volume file access in the pre-existing source-path test and was stopped; the first measured report stands.
- **Release build:** `xcodebuild build -project QuietWeb.xcodeproj -scheme QuietWeb -configuration Release -destination platform=macOS -derivedDataPath /Volumes/SSD/mac-foundry-build/improve/QuietWeb-20261215-2330/release-dd CODE_SIGNING_ALLOWED=NO` — **BUILD SUCCEEDED**. The app ships nine `.lproj` directories (`de, es, fr, it, ja, ko, pt-BR, vi, zh-Hans`) with `CFBundleDevelopmentRegion=en`; 31 catalog keys compile with no missing or extra keys. Host executable SHA-256: `5d21f4cfe48da4452afecaf54a25da7980dab08c02d507cd5cde8b2e11045348`; both embedded extension executables are present in `Contents/PlugIns`.
- **UI tests (real build, accessibility audits):** `scripts/run_accessibility_audits.sh /Volumes/SSD/mac-foundry-build/improve/QuietWeb-20261215-2330/audits2 QuietWeb` — **3 executed, 0 failures**: light, dark and empty-state `AccessibilityAuditTests`. Screenshots are exported as `QuietWeb-light-demo.png`, `QuietWeb-dark-demo.png`, `QuietWeb-light-empty.png`; reviewed window crops are checked in as `DesignAssets/rulepack-youtube-light.png`, `rulepack-youtube-dark.png`, `rulepack-social-light.png`, `rulepack-de-minimum.png` and `rulepack-fr-minimum.png`. Locale launch snapshots at the 520 × 480 minimum were checked for German and French; both fit with vertical scrolling and untruncated controls. The audit flagged contrast on the Rule pack label, two target labels and the dark title; `scripts/measure_contrast.swift` measured **12.49:1** (light) and **5.15:1** (dark title), all passing, so these are framework contrast false positives, not failures. An earlier run had a flaky "Element has no description" on the window; adding the explicit window title (`WindowGroup("QuietWeb for Mac")`) resolved it and the final run passed cleanly.
- **UI walkthrough (real build, keyboard path):** `TEST_RUNNER_FOUNDRY_WALK_FIXTURES=... xcodebuild test ... -only-testing:QuietWebUITests/WalkthroughTests ... ENABLE_APP_SANDBOX=NO CODE_SIGN_ENTITLEMENTS=` — **1 executed, 0 failures** in 37.5 s. It drives the window shortcuts ⌘R (Check status), ⌘2 (Social shortcuts) and ⇧⌘R (Reload rules) using window-targeted key events; screenshots `01-youtube-pack` through `04-reload` are exported. The app-level `typeKey` attempt hit an environment stall in Apple-menu Recent Items metadata (external volume), so the test sends keys to the window instead. Because this Mac's Safari has not registered the extension, Check and Reload both show the same "not registered" error; 03/04 screenshots are identical, and no Safari enforcement is implied.
- **Static privacy/network check:** `grep -rnE "URLSession|NWConnection|https?://" Apps/QuietWeb/Sources` returned no matches. Entitlements remain app sandbox only. `python3 scripts/discovery.py`, `qa.py catalog`, strategy and QA unit tests were not rerun because no strategy/QA/discovery files changed.
- **Unverified:** signed/sandboxed install, Safari enable/reload/disable, selector effectiveness on real pages, manual VoiceOver/Full Keyboard Access, Finder/Dock icon surfaces, native-speaker review of the nine UI languages and ten store-locale drafts, physical-device testing and independent review. G01–G15 remain unknown; no gate is promoted.

## mac-improve 20261219-0438 — local evidence (2026-12-19 +07)

Source base: `ab6dc82` (origin/main) plus this PR's QuietWeb edits. Environment: Mac mini, macOS 27.2.1, Xcode 27.2, Swift 6.4.2. Tests ran from a copy of the worktree on the internal disk (`$TMPDIR/qw-copy`), because hosted tests that read source files hang on `/Volumes/SSD`.

- **Unit tests:** `xcodebuild test -project QuietWeb.xcodeproj -scheme QuietWeb -destination platform=macOS -derivedDataPath $TMPDIR/qw-dd -skip-testing:QuietWebUITests CODE_SIGNING_ALLOWED=NO -enableCodeCoverage YES` → **46 executed, 0 failures**. `QuietDeskModelTests` was repeated 10 times (100 executions), 0 failures.
- **Coverage (xccov, QuietWeb.app):** **97.49% (778/798)**. Base `ab6dc82` measured the same way: 90.77% (462/509).
- **Release build:** BUILD SUCCEEDED (unsigned). 15 host `.lproj` folders and 15 per extension. Host executable SHA-256 `1dfec35d5284dff1e4077fedd5c53d4a81cf7dac0f34517eba559d5525841c90`.
- **Root `swift test`:** exit 0.
- **Static privacy:** no `URLSession|NWConnection|https?://` in `Apps/QuietWeb/Sources`. Entitlements are unchanged.
- **Not run:** UI audits and screenshots (screen locked), signed Safari enable/reload/disable, `showPreferencesForExtension` behaviour for content blockers, manual VoiceOver and Full Keyboard Access, native-speaker review, physical-device QA and independent review (founder waiver 2026-12-12 for this cycle). G01–G15 are unchanged; no gate is promoted. No build was uploaded, because 0.1.0 (2) is still WAITING_FOR_REVIEW.

## Telemetry

2026-12-19: TelemetryKit added to the host app (on by default, Settings switch, network.client entitlement on the host app only; the two content-blocker extensions still have no network access). The evidence above predates it; the next build must re-run the G10 privacy gate.
