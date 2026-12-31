# The next $29.99 Mac app

The **sole candidate in validation** is a local Mac workflow for U.S. film, television, and streaming cue-sheet delivery. A production company may own the delivery; a producer, post supervisor, editor, music supervisor, or composer may prepare the sheet. The actual user and payer remain unverified. The internal project key is CueSheet; the App Store name is undecided.

The proposed price is **$29.99 one time** in the U.S. Mac App Store. The candidate scores **44/100** and has **0 of 3 paid commitments**. The production gate is not met. See the [candidate brief](cue-sheet.md), [2026-12-28 market check](2026-12-28.md), and [2026-12-17 decision log](2026-12-17.md).

The earlier photo delivery caption-check candidate is **closed**. Parergon's current Mac app imports per-file metadata from CSV, previews current and proposed values before writing, and exports the review plan. That gives a photographer a documented way to compare embedded fields with assigned values. The published U.S. offer is five edits a day free, then $4.99/month or $44.99/year. This removes the proposed standalone gap. Details and source links are in the [2026-12-17 decision log](2026-12-17.md). The old photo design and synthetic demo remain historical artifacts; they are not active scope.

## Build decision

On 2026-12-19 the founder chose to build CueSheet before it passes the production gate ([decision 0004](../../decisions/0004-build-cuesheet-before-gate.md)). The score is 44/100 and commitments stay 0 of 3; the app is not validated and is not submitted. Engineering happens under `Apps/CueSheet/`.

## Schedule

Resume this record on each weekday automation run. Add dated evidence, source URLs, the decision, checks, and the next action. Keep one candidate in validation.

## Path

1. Keep the cue-sheet job as a hypothesis until buyers confirm who prepares and pays for it.
2. Do not initiate buyer outreach, offers, or payments while the repository ban applies. If the founder supplies evidence from an already-permissioned test, record only real events in [evidence.json](../../evidence.json), using pseudonyms and private proof references.
3. Treat CueSheet as unvalidated until the normal production gate passes: score at least 70/100, three independent $29.99 commitments for the same job, a plausible channel, and acceptable operational risk. Decision 0004 permits engineering before that gate; it does not waive validation or release gates.
4. CueSheet is registered in `Apps/CueSheet/DISCOVERY.json`. Keep that record current and follow the native Mac design, security, external SSD, unit-test, UX-test, release, and QA requirements for each engineering increment.
5. Use the approved signed build and authorized App Store Connect access. Read current store state before retrying any write. Verify the public U.S. listing, price, version, and build before closing this automation.

The repo bars new outreach, offers, payments, ad spend, store submission, and deployment. Decision 0005 requires first-party anonymous telemetry in configured builds, on by default. No configured CueSheet build exists; unconfigured builds store and send no telemetry. Decision 0004 permits narrow CueSheet engineering increments before the buyer gate; the app remains unvalidated.

**Latest market check (2026-12-31):** [current U.S. prices, buyer jobs, source-labeled search signals, CI evidence, and decision](2026-12-31.md). CueARC is US$29.99 one time; Music Cue Manager has three free credits and no verified U.S. paid price; Cue Sheet Services gives one sheet free per company, then starts at US$40; CueDB PRO is US$17.99/month or US$179.88/year; PT Music Sheets is US$150 lifetime; Smart Cue Sheet remains invite-only. Semrush's U.S. Google estimates were last queried on 2026-12-29; Apple Ads Search Popularity is a separate 1–5 signal with no candidate value retrieved. CueSheet remains at 44/100 with **0 of 3** paid commitments. PR #155 (editable Library column, now also in the PDF) was merged on 2026-12-31 after its two failing column tests were fixed; the production gate remains closed.
