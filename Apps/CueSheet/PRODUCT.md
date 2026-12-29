# CueSheet

Status: engineering preview built before the production gate by founder decision ([0004](../../strategy/decisions/0004-build-cuesheet-before-gate.md)). Not validated, not released, not submitted. Desk score 44/100, 0 of 3 paid commitments ([brief](../../strategy/validation/next-mac-app/cue-sheet.md)).

Internal project key: CueSheet. The App Store name is not selected.

**Buyer and payer hypothesis:** a U.S. production company usually owns delivery; preparation may land on a producer, post supervisor, editor, music supervisor, or composer. The actual Mac user and payer are unknown; this comes from one vendor description, not a representative study.

**Job:** turn DAW markers into a cue sheet (cue number, title, usage, in and out timecode, duration, composers and publishers with society and share) and export a spreadsheet or PDF without uploading session files.

**Offer hypothesis:** $29.99 one time on the U.S. Mac App Store (strategy §7). No buyer has accepted it.

## Implemented scope (slice 1, 2026-12-19)

- Import a marker file: CSV/TSV with Name and Start plus End or Length (for example a Reaper region export), or the marker section of a Pro Tools "Export Session Info as Text" file. Point markers end where the next marker starts.
- Frame rates 23.976, 24, 25, 29.97, 29.97 drop-frame and 30.
- Cue numbers such as `1M1` are split from titles.
- Project-level credits: composers and publishers with society and share, applied to every cue.
- Per-cue usage code (BI, BV, VI, VV, MT, ET, LO) and editable titles.
- Checks before export: missing or reversed out-times, overlapping cues, missing titles, duplicate numbers, composer and publisher shares that do not add up to 100%.
- Export CSV and PDF to a new file chosen in the save panel. The marker file is only read.

Saved projects arrived in slice 2 (2026-12-20): `.cuesheet` files that keep the sheet and its marker text, with Open (⇧⌘O), Save (⌘S) and Save As (⇧⌘S). Slice 4 (2026-12-26) added per-cue credit overrides in the engine, validation, CSV and PDF and the project file (format 2). Slice 5 (2026-12-26) added the per-cue credits editor: "Edit Credits for This Cue…" on a ledger row's context menu, Edit Credits for Selected Cue (⌥⌘K), "Reset to Sheet Credits", "Use Sheet Credits" in the editor, and a "Custom credits" marker on cues that have their own credits. Slice 10 made cue numbers editable in place in the ledger, like titles, with the same undo and saved-project behaviour. Not yet built: source/library music, other DAW formats (Cubase XML, Logic, MIDI), recipient-specific templates. No PRO, ASCAP, BMI, SESAC or production-company acceptance is claimed or tested.

## Privacy

Marker files, cue sheets and exports stay on the Mac; nothing is uploaded and there is no account. Like every Mac Foundry app (decision 0005), it includes first-party anonymous usage statistics (lifecycle events only: first open, session start and end, active day), on by default with a switch in Settings, so the app target carries `com.apple.security.network.client`. A build without telemetry configuration stores and sends nothing; no configured build of CueSheet has been made. Never sent: file names, cue titles, credits or any sheet content.

## Stop conditions

See decision 0004: fewer than four of ten qualified composers prepare cue sheets themselves, fewer than three paid $29.99 orders, or a competitor already offering the same local U.S. workflow at equal or lower total cost.
