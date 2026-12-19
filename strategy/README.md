# Strategy and demand evidence

Mac Foundry builds professional Mac tools for the one-person economy. The doctrine is [STRATEGY.md](STRATEGY.md), v1.1, which governs this repo per [decision 0001](decisions/0001-adopt-strategy-v1-1.md). In one line: **discover proven demand, take payment, then build one product.**

| File | What it is |
|---|---|
| [STRATEGY.md](STRATEGY.md) | Operating doctrine: ICP, rubric, pricing, acquisition economics, 90-day plan |
| [Idea intake registry](../ideas/README.md) | Shared-format imported hypotheses; does not alter the scored research ledger or paid-evidence gate |
| [opportunities.json](opportunities.json) | Stage A research ledger: 30 niches with sourced competitors, prices, complaints and rubric scores |
| [evidence.json](evidence.json) | What actually happened: paid commitments and experiments. Only real events. |
| [LEDGER.md](LEDGER.md) | Generated report: ranking, shortlist and production gate per niche |
| [validation/](validation/README.md) | Stage C kit (interviews, demo, paid offer, landing brief) and briefs for the first three tests |
| [decisions/](decisions/) | Decisions that change direction, scope or pricing |

## Long-tail distribution

[Offline discovery standard](OFFLINE-DISCOVERY.md), [app inventory](discovery/portfolio.json), [discovery template](discovery/template.json) and [landing brief](discovery/LANDING-BRIEF.md) add search-led acquisition research without changing ledger scores, paid events or product gates. Run `python3 scripts/discovery.py`; for commercial release use `python3 scripts/discovery.py --release <App>`. Query seeds are hypotheses.

## Commands

```sh
python3 scripts/strategy.py check                    # validate ledgers; fails if LEDGER.md is stale
python3 scripts/strategy.py ledger --write           # regenerate LEDGER.md after editing JSON
python3 scripts/strategy.py economics --price 49.99 --cpc 0.80 --cvr 0.03
python3 -m unittest discover -s strategy/tests -v     # reproduces every table in STRATEGY.md §8–9
```

## Where we are (2026-12-07)

| Stage (§5.2) | State | Evidence |
|---|---|---|
| A. Discover 30 niches | Done (desk research) | [LEDGER.md](LEDGER.md): 30 niches, 196 cited URLs (163 resolved on 2026-12-07; 33 block automated checks and are marked) |
| B. Shortlist five | Done (desk scores only) | Bates binder 58; contract compare, font management, PDF mail merge, time-to-invoice tied at 52 |
| C. Validate three | **Next: founder action** | Briefs ready: [Bates binder](validation/bates-exhibit-binder.md), [contract compare](validation/document-compare.md), [PDF mail merge](validation/pdf-mail-merge.md) |
| D. Build one | Blocked by the gate | 0 of 3 paid commitments for any niche |

No niche passes the production gate, and none should: it needs ≥ 3 independent paid commitments, and we have 0. Desk scores sit in the 30s to 50s because willingness to pay is capped at 3 and distribution held at 1 until our own evidence exists. Those caps are the strategy working as intended, not a defect in the research.

## Scorecard (§12)

Each metric below is unmeasured until it has a period, a definition and a source. Never record zero for something not yet measured.

| Metric | Value |
|---|---|
| Paid Core buyers | 0 (none sold; nothing offered yet) |
| Paid commitments | 0 |
| Core contribution, CAC, conversion, refunds | not measured |
| Plus attach, churn, MRR | not applicable (no recurring service; §9 gate not met) |
| Founder hours on portfolio support | not measured |

## Next observable actions

These are founder actions. Agents prepare materials but never send offers or take payment.

1. Check Keyword Planner for the keyword phrases listed under the three briefed niches. Record bids and volumes as an `acquisition` experiment in `evidence.json`.
2. Walk the [Bates demo](validation/bates-exhibit-binder.md#demo) by hand in the built Legal Binder app. The engine is ready: exhibit stamps, index page and working bookmarks are tested, and the synthetic 12-exhibit set and expected binder generate with one command. A hand walkthrough of the app UI has not been done.
3. Hold 10–20 qualified conversations across the three niches using the [validation kit](validation/README.md). Make the paid founding offer in each one.
4. Publish the [Bates landing draft](validation/landing/bates/index.html) once its delivery date and checkout link are set, and send qualified prospects to it.
5. Record every commitment and every failed offer. Rerun `ledger --write`. The first niche with three independent paid commitments becomes the one product in launch development.
