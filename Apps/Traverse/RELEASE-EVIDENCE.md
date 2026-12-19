# Traverse release evidence

Build/commit: engineering preview on branch `claude/daily-app-20261210` (see PR); unsigned Debug builds only
OS, hardware and distribution: macOS 27.2.1, Xcode 27.2, Apple silicon (Mac mini M4); no signed, sandboxed or distributed build exists
Reviewer/date: automated daily session, 2026-12-10; AI code and security review passes; no human review

Record a link or reproducible command and observed outcome for each gate in [release gates](../../docs/RELEASE-GATES.md). Unknown blocks commercial release.

| Gate | Status | Evidence / limitation |
|---|---|---|
| G01 | unknown | Imports only read the source; `testImportsPlainTextAndLeavesSourceUnchanged` compares the bytes before and after. Exports are new files chosen in a save panel. Apply suggestion is an undoable text edit. Not verified on a signed, sandboxed build. |
| G02 | unknown | Unit tests cover Empty/Incomplete/Open/Closes, and that never-read text never reads as Closes: unreadable bearings, bearings without distance, unplotted curves, unread `thence` clauses, a second tract and fewer than three calls all block the verdict. Incomplete hides closure figures in the window and the report. Self-crossing or degenerate figures withhold the area. The window marks results computed from older text as "Checking…" and disables export and Apply until the check matches the text (`DescriptionCheck.source`). No human review of real descriptions. |
| G03 | unknown | Document autosave relies on the system document architecture; force-quit recovery not tested. |
| G04 | unknown | Typo search checks for cancellation (`testCancellationStopsTheSearch`); each edit cancels the previous computation, propagated into the detached worker, after a 120 ms debounce. Not measured in the running app. |
| G05 | unknown | Menu commands and shortcuts exist for import, export, next/previous call and apply. Keyboard-only run not performed. |
| G06 | unknown | NSTextView editor, labelled controls, accessibility representation for the plat, accessibility identifiers on the editor, plat, verdict and empty-state actions. 2026-12-12: added `TraverseUITests` (shared `qa/UITests/AccessibilityAuditTests`: light, dark, empty). 2026-12-12 run (owner confirmed the Mac idle; Automation Mode ENABLED during the run): every `performAccessibilityAudit` call failed with `Code=-56 "Audit failed to complete in time"` before reporting findings — Traverse light/dark/empty, and the control run of LegalBinder's empty-state audit too, with and without team development signing. The app was idle on its main thread throughout, so this is an environment/toolchain failure on macOS 27.2.1 / Xcode 27.2, not a Traverse result. The first run audited the system Open panel; fixed in #40. Audit screenshots captured the whole screen and were deleted. Retry on another Mac/Xcode or after an OS update: `scripts/run_accessibility_audits.sh <out> Traverse` with `TEST_RUNNER_FOUNDRY_DEMO_DOCUMENT` set to a fixture on the internal disk. No manual VoiceOver or Full Keyboard Access audit. |
| G07 | unknown | Screenshots at 1180×760 and 860×540 (minimum), light and dark, inspected by eye (`DesignAssets/`). Multiple windows, displays and tabs not tested. |
| G08 | unknown | Tests cover missing, unreadable (mode 000, file left unchanged), folder, empty, Latin-1, malformed, oversized, password-protected, image-only (no text layer) and unsupported files, truncated documents, and damaged, newer-version or out-of-range documents. Locked files, permission loss, low disk and volume loss not tested. |
| G09 | unknown | Benchmarks (Debug build, Mac mini M4, macOS 27.2.1, 2026-12-12, `PerformanceBudgetTests`): 12-call check + typo search 0.5 ms; 100-call 3.1 ms; 2,000-call check incl. self-crossing test 0.32 s; 100-call PDF report + read-back 15 ms. No Instruments trace, no memory measurement, no Release or older-hardware timing. Input capped at 500,000 characters, 20 MB files (5 MB Word/RTF), PDF text read page by page and stopped at the cap. Hostile-input tests: 400,000 spaces after a bearing prefix, and 20,000 calls plus 20,000 POB marks, each within a time bound (regex made linear and tie detection single-pass after the security review). Self-crossing check limited to 2,000 sides. |
| G10 | unknown | 2026-12-12, ad-hoc-signed Release build (executable SHA-256 `eb8a668e9100789170b5dee555747d75583c8dc3fe72f7b1787a4dd3eea2113b`): `codesign -d --entitlements` shows only `app-sandbox` and `files.user-selected.read-write` (plus `get-task-allow` from ad-hoc signing, absent in a distribution build); hardened runtime on; no `FOUNDRY_` debug-hook strings; `nm -u` shows no URLSession, CFNetwork, Network.framework or socket symbols; launched sandboxed and received container `~/Library/Containers/com.runlumi.traverse`. Not done: team-signed/notarized build, runtime network-egress monitoring, clean Mac. |
| G11 | unknown | Every PDF report is re-opened with PDFKit and checked for the verdict, figures and every bearing before it is written (`ClosureReport.verify`, with tests). Not checked in other PDF readers. CSV escapes quotes and defuses formula-like cells. |
| G12 | not applicable | First release; document format version 1, and newer versions are refused. |
| G13 | unknown | Import and export errors give specific, actionable messages. No support documentation yet. |
| G14 | unknown | Synthetic fixtures only. No real descriptions, examiner review or domain assurance. The app and report state that it checks arithmetic only, plots curves as chords, and is not a survey. |
| G15 | unknown | Not signed, notarized or submitted. StoreKit not implemented. |

## Primary workflow
Synthetic fixtures in `Fixtures/`: `harrow-creek.traverse` closes; `harrow-creek-typo.traverse` is off by 533.24 ft and the typo search names call 3 (N/S swapped); `curve-incomplete.traverse` has an unplotted curve and an impossible bearing. `DocumentAndFixtureTests` asserts those verdicts. 66 app XCTest cases pass locally (`xcodebuild … -scheme Traverse test`). Screenshots of each state are in `DesignAssets/`. No timing or error observations with real users.

## User validation
None. No buyer interviews, no unassisted completion runs, no paid conversion data.

## Score
Not scored until hard gates pass.

## Release decision
BLOCKED pending applicable evidence. Do not store customer data here.

## Candidate QA record

- Candidate version/build, source commit, artifact SHA-256: none (no candidate)
- Structured evidence JSON / local report: not generated
- Master QA Q01–Q08 / product cases: unknown (smoke-only catalog entry)
- Native XCUIAutomation tests / xcresult: none
- Critical/high defects and independent review: AI code review (3 HIGH) and AI security review (2 HIGH) on 2026-12-10, all fixed with regression tests (`HostileInputTests`, `ReviewRegressionTests`); no human review

Use scripts/qa.py and docs/QA-RUBRIC.md; preserve exact candidate evidence. No applicable gate is marked passed by this template.

## Telemetry

2026-12-19: TelemetryKit added (on by default, Settings switch, network.client entitlement). The evidence above predates it; the next build must re-run the G10 privacy gate.
