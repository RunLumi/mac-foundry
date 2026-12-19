# ClipFlow release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `8626131892573d32316e23d360268412df242972db3775aa171eed6a50ef55dd` at `/private/tmp/mac-foundry-pr5-derived/ClipFlow/Build/Products/Debug/ClipFlow.app/Contents/MacOS/ClipFlow`. Five ClipHistoryTests passed with a synthetic pasteboard; live clipboard privacy, menu-bar accessibility and UI behavior were not inspected.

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

Primary acceptance: Synthetic tests cover explicit opt-in, exclusion of pre-existing clipboard content, marker exclusion, deduplication, search, pinned filter, copy-back, pause, clear, continued process-scoped capture after main-window close and 15-minute auto-pause. They do not verify real pasteboard privacy markers, OS-level files/network, or menu-bar accessibility. Inspect those behaviors on a real Mac; keep G05/G06/G10/G15 unknown.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 75d62a9c0e0e70f8d30a7d337490a59aca7232fc6c8f11f1e31ee5bf95e44cb7.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build ClipFlow (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.clipflow version 0.1.0 (1); executable SHA-256 734b58068d8a327bb2f064df2cc90e02348a28243b435c03b05770d9c8555d98; app bundle tree SHA-256 6835c2a7a98a17dd06fb02d2f6f5a4ec1b6fef4ced58c2f721501171cf3890e7.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `75d62a9c0e0e70f8d30a7d337490a59aca7232fc6c8f11f1e31ee5bf95e44cb7`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build ClipFlow` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.clipflow` version `0.1.0 (1)`; executable SHA-256 `734b58068d8a327bb2f064df2cc90e02348a28243b435c03b05770d9c8555d98`; app-tree SHA-256 `3010677be3ebb3863d099f9cbf8e2d041dd68a42bf119dcbb54347e9e5d332b9`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- Source ref: `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b` plus the then-current shared worktree; `Apps/ClipFlow/project.yml` SHA-256 `1720761cd009ae3260169680a2f84e067882e7e421c8dd0b64026de3e50589a0`. App icon assets were untracked local inputs; package SHA-256 identifies the exact candidate.
- Product: `com.runlumi.clipflow` version `0.1.0 (1)`.
- Signing profile: `Mac Foundry com.runlumi.clipflow App Store 6XHCFMB9N9`, UUID `b8845ccc-14d6-464b-96cd-698c2f9a23a3`, Team ID `7MBXZKYSY4`. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed.
- Package: `/private/tmp/mac-foundry-signed-candidates/ClipFlow-export/ClipFlow.pkg`, 477205 bytes; SHA-256 `ea4dcf7f485ce4446ebed91fa4ab015faeeff33d282300f27865f572a09d8cea`; MD5 `611f7615fe4d8b85baa48d1f3eea50c4`.
- App Store Connect API readback: version `0.1.0` (`986694c8-625b-4e9e-a769-c96e44d4a5a0`) is `PREPARE_FOR_SUBMISSION` with build `1` `a26a4581-ea1e-4c43-becb-e32895cb6665`; build state `VALID`, audience `APP_STORE_ELIGIBLE`, and version/build relationship verified. No App Review submission or public release.
- Limits: no App Review submission or public release. Runtime, accessibility, privacy, performance, visual and applicable G01–G15 evidence remain open; release remains blocked.

## Hosted CI — 2026-12-06

Hosted run [47646624649](https://github.com/RunLumi/mac-foundry/actions/runs/47646624649) passed on PR test merge ref `9cdb05707abbb6b9be96e039c70ed47edb52085c` for head `6fea3c46558d041c6c543939d6a698d8bdab6135` (macOS 15 / Xcode 16.4), including shared tests, scaffold, all app builds and app-specific XCTest. This is engineering validation only; release gates remain unknown.

## Current local PR-head verification — 2026-12-06

Source commit: `6df2b60a11957bb5915a38b78a1864803e09782b` on local `codex/pr5-share-ready`; remote PR head `6fea3c46558d041c6c543939d6a698d8bdab6135` includes this name-alignment/evidence update. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled. The generated Info.plist display name is `ClipFlow for Mac`, matching the App Store record.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- ClipHistoryTests passed 5/5. They cover session state and pasteboard rules, not live menu-bar/VoiceOver behavior.
- Unsigned app build: passed. Executable SHA-256: `b3130382ff023140b6499b2ebab34c83d563de8eb21ab0b2b21aaa5ba8562c81`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-6df2b60/ClipFlow/Build/Products/Debug/ClipFlow.app/Contents/MacOS/ClipFlow`.

This is compile and synthetic unit-test evidence only. No hard release gate is passed by this checkpoint. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.

## Local App Store icon build — source `d047392abd3bfa900aaf135ea8de739d5c3935bd`

Source commit: `d047392abd3bfa900aaf135ea8de739d5c3935bd` on local `codex/pr5-share-ready`; remote PR head `02cdc708aee5fc48b9858942b3db33f58ba1d3dc` does not include it yet. Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), unsigned Debug.

- `xcodegen generate --spec project.yml` completed.
- Command: `env TMPDIR=/private/tmp/mac-foundry-pr5/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-pr5/ClangModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-pr5/ClangModuleCache xcodebuild -project ClipFlow.xcodeproj -scheme ClipFlow -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-pr5/DerivedData/ClipFlow -packageCachePath /private/tmp/mac-foundry-pr5/PackageCache -clonedSourcePackagesDirPath /private/tmp/mac-foundry-pr5/SourcePackages CODE_SIGNING_ALLOWED=NO build` — passed.
- `CFBundleIconName=AppIcon`; `assetutil` reports ten AppIcon renditions at 16, 32, 64, 128, 256, 512 and 1024 px. The extracted 256 px `AppIcon.icns` was visually inspected.
- Main executable SHA-256: `1a88c163e5a6281762b361c6a4d57152c47d66be28e20554430a61b95d1b5888`; artifact: `/private/tmp/mac-foundry-pr5/DerivedData/ClipFlow/Build/Products/Debug/ClipFlow.app/Contents/MacOS/ClipFlow`.

This is an unsigned build and raster review only. The real clipboard UI, memory-only lifecycle, Finder/Dock/system appearance, signed sandbox and hard release gates remain open. No tests were rerun because application logic did not change.

## Latest hosted build/test validation — 2026-12-07

Mac Foundry CI run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) on PR head `b6dcd3af002d67b593b15f4c56f0f7393cf98caf` passed shared package tests, the smoke build, all 15 app builds and the workflow's app-specific unit-test step. This app's target is included. This is compile and synthetic unit-test evidence only; it does not pass any product-specific hard release gate. Signed runtime, accessibility, privacy, recovery, domain assurance, localization, listing readiness and independent review remain open as applicable.

## Failed copy-back recovery — source `dd4fe89a045c6fb20dab02a745d2ba2f7472768e` (2026-12-07)

ClipFlow now declares the plain-text pasteboard type before writing and reads the result back before reporting success. If a write fails and the pasteboard change count shows no new owner, it attempts to restore the prior plain text. If another app changed ownership, ClipFlow leaves that newer clipboard untouched. This recovery covers plain text only; it does not snapshot arbitrary non-text pasteboard representations.

The ad-hoc-signed ClipFlow Xcode test suite passed 7/7 with no skips on arm64 macOS 27.2.1 (26B131), Xcode 27.2 (27B52). The new deterministic tests cover a failed write with no ownership change and a concurrent new owner; the existing tests cover opt-in, deduplication, pause/clear and copy-back. Result bundle: `/private/tmp/mac-foundry-clipflow-tests-fixed.xcresult`; log: `/private/tmp/mac-foundry-clipflow-xcodebuild-fixed.log`.

Main executable SHA-256: `7c4a1df67a60bc7bfb0ff4f51fe29fe01547afa84f121244d4343d5be8151ab0`. Test executable SHA-256: `a92bcdc2f523294be07192bad9b502a45f2b0c19fb39f07de48c24e74a32b54c`. Strict app and test-bundle code-signature checks passed with local ad-hoc signing only. Artifacts are under `/private/tmp/mac-foundry-clipflow-derived/Build/Products/Debug/`.

The temporary XcodeGen project used absolute local package/entitlement paths and did not change repository project files. Apple documents `declareTypes` as preparing the new pasteboard types and `setString` as returning false when pasteboard ownership changes: [NSPasteboard `declareTypes`](https://developer.apple.com/documentation/appkit/nspasteboard/declaretypes%28_%3Aowner%3A%29), [NSPasteboard `setString`](https://developer.apple.com/documentation/appkit/nspasteboard/setstring%28_%3Afortype%3A%29). The suite uses a synthetic pasteboard adapter; it does not test actual system pasteboard contention, multi-format recovery, menu-bar visual/accessibility behavior, or privacy markers in live apps. All release gates remain unknown.

## Hosted CI — exact source b6dcd3a (2026-12-06)

- Source SHA: b6dcd3af002d67b593b15f4c56f0f7393cf98caf; PR test merge ref: c8e38b59204e7f101b4ce1bf1a90d54fb8110d31. Current PR head before this evidence-only update was c74344ebde3e1540a5cfbef7a63be4586af43583. The comparison contains documentation/listing/icon-source-note/upload-tool changes only; app source and project settings are unchanged from the tested source.
- [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404): macOS 15.8.2 arm64, Xcode 16.4, Swift 6.1.2. The shared Swift package tests, smoke build, all committed app builds, and app-specific unit-test steps passed. The full workflow run is the evidence for this app’s build/test target; it is not signed App Store distribution evidence.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed QA validator tests and catalog checks; Native UI and Maestro were skipped. No candidate-specific QA JSON, signed package, manual accessibility review, or clean-Mac distribution check is established here.
- This is engineering CI evidence only. **No G01–G15 hard gate is passed by this CI result; all statuses above remain unchanged.**

## App Store provisioning profile — 2026-12-07

- App Store Connect API readback confirms an ACTIVE `MAC_APP_STORE` profile for bundle ID `com.runlumi.clipflow`, expiring 2027-09-21 and linked to the existing team `MAC_APP_DISTRIBUTION` certificate. Profile backup is stored locally at `key-backup/profiles/com.runlumi.clipflow.provisionprofile` with owner-only permissions; the folder is Git-ignored.
- The matching private signing identity is not installed in this Mac's Keychain. **No G01–G15 hard gate is passed by profile creation; the app remains unsigned and unsubmitted.**

## Isolated system pasteboard adapter — source `eb29cc3` (2026-12-08)

- `SystemClipPasteboard` accepts an injected `NSPasteboard`; production still defaults to `NSPasteboard.general`. The added XCTest creates `NSPasteboard.withUniqueName()`, writes only generated text, verifies capture and copy-back through the production adapter, and calls `releaseGlobally()` in `defer`. It never reads or writes the user's general clipboard.
- On arm64 macOS 27.2.1 (26B131), Xcode 27.2 (27B52), the ClipFlow test suite passed **8/8, zero failures, no skips**. The new adapter test passed. Result bundle: `/private/tmp/mac-foundry-clipflow-current/ClipFlow-reviewed.xcresult`.
- Standalone Debug build passed with local ad-hoc signing (`CODE_SIGN_IDENTITY=-`). Strict bundle verification passed. Main executable SHA-256: `84599d029ffded93b1bd7a136e508810001979ac282a3b5fd152863bbf380fe3`; artifact: `/private/tmp/mac-foundry-clipflow-derived/Build/Products/Debug/ClipFlow.app/Contents/MacOS/ClipFlow`.
- Shared `swift test --disable-sandbox --manifest-cache=local` passed **34/34** using a task-scoped scratch path. Initial Xcode and SwiftPM attempts stopped before compilation because the host sandbox blocked Xcode's configured manifest cache; the approved retry used task-scoped package caches.
- This validates the adapter against an isolated named pasteboard only. It does not establish privacy-marker handling or ownership-race behavior on the general clipboard, restoration of rich/non-text formats, visual/accessibility behavior, or release readiness. All hard gates remain unknown.

Apple documents [`withUniqueName()`](https://developer.apple.com/documentation/appkit/nspasteboard/withuniquename()) as creating a system-unique pasteboard and [`releaseGlobally()`](https://developer.apple.com/documentation/appkit/nspasteboard/releaseglobally()) as releasing its pasteboard-server resources.

## Shared plain-text copy recovery — source `282d8cf` (2026-12-08)

- `FoundryUI.PasteboardTextCopy` now handles the plain-text copy path used by ClipFlow, ScreenText and VoiceLocal. It verifies a write by reading the text back. If a write fails, it attempts to restore prior plain text only when `changeCount` shows no concurrent owner. It does not read or restore rich/non-text clipboard representations.
- `swift test --disable-sandbox --manifest-cache=local` passed 52/52, including three `FoundryUITests` for failed-write restoration, concurrent-owner preservation and verified readback. Tests use a mock writer and never access `NSPasteboard.general`.
- Temporary SwiftPM executable targets compiled ClipFlow, ScreenText and VoiceLocal sources. ClipFlow executable SHA-256: `901887e7cd8c39498cd143cd208328d3042778b6a80fc929b5c89d8b85317fb3`; ScreenText: `37f5756e792ab174848edb7625096923f8c41b49c42e53499eaf9602d35f9e1f`; VoiceLocal: `05836f598485c7f1e775bc27cca6879a8731d604bbb9a734133a789c18576246`. These are unsigned Mach-O executables, not app bundles with resources or entitlements.
- A temporary SwiftPM test harness compiled the current ClipFlow source and `ClipHistoryTests`; seven mock-backed tests passed, including both copy-back failure cases. It removed only the `@main` annotation in the copied app source and skipped `testSystemPasteboardAdapterCapturesAndCopiesBackOnUniquePasteboard`; this is not a full Xcode target run.
- A direct `NSPasteboard.withUniqueName()` probe in the SwiftPM host failed because the pasteboard write returned false; it was removed. The previous Xcode unique-pasteboard test above predates this shared refactor. Current Xcode tests stop before package resolution because the host's shared manifest cache is not writable.
- Live general-pasteboard privacy markers, system contention, rich-format recovery, running-window feedback, accessibility and all G01–G15 gates remain unverified.

## Native UI test overlay build-for-testing - source `256a5a88171beec67b43056fb00e4d2c2c049761`

`python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-ui-local-20261208-0429` passed for all 15 app targets on Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52), Swift 6.4.2. The ClipFlow overlay log and result bundle are under `/private/tmp/mac-foundry-native-ui-local-20261208-0429/ClipFlow/` (`xcodebuild.log`, `Tests.xcresult`). Xcode used ad-hoc test signing (`CODE_SIGN_IDENTITY=-`); no production identity was used.

This action compiles the app and XCTest overlay only. **No test case ran.** It does not validate the running UI, accessibility, permissions, recovery or any G01-G15 gate.

## Shared copy helper Xcode verification — source tree `bc00f31` (2026-12-08)

- Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). A temporary XcodeGen overlay changed the app/test bundle IDs to `com.runlumi.qa.clipflow` and `com.runlumi.qa.clipflow.tests`; the generated project and overlay spec were removed after the run.
- `xcodebuild -project ClipFlowQA.xcodeproj -scheme ClipFlowQA -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-clipflow-unit-run-20261208/DerivedData -clonedSourcePackagesDirPath /private/tmp/mac-foundry-clipflow-unit-run-20261208/SourcePackages -resultBundlePath /private/tmp/mac-foundry-clipflow-unit-run-20261208/ClipFlowTests.xcresult -parallel-testing-enabled NO CODE_SIGN_IDENTITY=- CODE_SIGNING_ALLOWED=YES test -only-testing:ClipFlowTests` passed **8/8 tests**, including `testSystemPasteboardAdapterCapturesAndCopiesBackOnUniquePasteboard`. Main executable SHA-256: `0185036f1082400c2e217aeaf1c39a40463a46c297db1cc4e4ee1844182ebb7f`.
- The adapter test injects `NSPasteboard.withUniqueName()` and releases it. It does not read general-board text/types or write to the general board. The XCTest host launched the app under the QA bundle ID; `ClipFlowApp` initializes a default `ClipHistory`, whose initializer samples only `NSPasteboard.general.changeCount`. The host log says existing state was not touched and new state would be written under the QA app container.
- The app host logged an AppKit `layoutSubtreeIfNeeded` recursion warning before the XCTest suite began. A source/test search found no direct `layoutSubtreeIfNeeded`, `layoutIfNeeded`, or `setNeedsLayout` calls. The cause is unknown and needs native UI inspection. This was not a UI automation or visual test.
- Test log and result bundle are under `/private/tmp/mac-foundry-clipflow-unit-run-20261208/`. Xcode used ad-hoc signing only. No production identity, upload or release action was used. All G01–G15 and clipboard privacy/race gates remain open.

## mac-improve 2026-12-13 22:38 — source changes for the next version (no build uploaded)
- Source: branch `feat/mac-improve-ClipFlow-20261213-2238` from `origin/main` `8fa3879`. Mac mini M4, macOS 27.2.1, Xcode 27.2.
- `xcodebuild test -project ClipFlow.xcodeproj -scheme ClipFlow -destination platform=macOS -derivedDataPath $TMPDIR/clipflow-dd -skip-testing:ClipFlowUITests CODE_SIGNING_ALLOWED=NO`: Executed 69 tests, 0 failures, TEST SUCCEEDED (8 before this run).
- Unsigned Release build (`CODE_SIGNING_ALLOWED=NO`): BUILD SUCCEEDED; the app bundle contains de, es, fr, it, ja, ko, pt-BR, vi and zh-Hans `.lproj`.
- Repo-root `swift test`: exit 0, 0 failures.
- No network API or URL in `Apps/ClipFlow/Sources` (grep). Entitlements unchanged (app sandbox only).
- Gates: unit-level evidence only for G02 (kind and warnings with symbol and words), G05 (History menu and keys exist; keyboard-only walkthrough not run), G06 (row labels, named actions and announcements in code; no manual VoiceOver). No gate is marked passed.
- Not run: UI walkthrough and screenshots (it writes the system clipboard; not needed because 0.1.0 is in review), manual VoiceOver and Full Keyboard Access, German/French layout at minimum sizes, Dark Mode capture, physical-device QA on other Macs and independent review (not run, founder waiver 2026-12-12), native-speaker review of translations.

## mac-improve 2026-12-17 04:38 — source changes for the next version (no build uploaded)
- Source: branch `feat/mac-improve-ClipFlow-20261217-0438` from `origin/main` `befe2fa`. Mac mini M4, macOS 27.2.1, Xcode 27.2.
- `xcodebuild test -project ClipFlow.xcodeproj -scheme ClipFlow -destination platform=macOS -derivedDataPath $TMPDIR/clipflow-dd-r -skip-testing:ClipFlowUITests CODE_SIGNING_ALLOWED=NO`: Executed 102 tests, 0 failures, TEST SUCCEEDED (69 before this run).
- App coverage (`-enableCodeCoverage YES`, `xccov`): base 64.94% (878/1352), branch 68.83% (1062/1543). `ClipMenuBarView` 0% (view body; UI automation not run).
- Unsigned Release build (`CODE_SIGNING_ALLOWED=NO`): BUILD SUCCEEDED; 15 `.lproj` (de, es, fr, it, ja, ko, pt-BR, vi, zh-Hans, zh-Hant, nl, pl, tr, sv, id).
- Repo-root `swift test`: exit 0, 111 XCTests, 0 failures.
- No network API or URL in `Apps/ClipFlow/Sources` (grep). Entitlements unchanged (app sandbox only).
- Gates: unit-level evidence only for G02, G05 and G06 (see the run log). No gate is marked passed.
- Not run: UI walkthrough, screenshots and accessibility audit (screen locked), live ⌘1–⌘9 in the menu-bar panel, manual VoiceOver and Full Keyboard Access, long-language layout, Dark Mode capture, physical-device QA on other Macs and independent review (not run, founder waiver 2026-12-12), native-speaker review of translations. No signed build, upload or submission: 0.1.0 (2) is WAITING_FOR_REVIEW.

## Telemetry

2026-12-19: TelemetryKit added (on by default, Settings switch, network.client entitlement). The evidence above predates it; the next build must re-run the G10 privacy gate.
