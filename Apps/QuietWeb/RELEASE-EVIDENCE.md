# QuietWeb release evidence

Build and Safari runtime evidence are recorded separately. A source build or JSON test is not proof that Safari compiled or applied either rule list.

## Current evidence

- Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `26641820457bf0b76345b869e3220a55607e09647e21e8f9babaf0100d4e8854` at `/private/tmp/mac-foundry-pr5-derived/QuietWeb/Build/Products/Debug/QuietWeb.app/Contents/MacOS/QuietWeb`. Extension executable SHA-256: QuietWebBlocker `45549a35c2959bb47a3c5a0fc34a5df7fa0d24c3ff9af79be86bf63c21b912b4`; QuietWebSocialBlocker `fc249a53dac4dc5da3b184cd2b34584882f8bfbc251ae95245799abf9142a391`. Two static QuietWebRuleTests passed. Safari rule compilation and selector behavior remain unknown.
- Hosted run `47632027411` passed on remote PR head `fb28bf7` (macOS 15 / Xcode 16.4). It predates local source `55fdbcfd`; it does not validate the changes recorded here. Fresh hosted CI is pending.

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

## Local integrated PR-head verification — 2026-12-06

Source commit: `55fdbcfd8838341870c7f19ae2f56ac554f27670` on local `codex/pr5-share-ready`; remote PR head `fb28bf7` has not yet received these changes. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). The app was built in Debug with code signing disabled.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- App-specific QuietWebRuleTests passed 2/2 for static rule packs and entitlement manifests. Safari extension enable/disable and real-site enforcement remain unverified.
- Unsigned app build: passed. Executable SHA-256: `71f6bc26696fe1592f3bef3cbd39d0d81cec038b03c3ae0d527f7bee541b72c3`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-55fdb/QuietWeb/Build/Products/Debug/QuietWeb.app/Contents/MacOS/QuietWeb`.

This checkpoint records build and synthetic unit-test evidence only. It does not pass any release hard gate. Signed sandbox behavior, runtime UX, manual accessibility, performance and customer acceptance remain unverified where applicable.

## Exact local PR-head verification — 2026-12-06

Source commit: `55fdbcfd8838341870c7f19ae2f56ac554f27670` on local `codex/pr5-share-ready`; remote PR head `fb28bf7fec65fcb30e7ebd1c287365c8bc42287b` has not yet received these commits. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- QuietWebRuleTests passed 2/2 for static packs and entitlement manifests. Safari extension enable/disable and live-site enforcement remain unverified.
- Unsigned app build: passed. Executable SHA-256: `71f6bc26696fe1592f3bef3cbd39d0d81cec038b03c3ae0d527f7bee541b72c3`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-55fdb/QuietWeb/Build/Products/Debug/QuietWeb.app/Contents/MacOS/QuietWeb`.

This records compile and synthetic-test results only. It does not pass a release hard gate. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.
