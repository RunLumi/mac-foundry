# Billable release evidence

Build/commit: uncommitted working tree on `foundry/build-top-five` (base `2aae74a`)
OS, hardware and distribution: macOS 27.2.1, Xcode 27.2, Swift 6.4.2, Apple silicon; unsigned Debug build only
Reviewer/date: none (engineering self-check only), 2026-12-08

Record a link or reproducible command and observed outcome for each gate in [release gates](../../docs/RELEASE-GATES.md). Unknown blocks commercial release.

| Gate | Status | Evidence / limitation |
|---|---|---|
| G01 | unknown | Not validated |
| G02 | unknown | Not validated |
| G03 | unknown | Not validated |
| G04 | unknown | Not validated |
| G05 | unknown | Not validated |
| G06 | unknown | Not validated |
| G07 | unknown | Not validated |
| G08 | unknown | Not validated |
| G09 | unknown | Not validated |
| G10 | unknown | Not validated |
| G11 | unknown | Not validated |
| G12 | unknown | Not validated |
| G13 | unknown | Not validated |
| G14 | unknown | Not validated |
| G15 | unknown | Not validated |

## What was actually run (2026-12-08)

- `swift test --scratch-path <scratch>/build-billable --filter FoundryInvoiceTests`: **42 tests passed, 0 failed** (Swift Testing; 3 of them are parameterized, with 14 duration, 10 rejected-duration and 12 rounding cases). Covers every acceptance item 1–14 in PRODUCT.md. All data is synthetic, with fictitious clients.
- Defects found and fixed while testing: the JSON snapshot escaped `/` in the schema string (now written unescaped). In the PDF, date ranges wrapped onto two lines in the date column (column widened). A re-rendered page was checked visually.
- `FOUNDRY_DEMO_OUTPUT=<folder> swift test --filter demoInvoice` writes a synthetic Clockify-style export (60 rows), plus the invoice PDF, lines CSV and JSON snapshot. Page 1 of that PDF was rasterized with `sips` and inspected by eye. Header, bill-to, ruled lines, totals with a double rule, rounding note, payment instructions and page number did not overlap. Figures shown: subtotal $6,855.00, 5% discount −$342.75, VAT 20% $1,302.45, total $7,814.70. This used the same CoreGraphics/PDFKit stack as the writer, so it is not an independent parser check.
- `python3 scripts/foundry.py build Billable`: **BUILD SUCCEEDED** (unsigned Debug, `CODE_SIGNING_ALLOWED=NO`), with no compiler warnings in the Billable or FoundryInvoice sources.
- A search for networking APIs (`URLSession`, `Network`, `http`) in `Sources/FoundryInvoice` and `Apps/Billable/Sources` found nothing.
- Entitlements: App Sandbox plus `files.user-selected.read-write` only.

## Not run / unknown

- **The app UI was never launched.** The import → mapping → issue → save PDF flow, the drop target, the save panel's cancel path (the order of completion vs. dismissal is handled in code but unobserved), Settings save and the store write to Application Support are all untested at runtime.
- No XCUIAutomation tests, no VoiceOver, keyboard-only, light/dark, Increase Contrast, contrast measurement or small-window checks.
- Preset header names (Toggl Track, Clockify, Harvest, Timing) have **not** been checked against real exports.
- No performance measurement (large CSVs: the preview recomputes on the main actor, cost unmeasured).
- Decimal JSON round-trip was verified on macOS 27.2 only, not on the macOS 15 deployment floor.
- No icon, signing, notarization, privacy-manifest audit, clean-Mac sandbox test or independent reviewer.

## User validation
None. No buyer has seen this build. 0 paid commitments ([LEDGER](../../strategy/LEDGER.md#time-to-invoice)).

## Score
Not scored until hard gates pass.

## Release decision
BLOCKED. This is a Stage C demonstration build under decision 0002 and is not a release candidate. Do not store customer data here.

## Runtime snapshot (2026-12-08, unsigned Debug build)

Method: the Debug app was launched against a throwaway store (`FOUNDRY_STORE_DIR`) with the synthetic Clockify-style export (`FOUNDRY_DEMO_INPUT`, `#if DEBUG` hooks only), and snapshotted by FoundryUI `DebugSnapshot` in light appearance. The app drew its own view hierarchy; this is not a screen capture. System materials such as the sidebar are not drawn faithfully, so those are **not visually verified**. Nothing was clicked by hand.

Observed:
- The mapping sheet recognised the file as Clockify (best-effort) and mapped all 10 roles: 60 of 60 rows read, 0 warnings, and the dates were unambiguous.
- After accepting, the ledger desk listed 30 entries (50:00 h) for the first client with included checkboxes and "Unbilled" ledger status.
- The live invoice preview grouped the entries by project (16.83 / 18.17 / 15.00 h). With no rates set it showed $0.00 and the notice "3 lines have a zero hourly rate".

Defect found and fixed: the "From" date label wrapped onto two lines.

Not exercised: issuing, saving the PDF, the double-billing warning in the UI, Settings, keyboard-only use, VoiceOver, dark appearance.

## mac-improve run 2026-12-13 16:39 (branch feat/mac-improve-Billable-20261213-1639, unsigned, not a release build)

Machine: Mac mini M4, macOS 27.2.1, Xcode 27.2. Details: [run log](../../docs/mac-improve-runs/20261213-1639-Billable.md).

- `xcodebuild test … -skip-testing:BillableUITests CODE_SIGNING_ALLOWED=NO` (DerivedData on the internal disk): Executed 145 tests, 0 failures. New suites: JournalSelectionTests, BillingPeriodTests, AccessibilityLabelTests, InvoicePDFCheckTests, LocalizationTests.
- Release build (`CODE_SIGNING_ALLOWED=NO`): BUILD SUCCEEDED; nine `.lproj` folders in the app.
- Repo-root `swift test`: exit 0, 0 failures.
- G02/G05/G06/G11: unit-level evidence only (states, menu commands, labels and contrast ratios, PDF read-back with the same PDFKit stack). Gate status unchanged: still **unknown** until manual and independent checks run.
- Not run: UI walkthrough and screenshots, manual VoiceOver and Full Keyboard Access, minimum-width layout in German and French, physical-device QA on other Macs and independent review (not run, founder waiver 2026-12-12), native-speaker review of translations.

## mac-improve run 2026-12-16 22:38 (branch feat/mac-improve-Billable-20261216-2238, unsigned, not a release build)

Machine: Mac mini M4, macOS 27.2.1, Xcode 27.3. Details: [run log](../../docs/mac-improve-runs/20261216-2238-Billable.md).

- `xcodebuild test … -skip-testing:BillableUITests CODE_SIGNING_ALLOWED=NO -enableCodeCoverage YES` (DerivedData on the internal disk): Executed 196 tests, 0 failures. New suites: JournalSearchTests, FindEntriesCommandTests, JournalUndoTests, SavedPDFTests. Coverage of `Billable.app`: 94.63% (2518/2661), against 94.61% (2333/2466) at base `7caa22f`.
- Release build (`CODE_SIGNING_ALLOWED=NO`): BUILD SUCCEEDED; fifteen `.lproj` folders in the app. Catalog: 201 keys, all in 15 languages, placeholder types checked by script.
- Repo-root `swift test`: exit 0, 0 failures.
- G05/G06/G11: unit-level evidence only (Find, Undo/Redo and Show in Finder commands; high-contrast ratios 4.3–11.4:1; undo recovery). Gate status unchanged: still **unknown**.
- Not run: UI walkthrough, screenshots and the XCUITest accessibility audit (Mac in use, idle-guard BUSY); ⌘F routing and Edit-menu undo names in the real window; Show in Finder from the sandboxed build; live Increase Contrast; manual VoiceOver; physical-device QA on other Macs and independent review (not run, founder waiver 2026-12-12); native-speaker review of translations.

## Telemetry

2026-12-19: TelemetryKit added (on by default, Settings switch, network.client entitlement). The evidence above predates it; the next build must re-run the G10 privacy gate.
