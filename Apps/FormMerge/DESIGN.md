# Form Merge — Product design contract

Inherits [Mac Foundry DESIGN.md](../../DESIGN.md) and the [security contract](../../docs/SECURITY.md). This records the design target and what the demo build implements. Neither the visuals nor the accessibility of this build have been checked on screen (see RELEASE-EVIDENCE.md).

## Identity
- **User, context and pressure:**
  - An office manager, HR generalist, school administrator or bookkeeper.
  - They have an official fillable PDF (an enrolment, onboarding or certificate form) and a list of people.
  - Deadline pressure is moderate. The consequence is a wrong value on a document someone signs or files.
- **Primary job, working object and output:** the working object is the form itself, filled with one row. The output is a folder of named, finished PDFs (or one combined PDF) plus a log.
- **Emotional promise:** exact, unhurried, accountable.
- **Working metaphor:** a print shop's **collating table**.
  - The job ticket sits on the left: template, stock (the spreadsheet), finishing (editable or flattened, separate or combined) and the delivery tray (folder).
  - The proof of the current set lies in the middle.
  - The trays on the right hold the mapping, the row stack, the check report and the results.
  - Archetype: document workbench.
- **Signature interaction:** step through rows on the proof (⌘[ / ⌘]) and see the template filled *exactly* as that row will be written. A "row slug" tab on top of the proof, like a slip sheet between collated sets, names the row and its output file.
  - Problems shown in the Check tray jump the proof to that row ("Show").
  - Values with problems are left blank in the proof and named in the slug, so a bad row looks wrong before anything is written.
- **Visual fingerprint:**
  - Accent "press ink" (light #9E4521, dark #F0A17A), used only for the row slug, the selected row and the icon.
  - Status always uses system semantic colour **plus** a symbol and words.
  - Icon direction (not drawn yet): a fanned stack of three form sheets with one ink-coloured slip sheet protruding.
- **Anti-reference:** a mail-marketing dashboard, a spreadsheet clone, or a wizard of modal sheets. Do not imitate Acrobat's tool chrome.
- **Competitors and references:**
  - Acrobat (no Mac merge for individuals: Adobe Community thread, 2017 to 2026-12-07).
  - Mergeform (DOCX-based).
  - Transferable patterns: Panic Transmit's per-item batch results, and Final Cut-style preview of the actual output.

## Workspace
- **Window:** a single `Window` scene (one job, one model). Default 1320 × 820; minimum 980 × 620.
  - Sidebar (job ticket): 260–360.
  - Inspector trays: 320–560, collapsible from the toolbar.
- **Flow:**
  1. Choose the template (⌘O). The proof shows it blank and the Mapping tray lists its fields.
  2. Choose the CSV (⇧⌘O). The Rows tray and auto-mapping appear, with auto marks shown by a wand symbol.
  3. Adjust the mapping.
  4. Check the per-row problems, then exclude rows or fix the mapping.
  5. Set the naming pattern (live preview of the first 3 names), Keep editable / Flatten, Separate / Combined, and the folder (⌥⌘O).
  6. Merge (⌘↩), with progress and Cancel (⌘.).
  7. Results: Reveal in Finder, Export Log.
- **Commands:**
  - File menu: open template, open CSV, choose folder, Reload Inputs (⌘R).
  - View menu: Show/Hide Trays (⌥⌘I), and Mapping, Rows, Check and Results (⌘1–⌘4).
  - Merge menu: previous/next row, previous/next row with a problem (⌥⌘[ / ⌥⌘], wraps around), Copy Row Values (⇧⌘C: the proof row as `Column: value` lines plus its problems, plain text on the clipboard, added 2026-12-17), exclude rows with problems, include all rows, merge, cancel.
  - Output settings: an Insert Column menu picker beside the file name pattern appends `{Column}` or `{row}` (2026-12-17). Columns with braces, empty names or the name "row" are not offered, because they cannot round-trip through the pattern.
  - Rows tray (2026-12-17): a find field matches any cell (case- and diacritic-insensitive) or a row number; a segmented filter shows All, Problems or Excluded. "No matching rows" is a designed empty state with Show All Rows. The stack scrolls (without animation) to the row on the proof whenever the proof row changes, never while typing a query.
  - Every toolbar or tray action is also a button.
  - Dropping a PDF and/or a CSV on the window is a shortcut only (added 2026-12-14). Nothing depends on dragging.
- **Cancellation:** stops between rows. Separate files already written remain and are listed. A cancelled combined PDF is discarded, and no staged file is left behind.

## States and trust
- **First launch:** an empty proof with one action (Choose Template PDF).
- **Rejected template:** a plain-language alert (locked, encrypted, no fillable fields, XFA-only, XFA hybrid, over the limits).
- **Template only:** a blank proof; the field list is visible.
- **Stale input (2026-12-14):** if the template or the CSV changed (size or modification date) or went missing after it was read, Merge writes nothing. A warning on the job ticket and an alert name the file. Reload Inputs keeps the manual mapping choices that still apply and clears exclusions, with a sentence saying why.
- **Drop:** while a file hovers, a dashed separator-colour outline appears with "Drop a fillable PDF or a CSV". Wrong drops are refused in an alert, and the current inputs are kept.
- **Checking:** "Checking rows…". Validation runs off the main actor, and stale results are discarded.
- **Problems:** Merge is disabled, with the reason. The Check tray lists setting problems and per-row problems; each row has Show.
- **Busy:** a determinate progress bar with real counts ("3 of 20 done"), and Cancel.
- **Partial or cancelled:** a headline such as "3 of 10 rows written · 7 not run (cancelled)". Each row shows its file or reason.
- **Success:** files are listed, and the folder can be revealed.
  - Flattened output is labelled "not editable".
  - Editable output says values were checked by reopening with PDFKit. That is a consistency check, not independent verification.
- **Honest notices:** XFA/dynamic forms are not supported; calculated fields and JavaScript are not run; signatures are not applied; a combined PDF is always flattened.
- **Ownership:**
  - The template is read once into memory and never written (a SHA-256 test confirms it).
  - Outputs are staged and then moved without replacement.
  - The log holds file names and reasons, never field values.
- **Sandbox:** user-selected read-write, plus outgoing network used only for anonymous usage statistics (lifecycle events only; on by default, off in Settings; [docs/TELEMETRY.md](../../docs/TELEMETRY.md)). The output folder's security scope is held for the run. Files and field values are never sent.
- **Temporary data:** a hidden `.formmerge-*.partial` file in the chosen folder while a combined PDF is written. It is removed on cancel or failure; a crash could leave it behind (not tested).

## Accessibility and performance
- Controls are native. Icon-only row-stepper buttons have labels. Status pairs a symbol with text. The proof has an accessibility label, and result and issue rows are combined VoiceOver elements.
- **Row slug:**
  - The text on the ink is white in light mode (6.3:1) and near-black in dark mode (about 10:1). The old white-on-peach was about 2.1:1. These are WCAG ratios computed in unit tests, not measured on screen.
  - The slug is one VoiceOver element ("Row 12 of 40, will be saved as …, ready").
  - It is announced only when a person steps or picks a row.
- **Row stack (2026-12-17):** the row on the proof carries an ink triangle marker as well as the tint, so the current row is not colour-only. Each row's button reads "Row 12, included, has problems, on the proof"; the include checkbox stays a separate control.
- **Languages:** English plus de, es, fr, it, ja, ko, pt-BR, vi, zh-Hans and (2026-12-17) zh-Hant, nl, pl, tr, sv, id (String Catalog, machine-drafted, not native-reviewed). Messages from the shared engine stay English.
- **Not yet tested:** VoiceOver walkthrough, Full Keyboard Access, German/French layout at the minimum window size, and timing on a 5,000-row / 200-page workload.
- **Memory:** bounded by processing one row at a time inside an autorelease pool. The combined PDF is streamed to disk. Not measured.

## Acceptance and validation
- [x] Engine workflow demonstrated with synthetic inputs (tests and the demo hook).
- [ ] Primary and failure states tested in light/dark and at minimum window size.
- [ ] Keyboard, VoiceOver and accessibility inspection completed.
- [ ] Outputs verified independently in Acrobat and a non-Apple parser.
- [ ] Benchmarks and peak memory at the limits.
- [ ] Real screenshots, icon sources and design scorecard.

## Decision log
- **2026-12-08 — Editable output blocks radios and non-"Yes" checkboxes.**
  - Measured: after PDFKit saves, those buttons reopen unticked in PDFKit (and so Preview), although flattened output renders them correctly.
  - Alternatives tried: writing `/AS` and `/V` through annotation keys, and patching names in the saved bytes. Neither changed the reopened state.
  - Remaining uncertainty: Acrobat's rendering has not been tested.
- **2026-12-08 — The combined PDF is always flattened.** Same-named fields on different pages would share one value in any viewer.
