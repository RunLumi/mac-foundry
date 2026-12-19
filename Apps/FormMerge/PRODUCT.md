# Form Merge

Status: Stage C demonstration build ([decision 0002](../../strategy/decisions/0002-build-top-five-before-gate.md)). It is not released, not signed and not validated with buyers. Paid commitments: 0 ([validation brief](../../strategy/validation/pdf-mail-merge.md)).

## Job
Fill an existing fillable PDF from a spreadsheet and get one finished PDF per row, entirely on this Mac.

- **Buyers and payers:** small businesses, HR and admin staff, schools, bookkeepers and freelancers. They produce certificates, onboarding packs and client forms from a list.
- **Signal (research, not demand):** an Adobe Community thread asking for PDF mail merge, opened in 2017, still had replies on 2026-12-07. Acrobat on Mac has no mail merge for individual users. Mergeform ($29.99 lifetime) fills DOCX templates, not existing fillable PDFs.
- **Current alternatives:** retyping each form by hand; Windows-only Acrobat plug-ins; converting to DOCX and using a Word-based merge, which loses the official form layout.
- **Frequency and cost of failure:** a hypothesis that it recurs monthly or per intake cycle; unmeasured. A failure means a wrong value on a document someone signs or files, so every row is checked before any file is written.

## Price hypothesis
Professional Core **$29.99 one-time** (test $39.99), per strategy §7. There is no subscription. It is not quoted to any named person; only the founder sends offers.

## MVP scope (implemented in this build)
- Inspect an AcroForm template with PDFKit and list each field: name, type, pages, options, on-state, max length and read-only. Widgets sharing a name form one field.
- Reject PDFs that are password-locked, encrypted with restrictions, have no fillable fields, are XFA-only, or are XFA hybrids (detected from the `/AcroForm /XFA` key).
- Read CSV through the shared `CSVTable` reader. Rows are capped at 5,000 and templates at 200 pages.
- Auto-map columns to fields by normalised name, with a manual column picker per field.
- Before writing anything, produce a validation report:
  - unmapped fields and unused columns;
  - mapped columns that are missing;
  - unknown name-pattern tokens;
  - per-row problems: checkbox words, choice and radio values not among the options, and text longer than MaxLen.
- Exclude rows (individually, or all rows with problems).
- Preview the exact output of any row in the proof view, stepping through the rows.
- Output options:
  - one PDF per row, kept editable or flattened (burn-in, with a drawing fallback);
  - or one combined, flattened PDF, streamed to disk.
- File names come from a pattern (`{Column}`, `{row}`) and are sanitised and made unique. An existing file is never overwritten: a clash gets ` (2)`. Files go into a folder the user picks.
- Each output is reopened and checked before it is published.
- Async run with progress, cancellation between rows, a per-row result, Reveal in Finder, and a CSV log export.
- Added 2026-12-14 (mac-improve run, next version):
  - drop a PDF and/or CSV on the window;
  - keyboard commands for the trays and for jumping between rows with problems;
  - a stale-input guard (merge refuses if an input changed or disappeared after it was read) and Reload Inputs;
  - a readable, VoiceOver-labelled row slug in Dark Mode;
  - the interface in nine more languages (machine-drafted).
- Added 2026-12-17 (mac-improve run, next version):
  - Copy Row Values (⇧⌘C) for the row on the proof, with its problems;
  - find and filter in the Rows tray, which also follows the proof;
  - Insert Column for the file name pattern;
  - six more interface languages (zh-Hant, nl, pl, tr, sv, id; machine-drafted).

## Excluded scope
- XFA / dynamic forms.
- Running form JavaScript or recalculating calculated fields.
- Applying signatures.
- Numbers/Excel files directly (export CSV instead).
- Email delivery.
- Saved mapping presets.
- Choice export values that differ from display text.
- Hierarchical fields that share a partial name.
- OCR or creating fields on flat PDFs.

## Known PDFKit limitations (measured on macOS 27.2.1; see RELEASE-EVIDENCE.md)
- **Editable buttons:** in editable output, PDFKit saves radios and checkboxes whose on-state is not "Yes" in a way PDFKit (and so Preview) reopens as unticked. Form Merge therefore blocks editable output for those fields and asks for Flatten or unmapping. Checkboxes whose on-state is "Yes", text and choice fields round-trip.
- **Max length:** PDFKit silently truncates text at MaxLen. Validation blocks such rows instead.

## Acceptance tests
1. The validation brief's criterion still applies: the buyer's own form and a 50-row sheet produce 50 correct PDFs that open in Preview **and Acrobat** with fields filled and the chosen names. **Not yet run.** No buyer form and no Acrobat check yet.
2. Synthetic engine acceptance (`swift test`, FoundryMergeTests): 27 tests covering inspection, rejection, mapping, validation, per-row values, flatten, naming, no overwrite, cancellation, combined PDF, template hash and log.
3. Demo: `FOUNDRY_DEMO_OUTPUT=<folder> swift test --filter demoFormMerge` writes the synthetic template, a 20-row CSV, 20 flattened PDFs with a log, and one combined PDF.

## Stop conditions
- Buyers mostly need DOCX templates: Mergeform already serves them; stop.
- The job is rare (fewer than a few times a year): low pain; stop or bundle into a document toolkit later.
- Buyers' real forms are mostly XFA, or need editable radios/checkboxes that PDFKit cannot round-trip: reframe (another PDF writer) or stop.
- Fewer than 3 independent paid commitments: no further engineering beyond defect fixes (decision 0002).
