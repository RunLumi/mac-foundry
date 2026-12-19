# Daily idea — 2026-12-17: lead found (composer cue sheets), no build

Status: desk research by an automated session, not founder-reviewed. No buyer was interviewed and no payment was taken. Sources were retrieved on 2026-12-17 with web search. Forum threads are first-hand but several are years old; vendor pages show what the market charges, not how many people pay.

## Decision

**No app was scaffolded today.** One candidate, music cue sheets for media composers, is the strongest lead the daily job has found since 2026-12-14: it has first-hand complaint threads, not only competitor listings. It still has 0 paid commitments, and [AGENTS.md](../../../AGENTS.md) forbids scaffolding a product that has not passed the production gate in [strategy/LEDGER.md](../../../strategy/LEDGER.md). [Decision 0002](../../../strategy/decisions/0002-build-top-five-before-gate.md) allowed Stage C demos only for the five shortlisted niches, and the founder has not yet answered the question raised in the [2026-12-14](2026-12-14-draw.md) and [2026-12-16](2026-12-16-no-build.md) notes on whether daily builds continue under the gate. So this note records the lead and the tests that would earn it a build.

## Candidates considered

Excluded up front: the 23 apps in `Apps/` (including StageCue, which runs live cues, not paperwork), the 30 niches in the ledger, and earlier daily ideas and their rejects. Scores 1–5, higher is better.

| Candidate | Pain | Freq. | Pays $29.99 | Local | Differentiation | Total | Verdict |
|---|---:|---:|---:|---:|---:|---:|---|
| Music cue sheet from DAW markers (film, TV and game composers) | 4 | 3 | 3 | 5 | 3 | **18** | Lead. See below. |
| Master key system bitting charts (locksmiths) | 3 | 3 | 4 | 5 | 3 | 18 → 16 | Desktop tools are Windows-only ([SuperKey9, $299](https://slashdot.org/software/comparison/Perfect-Master-vs-SuperKey9/)) or a subscription ([Master Key Genie, $399 a year](https://apps.apple.com/sc/app/master-key-genie/id6826968898), an iPad app that also runs on Apple silicon Macs), but there is no evidence locksmiths work on Macs, and a wrong chart (cross-keying) is a physical-security failure. Down-weighted for Mac demand and consequence. |
| ADR cue sheets from Pro Tools markers (dialogue editors) | 3 | 3 | 3 | 5 | 2 | 16 | EdiCue (about $700) is the standard; only one 2013 thread of complaints found. Overlaps the lead's engine, so revisit only if the lead validates. |

## The lead: cue sheets from DAW markers

**Buyer.** An independent composer or music editor on a Mac who scores TV episodes, documentaries, games or indie films, and either writes the PRO cue sheet or hands the production a draft so the music gets registered and paid.

**Painful job.** Turning the cues in a final mix into a cue sheet: cue number, title, timecode in and out, duration (whole seconds), usage type, and writer and publisher shares, in the layout PROs and cue-sheet services accept. Today people export a marker or region list from Reaper, Logic, Cubase, Nuendo or Digital Performer, paste it into a spreadsheet, and fix timecode formats and durations by hand.

**Evidence of pain (first-hand, independent):**

1. [Gearspace, 2019](https://gearspace.com/threads/software-to-help-me-make-music-cue-sheets.1247355/): a Logic user facing 500–600 cues across 39 episodes; Logic's list editor will not copy SMPTE times. Ended up in Adobe Audition and CSV, "still quite a bit of work".
2. [VI-Control, 2020](https://vi-control.net/community/threads/cue-sheet-app-website-generator-recommendation.100526/): a composer exports Reaper regions into a Google Docs template for every film.
3. [Steinberg forum, 2018](https://forums.steinberg.net/t/how-to-export-a-cue-sheet-the-same-way-as-you-can-with-pro-tools/103695): Nuendo users asking for cue-sheet export since Nuendo 3; one needs total use per music file across many short TV items each day; another needed help with a spreadsheet formula for minutes and seconds.
4. [MOTUnation, 2018](https://www.motunation.com/forum/viewtopic.php?t=65856): a composer drafts cue sheets for the director so BMI registration actually happens; Digital Performer has no export for it.
5. [VI-Control, 2016](https://vi-control.net/community/threads/create-a-cue-sheet-from-cubases-marker-track.53838/): a composer wrote a free web script turning Cubase markers into an `.xls`, calling it "a boring 2 hour job" made into 20 seconds.

**What people pay today (vendor pages):**

- [CueDB](https://cuedb.com/pricing): cloud, $179.88 a year (PRO) for DAW import and PRO cue-sheet export; the free plan cannot export cue sheets. It exports [RapidCue and MusicForce Excel templates and rounds durations to whole seconds](https://support.cuedb.com/article/79-export-cue-sheet).
- [PT Music Sheets](https://www.petegates.com/pt-sheets): Mac, offline after activation, $150 lifetime, built around Pro Tools sessions.
- [CueChronicle](http://www.cuechronicle.com/Price.html): FileMaker-based, $349, Pro Tools focused.
- [Cue Tracker](https://www.cuetracker.com/): Mac, $99 in a 2009 thread; last listed version is a 2020 beta.

**Gap.** Nothing found that is one-time, Mac-native, fully offline with no account, and takes the marker exports of *every* major DAW (Logic, Cubase/Nuendo, Reaper, Digital Performer, Pro Tools session text) to a PRO-ready sheet. The paid tools are Pro Tools-centric, database-heavy or a subscription. That is the opening for a narrow $29.99 tool.

**Narrowest "wow".** Drop a marker CSV or Pro Tools session text on the window; cues appear on a reel-strip timeline with timecode-correct durations at the right frame rate; repeated uses of the same cue roll up; type writer and publisher shares once per cue (saved as a local preset); export the PRO template as `.xlsx` or CSV plus a PDF for the producer. Originals are never changed.

## Pricing

Follow [PRICING-MODEL.md](../../PRICING-MODEL.md): one binary, a free tier that completes the real job for one short project (for example up to 15 cues per sheet), and a Pro unlock. Record **$29.99 Pro unlock** as this app's hypothesis. That differs from the portfolio's current $9.99 hypothesis and sits well under the $99–$349 one-time and $180-a-year alternatives. Not tested.

## Risks and what would disprove it

- **Production does it.** Several posters say the production or music supervisor should file the sheet. Disproof: in 10 conversations with working composers, fewer than 4 write or draft their own cue sheets.
- **Free scripts are enough.** Disproof: composers shown a demo say a spreadsheet template or a free script does the job and will not pay $29.99.
- **Format churn.** PROs and services change templates; ASCAP's RapidCue template must be checked against the current download before any export is claimed as accepted.
- **Mac demand.** Most posters are on Mac DAWs (Logic, DP, Reaper on Mac), but this is not measured.
- **Stale evidence.** The threads are 2016–2020. Disproof: no current (2025–2026) thread or survey shows the pain.

## Next action (founder)

1. Decide whether daily builds continue under the gate (still open since 2026-12-14).
2. If this lead is worth pursuing: add it to `strategy/opportunities.json` as a Stage A niche, ask 10 composers (VI-Control, Gearspace, a composers' Discord) how they make cue sheets today, and collect 3 sample marker exports from different DAWs (synthetic or with consent) to test parsing before any code.
