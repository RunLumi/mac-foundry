# Issue Sheet — Product design contract

Inherits [Mac Foundry DESIGN.md](../../DESIGN.md) and [security contract](../../docs/SECURITY.md).

## Identity
- **User, context and pressure:** an architect on issue day, often late, sending a set to a planner, client or contractor. They need confidence that what goes out matches what the register says.
- **Primary job, object and output:** the project's drawing issue sheet. Output: a new dated column, a transmittal PDF and an updated issue sheet PDF/CSV.
- **Emotional promise:** exact, calm, unhurried.
- **Working metaphor / archetype:** the paper office issue sheet (sheets down, issues across, revision letters in cells); a Library/document workbench hybrid.
- **Signature interaction:** drop the set on the sheet and the *next issue* appears as a live column on the right, each cell showing the proposed revision with a symbol and a word (Revised, Reissued, Changed, No revision…). Fix or accept in the inspector, then ⌘↩ inks the column into the register. It turns a typing chore into a check.
- **Icon, accent and motif:** a ruled sheet with the rightmost column inked in drafting-ink blue (#1F4E79 light / #8DB8E8 dark). The same motif is the empty-state glyph.
- **Anti-reference:** not a document-management dashboard, not a file browser with tags, not a sidebar + cards template.
- **References:** Numbers/Excel issue-sheet templates (the paper form being replaced); Transmit (adjacent panes with distinct jobs); Finder tables (native selection, columns).

## Workspace
- Default 1180×740, minimum 820×520. Native `Table` fills the window; trailing inspector 280–420 (default 320), toggled with ⌥⌘I. At the minimum size the table keeps Sheet, Title, latest issue and Next issue visible; the inspector can be hidden.
- Flow: name project → drop or ⇧⌘O → review findings (worst first is selected) → fix (type number/revision, Remove from Set) or Accept → set date, purpose, recipients → ⌘↩ Issue → Export Transmittal.
- Wireframe:
  ```
  [Project name]                              [Add] [Export ▾] [Inspector]
  Sheet | Title              | 18 Nov · Comment | Next issue  || Next issue: 6 drawings · 2 to fix…
  A-101 | Ground Floor Plan  |        A         | ⬆ B Revised ||  Date / Purpose / To
  A-103 | Roof Plan          |        A         | ⚠ A Changed ||  [Discard]          [Issue 6]
  —     | Site photo.pdf     |                  | ✕ ? No number|| Selected: finding, fix, history
  ```
- Windows: one per register document (DocumentGroup); multiple projects side by side. Restoration by the system.
- Menus: File ▸ Export Issue Sheet PDF (⌘E), CSV (⌥⌘E), Latest Transmittal (⇧⌘E); Issue ▸ Add Drawings (⇧⌘O), Issue Drawings (⌘↩), Discard Next Issue; View ▸ Show or Hide Inspector (⌥⌘I); Help ▸ Open Sample Register. Commands disable (not hide) when unavailable.
- Drag and drop: files or a folder anywhere on the window; a dashed ink outline shows the drop target. Alternative: Add Drawings panel. Undo: issuing, renaming project and sheet titles. Cancellation: Cancel (Esc) while reading.

## States and trust
- First launch / empty: one action (Add Drawings), project name field, statement that files are only read.
- Reading: compact status capsule with Cancel; indeterminate (no fabricated percentage).
- Ready with findings: counts line ("6 drawings · 2 to fix · 1 to review · 3 ready"), the Issue button disabled with the reason in words.
- Review: accepted findings are written into the register entry ("Accepted: Changed without a new revision (A)").
- Stale: editing a row re-checks it and clears its acceptance; an undo of the register re-checks the draft.
- Error: plain alerts naming the files ("None of those files are drawings…"); unreadable files listed under "files not listed".
- Export: PDF verified by re-reading before saving; on failure, the PDF is not offered and CSV is suggested.
- Recovery: the register autosaves; the unissued draft is not persisted (stated in PRODUCT.md).
- Not checked: drawing contents beyond byte identity, title blocks, revision clouds.

## Accessibility and performance
- Native Table gives keyboard row navigation and VoiceOver rows; draft cells expose one label ("Next issue revision B. Revised from A"). Status always has symbol + word. Inspector fields are labelled.
- Hashing streams 1 MB chunks (bounded memory; 48 MB test). File limit 2,000 per drop. Table is not lazily virtualised for columns; target register size 500 sheets × 50 issues — unmeasured.
- Light/dark verified in Debug snapshots; Increase Contrast, VoiceOver and Full Keyboard Access not yet audited.

## Acceptance and validation
- [x] Signature workflow demonstrated with synthetic inputs (Debug snapshots in `DesignAssets/`, `FixtureWorkflowTests`).
- [x] Primary states captured in light and dark; minimum size 820×520 captured in light.
- [ ] Keyboard-only run, VoiceOver and Accessibility Inspector audit.
- [x] Export correctness: PDFs re-read with PDFKit in tests; CSV quoting tested. [ ] Opened in Excel/Numbers by a human.
- [ ] Real practice exports (false "changed" rate).
- [x] Icon source in `scripts/make_app_icons.swift`; screenshots in `screenshots/`.

## Decision log
- 2026-12-09: DocumentGroup (one register per project) over a single-window library — registers are project files people keep with the project. Draft kept in memory only, to avoid half-issued state on disk.
- 2026-12-09: native `Table` with dynamic issue columns over a custom grid — accessibility and keyboard for free; cost: first columns do not stay pinned when scrolling horizontally.
- 2026-12-09: content fingerprint (SHA-256) rather than visual diff — exact and fast; risk of false "changed" with timestamped exports recorded as the top validation question.
