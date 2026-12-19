# Redline — Product design contract

Inherits [Mac Foundry DESIGN.md](../../DESIGN.md) and [security contract](../../docs/SECURITY.md). This records the target and what the current build implements; it does not certify visual or accessibility review (none has been done).

## Identity

- **User, context and pressure:** a solo lawyer or contract manager with a counterparty's new draft and a deadline. Often one version is a PDF, the other Word. They must not miss a changed word in a payment, liability or termination clause.
- **Primary job, working object and output:** two versions of one contract → a marked-up galley and a redline PDF they can file or send.
- **Emotional promise:** exact, calm, accountable.
- **Working metaphor / archetype:** the proofreader's desk, a comparison bench (root §4). Two proof slips on the desk, the marked galley in front, numbered proof marks in the margin.
- **Signature interaction:** numbered margin notes tied to "[n]" proof marks in the galley. Selecting a note, or pressing ⌘] / ⌘[, scrolls the galley to that change and highlights it. The same numbers appear in the PDF body and its change list, so a reviewer can say "change 7" and everyone finds it.
- **Visual fingerprint:** paper-white galley on the under-page desk surface; serif reading text; proof marks and slip labels in galley ochre (#8A5A00 light / #E3B862 dark); red strikethrough (#B3261E light / #FF8A80 dark) and blue underline (#0B57D0 / #8AB4F8) reserved for the marks, deeper inks under Increase Contrast. Ratios computed in `DeskContrastTests` (≥ 4.5:1 on paper and highlighted paper; ≥ 7:1 for Increase Contrast inks); not measured on screen. Icon concept (not drawn): two offset sheets with one red strike and one blue double underline crossing them.
- **Anti-reference:** a diff tool for code (gutters, line numbers, green/red line bands), a dashboard of change statistics, a chatbot "summarise the changes" panel.
- **Competitors and references:** Word Compare (three-pane, Word only), Draftable (side-by-side, no Mac app), DocCompare (Mac, small). Transferable: Transmit's two adjacent contexts; Final Cut's domain-specific model.

## Workspace

- Default 1180 × 760; minimum 820 × 540. Top: two slips with a swap button. Centre: galley (min 460 pt). Right: margin notes (260–380 pt, resizable with HSplitView). Bottom: status line with counts, the quote option and the notice.

```
[ ORIGINAL  MSA v1.pdf  PDF ]  ⇄  [ REVISED  MSA v2.docx  Word ]
┌───────────────────────────────────────┬───────────────────┐
│ galley: … within [1] ~~thirty (30~~   │ Margin notes    4 │
│ _forty-five (45)_ days …              │ ① Replacement ¶4  │
│ [4] Moved from original ¶7 …          │ ② Deletion ¶6 …   │
└───────────────────────────────────────┴───────────────────┘
4 changes: 1 insertions, … · +14 / −9 words · [x] quotes equal
ⓘ Text comparison only. …
```

- Commands: File › Choose Original… (⌘O), Choose Revised… (⇧⌘O), Choose Both Versions… (⌥⌘O); View › Show All Changes / Insertions / Deletions / Replacements / Moves (⌘1–⌘5, also a picker in the Margin notes header; numbers never change and stepping stays within the shown kind); Edit › Find in Changes (⌘F, listed before the standard Find submenu; focuses the search field under the Margin notes header, Escape clears it); Compare › Compare (⌘R), Previous/Next Change (⌘[ / ⌘]), Swap Original and Revised, Export Redline PDF… (⌘E), Copy Change List (⇧⌘C), Copy Selected Change (⌥⌘C; also Copy Change in a margin note's shortcut menu, same text as that change's block in the list), Go to Change… (⌘L; a small sheet with one number field, Return goes, Escape cancels; a change hidden by the filter or search is revealed by resetting both), Export Change List as CSV… (⇧⌘E; every change, whatever is shown), Copy Shown Changes (⇧⌥⌘C; only while the list is narrowed; header says how many of how many and which filter/search). A filled slip's shortcut menu offers Show in Finder, Open in Default App and Remove File (none changes the file; Show in Finder is also a VoiceOver action). Toolbar mirrors Compare, previous/next and export, with help tags.
- Drag and drop has file-picker and menu equivalents. Two files dropped on either slip or the empty desk fill both slips, older modification date as Original, and the status line says so. Cancel is available while busy (Escape).

## States and trust

- First launch / empty: explains the job and accepted formats; Compare disabled until both slips are filled, and while both slips hold the same file (status line: "Both slips hold the same file…").
- Slips: each filled slip reads "Format · size · Modified <date>" (missing values left out). When the Original's modification date is later than the Revised's, a line under the slips says "The Original was modified after the Revised. Swap if that's wrong." with a Swap button (icon and words, not colour). It is a hint and never blocks Compare.
- Searching: Find in changes matches the deleted, inserted and moved text, ignoring case and accents, together with the kind filter; the header count and status line read "n of N shown"; no match shows "No changes contain “x”." with Clear Search. The query clears with the filter on any new file, swap, option change or Compare.
- Filtered: a kind with no changes shows "No deletions in this comparison." with Show All Changes; the filter resets to All on any new file, swap, option change or Compare.
- Busy: phase text and Cancel; a cancelled job publishes nothing.
- Error: alert with the engine's plain-language message (locked, scanned/needs OCR, unsupported, empty, too large). An export refused because a draft changed or went missing after Compare offers Compare Again beside OK. Unsupported drops are refused with a message in the status line.
- Stale: changing a file, swapping or toggling quote folding discards the result and selection. Export re-hashes both sources and refuses if either is missing or changed since Compare, and checks the rendered PDF opens with pages before the save panel.
- Result: identical text says "No differences were found in the compared text" and never implies formatting was checked. The notice is always visible.
- Ownership: files are read, hashed and released; nothing is written beside them. Export goes only where the user chooses. Documents never leave the Mac. Anonymous usage statistics (lifecycle events only) go to our own server; on by default, off in Settings ([docs/TELEMETRY.md](../../docs/TELEMETRY.md)). Sandbox: user-selected read-write, plus outgoing network used only for those statistics.

## Accessibility and performance

- Colour is never the only signal: strikethrough vs underline, "−" / "+" prefixes in notes, kind labels with symbols, and a PDF legend. Galley paragraphs speak "deleted: … inserted: …"; notes speak number, kind, location and text. Icon-only buttons have labels.
- Status line shows "Change n of N" while stepping; selecting a change and finishing a comparison post a VoiceOver announcement; with Reduce Motion the galley jumps without animation.
- Interface localized in fifteen languages (de, es, fr, it, ja, ko, pt-BR, vi, zh-Hans; zh-Hant, nl, pl, tr, sv, id added 2026-12-17; none native-reviewed). Exported PDFs, the export file name and shared-engine messages (cancel/failure status, file errors, format names) stay English.
- Not yet done: VoiceOver walkthrough, Full Keyboard Access, contrast measurement, Increase Contrast, dark-mode capture.
- Engine sanity: 20k words with 50 edits diffs in well under a second in a debug test run; not a measured benchmark on target hardware.

## Acceptance and validation

- [x] Signature workflow implemented with synthetic inputs (engine tests; app not exercised by hand).
- [ ] Primary and failure states tested in light/dark and at minimum window size.
- [ ] Keyboard, VoiceOver and accessibility inspection completed.
- [x] Export content checked by re-opening in PDFKit (same-stack check, not independent).
- [ ] Real screenshots, icon sources and design scorecard recorded.

## Decision log

- 2026-12-17: Find in changes narrows the margin notes and stepping only, like the kind filter; numbers, galley, change list and PDF keep every change. ⌘F goes to the Edit menu ahead of the system Find submenu (Billable's pattern). Slip dates are a hint (copied files and attachments can carry misleading dates), so the order line never blocks. Compare Again appears only for the source-changed/missing export refusals, matched against this comparison's own messages.

- 2026-12-16: The change-kind filter narrows the margin notes and stepping only; the galley, Copy Change List and PDF keep every change so numbers stay shared. Same file in both slips refuses Compare rather than reporting "no differences". Custom inks replace system red/blue for contrast; Increase Contrast uses separate deeper inks.

- 2026-12-12: Two-file drop orders by modification date (oldest = Original) rather than by name; wrong guesses are one Swap away and are announced in the status line. Export guard re-hashes sources (cost bounded by the 200 MB limit, cancellable).

- 2026-12-08: Redline in-app uses single underline (SwiftUI Text has no double underline); the PDF uses double underline. Both differ from strikethrough, so meaning holds without colour.
- 2026-12-08: Paragraph breaks are not reported as changes, to keep PDF ↔ Word comparisons quiet. Trade-off: a clause split into two paragraphs with identical words shows no change. Revisit if buyers object.
- 2026-12-19: Go to Change uses a sheet rather than a toolbar field so ⌘L is one keystroke from anywhere and the refusal text has room. The CSV writes every change, like the PDF, because a negotiation log must not silently lose rows to a forgotten filter; Copy Shown Changes is the narrowed path, and it labels itself. CSV cells that a spreadsheet would read as a formula (= + - @ tab CR) get a leading apostrophe.
