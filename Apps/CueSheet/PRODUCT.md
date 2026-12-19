# CueSheet

Status: engineering preview built before the production gate by founder decision ([0004](../../strategy/decisions/0004-build-cuesheet-before-gate.md)). Not validated, not released, not submitted. Desk score 47/100, 0 of 3 paid commitments ([brief](../../strategy/validation/next-mac-app/cue-sheet.md)).

Internal project key: CueSheet. The App Store name is not selected.

**Buyer hypothesis:** an independent U.S. film or television composer or music editor on a Mac who prepares the music cue sheet for a production company or rights registration.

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

Not in this slice: per-cue credits, source/library music, saved projects, other DAW formats (Cubase XML, Logic, MIDI), recipient-specific templates. No PRO, ASCAP, BMI, SESAC or production-company acceptance is claimed or tested.

## Privacy

Local only. No network, account, analytics or telemetry. Sandbox with user-selected file access only.

## Stop conditions

See decision 0004: fewer than four of ten qualified composers prepare cue sheets themselves, fewer than three paid $29.99 orders, or a competitor already offering the same local U.S. workflow at equal or lower total cost.
