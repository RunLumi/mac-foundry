# Mac Foundry agent contract

## Strategy first

Read [strategy/STRATEGY.md](strategy/STRATEGY.md) and [strategy/README.md](strategy/README.md) before choosing what to build. Where any other document disagrees on product, price, segment or scope, the strategy wins ([decision 0001](strategy/decisions/0001-adopt-strategy-v1-1.md)).

- Demand before invention. Do not scaffold a new app or start new feature scope for an unvalidated product. A niche earns engineering only by passing the production gate in [strategy/LEDGER.md](strategy/LEDGER.md): score ≥ 70 and ≥ 3 independent paid commitments. Demo work for a shortlisted niche is allowed when it is limited to what its [validation brief](strategy/validation/) needs.
- At most one product in active launch development.
- Record demand only as real events in `strategy/evidence.json`. Never fabricate commitments, sources, volumes, CPCs or prices, and never upgrade a research hypothesis into a fact. Use pseudonyms; no customer PII in the repo.
- Price per strategy §7: one-time Core; subscriptions only for genuinely recurring service after the §9 gate.
- Agents prepare research, demos and drafts. Only the founder sends offers, quotes a price to a named person, spends ad budget or takes payment.
- After editing the ledgers, run `python3 scripts/strategy.py ledger --write` and `python3 -m unittest discover -s strategy/tests`.

## Engineering contract

Outcome: independently profitable, trustworthy native professional tools. First prove a buyer's painful job, then ship the narrowest reliable solution.

- Read root DESIGN.md, the app's PRODUCT.md and DESIGN.md, and docs/SECURITY.md before changes. Root DESIGN.md is the studio-wide desktop design contract.
- Each app must have a distinct working metaphor, signature interaction, icon and task-specific layout; reuse native interaction semantics, not a generic dashboard. Follow the root design evidence, accessibility and release gates. Never claim visual or runtime validation without actual evidence.
- Swift 6 strict concurrency, SwiftUI first; AppKit when native behavior demands it. SPM modules with explicit ownership. Never add dependencies, entitlements or services silently.
- Build an app-specific vertical slice before generalizing. Extract shared code only when two products actually need it.
- Keep sensitive inputs, OCR, model prompts, logs and temporary files local. Do not overwrite originals. Never commit customer data, credentials or certificates.
- Every feature has cancellation, bounded memory, errors, accessibility and offline tests appropriate to its risk. Use synthetic fixtures.
- Redaction, preflight and clinical notes are high-consequence workflows: no unsupported compliance claims, destructive silent fixes or unchecked AI output. Require verified export and human approval.
- Each app has independent bundle ID, SKU, versions, permissions and distribution. Do not release, sign with production credentials or submit to stores without authorization.
- Read docs/research/MAC-APP-EXCELLENCE-2026-12-06.md for evidence and docs/EXCELLENCE-ROADMAP.md for priorities. Keep the skill gradient, recoverability, explicit data lifecycle, and independent artifact checks central. Share engines, not generic product experiences.
- Apply docs/RELEASE-GATES.md and record exact-build evidence in each app's RELEASE-EVIDENCE.md. Unknown applicable hard gates block release; a successful CI build alone does not pass them. Do not mark any gate passed without evidence.
- Run swift test and the app build. Report actual results and missing checks; do not call scaffolding production-ready.
- Prefer small PRs with real tests, benchmark evidence and clear rollback. No placeholder features marketed as working.

## Long-horizon lifetime utility completion

Decision 0001 proposes parking this loop: finish or close open PRs on their merits, and do not start new utility scope. Do not delete or rewrite other workers' branches.

For work on the ten lifetime utilities, read [docs/execution/MASTER-PROMPT.md](docs/execution/MASTER-PROMPT.md), [docs/execution/PROGRESS.md](docs/execution/PROGRESS.md), and the latest [docs/execution/SESSION-LOG.md](docs/execution/SESSION-LOG.md) entry before beginning. Reconcile against actual Git/PR/CI state. Follow the checkpoint and ownership protocol: claim scoped work, update ledger and exact-build evidence at meaningful checkpoints and before handoff/context loss, append observed results and failures, and leave a specific next executable action. No false completion, repeated planning in place of implementation, or unverified release claims. The lead integrates at most five concurrent workers and preserves unrelated work. Existing DESIGN.md, SECURITY.md and hard release gates remain authoritative.

## Mandatory release QA

For every commercial app, apply [docs/QA-RUBRIC.md](docs/QA-RUBRIC.md) and the canonical machine-readable [qa/rubric.json](qa/rubric.json). Preserve G01–G15 and complete Q01–Q08 plus app-specific cases. Generate exact-candidate evidence with scripts/qa.py; run validator, shared tests and native UI tests. Do not confuse passing schema checks or compile-only tests with runtime or release readiness. Native macOS uses XCTest/XCUIAutomation; Maestro is restricted to supported mobile/web targets and the local synthetic QA report. Record actual failures, skips, screenshots, artifacts and independent reviewer evidence. No release-ready label until mandatory gates, applicable rubric score and defect criteria are satisfied. Human release authorization remains separate. See [qa/README.md](qa/README.md).
