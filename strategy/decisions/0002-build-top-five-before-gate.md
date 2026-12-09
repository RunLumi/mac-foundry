# 0002 — Build the top five shortlisted apps before the production gate

Date: 2026-12-08 · Decider: founder · Status: accepted

## Context

[Decision 0001](0001-adopt-strategy-v1-1.md) §A says no new app is scaffolded until a niche passes the production gate (score ≥ 70 and ≥ 3 independent paid commitments). On 2026-12-08 no niche passes it. [LEDGER.md](../LEDGER.md) shows 0 commitments. The founder directed the team to build the top five shortlisted apps anyway:

| Rank | Niche | Desk score | App |
|---|---|---|---|
| 1 | `bates-exhibit-binder` | 58 | Legal Binder (existing) |
| 2 | `document-compare` | 52 | Redline |
| 2 | `font-management` | 52 | Typecase |
| 2 | `pdf-mail-merge` | 52 | Form Merge |
| 2 | `time-to-invoice` | 52 | Billable |

## Decision

- Build a narrow, working, tested vertical slice of each of the five. Each one does the niche's core job end to end on synthetic data, with engine tests and a Debug app build.
- Treat these as Stage C demonstration builds, not launches. Each one serves its validation brief, so a prospect sees the outcome working before being asked to pay.
- The production gate still controls **launch**: release candidates, signing, store submission, paid acquisition and further feature scope. A niche that does not reach ≥ 3 independent paid commitments gets no further engineering beyond defect fixes.
- At most one product moves into active launch development at a time (0001 §A is unchanged).

## Consequences

- Engineering spends now on five products before demand evidence exists. This is the risk the strategy warns against (§6, §16). The founder has accepted it so that demos and paid founding offers rest on working software, not mock-ups.
- Builds never count as demand. [evidence.json](../evidence.json) records only money received or signed paid-beta orders.
- Each app's RELEASE-EVIDENCE.md stays honest. Engine tests and a Debug build pass no release gate on their own.
