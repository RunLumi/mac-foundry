# The next $29.99 Mac app

The **sole candidate in validation** is a local Mac workflow that turns DAW markers into a cue sheet for U.S. film and television composers. The internal project key is CueSheet; the App Store name is undecided.

The proposed price is **$29.99 one time** in the U.S. Mac App Store. The candidate scores **47/100** and has **0 of 3 paid commitments**. The production gate is not met. See the [candidate brief](cue-sheet.md), [2026-12-21 market check](2026-12-21.md), and [2026-12-17 decision log](2026-12-17.md).

The earlier photo delivery caption-check candidate is **closed**. Parergon's current Mac app imports per-file metadata from CSV, previews current and proposed values before writing, and exports the review plan. That gives a photographer a documented way to compare embedded fields with assigned values. The published U.S. offer is five edits a day free, then $4.99/month or $44.99/year. This removes the proposed standalone gap. Details and source links are in the [2026-12-17 decision log](2026-12-17.md). The old photo design and synthetic demo remain historical artifacts; they are not active scope.

## Build decision

On 2026-12-19 the founder chose to build CueSheet before it passes the production gate ([decision 0004](../../decisions/0004-build-cuesheet-before-gate.md)). The score stays 47/100 and commitments stay 0 of 3; the app is not validated and is not submitted. Engineering happens under `Apps/CueSheet/`.

## Schedule

Resume this record on each weekday automation run. Add dated evidence, source URLs, the decision, checks, and the next action. Keep one candidate in validation.

## Path

1. Keep the cue-sheet job as a hypothesis until buyers confirm who prepares and pays for it.
2. Do not initiate buyer outreach, offers, or payments while the repository ban applies. If the founder supplies evidence from an already-permissioned test, record only real events in [evidence.json](../../evidence.json), using pseudonyms and private proof references.
3. Treat CueSheet as unvalidated until the normal production gate passes: score at least 70/100, three independent $29.99 commitments for the same job, a plausible channel, and acceptable operational risk. Decision 0004 permits engineering before that gate; it does not waive validation or release gates.
4. CueSheet is registered in `Apps/CueSheet/DISCOVERY.json`. Keep that record current and follow the native Mac design, security, external SSD, unit-test, UX-test, release, and QA requirements for each engineering increment.
5. Use the approved signed build and authorized App Store Connect access. Read current store state before retrying any write. Verify the public U.S. listing, price, version, and build before closing this automation.

The repo bars new outreach, offers, payments, ad spend, store submission, and deployment. Decision 0005 requires first-party anonymous telemetry in configured builds, on by default. No configured CueSheet build exists; unconfigured builds store and send no telemetry. Decision 0004 permits narrow CueSheet engineering increments before the buyer gate; the app remains unvalidated.

**Latest market and build check (2026-12-22):** [current alternatives, source-labeled search signals, and fetched GitHub state](2026-12-22.md). CueARC lists US$29.99 once; Music Cue Manager offers three free credits and NZD credit packs, while its U.S. Mac App Store price remains unknown; Cue Sheet Services is from US$40 per sheet after the first free. Smart Cue Sheet now documents broad DAW, MIDI, QLab, and audio workflows, but remains invite-only beta with no public price. Semrush U.S. Google search estimates were last retrieved 2026-12-20; no Apple Ads Search Popularity value is available for this candidate. CueSheet stays at 47/100 with **0 of 3** paid commitments; the production gate remains closed. PR #130 merged at `d114750`; its docs checks passed, while main CI run #355 was retried after hosted-runner acquisition failed. See the dated CI follow-up for the retry result.
