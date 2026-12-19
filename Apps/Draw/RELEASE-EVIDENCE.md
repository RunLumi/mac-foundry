# Draw release evidence

Build/commit: engineering preview on branch `claude/daily-app-20261214` (see PR); unsigned Debug builds only
OS, hardware and distribution: macOS 27.2.1, Xcode 27.2, Apple silicon (Mac mini M4); no signed, sandboxed or distributed build exists
Reviewer/date: automated daily session, 2026-12-14; AI code and security review passes; no human review

Record a link or reproducible command and observed outcome for each gate in [release gates](../../docs/RELEASE-GATES.md). Unknown blocks commercial release.

| Gate | Status | Evidence / limitation |
|---|---|---|
| G01 | unknown | The imported CSV is only read (bounded `FileHandle` read); `FixtureTests.testImportNeverModifiesTheOriginal` compares bytes and modification date. Exports are new files chosen in the save panel; the job file is saved by the system document machinery. Not verified on a signed, sandboxed build. |
| G02 | unknown | Verdict levels tested (`CheckTests`): errors block PDF export, checks do not; sent applications are read-only (`JobFileTests.testEditability`, `CalculatorTests`). Retainage is stored per application so a later change cannot alter a sent one (`SentApplicationTests`). Known limitation: the contract-side lines of an earlier application (contract sum, approved change orders, balance to finish) show the current schedule of values; money due does not depend on them. CSV export is not blocked by problems. No human review of real jobs. |
| G03 | unknown | Document-based: the system autosaves and restores. Not tested by force-quit. |
| G04 | not applicable | No long-running work: import is capped at 2 MB / 5,000 rows, calculation is linear, export is synchronous and bounded. |
| G05 | unknown | Menu commands and shortcuts for every action (⌘I ⌘J ⇧⌘L ⌘E ⌥⌘E ⇧⌘N ⌘[ ⌘] ⌘G ⇧⌘G). No keyboard walkthrough was run: UI automation injects keystrokes into the frontmost app and the owner was using this Mac. `DrawUITests` is a launch smoke test only. |
| G06 | unknown | Labels, spoken values, an adjustable progress bar and text labels on severity symbols are in the code. No Xcode accessibility audit, VoiceOver, Full Keyboard Access or contrast measurement was run. The shared audit is not included because a document-based app opens to the document picker. |
| G07 | unknown | Offscreen renders of the real SwiftUI view at 1240×740 and 1180×540, light and dark (`DesignAssets/`, `Tests/SnapshotTests.swift`), inspected by eye; fixes made after inspection are in DESIGN.md. They are not screenshots of the running app: no title bar or toolbar, an inactive window (prominent buttons draw grey). Multiple windows and displays not tested. |
| G08 | unknown | Tests cover: not-a-job file, truncated CSV, binary data, oversized import and job file, hostile amounts (`Int64.max`, `Int.min` retainage), duplicate or unknown line IDs, bad dates, too many lines or applications, quoted line breaks, wrong delimiters, a Total row. Locked files, permission loss and volume loss not tested. |
| G09 | unknown | Debug unit test on Mac mini M4: a 400-line, 100-application job computes in well under the 5 s bound (linear after the security review). Caps: job file 8 MB, 5,000 lines, 240 applications; import 2 MB / 5,000 rows. No Instruments trace; PDF export of thousands of lines not timed. |
| G10 | unknown | Entitlements: app sandbox + user-selected read-write only. No network, analytics or logging code (static read by an AI security review; no signed-build egress test). Not done: signed build, sandbox container check, runtime egress monitoring, clean Mac. |
| G11 | unknown | Every PDF is re-opened with PDFKit; the page count, application number, all summary amounts and every line and totals-row amount must appear as whole words, or nothing is offered for saving (`ExportTests`, `PDFLayoutTests`: pagination at 1, 21, 22, 23, 44 and 45 rows; a column too narrow for $9,999,999,999.99 is refused, never clipped). CSV is parsed in tests; formula-like text is defused. Not opened in other PDF readers, Excel or Numbers; not compared with a real AIA or GC form. |
| G12 | not applicable | First release; the job file has `version` 1 and refuses newer versions. |
| G13 | unknown | Errors name what to do next (tested for import, file and export failures). No support documentation yet. |
| G14 | unknown | Synthetic fixtures only (`Fixtures/`, `SampleJob`). No real job histories and no contractor or construction-accounting review. Retainage release, per-application rate changes, stored-material conventions and local prompt-payment rules are not modelled. The product copy says Draw checks arithmetic, not contract terms, and is not an AIA document. |
| G15 | unknown | Not signed, notarized or submitted. StoreKit not implemented. |

## Primary workflow
Synthetic fixtures in `Fixtures/`: `riverside-schedule.csv` (12 lines plus a spreadsheet Total row, adds up to the sample contract sum), `not-a-job.drawjob`, `truncated.csv`; the in-app sample job (`SampleJob`: two clean applications, a third with an over-billed line and a change order billed before approval). 77 XCTest cases pass locally (one is skipped unless `TEST_RUNNER_FOUNDRY_SNAPSHOT_DIR` is set):

```
cd Apps/Draw && python3 ../../scripts/foundry.py generate Draw
xcodebuild -project Draw.xcodeproj -scheme Draw -destination platform=macOS \
  -derivedDataPath /Volumes/SSD/mac-foundry-build/draw-daily CODE_SIGNING_ALLOWED=NO \
  -only-testing:DrawTests -enableCodeCoverage YES test
```

Also run locally: `swift test` (shared package, passed), `python3 scripts/foundry.py build Draw` (BUILD SUCCEEDED), `python3 scripts/discovery.py` (PASS, structure only), `python3 scripts/qa.py catalog`, `python3 -m unittest discover -s strategy/tests` and `-s qa/tests` (OK).

Coverage (Xcode, run with snapshot rendering on): Draw.app 75.65% of lines (1939/2563). Engine: Money 99.2%, Checks 99.3%, Calculator 98.9%, PayApplicationPDF 97.1%, SampleJob 97.9%, Job 96.6%, ScheduleImport 94.4%. UI: TapeView 97.6%, SheetView 91.1%, DrawStyle 88.8%, App 85.6%, DrawDocument 70.5%, JobWindow 57.7%, **Editors 8.4%** (Job Details and Schedule of Values sheets are not unit tested). The view numbers come from rendering the views offscreen, not from driving them. Below the 100% target; uncovered lines are mostly view bodies, error alerts and sheets.

Not run: the app was never launched for a human-style walkthrough. No screenshot of the running app exists.

## User validation
None. No subcontractor interviews, no unassisted completion runs, no paid conversion data.

## Score
Not scored until hard gates pass.

## Release decision
BLOCKED pending applicable evidence and the strategy gate. Do not store customer data here.

## Candidate QA record

- Candidate version/build, source commit, artifact SHA-256: none (no candidate)
- Structured evidence JSON / local report: not generated
- Master QA Q01–Q08 / product cases: unknown (smoke-only catalog entry)
- Native XCUIAutomation tests / xcresult: `DrawUITests` launch smoke test written, not run locally; CI result to be linked from the PR
- Critical/high defects and independent review: AI code review 2026-12-14 (HIGH: retainage change rewrote sent applications and the next application's previous certificates; HIGH: continuation-page rows overflowed into the footer and clipped the totals row; HIGH: CSV import could choose "Unit Price" as the value column) and AI security review (HIGH: `Int64` overflow and `Int.min` retainage traps on open; HIGH: quadratic work and deep recursion on a hostile job file; MEDIUM: weak and quadratic PDF verification). All fixed with regression tests (`SentApplicationTests`, `PDFLayoutTests`, `ImportColumnTests`, `HostileFileTests`). Remaining review notes, not fixed: ⌘Z while viewing a sent application undoes the newest application's last edit; CSV export is not blocked by open problems; `@unchecked Sendable` on the document. No human review.

Use scripts/qa.py and docs/QA-RUBRIC.md; preserve exact candidate evidence. No applicable gate is marked passed by this template.

## Telemetry

2026-12-19: TelemetryKit added (on by default, Settings switch, network.client entitlement). The evidence above predates it; the next build must re-run the G10 privacy gate.
