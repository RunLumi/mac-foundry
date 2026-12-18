# Legal Binder design

Native resizable desktop window, standard controls, system typography, keyboard-friendly actions, explicit empty/progress/error states and clear review boundaries. Use native file dialogs. No webview, external fonts or hidden network calls. Product-specific accessibility and visual polish must be tested on actual hardware before release.

Primary workflow: Assemble a Bates-numbered exhibit PDF with bookmarks and sensitive-text review flags. No secure redaction claim.

Inherits the [Mac Foundry design standard](../../DESIGN.md) and [security contract](../../docs/SECURITY.md). The following defines the target experience; it does not certify current implementation.

## Product-specific direction — The Case Desk

**Character:** orderly, authoritative, discreet. **Promise:** assemble a predictable evidence packet without losing control over what it contains.

Primary object: the actual exhibit page and its place in an ordered case. Default 1200 × 780; compact 800 × 560. Leading exhibit navigator (250 pt) supports drag reorder and keyboard move commands. Center is a native PDF reading area. Trailing review ledger (300 pt) is contextual and collapsible. Separate binder assembly and experimental masking into visibly different workspaces. Use a persistent current-output status, never ambiguous unlabeled export icons.

**Signature interaction: page-linked review ledger.** Select a review item and jump to the exact exhibit/page, with disposition and scope visible. Keep a clear distinction between not scanned, text found, possible identifier, page reviewed and independently verified export. A regex finding is not a determination of sensitive data; absence of a flag is not assurance.

| Surface | Design target |
|---|---|
| Exhibit navigator | Sequence, title, page count, Bates span preview, selection and missing/locked source state |
| Evidence canvas | Page/zoom/search controls, clearly differentiated review marks, focus-safe editing |
| Review ledger | Finding type, source/page, disposition, review status, remaining items |
| Export plan | Exhibit order, numbering prefix/start/end, page counts, bookmarks, output type and losses/limits |
| Masking lab | Fixed source snapshot, page-linked masks, undo, explicit scope, image-only export; independently verify afterward |

Commands: Add Exhibits, Move Up/Down, Find, Next/Previous Finding, Export Plan, Show/Hide Review Ledger. All high-frequency commands discoverable from a menu. Drawing is not the sole path for masks; provide accessible numeric geometry or equivalent commands and test them. Do not reuse standard delete shortcuts to remove original files. Reorder, remove references and edit numbering are reversible; export must name the actual output.

**Identity:** stacked paper with a single indexed folio tab, ink-blue/stone accents (root palette). The App Store icon uses this indexed-exhibit motif; see [brand/ICON.md](brand/ICON.md). Use clear, restrained text, tabular numbers, and an unambiguous unredacted/experimental status. No faux legal stamps, gold seals, or claims of court approval.

**Acceptance:** synthetic multi-file cases with missing, duplicate, rotated, locked and scanned pages; expected order/Bates continuity/bookmarks; original hashes unchanged; cancellation and recovery; explicit unredacted export state; keyboard-only reordering and review. For masking, adversarial fixtures must test hidden objects, transforms, pixel coverage, original-text removal, metadata and independent reinspection. Do not ship secure-redaction claims until domain and security review. No real client evidence during preview testing.

**Implementation status (2026-12-08):** navigator, evidence canvas, page-linked review ledger and export plan are implemented (see RELEASE-EVIDENCE.md for what was and was not verified). A reviewed scan is bound to each source PDF's SHA-256; export uses private temporary snapshots that must match those hashes. Add/remove/reorder/review actions are blocked during a job. Index names are measured and Bates ranges wrap when needed. Not yet built: finding dispositions beyond reviewed/unreviewed (in-canvas search shipped 2026-12-18). Secure export still needs separate verification.

**Update (2026-12-14, mac-improve 20261214-1639):**
- Keyboard review: Binder ▸ Mark Reviewed / Mark Not Reviewed (⌘↩) and Mark Reviewed and Show Next (⇧⌘↩). They act only on the finding of the page on screen.
- Undo/Redo for reorder and Remove from Binder. Undoing a removal clears every scan, so a rescan is required.
- VoiceOver reads each exhibit row as one sentence, with Move Up/Down/Remove actions. Finding rows state their review state in words, and a visible "Reviewed" caption is shown.
- After saving, the export plan shows a persistent read-back line (byte comparison with the built binder, page and bookmark counts) with Show in Finder. It never claims verification or redaction.
- The UI is localized in de, es, fr, it, ja, ko, pt-BR, vi and zh-Hans; translations are not native-reviewed.

Keyboard-only review has unit tests and menu commands; a keyboard-only walkthrough is still not done.

**Update (2026-12-18, mac-improve 20261218-0438):**
- Find in exhibit: Edit ▸ Find… (⌘F) opens a find bar under the canvas; Return or ⌘G goes to the next match and ⇧⌘G to the previous, wrapping. Every match is highlighted with PDFKit's own selection highlight and the bar states "2 of 7 · page 4" or "No matches" in words. Escape or Done closes it and clears the highlights. Results clear when another exhibit is selected. The PDF view and the search share one loaded document so the highlights belong to the page on screen.
- Go to Bates Number (Binder ▸ ⌘L, after scanning): a small sheet takes "SMITH000123", "smith123" or "123", shows the planned span, and opens that exhibit and page. Input outside the plan is answered in words with the span.
- In place: the canvas footer adds the Bates number of the page on screen ("Page 3 of 5 · SMITH000012"); each navigator row shows "N to review" (secondary text with an orange magnifier icon, never colour alone) and VoiceOver appends it to the row sentence.
- Export Review Log… (ledger, after a scan with findings): a CSV with one row per finding (position, label, file, page, kind, reviewed / not reviewed). Its first line says a flag is a review aid, not a determination, and the binder is not redacted. Cells are RFC 4180 quoted and leading =, +, -, @ are neutralised. Written only through the save panel.
- UI in 15 languages plus English: zh-Hant, nl, pl, tr, sv and id added (machine-drafted, not native-reviewed).

Not yet verified on screen: find bar layout at 800 × 560, sheet focus, keyboard-only walkthrough, VoiceOver.

