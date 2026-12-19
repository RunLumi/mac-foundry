# FormMerge release evidence

Build/commit: uncommitted working tree on `foundry/build-top-five` (base 2aae74a); unsigned Debug only
OS, hardware and distribution: macOS 27.2.1 (26B131), Xcode 27.2 (27B52), Swift 6.4.2, Apple silicon; not distributed
Reviewer/date: none (agent-run checks only), 2026-12-08

Record a link or reproducible command and observed outcome for each gate in [release gates](../../docs/RELEASE-GATES.md). Unknown blocks commercial release.

| Gate | Status | Evidence / limitation |
|---|---|---|
| G01 | partial | Engine test `templateBytesAreUnchanged` checks SHA-256 before/after inspect + two runs + preview; `neverOverwritesAnExistingFile` checks an existing file is untouched and clashes get " (2)". Not tested in the signed app. |
| G02 | unknown | Not validated |
| G03 | unknown | Not validated |
| G04 | partial | Engine tests: separate-file cancel after 3 of 10 rows (3 files, 7 not run); combined cancel leaves the folder empty, no staged file. App UI cancel not exercised. |
| G05 | unknown | Not validated |
| G06 | unknown | Not validated |
| G07 | unknown | Not validated |
| G08 | unknown | Not validated |
| G09 | unknown | Not validated |
| G10 | unknown | Not validated |
| G11 | unknown | Outputs reopened only with PDFKit/CoreGraphics (same stack that wrote them); not opened in Acrobat or a non-Apple parser. |
| G12 | unknown | Not validated |
| G13 | unknown | Not validated |
| G14 | unknown | Not validated |
| G15 | unknown | Not validated |

## Primary workflow
Synthetic fixture, expected artifact, independent verification, actual time/error observations:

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

## Primary workflow — what was actually run (2026-12-08)

Engine level only, synthetic fixtures. Not a UI walkthrough, not a signed build, no buyer form.

- **Tests:**
  - `swift test --filter FoundryMergeTests` could not complete in the shared checkout. Other agents' test targets failed to compile at the time (first FoundryCompareTests, then FoundryInvoiceTests), and `swift test` builds every test target.
  - The identical sources (FoundryCore, FoundryMerge, Tests/FoundryMergeTests, symlinked) were run in an isolated scratch package instead: **27 tests, 27 passed, 0 failed**.
- **Fixtures:**
  - A two-page form generated with PDFKit in `Tests/FoundryMergeTests/SyntheticForms.swift`:
    - text fields First Name, Last Name, Amount (max 8) and read-only Office Use;
    - checkbox Member (on-state Yes), combo Plan, and radio Contact (Email/Phone).
  - A hand-written spec-style AcroForm (`RawAcroForm`): a parent radio with kids, an on-state "Ja", export/display choice pairs, plus XFA and script variants.
- **Demo:** `FOUNDRY_DEMO_OUTPUT=<folder> swift test --filter demoFormMerge` wrote the template, a 20-row CSV, 20 flattened PDFs, `merge-log.csv`, and one 40-page combined PDF.
  - Page 1 of "Lovelace - Ada.pdf" was rendered with `sips` and inspected: values in place, Member unticked (row value "no"), Email radio selected.
  - This is the same Apple PDF stack, so it is not independent.
- **App:** `python3 scripts/foundry.py build FormMerge` gave BUILD SUCCEEDED (unsigned Debug, no compiler warnings from app sources). The app was **not launched**, so no UI flow, VoiceOver, keyboard, light/dark or window-size check has been done.

### PDFKit behaviour measured (macOS 27.2.1)
- **Flattening:** `dataRepresentation(options: [.burnInAnnotationsOption: true])` really flattens. No widgets remain, field text is in `page.string`, and ticks render (pixel check). The drawing fallback (`PDFPage.draw` into a CG PDF) also passes the same checks.
- **Editable button fields:**
  - On save, PDFKit writes `/V` and `/AS` as strings and collapses `/AP /N` to one stream.
  - On reopen, PDFKit shows radios, and checkboxes whose on-state is not "Yes", as unticked. Test `editableRoundTripMatchesPDFKitBehaviour` records this.
  - Version-dependent (hosted CI, 2026-12-12): on the macOS 15 runner the "Ja" checkbox keeps its tick after reopening; on macOS 27 it does not. macOS 15 also draws a border around widgets. The restriction stays on every version. Other versions are not observed.
  - The engine blocks editable output for those fields. Acrobat's behaviour with these files is unknown.
- **Radio order:** turning a sibling off after selecting one clears the group value, so the filler sets the others off first and then the selection.
- **Max length:** text over MaxLen is silently truncated by PDFKit, so validation blocks it.
- **Creating radios:** radios can be created with PDFKit (separate widgets sharing a name, `.radioButtonControl`). Their on-states are lost on save if the widgets were added to a document opened straight from Core Graphics data; re-homing the pages in a fresh `PDFDocument` keeps them.
- **Annotation type:** `PDFAnnotation.type` is "Widget" while `PDFAnnotationSubtype.widget.rawValue` is "/Widget".
- **Encryption:** a user password gives `isLocked`; an owner password only gives `isEncrypted`. Both are rejected.

### Not run / unknown
- Acrobat; a 50-row buyer form; 5,000-row and 200-page performance and memory; crash during a combined run (a hidden `.formmerge-*.partial` file could remain); sandboxed folder access in a signed build; low disk; non-UTF-8 CSV in the app.

## Runtime snapshot (2026-12-08, unsigned Debug build)

Method: the Debug app was launched with synthetic demo inputs passed in environment variables (`#if DEBUG` hooks only) and `FOUNDRY_SNAPSHOT_DIR` (FoundryUI `DebugSnapshot`), in light appearance at the default window size. The app drew its own view hierarchy; this is not a screen capture. System materials (sidebar, selection highlight) and some PDFView content are not drawn faithfully, so those areas are **not visually verified**. Nothing was clicked by hand. Keyboard-only use, VoiceOver, dark appearance and small-window layouts are **not tested**.

Observed: the template loaded (2 pages, 6 of 7 fields fillable, 1 read-only) and the CSV loaded (20 rows, 7 columns). Auto-mapping matched every fillable field; the row stepper showed row 1 of 20 as "Row ready", with a live filename preview. Not verified: the filled values in the live preview canvas. The snapshot drew the page text but no form widgets, so whether the preview really shows row values on screen is unknown.

## mac-improve run 2026-12-14 10:39 (source only; no build uploaded)

Commit: the mac-improve 20261214-1039 PR on top of `73a63c3`. Unsigned builds only; the version and build stay 1.0 (2).

- **Unit tests:** `xcodebuild test … -skip-testing:FormMergeUITests CODE_SIGNING_ALLOWED=NO` executed **102 tests, 0 failures** (51 before).
- **Repo-root `swift test`:** exit 0. **Release build** (unsigned): BUILD SUCCEEDED, with ten `.lproj` folders.
- **Gate evidence added (unit level only, nothing marked passed):**
  - **G01:** a changed or missing template/CSV blocks merge before any write (`InputReloadTests`).
  - **G02:** the stale state is shown in words plus a symbol.
  - **G05:** menu commands with shortcuts for the trays and the problem rows; no keyboard-only walkthrough.
  - **G06:** slug text contrast is computed at ≥ 4.5:1 in both appearances (`InkContrastTests`), and the slug is a labelled VoiceOver element; no manual VoiceOver.
  - **G08:** wrong drop types, folders, and changed or missing inputs are refused in words (`InputDropTests`, `InputFingerprintTests`).
- **Not run:**
  - UI tests and the accessibility audit: the runner hung before connecting on this Mac (exit 65).
  - Screenshots, and signed sandbox drag and drop.
  - Native-speaker translation review.
  - Physical-device QA and independent review: not run (founder waiver 2026-12-12).

## mac-improve run 2026-12-17 16:38 (source only; no build uploaded)

Commit: the mac-improve 20261217-1638 PR on top of `d1975de`. Unsigned builds only; the version and build stay 1.0 (2), which is still WAITING_FOR_REVIEW.

- **Unit tests:** `xcodebuild test … -skip-testing:FormMergeUITests -enableCodeCoverage YES CODE_SIGNING_ALLOWED=NO` executed **156 tests, 0 failures** (102 at base).
- **Coverage:** FormMerge.app lines 94.78 % (1778/1876); base 93.98 % (1515/1612).
- **Repo-root `swift test`:** exit 0. **Release build** (unsigned): BUILD SUCCEEDED, with 16 `.lproj` folders. Catalog: 158 extracted = 158 catalog keys, all 15 languages complete.
- **Gate evidence added (unit level only, nothing marked passed):** G05 (Copy Row Values command and shortcut), G06 (current row marked by a symbol, combined VoiceOver row labels), G08 (file name pattern built from real columns).
- **Not run:** UI tests, accessibility audit and screenshots (screen locked); manual VoiceOver and keyboard walkthrough; 5,000-row filter timing; native-speaker translation review; physical-device QA and independent review: not run (founder waiver 2026-12-12).
