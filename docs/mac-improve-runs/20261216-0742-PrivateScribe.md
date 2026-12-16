# mac-improve run 2026-12-16 07:42 +07 — PrivateScribe

**Why PrivateScribe.** It was the only store app without an improve pass. Version 0.1.0 (3) is WAITING_FOR_REVIEW (read back 2026-12-16 07:41 +07). PrivateScribe is a high-consequence app (clinical notes), so its next submission is queued for founder approval. This run builds and uploads nothing. No App Review rejection or open mac-improve PR was found at the start.

Ideas and their acceptance criteria are in [Apps/PrivateScribe/docs/improvements/ideas-20261216-0742.md](../../Apps/PrivateScribe/docs/improvements/ideas-20261216-0742.md).

## Shipped (all five)
1. **Session menu.** Start/Stop Recording ⇧⌘R, Import Audio… ⌘O, Transcribe Recording ⌘T, Cancel Transcription ⌘., Draft Locally ⇧⌘D, Export Reviewed Note… ⌘E, Delete Local Recording (no shortcut on purpose), Clear Session… ⇧⌘⌫. Every item is enabled through `ScribeSession.isEnabled(_:)`, which maps to the existing `can…` gates, and runs through `perform(_:router:)`, which checks the gate again. File pickers, export and the clear confirmation are routed to the workspace view.
2. **Review path strip.** Consent → Transcript checked → Draft → Reviewed. Each step shows a symbol and text, plus one next-step sentence, and VoiceOver reads the strip as a single element. Tests prove the sentence reads "Ready to export" exactly when `canExport` is true.
3. **Recording indicator.** A dot plus "Recording m:ss" (h:mm:ss past an hour) in monospaced digits, with no animation and an accessibility label. `recordingStartedAt` comes from an injectable clock.
4. **Unfilled-template guard.** While a note still contains the manual template marker "[Clinician to complete from transcript]", the reviewed toggle, Export and `prepareExport()` are all refused, and the strip says how many markers remain. The template text itself is unchanged.
5. **Localization.** A 53-key String Catalog covers the window chrome, menu and review strip in de, es, fr, it, ja, ko, pt-BR, vi and zh-Hans. Localized listing drafts for those nine locales are in STORE-LISTING.md. The translations are **not native-reviewed and not synced**. English strings are unchanged.

No idea was dropped. The commander's review added one change: the menu dispatch moved into the tested `perform(_:router:)`, and a hosted render test now covers the new view code.

## Files
- `Apps/PrivateScribe/Sources/App.swift`, `Sources/ScribeSeams.swift`, `project.yml` (`developmentLanguage: en`).
- New sources: `Sources/ScribeCommands.swift`, `Sources/ScribeReviewProgress.swift`, `Sources/BundleToken.swift`, `Resources/Localizable.xcstrings`.
- Tests: `Tests/ScribeTestSupport.swift` (harness clock). New tests: `ScribeCommandsTests`, `ScribeCommandDispatchTests`, `ScribeReviewProgressTests`, `ScribeElapsedTests`, `ScribeTemplateGuardTests`, `ScribeWorkspaceRenderTests`, `LocalizationTests`.
- Docs: `DESIGN.md`, `PRODUCT.md`, `STORE-LISTING.md`, `RELEASE-EVIDENCE.md`, the ideas file, `docs/release-queue.md`, `docs/execution/SESSION-LOG.md` and this log.

## Commands and results (Mac mini, macOS 27.2, local)
- `swift test --scratch-path /Volumes/SSD/mac-foundry-build/improve/PrivateScribe/20261216-0742/spm` at the repo root: exit 0, all suites passed (220 swift-testing tests across 9 runs plus XCTest suites). The DocumentGapTests environmental failure did not occur.
- `xcodegen generate && xcodebuild test -project PrivateScribe.xcodeproj -scheme PrivateScribe -destination platform=macOS -derivedDataPath …/dd -skip-testing:PrivateScribeUITests -enableCodeCoverage YES CODE_SIGNING_ALLOWED=NO`: **94 tests, 0 failures**, TEST SUCCEEDED.
- Coverage of the app target, measured by xccov on the same result bundle: **91.70% (795/867)**, against the `origin/main` baseline of **88.40% (526/595)** measured the same way this run (63 tests). New logic files are 100% covered. The remaining uncovered lines are button and menu action closures and the file importer/exporter callbacks in SwiftUI view bodies. Those need XCUITest, which was not run.
- Release build (`-configuration Release CODE_SIGNING_ALLOWED=NO`): BUILD SUCCEEDED. It includes nine `.lproj` folders. Executable SHA-256 `c2b7597b48bcb9cb1ee04f29b485e67bd6b81ca0506fcdc3f91677defa55041d`.
- UI automation **not run (screen locked)**. `idle-guard.sh 300` passed (idle 799 s), but `CGSSessionScreenIsLocked = true`. No walkthrough, accessibility audit, screenshots or contrast measurement were done.

## CI round 1 (PR #74, run 49688293174)
The smoke job's PrivateScribe accessibility audit failed in light, dark and empty states with one issue each: **"Unknown role"** on the new review strip. An element with `accessibilityElement(children: .ignore)` had no role. Fix: `.accessibilityAddTraits(.isStaticText)` on the strip and on the recording indicator, which used the same pattern but is not shown in the audited states. The unit tests and the Release build were re-run on the fix (results above). The audit also logged a contrast note on the pre-existing retention paragraph, which was not counted as a failure; it is worth measuring with `scripts/measure_contrast.swift` in a later run.

## Gates and QA rows
No hard gate is passed. G05 (keyboard) and G06 (accessibility: status is shown with text, not colour alone) advanced in source and unit tests only, and still need XCUITest, VoiceOver and an audit on the real build. G13 (localization) advanced in part: the host tables are complete, but they are not native-reviewed, and the status and error lines, the microphone and speech permission strings, SOAP/DAP section names and template text remain English. The data-safety change (the template guard) tightens export and loosens nothing.

## Not verified
VoiceOver, keyboard-only use of the real build, layout of longer translations at the 850 × 560 minimum, Increase Contrast, light and dark screenshots, physical-device QA and independent review ("not run (founder waiver 2026-12-12)"), native review of translations, clinical or domain review, and live refresh of the menu's enabled state in a running app.

## Release
Not built and not submitted. PrivateScribe 0.1.0 is still WAITING_FOR_REVIEW, and as a high-consequence app its 0.1.1 submission needs founder approval. The queue entry is in `docs/release-queue.md`.

## Next suggested idea
Localize the `ScribeSession` status and error lines and the `NSMicrophoneUsageDescription` and `NSSpeechRecognitionUsageDescription` strings (an InfoPlist catalog), then capture light and dark walkthrough screenshots while the Mac is unlocked and idle.
