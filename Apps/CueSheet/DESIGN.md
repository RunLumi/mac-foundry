# CueSheet design

Inherits the [Mac Foundry design standard](../../DESIGN.md) and [security contract](../../docs/SECURITY.md). This is the target and the slice-1 implementation; runtime review on the real build is recorded in RELEASE-EVIDENCE.md, not assumed here.

## The spotting ledger

**Primary work object:** the cue list of one episode or film, read top to bottom in picture order. **Reference:** the composer's spotting notes and a music editor's printed cue sheet: a ruled ledger, timecode in fixed-width digits, credits stated once at the top. Principle adopted from Apple HIG (tables and inspectors) and from the music editor's paper form: the sheet is the interface; editing happens in place.

**Signature interaction: the share meter.** Credits sit above the ledger as a band. Composer shares and publisher shares each fill a horizontal meter that reads "100%" and turns to its settled state only when the shares add up exactly. The meter carries text (for example "Composers 90% of 100%"), never colour alone. Export stays available but the issue list names what is wrong.

**Second interaction: Next Issue (⌥⌘↓).** Moves selection to the next cue with a problem (missing out-time, overlap, duplicate number) so the composer can fix a 60-cue sheet without scanning.

## Window and layout

Default 1180 × 760 pt, minimum 880 × 560 pt.

```text
Import Markers   Frame rate [23.976 ▾]            Next Issue   Export CSV   Export PDF
Production [Harbor Lights]   Episode [104 "Low Tide"]           38 cues · 41:12 of music
──────────────────────────────────────────────────────────────────────────────────────
Composers  ███████████████ 100%   Publishers  ██████████░░░░ 75% of 100%   Edit Credits
──────────────────────────────────────────────────────────────────────────────────────
Cue    Title                 Usage   In            Out           Duration
1M1    Cold Open             BI      01:00:12:04   01:01:03:10   0:52
1M2    Docks                 VI      01:02:40:00   —             Needs out-time
──────────────────────────────────────────────────────────────────────────────────────
2 issues · Publisher shares add up to 75%. They must add up to 100%.
```

- **Ledger:** native SwiftUI `Table` with sortable-by-order rows; titles and usage editable in place; In/Out/Duration in monospaced digits, right-aligned.
- **Credits band:** two meters and an Edit Credits sheet listing parties (name, role, society, share %).
- **Status bar:** issue count and the first issue's sentence, so state is never colour-only.

## Visual language

| Role | Light | Dark |
|---|---|---|
| Ledger surface | `#F7F4EC` (score paper) | `#1E1D1A` |
| Ink | `#1F1D1A` | `#EFEBE2` |
| Secondary ink | `#575247` | `#B5AE9F` |
| Accent (oxblood, selection details, meters) | `#7A2E2E` | `#E39B8C` |
| Issue | system orange symbol + text | system orange symbol + text |

System font; 20 pt semibold production title; 13 pt rows; 11 pt column headings in small caps style via `.textCase(.uppercase)` and tracking. Timecode in `.monospacedDigit()`. Spacing on a 4 pt grid; 20 pt window gutters. Respect Reduce Motion (meters update without animation). Increase Contrast uses system label colours.

**Icon direction (not made yet):** a ruled sheet with a single timecode bracket. No placeholder art ships.

## States

| State | What the composer sees |
|---|---|
| Empty | "Import a marker file to start a cue sheet." with Import Markers and the accepted formats in one line. Drag and drop supported. |
| Imported with skips | The cues, plus "Skipped 3 rows that had no name or start time (lines 7, 12, 19)." |
| Issues | Rows with a warning symbol and a sentence; status bar count; Next Issue enabled. |
| Ready | "Ready to export: 38 cues, 41:12 of music." |
| Import error | Plain sentence naming what CueSheet accepts; previous sheet kept. |
| Export error | Save panel error sentence; the sheet is unchanged. |

## Keyboard path

⌘O Import Markers · ⇧⌘O Open Project · ⌘S Save Project · ⇧⌘S Save Project As · ⌘E Export CSV · ⇧⌘E Export PDF · ⌥⌘↓ Next Issue · ⌘K Edit Credits · ⌥⌘K Edit Credits for Selected Cue · arrows move in the ledger · Return edits the selected title.

## Implementation notes (slice 1, 2026-12-19)

- Column headings use the system table header style for now; the small-caps 11 pt treatment above is not applied yet.
- Exports use `NSSavePanel` with the suggested name "<Production> <Episode> Cue Sheet"; a failed write shows a sentence and leaves the sheet unchanged.
- The credits editor keeps an unparseable share as typed, names the expected format inline and disables Done until every share parses.
- Settings has one pane: "Share anonymous usage statistics" (decision 0005).
- None of this has been reviewed on screen yet; see RELEASE-EVIDENCE.md.

## Implementation notes (slice 2, saved projects, 2026-12-20)

- A project is a `.cuesheet` file: versioned JSON (`formatVersion` 1) holding the sheet and the imported marker text, so a frame-rate change after reopening still re-reads the markers. Decoding reads the version first; a newer version is refused with "Update CueSheet to open it", and a damaged file leaves the open sheet unchanged.
- The window title is the project name ("Untitled Cue Sheet" before the first save) with an "Edited" subtitle while the sheet differs from the last save or open.
- Open Project (menu, ⇧⌘O, or dropping a `.cuesheet` file) asks "Replace the current cue sheet?" when there are unsaved changes. Save writes atomically to the project's own file; Save As writes only the file chosen in the save panel. Marker files and exports are never overwritten.
- File > Open Recent lists up to 10 opened or saved projects by file name, newest first, with Clear Menu at the bottom (disabled when empty). Only security-scoped bookmarks are stored, and a missing file is dropped when it fails to open. Choosing an item follows the same unsaved-changes prompt as Open Project.
- The type is declared by extension only (no Info.plist type declaration), so Finder does not yet associate the file or show a document icon.
- Import Markers (toolbar, ⌘O, empty state or a dropped marker file) asks "Replace the edited cues?" when the cues differ from the last save or open; credits and header edits survive an import, so they alone never ask. Destructive button "Import and Replace", Cancel is the default.
- Quitting with unsaved changes asks "Save changes to “<project>” before quitting?" with Save (Save… for an untitled sheet, which opens the save panel), Don’t Save (⌘D) and Cancel (Esc). Quitting continues only after a successful save; a cancelled panel or a failed write keeps the app open with the sheet intact.
- Not yet: Open Recent, a Finder document icon. The two prompts have not been reviewed on screen (screen locked).

## Implementation notes (slice 5, per-cue credits, 2026-12-26)

- A cue with its own credits shows a person.2.fill symbol after its number, labelled "Custom credits" with a help tip. The state is never shown by colour alone.
- The per-cue editor reuses the sheet-level editor. Its heading names the cue number, and its subtitle says only this cue uses these credits. "Use Sheet Credits" removes the override and dismisses. Rows that start from the sheet credits get fresh IDs.

**Implementation update (mac-improve 20261230-1036):** In and Out timecodes are edited in place in the ledger (Return or focus loss commits; an unreadable entry reverts; an empty Out clears it). Unit-tested only; no on-screen review, UI test or accessibility audit ran. An Out earlier than In is not yet flagged.

**Implementation update (next-mac-app 20261231-0443):** The ledger has an editable Library column between Title and Usage (empty shows "Original score" as a prompt). Edits are undoable and saved in the project; the CSV already carried the field, and the PDF has a Library column too, taken from the width of Title, Composers and Publishers. Unit-tested only; no on-screen review, UI test or accessibility audit ran.
