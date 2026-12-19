# WorkspaceFlow release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `7491efb4ac8c04442c16de2bd8f1f5ca7d915f89062d23fa1dbddaddf71ee8eb` at `/private/tmp/mac-foundry-pr5-derived/WorkspaceFlow/Build/Products/Debug/WorkspaceFlow.app/Contents/MacOS/WorkspaceFlow`. Four frame-validation tests passed; actual Accessibility-driven multi-display restore remains untested.

Earlier header from the App Store checkpoint branch (`codex/portfolio-execution-checkpoint`), kept for history:
> Unsigned Debug evidence and a signed candidate rejection are recorded below. Apple rejected the package because the app sandbox entitlement is missing; runtime and UI review remain unverified.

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

Primary acceptance: Pure tests reject fully off-screen/invalid frames and allow ordinary/partially visible edge frames before Accessibility calls. On a signed development Mac, explicitly allow Accessibility; capture two regular app windows, move them, restore and independently measure frames. Deny/revoke permission, change display geometry, close/reopen windows, use duplicate titles, and test unsupported apps. Report partial outcomes without claiming all restored. G06/G07/G10/G15 remain unknown.

Release decision: Mac App Store withdrawn (see distribution decision below). Developer ID release BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 1dac1fd62cc37f2f3c0ad0962161ad9bb6b88d2a7f17fc4e81b0ae2dd8c91d22.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build WorkspaceFlow (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.workspaceflow version 0.1.0 (1); executable SHA-256 56ed6451f34d20faa5b7b30f1a6870674d1d4add393e0dd3f4518e84edf8f72e; app bundle tree SHA-256 3213edbf805bf7f10fb9f6d6649056d9c2a9e6cb80e62cbb3c5484a671665381.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `1dac1fd62cc37f2f3c0ad0962161ad9bb6b88d2a7f17fc4e81b0ae2dd8c91d22`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build WorkspaceFlow` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.workspaceflow` version `0.1.0 (1)`; executable SHA-256 `56ed6451f34d20faa5b7b30f1a6870674d1d4add393e0dd3f4518e84edf8f72e`; app-tree SHA-256 `f9ea61929891f25159183c7f798ea9491ef386b2feada9729e3c87a4c740a33b`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Product: `com.runlumi.workspaceflow` version `0.1.0 (1)`; Team ID `7MBXZKYSY4`; profile UUID `2e3006bb-45f1-4bea-96dc-1387b2a56160`.
- Signed candidate: `/private/tmp/mac-foundry-signed-candidates/WorkspaceFlow-export/WorkspaceFlow.pkg`, 467,539 bytes; SHA-256 `c1659fce7a1d8f89805dd04381cc9b497d816475bb4392f1a6776172f0fe3e3b`; MD5 `1d5aed75600e84f1c093a5d51bb10230`. Local app and installer signature checks passed.
- Apple Transporter rejected upload reservation `e0ec4cbe-3342-411a-a4fb-7729e5678bcc`: the app executable is missing `com.apple.security.app-sandbox=true`.
- Eligibility evidence: `Apps/WorkspaceFlow/Sources/App.swift` uses `AXUIElementCopyAttributeValue`, `AXUIElementSetAttributeValue`, and `AXIsProcessTrusted` to inspect and move/resize other apps' windows; `project.yml` sets `ENABLE_APP_SANDBOX: NO`. Apple requires App Sandbox for Mac App Store apps and lists Accessibility API use in assistive apps among sandbox-incompatible activities ([App Sandbox](https://developer.apple.com/documentation/security/protecting-user-data-with-app-sandbox)). Apple Developer Technical Support states that Accessibility APIs cannot be used from a sandboxed app, for a window-manager submission ([DTS accepted answer, Oct 2025](https://developer.apple.com/forums/thread/805556); [Jan 2026 follow-up pointing to it](https://developer.apple.com/forums/thread/810677)). No supported exception preserving arbitrary cross-app window restoration is established.
- Limits: this package cannot be made eligible by setting one Boolean while retaining the verified current behavior. Do not add sandboxing or change Accessibility behavior without a supported architecture. G01–G15 remain unknown; Mac App Store release is blocked for this design.

### Distribution decision — 2026-12-08
- Decision: ship WorkspaceFlow only by Developer ID direct distribution (hardened runtime, notarized, stapled). Do not resubmit to the Mac App Store while cross-app move/resize is the core feature. Keep `ENABLE_APP_SANDBOX: NO`; do not add sandboxing.
- Evidence checked 2026-12-08 on Apple's live pages:
  - [Protecting user data with App Sandbox](https://developer.apple.com/documentation/security/protecting-user-data-with-app-sandbox), section "Review functionality that is incompatible with App Sandbox", lists "Use of accessibility APIs in assistive apps" among activities the OS forbids in a sandbox.
  - [App Review Guideline 2.4.5(i)](https://developer.apple.com/app-store/review/guidelines/): Mac App Store apps must be appropriately sandboxed.
  - DTS (Quinn, accepted answer on [thread 805556](https://developer.apple.com/forums/thread/805556), Oct 2025): Accessibility APIs cannot be used from a sandboxed app; `com.apple.security.accessibility` is not a real entitlement; the only path for that window manager is Developer ID. The Jan 2026 thread [810677](https://developer.apple.com/forums/thread/810677) reports sandboxed AX trust never granting and DTS points back to 805556.
  - No temporary-exception or managed entitlement covers Accessibility control of other apps. Apple Events temporary exceptions do not move arbitrary windows. Older window managers still on the Mac App Store are not precedent: DTS notes that apps first published before the sandbox requirement (macOS 10.7.3 era) may be unsandboxed.
- Rejected alternatives: (a) sandboxed build limited to WorkspaceFlow's own windows, which removes the product's job; (b) AppleScript/Apple Events per-app scripting, which needs per-target temporary exceptions, misses most apps and would still face review; (c) a non-sandboxed helper bundled in the store app, which App Review does not allow.
- App Store Connect record `6843599424` stays as an unsubmitted draft. Removing it is the account owner's call.
- Evidence that would verify the Developer ID path (none collected yet):
  1. Developer ID Application-signed build of the exact source commit: `codesign --verify --deep --strict` passes and `codesign -d --entitlements -` shows no sandbox and no `com.apple.security.accessibility` key.
  2. `xcrun notarytool submit --wait` returns Accepted with a recorded submission ID; `xcrun stapler validate` passes; `spctl -a -vv -t exec` reports "source=Notarized Developer ID".
  3. On a clean Mac (or fresh user account): first launch passes Gatekeeper; the Accessibility prompt appears; after grant, `AXIsProcessTrusted()` is true; the primary acceptance run above passes, with independently measured frames before and after restore; revoking permission produces the designed error.
  4. Gates G01–G15 recorded against that signed build's hashes.
- Would reverse this decision: an Apple documentation change or written App Review/DTS confirmation that a sandboxed app may control other apps' windows through a supported API or entitlement.

## Hosted CI — 2026-12-06

Hosted run [47646624649](https://github.com/RunLumi/mac-foundry/actions/runs/47646624649) passed on PR test merge ref `9cdb05707abbb6b9be96e039c70ed47edb52085c` for head `6fea3c46558d041c6c543939d6a698d8bdab6135` (macOS 15 / Xcode 16.4), including shared tests, scaffold, all app builds and app-specific XCTest. This is engineering validation only; release gates remain unknown.

## Current local PR-head verification — 2026-12-06

Source commit: `6df2b60a11957bb5915a38b78a1864803e09782b` on local `codex/pr5-share-ready`; remote PR head `6fea3c46558d041c6c543939d6a698d8bdab6135` includes this name-alignment/evidence update. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled. The generated Info.plist display name is `WorkspaceFlow`, matching the App Store record.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- DisplayFrameValidationTests passed 4/4. Real Accessibility restore is untested; App Store eligibility remains unestablished with App Sandbox disabled.
- Unsigned app build: passed. Executable SHA-256: `bc357b4a4854740b21ecd649872be11813a9973e690e214956b1a1811edd9ad9`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-6df2b60/WorkspaceFlow/Build/Products/Debug/WorkspaceFlow.app/Contents/MacOS/WorkspaceFlow`.

This is compile and synthetic unit-test evidence only. No hard release gate is passed by this checkpoint. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.

## Mac App Store eligibility review — 2026-12-06

Current source uses AXUIElement to inspect and set positions and sizes of other apps' windows (see Sources/App.swift). The app's product/design contract describes the current build as a direct-distribution preview without App Sandbox.

Apple's current [Mac App Review Guidelines, 2.4.5(i)](https://developer.apple.com/app-store/review/guidelines/) require Mac App Store apps to be appropriately sandboxed. Apple's [App Sandbox documentation](https://developer.apple.com/documentation/security/protecting-user-data-with-app-sandbox) lists Accessibility API use among sandbox-incompatible functions for assistive apps. In an Apple Developer Technical Support [answer about a macOS window manager](https://developer.apple.com/forums/thread/805556), DTS states that Accessibility APIs cannot be used from a sandboxed app and recommends Developer ID direct distribution. The current WorkspaceFlow implementation depends on those APIs for its core restore workflow.

Interim decision (superseded by the 2026-12-08 distribution decision below): BLOCKED for Mac App Store submission unless the core workflow is redesigned to use a supported sandbox-compatible API or Apple confirms an applicable exception. This is an engineering eligibility assessment, not a final App Review ruling. No upload or submission has been attempted.

## AppIcon source and catalog validation — source `d826e394c801f27f26293b914d62b3f5fd4defe3` (2026-12-06)

Three WorkspaceFlow concepts were rendered and compared. The selected “Arranged windows” mark shows one large foreground window with two smaller windows in a measured layout. A separate warm tab signals a saved snapshot; there is no checkmark or restore arrow. The icon does not claim that another application will accept restoration.

- Renderer: `python3 Apps/WorkspaceFlow/brand/render_icon.py`; design-time Pillow 12.3.0, no runtime dependency.
- XcodeGen: `xcodegen generate --spec Apps/WorkspaceFlow/project.yml` passed.
- Catalog validation: 10 image entries, all filenames present and all 16, 32, 64, 128, 256 and 512 point 1x/2x dimensions matched the manifest.
- SHA-256: master `ac2001da063872cab8c81db2681d58c5dc58f7617da2de271ad94205c8328386`; concepts `b2d766c0871906da7eb1d7071092bd3b0d072c48def7eb3c1f22be673fb3134b`; size review `7eb48b8f7b1893ef20c5b515c9b5e753d0fcde6624409783a8feffc90b80e504`; `Contents.json` `ef8edf7385f1dd501e92ffc01ac7c06699a09d38dd4912e9a5239bab7923e7a5`.
- Visual inspection covered the three concepts, 16–1024 px review sheet and 1024 px master. At 32 px the arrangement reads clearly; at 16 px the smaller windows compress. Finder, Dock, application switcher, system appearance and independent review remain pending.
- The unsigned app build and WorkspaceFlowTests were not run in this worktree. No `AppIcon.icns` or `Assets.car` review is claimed.

All release gates remain unknown. This icon work does not verify Accessibility-driven restoration, app behavior or customer demand.

## Latest hosted build/test validation — 2026-12-07

Mac Foundry CI run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) on PR head `b6dcd3af002d67b593b15f4c56f0f7393cf98caf` passed shared package tests, the smoke build, all 15 app builds and the workflow's app-specific unit-test step. This app's target is included. This is compile and synthetic unit-test evidence only; it does not pass any product-specific hard release gate. Signed runtime, accessibility, privacy, recovery, domain assurance, localization, listing readiness and independent review remain open as applicable.


## Hosted CI — exact source b6dcd3a (2026-12-06)

- Source SHA: b6dcd3af002d67b593b15f4c56f0f7393cf98caf; PR test merge ref: c8e38b59204e7f101b4ce1bf1a90d54fb8110d31. Current PR head before this evidence-only update was c74344ebde3e1540a5cfbef7a63be4586af43583. The comparison contains documentation/listing/icon-source-note/upload-tool changes only; app source and project settings are unchanged from the tested source.
- [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404): macOS 15.8.2 arm64, Xcode 16.4, Swift 6.1.2. The shared Swift package tests, smoke build, all committed app builds, and app-specific unit-test steps passed. The full workflow run is the evidence for this app’s build/test target; it is not signed App Store distribution evidence.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed QA validator tests and catalog checks; Native UI and Maestro were skipped. No candidate-specific QA JSON, signed package, manual accessibility review, or clean-Mac distribution check is established here.
- This is engineering CI evidence only. **No G01–G15 hard gate is passed by this CI result; all statuses above remain unchanged.**

## App Store provisioning profile — 2026-12-07

- App Store Connect API readback confirms an ACTIVE `MAC_APP_STORE` profile for bundle ID `com.runlumi.workspaceflow`, expiring 2027-09-21 and linked to the existing team `MAC_APP_DISTRIBUTION` certificate. profile created; distribution route still on hold Profile backup is local at `key-backup/profiles/com.runlumi.workspaceflow.provisionprofile` with owner-only permissions; the folder is Git-ignored.
- The matching private signing identity is not installed in this Mac's Keychain. **No G01–G15 hard gate is passed by profile creation; the app remains unsigned and unsubmitted.**

## Native UI test overlay build-for-testing - source `256a5a88171beec67b43056fb00e4d2c2c049761`

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-local-20261208-0429` passed for all 15 app targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. The WorkspaceFlow overlay log and result bundle are under `/private/tmp/mac-foundry-native-ui-local-20261208-0429/WorkspaceFlow/` (`xcodebuild.log`, `Tests.xcresult`). Xcode used ad-hoc test signing (`CODE_SIGN_IDENTITY=-`); no production identity was used.

This action compiles the app and XCTest overlay only. **No test case ran.** It does not validate the running UI, accessibility, permissions, recovery or any G01-G15 gate.

### Distribution decision — 2026-12-08
- Trigger: a signed Mac App Store package (`com.runlumi.workspaceflow` 0.1.0 (1)) was rejected by Apple Transporter at upload because the executable lacks `com.apple.security.app-sandbox=true`.
- Decision: ship WorkspaceFlow only by Developer ID direct distribution (hardened runtime, notarized, stapled). Do not resubmit to the Mac App Store while cross-app move/resize is the core feature. Keep `ENABLE_APP_SANDBOX: NO`; do not add sandboxing.
- Evidence rechecked 2026-12-08 on Apple's live pages:
  - [Protecting user data with App Sandbox](https://developer.apple.com/documentation/security/protecting-user-data-with-app-sandbox), section "Review functionality that is incompatible with App Sandbox", lists "Use of accessibility APIs in assistive apps" among activities the OS forbids in a sandbox.
  - [App Review Guideline 2.4.5(i)](https://developer.apple.com/app-store/review/guidelines/): Mac App Store apps must be appropriately sandboxed.
  - DTS (Quinn, accepted answer on [thread 805556](https://developer.apple.com/forums/thread/805556), Oct 2025): Accessibility APIs cannot be used from a sandboxed app; `com.apple.security.accessibility` is not a real entitlement; the only path for that window manager is Developer ID. In Jan 2026, [thread 810677](https://developer.apple.com/forums/thread/810677) reports sandboxed AX trust never being granted, and DTS points back to 805556.
  - No temporary-exception or managed entitlement covers Accessibility control of other apps. Apple Events temporary exceptions do not move arbitrary windows. Older window managers still on the Mac App Store are not precedent: DTS notes that apps first published before the sandbox requirement (macOS 10.7.3 era) may be unsandboxed.
- Rejected alternatives: (a) a sandboxed build limited to WorkspaceFlow's own windows, which removes the product's job; (b) AppleScript/Apple Events per-app scripting, which needs per-target temporary exceptions, misses most apps and would still face review; (c) a non-sandboxed helper bundled in the store app, which App Review does not allow.
- App Store Connect record `6843599424` stays as an unsubmitted draft. Removing it is the account owner's call.
- Evidence that would verify the Developer ID path (none collected yet):
  1. A Developer ID Application-signed build of the exact source commit: `codesign --verify --deep --strict` passes, and `codesign -d --entitlements -` shows no sandbox and no `com.apple.security.accessibility` key.
  2. `xcrun notarytool submit --wait` returns Accepted with a recorded submission ID; `xcrun stapler validate` passes; `spctl -a -vv -t exec` reports "source=Notarized Developer ID".
  3. On a clean Mac (or a fresh user account): first launch passes Gatekeeper; the Accessibility prompt appears; after grant, `AXIsProcessTrusted()` is true; the primary acceptance run above passes, with independently measured frames before and after restore; revoking permission produces the designed error.
  4. Gates G01–G15 recorded against that signed build's hashes.
- Would reverse this decision: an Apple documentation change, or written App Review/DTS confirmation, that a sandboxed app may control other apps' windows through a supported API or entitlement.

## mac-improve 20261216-0240 — local evidence (2026-12-16 +07)

Source base: `cbf3a3f` (origin/main) plus WorkspaceFlow improvement edits in this PR. Environment: Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.3 (27C47), Swift 6.4.2; builds on `/Volumes/SSD/mac-foundry-build/improve/WorkspaceFlow-20261216`.

- **Unit tests:** `xcodebuild build-for-testing` succeeded; `CGSSessionScreenIsLocked = true` blocked the normal `xcodebuild test` host, so the instrumented Debug app + `WorkspaceFlowTests.xctest` was launched directly with Xcode's test-injection environment: **10 executed, 0 failures** (DisplayFrameValidation 4, Localization 3, WorkspaceFlowPresentation 3). No skips. Real XCTest-host execution, not an `xcodebuild test` launcher result.
- **Coverage:** instrumented Debug + `llvm-cov`: app sources **257/550 lines (46.7%)**. `WorkspaceFlowPresentation.swift` 71/78 (91.0%), `App.swift` 186/472 (39.4%, SwiftUI bodies and Accessibility code paths). Real Accessibility capture/restore cannot run under the screen lock and is not tested by unit tests.
- **Release build:** `xcodebuild build -project WorkspaceFlow.xcodeproj -scheme WorkspaceFlow -configuration Release -destination platform=macOS -derivedDataPath /Volumes/SSD/mac-foundry-build/improve/WorkspaceFlow-20261216/release-dd CODE_SIGNING_ALLOWED=NO` — **BUILD SUCCEEDED**. Host executable SHA-256 `d38e175ea9a42397e48b521c239975b058b29e2d469a19b18daf8b12151a6e8f`. Nine `.lproj` directories ship (`de, es, fr, it, ja, ko, pt-BR, vi, zh-Hans`) with `CFBundleDevelopmentRegion=en`; 25 catalog keys compile with no missing/extra keys. App Sandbox remains disabled for direct-distribution Accessibility preview.
- **Localization:** 25 host keys × nine languages for Layout menu, title, buttons, notice, table columns, empty state, confirmation dialog and job phases. `WindowAccess` outcome/error strings and `LayoutSnapshot.validate` errors remain English.
- **Static check:** no network APIs in WorkspaceFlow sources; entitlements unchanged. Strategy/QA/discovery files unchanged.
- **UI tests / visual review:** **not run** (screen locked). No new screenshots, dark mode, Increase Contrast, VoiceOver, minimum-size localized layout, real Accessibility permission flow, multi-display/unplug behavior, signed Developer ID notarization or independent review.
- **Unverified:** real window capture/restore on a clean signed Mac, grant/revoke Accessibility, duplicate titles/unsupported apps, display geometry changes, cancellation leaving partial moves, notarization/stapling, native-speaker review and independent review. G01–G15 remain unknown; no gate promoted.

## Telemetry

2026-12-19: TelemetryKit added (on by default, Settings switch; WorkspaceFlow is not sandboxed, so there is no entitlement change). The evidence above predates it; the next build must re-run the G10 privacy gate.
