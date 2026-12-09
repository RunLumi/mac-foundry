# Product hypotheses

> Superseded for prioritisation by [strategy/LEDGER.md](../strategy/LEDGER.md) and for pricing by [STRATEGY.md §7](../strategy/STRATEGY.md#7-pricing-architecture). The monthly prices below are historical. Professional products default to a one-time Core price, with subscriptions only for recurring service ([decision 0001](../strategy/decisions/0001-adopt-strategy-v1-1.md)). Legal Binder maps to `bates-exhibit-binder` (top of the ledger) and Print Preflight to `print-preflight`.

Target: 100–500 paying buyers per app, $30–49/month where recurring value supports it. At $39/month, gross annual recurring revenue at 100–500 subscribers is $46,800–234,000 before fees, taxes, refunds, churn and costs. These are scenarios, not forecasts. Test $39 monthly, $299 annual and a project pass only if the frequency of work supports recurring value. Packaging: one app per product with a free tier and in-app Pro unlock; see [PRICING-MODEL.md](PRICING-MODEL.md).

| Candidate | Buyer | Narrow wedge | Main technical risk |
|---|---|---|---|
| Print preflight | small print shops and packaging studios | batch PDF findings and sign-off | color spaces, overprint, spot colors, ink coverage, fonts, PDF/X; PDFKit alone is insufficient |
| Legal binder | boutique litigators/paralegals | Bates-stamped exhibit packet with bookmarks | jurisdiction-specific requirements; secure redaction separate high-risk milestone |
| Private scribe | consent-based solo practices | local transcript and editable draft notes | recording law, model accuracy and hallucinations, clinical validation |
| Live event | AV freelancers | run-of-show timer / confidence monitor | hardware and display behavior; NDI licensing/SDK later |

First commercial test: legal exhibit binder (without redaction claims) or print preflight report. Reuse document inspection only after tests demonstrate correctness. Clinical and redaction liability is not low merely because the interface is small.

7 days: 10–30 targeted buyers, 10 workflow interviews, 3–5 real anonymized/synthetic fixture sets, demo one painful task, ask for paid refundable founding commitments only with clear delivery/refund terms. Continue on 5 independent paid commitments or equivalent strong paid-pilot signal. Stop/reframe if no buyer pays after 20 qualified conversations. Validate actual reachable market, usage frequency, alternative tools and procurement, not just a theoretical TAM. Do not build all four in parallel.
