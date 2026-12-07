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
