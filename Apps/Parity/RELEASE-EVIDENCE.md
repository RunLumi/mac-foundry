# Parity release evidence

Build/commit: engineering preview on branch `claude/daily-app-20261213` (see PR); unsigned Debug and Release builds only
OS, hardware and distribution: macOS 27.2.1, Xcode 27.2, Apple silicon (Mac mini M4); no signed, sandboxed or distributed build exists
Reviewer/date: automated daily session, 2026-12-13; AI code and security review passes; no human review

Record a link or reproducible command and observed outcome for each gate in [release gates](../../docs/RELEASE-GATES.md). Unknown blocks commercial release.

| Gate | Status | Evidence / limitation |
|---|---|---|
| G01 | unknown | Files are only read (bounded `FileHandle` read, never memory-mapped); `testOriginalsAreNeverModified` compares bytes and modification date after a check and a PDF export. Exports are new files chosen in a save panel. Not verified on a signed, sandboxed build. |
| G02 | unknown | Verdict levels tested (`testVerdictLevelsAndHeadlines`): errors block, checks and style do not. A check that did not run (Terminology without a glossary) shows "No glossary", never a tick. Unreadable files are named and removed, never silently skipped. No human review of real files. |
| G03 | not applicable | No documents or saved state: marks live with the window by design (stated in PRODUCT.md). Force-quit loses marks only. |
| G04 | unknown | Reading polls for cancellation every 256 elements, checking every 500 segments; a new check cancels the previous one; Cancel in the verdict bar (`testCancellationStopsALargeFile`, `testCheckingIsCancellable`, `testCancelStopsChecking`). PDF build runs off the main thread. Not measured in the running app. |
| G05 | unknown | Menu commands and shortcuts for every action (⌘O ⇧⌘G ⌘R ⌘] ⌘[ ⌘K ⇧⌘C ⌘E ⌥⌘E). `ProofKeyboardTests` (XCUITest: ⌘] ⌘K ⌘Z on the sample) is written for CI; not run locally (keystroke-injection rule while the owner uses this Mac). |
| G06 | unknown | Combined accessibility elements with labels and custom actions on finding and check rows; severity symbols labelled. `ParityUITests` includes the shared `AccessibilityAuditTests` (light, dark, empty), which CI runs; no local audit, VoiceOver or Full Keyboard Access run. Contrast not measured with `scripts/measure_contrast.swift`. |
| G07 | unknown | Self-snapshots at 1120×740 and 780×480 (minimum), light and dark, inspected by eye (`DesignAssets/`); fixes listed in DESIGN.md. Multiple windows and displays not tested. |
| G08 | unknown | Tests cover missing, folder (non-regular), truncated/malformed, non-XLIFF, unsupported version, no segments, too large, too many segments/elements/characters, entity declarations, over-long attributes, glossary not UTF-8 / wrong type / empty / too large, and a mixed batch where one file fails and the rest are still checked. Locked files, permission loss and volume loss not tested. |
| G09 | unknown | Debug unit tests on Mac mini M4 within bounds: 20,000 segments read and checked (< 20 s bound; whole suite of 79 tests ran in 4.0 s); hostile 400,000-letter and 200,000-digit runs, 300,000 text chunks, a 20,000-segment inconsistency group, and a 20,000-term glossary over 5,000 segments each within their bounds (linear algorithms after the security review). Caps: 64 MB per file, 200,000 segments, 5 M elements, 40 M characters; glossary 2 MB / 20,000 terms; report cells clipped at 2,000 characters. No Instruments trace or memory measurement. |
| G10 | unknown | 2026-12-13, unsigned Release build (executable SHA-256 `8c64e99c3de5515597fbefdf2e6e4547d068e6094b656e58520f65ee5fd9b659`): `strings` finds no `FOUNDRY_` debug-hook strings; `nm -u` shows no URLSession, CFNetwork, Network.framework or socket symbols. Entitlements: app sandbox + user-selected read-write only. Not done: signed build, sandbox container check, runtime egress monitoring, clean Mac. |
| G11 | unknown | Every PDF report is re-opened with PDFKit and checked for the summary and every finding's header and detail, in order, before it is offered for saving; a report longer than 5,000 pages is refused (`testVerificationNeedsEveryFindingInOrderNotJustRepeatedText`). CSV is RFC 4180 with a UTF-8 BOM, quotes line breaks and defuses formula-like cells. Not opened in Excel, Numbers or other PDF readers. |
| G12 | not applicable | First release; no stored format. |
| G13 | unknown | Errors name the file and say what to do next (tested for every case). No support documentation yet. |
| G14 | unknown | Synthetic fixtures only (`Fixtures/`). No real client files or translator review. The app and report say Parity checks form, not meaning, grammar or style. |
| G15 | unknown | Not signed, notarized or submitted. StoreKit not implemented. |

## Primary workflow
Synthetic fixtures in `Fixtures/`: `brochure.en-de.xlf` (XLIFF 1.2, one planted mistake per check) with `terms.en-de.csv`; `manual.en-fr.xlf` (XLIFF 2.0, clean, French number notation); `handbook.en-es.sdlxliff` (seg-source segmentation, transposed digits); `catalog.en-it.mqxliff` (alt-trans matches, a comment mark, a locked group, an unsegmented target); `truncated.xlf` and `not-xliff.xml`. `FixtureTests` asserts the exact findings per unit and the verdict "4 errors to fix" / "Ready to deliver". 79 app XCTest cases pass locally:

```
xcodebuild -project Apps/Parity/Parity.xcodeproj -scheme Parity -destination platform=macOS \
  CODE_SIGNING_ALLOWED=NO -only-testing:ParityTests -enableCodeCoverage YES test
```

Coverage (Xcode, same run): Parity.app 67.9% of lines. Engine files 94.8–100% (XLIFFReader 94.8%, ProofCheck 98.8%, QAReport 98.7%, Glossary 99.2%, TextTokens, Segment, BoundedFile 100%); ProofSession 97.4%. SwiftUI view bodies are low (ProofViews 12.6%, ProofWindow 44.4%) and are left to the XCUITests on CI. No timing or error observations with real users.

## User validation
None. No translator interviews, no unassisted completion runs, no paid conversion data.

## Score
Not scored until hard gates pass.

## Release decision
BLOCKED pending applicable evidence and the strategy gate. Do not store customer data here.

## Candidate QA record

- Candidate version/build, source commit, artifact SHA-256: none (no candidate)
- Structured evidence JSON / local report: not generated
- Master QA Q01–Q08 / product cases: unknown (smoke-only catalog entry)
- Native XCUIAutomation tests / xcresult: written (`ParityUITests`); CI result to be linked from the PR
- Critical/high defects and independent review: AI code review (1 CRITICAL: alt-trans text merged into segments; 4 HIGH: CSV line breaks, colliding ids, weak PDF verification, unsegmented targets) and AI security review (4 HIGH: unbounded link regex, quadratic consistency, quadratic text merge, glossary × segments and verification cost) on 2026-12-13, all fixed with regression tests (`ReviewRegressionTests` and additions to the report, glossary and session tests). No human review.

Use scripts/qa.py and docs/QA-RUBRIC.md; preserve exact candidate evidence. No applicable gate is marked passed by this template.

## Telemetry

2026-12-19: TelemetryKit added (on by default, Settings switch, network.client entitlement). The evidence above predates it; the next build must re-run the G10 privacy gate.
