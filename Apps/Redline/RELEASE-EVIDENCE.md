# Redline release evidence

Build/commit: uncommitted working tree on branch `foundry/build-top-five` (base 2aae74a); unsigned Debug build only
OS, hardware and distribution: macOS 27.2.1, Xcode 27.2, Apple silicon (arm64); not distributed
Reviewer/date: none (agent-run checks only), 2026-12-08

Record a link or reproducible command and observed outcome for each gate in [release gates](../../docs/RELEASE-GATES.md). Unknown blocks commercial release.

| Gate | Status | Evidence / limitation |
|---|---|---|
| G01 | unknown | Engine test hashes both originals before and after a PDF ↔ DOCX compare (unchanged). The app was not exercised, so not passed. |
| G02 | unknown | Not validated |
| G03 | unknown | Not validated |
| G04 | unknown | Engine tests show compare and PDF render throw CancellationError when cancelled. App cancel path not exercised. |
| G05 | unknown | Not validated |
| G06 | unknown | Not validated |
| G07 | unknown | Not validated |
| G08 | unknown | Engine tests cover empty, unsupported, locked, text-less, damaged, non-UTF-8 and over-limit files. Missing/changed files, permissions, low disk and volume loss not tested. |
| G09 | unknown | Not validated |
| G10 | unknown | Not validated |
| G11 | unknown | Redline PDF re-opened with PDFKit (same Apple stack, not independent). One page rendered with `sips` and inspected visually. |
| G12 | unknown | Not validated |
| G13 | unknown | Not validated |
| G14 | unknown | Not validated |
| G15 | unknown | Not validated |

## Primary workflow
Synthetic fixture, expected artifact, independent verification, actual time/error observations:

2026-12-08, engine level only (not a UI walkthrough, not a signed build):

- Fixture: fictitious 9-paragraph services agreement and a revision with one replacement, one deletion, one inserted clause and one moved clause (`Tests/FoundryCompareTests/Fixtures.swift`). Regenerate the demo pair (PDF original, DOCX revision) and redline with `FOUNDRY_DEMO_OUTPUT=<folder> swift test --filter demoRedline`.
- Expected artifact: "4 changes: 1 insertions, 1 deletions, 1 replacements, 1 moves", words +14 / −9; cover with both SHA-256 hashes; redline body; change list on its own page; "Page n of N" footers.
- `swift test --scratch-path <own path> --filter FoundryCompareTests`: **37 tests, 37 passed, 0 failed** (run in the shared package). The three 20k-word performance tests each finished in under 0.3 s in that debug run; this is a sanity bound, not a G09 measurement.
- Defects found and fixed during this work: a wrapped line starting "Schedule A." was treated as a new clause; a paragraph split by a PDF page break was not recognised as a moved paragraph (now rejoined across the break).
- Visual check: page 1 of the demo redline converted with `sips` and inspected. Strikethrough, double underline, change marks, move notes, hashes and legend render as intended. Same rendering stack, not independent.
- `python3 scripts/foundry.py build Redline`: **BUILD SUCCEEDED** (unsigned Debug, `CODE_SIGNING_ALLOWED=NO`), no warnings from Redline or FoundryCompare sources. The app was not launched; no UI, keyboard, VoiceOver or screenshot evidence exists.

## User validation
Sample, target segment, unassisted completion, baseline comparator, repeated jobs, paid conversion, retention, refunds/support (record actual observations only):

## Score
Not scored until hard gates pass.

## Release decision
BLOCKED pending applicable evidence. Do not store customer data here.

## Candidate QA record

- Candidate version/build, source commit, artifact SHA-256: unknown
- Structured evidence JSON / local report: not generated
- Master QA Q01–Q08 / product cases: unknown
- Native XCUIAutomation tests / xcresult: unknown
- Critical/high defects and independent review: unknown

Use scripts/qa.py and docs/QA-RUBRIC.md; preserve exact candidate evidence. No applicable gate is marked passed by this template.

## Runtime snapshot (2026-12-08, unsigned Debug build)

Method: the Debug app was launched with synthetic demo inputs passed in environment variables (`#if DEBUG` hooks only) and `FOUNDRY_SNAPSHOT_DIR` (FoundryUI `DebugSnapshot`), in light appearance at the default window size. The app drew its own view hierarchy; this is not a screen capture. System materials (sidebar, selection highlight) and some PDFView content are not drawn faithfully, so those areas are **not visually verified**. Nothing was clicked by hand. Keyboard-only use, VoiceOver, dark appearance and small-window layouts are **not tested**.

Observed: original `MSA v1 (synthetic).pdf` vs revised `MSA v2 (synthetic).docx` compared to 4 changes (1 replacement, 1 deletion, 1 insertion, 1 moved paragraph, +14/−9 words). The galley shows strikethrough deletions, underlined insertions and bracketed change numbers; the margin notes list all four with locations; the first change is selected. To check on screen: contrast of the fixed red/blue change text on the system selection highlight.
