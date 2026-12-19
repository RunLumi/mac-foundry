# 0004 — Build CueSheet before the production gate

Date: 2026-12-19 · Decider: founder · Status: accepted

## Context

CueSheet is the sole candidate in [next-mac-app validation](../validation/next-mac-app/README.md): turn DAW markers into a U.S. film and television music cue sheet ([brief](../validation/next-mac-app/cue-sheet.md)). It does not pass the production gate in [LEDGER.md](../LEDGER.md):

- Desk score **47/100**, confidence low (gate: ≥ 70).
- Paid commitments **0 of 3**.
- No plausible acquisition channel recorded.

CLAUDE.md "demand before invention" and [decision 0001](0001-adopt-strategy-v1-1.md) bar scaffolding an unvalidated product. On 2026-12-19 the founder chose to build CueSheet anyway, through the `mac-foundry-app-improve` scheduled cycle, which now builds the next Mac app before store-app improvements.

## Decision

- Build CueSheet as a native Mac app under `Apps/CueSheet/`, one narrow vertical slice per run, under every other repo rule: root DESIGN.md, docs/SECURITY.md, Swift 6 strict concurrency, SwiftUI first, no new dependencies, no entitlements beyond user-selected files, no network, telemetry or accounts, synthetic fixtures only, originals never overwritten, unit tests with coverage, builds on `/Volumes/SSD`.
- This override applies to this one candidate only. Every other candidate still needs the gate.
- The evidence does not change: score stays 47/100, commitments stay 0 of 3, LEDGER and evidence.json are untouched. CueSheet is never described as validated.
- No App Store record, bundle registration, price, submission, outreach, offer, payment, ad spend or public deployment. Those stay with the founder.
- No claim of ASCAP, BMI, SESAC, PRO or production-company acceptance, compliance or accuracy.

## Stop conditions (from the brief)

Stop or reframe engineering when any of these is observed:

- After a founder-authorized test with 10 qualified U.S. Mac composers, fewer than four personally prepare or draft cue sheets.
- Fewer than three independent buyers place a paid $29.99 order for this job.
- A current competing product already supplies the same local U.S. workflow at an equal or lower total cost (watch Music Cue Manager's U.S. price and CueARC's import support; see the [2026-12-19 market check](../validation/next-mac-app/2026-12-19.md)).

## Consequences

- Engineering spends before demand evidence exists, the risk STRATEGY.md §6 and §16 warn against. The founder accepts it so that buyer conversations can use working software.
- Builds never count as demand.
- The app's RELEASE-EVIDENCE.md stays honest: unit tests and a Debug or Release build pass no release gate on their own.
