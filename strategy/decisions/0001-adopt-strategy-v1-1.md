# 0001 — Adopt strategy v1.1 as the operating doctrine

Date: 2026-12-07 · Decider: founder · Status: see each section

## Context

[STRATEGY.md](../STRATEGY.md) v1.1 sets Mac Foundry's direction for 2027–2029: professional Mac tools for independent professionals and boutique agencies, demand before invention, profitable first purchase, one product in launch development at a time.

The repository grew before that doctrine existed. On `main` (e6f34b7) it holds 15 apps: four professional engineering previews, ten $9.99 consumer utilities driven by a long-horizon completion prompt, and a reference app. None has a paying customer, a validated channel or passed release gates. The repo had no opportunity ledger, rubric, evidence ledger or unit-economics model.

Three conflicts with the doctrine:

1. **Price.** At $9.99 the first purchase contributes about $7.24. At the strategy's illustrative $0.60 CPC and 4% conversion, each bought customer loses about $7.76 (§8). The consumer track can only grow organically, and it targets the segment the strategy ranks *low* (general consumers, §4).
2. **Scope.** [MASTER-PROMPT.md](../../docs/execution/MASTER-PROMPT.md) says "finish all ten products". The strategy says "do not launch unrelated applications simply because they are inexpensive to build with AI" (§6), "keep only one new product in active launch development" (§11), and "the next priority is not … launching multiple applications" (§16).
3. **Pricing model.** The four professional briefs assumed $39–49/month. The strategy's default is paymium: a permanent Core purchase, and a subscription only for genuinely recurring service (§7, §9).

## Decision

### A. Accepted (restates the doctrine)

- STRATEGY.md is the governing document for product, pricing and distribution choices in this repo. Where older docs disagree, STRATEGY.md wins.
- No new app is scaffolded until a niche passes the production gate in [LEDGER.md](../LEDGER.md): score ≥ 70, ≥ 3 independent paid commitments for the same job, a plausible channel, and no stop condition.
- At most one product is in active launch development at any time.
- Demand evidence lives in [evidence.json](../evidence.json) and only counts if it is real: money received or a signed paid-beta order. Research, compliments, waitlists and builds never count.
- Professional brief prices are restated as one-time Core hypotheses. Recurring pricing waits for the subscription launch gate (§9).

### B. Proposed — founder to confirm

- **Park the ten-utility completion loop.** Finish or close the already-open PRs (#5 and the local `codex/*` worktrees) on their merits. Do not open new utility feature work. Keep the ten apps as reusable engineering IP. Their engines (ZIP, image byte-budget, OCR, transcription, media passthrough) may be reused for a professional niche once it is shortlisted.
- **Reuse existing previews as Stage C demonstrations** only where they match a shortlisted niche, for example Legal Binder for `bates-exhibit-binder` and Print Preflight for `print-preflight`. A demo shows the outcome with synthetic files. It is not a launch.
- **Private Scribe and Stage Cue** sit outside the initial wedge (clinical consent and live-event hardware risk). Park them unless the ledger ranks their niche highly.

Until the founder confirms B, agents must not delete, close or rewrite another worker's branches. They should still avoid starting new utility scope.

## Consequences

- Engineering effort shifts from feature completion to Stage A–C: ledger, shortlist, demonstrations, paid offers.
- The first meaningful milestone becomes three independent customers paying for the same outcome, not an app count.
- Release gates, design and security contracts are unchanged and still apply to whichever product is built.

## Reversal

Revisit at the Day-90 gate (§13), or earlier if paid validation shows a utility outperforming every professional niche at comparable effort. The strategy allows a change of direction when evidence supports it (§14).
