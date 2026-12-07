# ClipFlow release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `8626131892573d32316e23d360268412df242972db3775aa171eed6a50ef55dd` at `/private/tmp/mac-foundry-pr5-derived/ClipFlow/Build/Products/Debug/ClipFlow.app/Contents/MacOS/ClipFlow`. Five ClipHistoryTests passed with a synthetic pasteboard; live clipboard privacy, menu-bar accessibility and UI behavior were not inspected.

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
- A direct `NSPasteboard.withUniqueName()` probe in the SwiftPM host failed because the pasteboard write returned false; it was removed. The previous Xcode unique-pasteboard test above predates this shared refactor. Current Xcode tests stop before package resolution because the host's shared manifest cache is not writable.
- Live general-pasteboard privacy markers, system contention, rich-format recovery, running-window feedback, accessibility and all G01–G15 gates remain unverified.

## Shared plain-text copy recovery — source `282d8cf` (2026-12-08)

- `FoundryUI.PasteboardTextCopy` now handles the plain-text copy path used by ClipFlow, ScreenText and VoiceLocal. It reads text back before reporting success. If a write fails, it tries to restore the previous plain text only when `changeCount` shows no concurrent owner. It does not read or restore rich/non-text pasteboard representations.
- `swift test --disable-sandbox --manifest-cache=local` passed 52/52, including three `FoundryUITests` for failed-write restoration, concurrent-owner preservation and verified readback. The tests use a mock writer and never access `NSPasteboard.general`.
- Temporary SwiftPM executable targets compiled ClipFlow, ScreenText and VoiceLocal source. ClipFlow executable SHA-256: `901887e7cd8c39498cd143cd208328d3042778b6a80fc929b5c89d8b85317fb3`; ScreenText: `37f5756e792ab174848edb7625096923f8c41b49c42e53499eaf9602d35f9e1f`; VoiceLocal: `05836f598485c7f1e775bc27cca6879a8731d604bbb9a734133a789c18576246`. These are unsigned Mach-O executables, not app bundles with resources or entitlements.
- A direct `NSPasteboard.withUniqueName()` test in the SwiftPM host failed because the pasteboard write returned false; it was removed. The prior unique-pasteboard Xcode test above predates the shared refactor. Current Xcode tests stop before package resolution because the host's shared manifest cache is not writable.
- Live general-pasteboard privacy markers, system contention, rich-format recovery, running-window feedback, accessibility and all G01–G15 gates remain unverified.

## Shared plain-text copy recovery — source `282d8cf` (2026-12-08)

- `FoundryUI.PasteboardTextCopy` now handles plain-text replacement for ClipFlow and the `UtilityPicker.copy` callers in ScreenText and VoiceLocal. It verifies the write by reading the text back; after a failed write it tries to restore prior plain text only if the pasteboard change count shows no concurrent owner. It does not read or restore rich/non-text clipboard representations.
- The shared `swift test` suite passed 52/52, including three `FoundryUITests` for failed-write restoration, concurrent-owner preservation and readback success. Tests use a mock writer and never access `NSPasteboard.general`.
- Temporary SwiftPM executable targets compiled ClipFlow, ScreenText and VoiceLocal sources. The ClipFlow executable SHA-256 is `901887e7cd8c39498cd143cd208328d3042778b6a80fc929b5c89d8b85317fb3`; it is a Mach-O executable, not a packaged, signed or sandboxed `.app`.
- The configured ClipFlow `xcodebuild test` stopped before package resolution because the host could not write `mac-foundry-evidence-clean.dia` in the shared SwiftPM manifest cache. A direct unique-pasteboard test inside the SwiftPM harness also failed because the host pasteboard write returned false; that test was removed. The existing Xcode unique-pasteboard run above predates this shared helper and has not been rerun against source `282d8cf`.
- No live general-clipboard, privacy-marker, rich-format recovery, menu-bar UI, accessibility or release-gate check passed. All G01–G15 remain unknown.
