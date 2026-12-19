# Issue Sheet

Status: engineering preview built by the daily idea job on 2026-12-09. Not released, not signed, no buyer interviews, no paid commitments. Research: [2026-12-09-issue-sheet.md](../../docs/research/daily-ideas/2026-12-09-issue-sheet.md).

**Job:** before a drawing set goes out, know exactly what changed since the last issue, then update the drawing issue sheet and produce the transmittal in one step.

- **Buyer and payer:** principals, project architects and practice managers in 1–20 person architecture and interior practices, especially on Archicad or Vectorworks on the Mac. They buy their own tools. Hypothesis, not interviewed.
- **Expensive recurring job:** every issue (often weekly during design and tender stages), someone types revision letters into an Excel issue sheet and writes a transmittal. The costly failures are a sheet that changed but kept its revision, a sheet re-issued at an older revision, and duplicate sheet numbers. These reach contractors.
- **Current alternatives:** Excel templates (free to $5); CAD-specific schedules and add-ins (Archicad Transmittal Sets; a paid Revit-only Drawing Register Exporter add-in); practice-management suites with register modules (subscription); cloud CDEs on larger jobs.
- **Wedge:** tool-agnostic (works from the exported files themselves), checks file *content* against what was issued before, and runs fully offline on the Mac.
- **Frequency and cost of failure:** per issue. A missed change can cost a contractor's rework; a false alarm costs a minute of review.
- **Price hypothesis:** free tier plus **$29.99 one-time Pro unlock** (differs from the portfolio's $9.99 lifetime-utility hypothesis; see research). Willingness to pay untested.

## Free tier (stated before work starts)

Free: every check, every export, unlimited sheets, **up to 3 issues per register**. Pro: unlimited issues. Safety checks and exports are identical in both. Registers and exports remain readable and exportable whatever the purchase state. **Not yet enforced:** StoreKit is not integrated (needs explicit authorization), so the current build has no limit and no purchase UI. It must not be submitted until that is added or the decision changes.

## Narrow MVP (implemented)

- One document per project (`.issuesheet`, versioned JSON), native document windows: autosave, versions, duplicate, undo.
- Drop or choose drawings (PDF, DWG, DXF, IFC, RVT, PLN, VWX; one folder level; up to 2,000 files). Files are read and SHA-256 fingerprinted, never written.
- Filename parsing: classic numbers (A-101, A101, S.201, A-501.2), ISO 19650 container names, revisions `-`, letters, numbers, stage codes P/T/C, written bare, bracketed or after "rev". Unreadable names are not guessed.
- Findings per file: New, Revised, Reissued; review — Changed without revision, Same file under a new revision, Revision scheme changed; blocking — Revision backwards, Duplicate in set, No number, No revision. Blocking must be fixed (type the value or remove the file); review findings must be accepted, and the accepted finding is written into the register. Editing a row clears its acceptance.
- Issue: commits a dated column with purpose and recipients (undoable).
- Export: issue sheet PDF (latest 12 issues, A4 landscape) and CSV (all issues, formula-safe), transmittal PDF per issue. PDFs are re-opened with PDFKit and checked for every sheet number before the save panel appears.

## Excluded scope

Title-block OCR, reading revision from inside PDFs, revision clouds/descriptions, distribution matrices with copy counts, emailing, cloud sync, CAD plug-ins, batch renaming, more than one folder level, merging or stamping PDFs.

## Known limits and risks

- Exporters that embed a timestamp make every re-export byte-different, so unchanged sheets would read "Changed without a new revision". Must be measured with real Archicad, Vectorworks and Revit exports; a visual/text comparison mode may be needed.
- Filename conventions vary by office; parsing accuracy on real sets is unmeasured.
- The unissued draft is session state: closing the window or a crash discards it (the files themselves are untouched and can be dropped again). The register is autosaved.

## Data lifecycle

Stored: the register document wherever the person saves it (project name, sheet numbers and titles, issue dates, purposes, recipients, filenames, sizes, SHA-256 fingerprints, accepted findings). Not stored: drawing contents, file paths or bookmarks. Exports are written only where the person chooses. No third-party analytics, crash reporting or accounts. Anonymous usage statistics (lifecycle events only) go to our own server; on by default, off in Settings ([docs/TELEMETRY.md](../../docs/TELEMETRY.md)). Temporary data: none written by the app; macOS may keep document versions and autosave copies.

## Acceptance tests and stop conditions

Acceptance: synthetic fixture workflow (`Fixtures/`, `FixtureWorkflowTests`) passes; a practice completes a real issue unassisted in under 5 minutes; zero missed content changes on real exports. Stop or reframe if fewer than 3 of 20 qualified practices would pay after the free tier, or if false "changed" findings exceed a few per issue on real exports and cannot be fixed.
