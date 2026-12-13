# Parity — Product design contract

Inherits [Mac Foundry DESIGN.md](../../DESIGN.md) and [security contract](../../docs/SECURITY.md).

## Identity
- **User, context and pressure:** a freelance translator with a delivery due in an hour, several bilingual files open in a CAT tool, and an agency that expects a clean QA report. They know exactly what a tag and a segment are; they want the real errors, fast, and no lecture.
- **Primary job, working object and valuable output:** the working object is the flagged segment pair, source over target, as the client will read it. The output is a delivery verdict (errors to fix, things to check, ready) and a report they can attach.
- **Emotional promise:** nothing slips through; quiet and exact.
- **Working metaphor / desktop archetype:** the proofreader's galley. Only the segments that need a mark appear, source over target on a language rail, with the offending number, tag or address marked in place, as a proofreader circles it. The checks column on the left is the proofreader's checklist, every check listed with its count or a tick. The verdict sits along the bottom like the stamp on a proof.
- **Signature interaction: clear the galley.** ⌘] and ⌘[ walk the findings; ⌘K (or Space in the list) marks the current one "Not an error" and moves on, undoable with ⌘Z; ⌘R re-reads the files after fixes in the CAT tool and keeps the marks. The verdict changes from "4 errors to fix" to "Ready to deliver" as the galley clears. This replaces scrolling an Xbench result grid and switching to Excel to annotate false positives.
- **Icon:** an ultramarine tile with two paper galley strips, source over target; matching words are tied by pale proof lines, and the one that does not match is circled in red. Accent: proofreader's blue pencil, ultramarine (#2446B0 light, #8EA8F7 dark); prominent buttons use #3557C9 in dark mode so white labels keep contrast. Status colours are semantic and always come with a symbol and words.
- **Anti-reference:** not an Xbench-style spreadsheet grid of every segment, not a CAT editor, not a dashboard of charts.
- **Competitors and references (2026-12-13):** ApSIC Xbench (Windows; grid of results by check, list of key terms), Okapi CheckMate (Java; issue list with source/target panes), Xcode's issue navigator (checklist with counts, jump to issue). Transferable lessons: group by check with counts (Xbench), keep source and target together for each issue (CheckMate), make the issue list keyboard-navigable and filterable (Xcode).

## Workspace
- **Sizes:** default 1120 × 740, minimum 780 × 480. Native NavigationSplitView: Checks column (220–320 pt) and the Proof sheet (min 460 pt); the verdict bar is fixed under the sheet.
- **Primary flow:** drop files or Add Files… (⌘O); optionally Choose Glossary… (⇧⌘G) or drop a .csv/.tsv; read the verdict; walk findings (⌘] ⌘[); mark false alarms (⌘K / Space); fix in the CAT tool; Check Again (⌘R); Export QA Report… (⌘E) or Export Findings as CSV… (⌥⌘E).

```
┌ Checks ────────────────┬ brochure.en-de.xlf and 1 more        [+] [Glossary▾] [↻] [Export▾] ┐
│ All Open Findings   12 │ 📄 brochure.en-de.xlf  en-US → de-DE · 13 segments                  │
│ ERRORS                 │ ✕ Numbers  Segment 2                               Not an Error     │
│ ✕ Untranslated       1 │   EN  Order [1,250] units by 30 June.                               │
│ # Numbers            2 │   DE  Bestellen Sie [1.205] Einheiten bis 30. Juni.                 │
│ </> Tags             1 │   1,250 is in the source but not the target; 1.205 is only in …    │
│ CHECK                  │ ✕ Tags  Segment 3 …                                                 │
│ Terminology  No glossary│                                                                    │
│ STYLE …                ├────────────────────────────────────────────────────────────────────┤
│ REVIEWED Not an Error 0│ ✕ 5 errors to fix · 15 segments · 2 files · 5 to check   [Export QA Report…] │
└────────────────────────┴────────────────────────────────────────────────────────────────────┘
```

- **Secondary windows:** none. New Proof Window (⌘N) opens another job; each window has its own files and marks.
- **Commands:** File: New Proof Window ⌘N, Add Files… ⌘O, Choose Glossary… ⇧⌘G, Remove Glossary, Export QA Report… ⌘E, Export Findings as CSV… ⌥⌘E. Finding: Check Again ⌘R, Next Finding ⌘], Previous Finding ⌘[, Mark as Not an Error ⌘K, Copy Segment ID ⇧⌘C (to search for it in the CAT tool). Help: Open Sample Project.
- **Drag/drop, undo, cancellation:** drop XLIFF files to add them (a file with the same name replaces the earlier one) and a .csv/.tsv/.txt to set the glossary. Marks are undoable. Checking runs off the main thread; each new check cancels the previous one, reading and checking poll for cancellation, and Cancel appears in the verdict bar while a check runs.

## States and trust
- **First launch / empty:** a dashed drop target, "Drop bilingual files to proof them", the supported formats and checks, Add Files… (default button) and Open Sample Project, and "Checked on this Mac. Files are read, never changed or uploaded."
- **Checking:** the previous findings stay visible; the verdict bar shows a spinner, "Checking…" and Cancel.
- **Findings:** errors (red ✕), checks (orange ⚠), style (grey Aa); marks highlighted in the severity colour with an underline, so colour is never the only signal. Tags show as quiet ⟨id⟩ placeholders.
- **Ready:** green seal + "Ready to deliver"; every check in the column shows a tick, except Terminology, which says "No glossary" when none is loaded (never a tick for a check that did not run).
- **Partial failure:** a file that cannot be read is named in an alert with the reason in plain words and what to do; it is removed from the window and the other files are still checked. Non-XLIFF extensions are refused before reading.
- **Export failure:** if the PDF read-back does not find the summary and every finding, nothing is saved and the alert says so.
- **What is not checked** (stated in the report): meaning, grammar, spelling, style guides, legal adequacy.
- **Source ownership:** files are only read; exports are new files.

## Accessibility and performance
- Native List, NavigationSplitView and toolbar controls. Each finding row is one combined accessibility element with a custom action "Mark as not an error" / "Restore"; each check row reads "Numbers, 2 open" or "Terminology, not checked: no glossary". Severity symbols carry labels.
- Keyboard path: ⌘O (open panel), ⌘], ⌘K, ⌘Z, ⌘R, ⌘E. `ProofKeyboardTests` (XCUITest) drives ⌘] ⌘K ⌘Z on the sample; it runs on CI, not locally (keystroke-injection rule while the owner uses the Mac).
- Contrast: text on system backgrounds; highlights are a 22% tint plus underline; prominent button fill darkened in dark mode. Not yet measured with `scripts/measure_contrast.swift`.
- Budget (measured in a Debug unit test on Mac mini M4): 20,000 segments read and checked well inside the 20 s test bound. Caps: 64 MB per file, 200,000 segments, 40 M characters; glossary 2 MB / 20,000 terms.

## Acceptance and validation
- [x] Signature workflow demonstrated with synthetic inputs (unit tests and the sample project; keyboard XCUITest written for CI).
- [x] Empty, findings, filtered with a mark, ready, error alert, light/dark, default (1120×740) and minimum (780×480) inspected by eye from Debug self-snapshots (`DesignAssets/`). Fixed from that inspection: dark-mode export button contrast, truncated check names, a too-wide language rail, parser jargon in the damaged-file alert, row clipping at minimum size, and a tick shown for Terminology when no glossary was loaded.
- [ ] Keyboard-only, VoiceOver and accessibility audit on a running build (CI runs the shared audit; not observed locally).
- [x] Export read-back: the PDF is re-opened with PDFKit and checked for the summary and every finding before it is saved.
- [ ] Real client files from translators (none yet).
- [ ] Design scorecard by a human reviewer.

## Decision log
- 2026-12-13: Show only flagged segments, not every segment. Reason: the job is clearing problems; a full grid is what the CAT tool already shows.
- 2026-12-13: Never edit XLIFF. Reason: CAT tools own the file (locks, statuses, proprietary attributes); a round-trip writer is a large, high-risk scope. The translator fixes in the CAT tool and presses ⌘R.
- 2026-12-13: Numbers compare by digits only, so any locale's grouping and decimal marks match (1,250 = 1.250 = 1 250). Accepted risk: 1,5 and 15 compare equal; spelled-out numbers are flagged (mark "Not an error").
- 2026-12-13: Tags compare as a multiset of kind + id; order may change (word order differs between languages).
- 2026-12-13: Glossary source terms match whole words, target terms match as case- and accent-insensitive substrings, so German compounds (Akku → Akkulaufzeit) pass.
- 2026-12-13: Marks live with the window and are not saved. Reason: no project file in v1; the exported report keeps the record.
- 2026-12-13 (taste pass): accent moved from indigo/lavender to ultramarine blue. Reason: the taste skill rejects violet and lavender as an accent; blue also reads as the proofreader's pencil. Kept distinct from Issue Sheet's steel blue by saturation and the galley-strip icon.
- 2026-12-13 (CI audit): toolbar items are plain buttons (Add Files, Glossary, Check Again, Export QA Report); toolbar menus were reported as undescribed menu buttons by the accessibility audit. CSV export and Remove Glossary are in the File menu. The screenshots in `DesignAssets/` predate this change (they show the Glossary and Export menus); a recapture at 11:45 came back blank (display asleep or locked), so they were kept.
- 2026-12-13 (review): only the unit's own source and target are read (never `alt-trans` TM/MT matches); annotation `mrk` elements (comments, terms) are transparent text, not tags; `translate="no"` on a file or group locks its units; a target without segment marks is compared with the whole unit; files with entity declarations are refused; every finding id includes the segment's position.
