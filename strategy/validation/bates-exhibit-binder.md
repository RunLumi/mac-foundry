# Stage C brief — Bates numbering and exhibit binders

Ledger entry: [`bates-exhibit-binder`](../LEDGER.md#bates-exhibit-binder) · desk score 58/100, the highest of 30 · paid commitments: 0

## Why this one first

- **Paid alternatives exist across a wide price range.** LIT SUITE sells a $600 in-app purchase for its legal exhibit apps. Bundle Builder, a new Mac App Store entrant, charges $9.99/month or $99.99/year. Acrobat Pro is a subscription and needs custom Actions to batch exhibit labels (Adobe Community thread linked in the ledger).
- **The buyer is a solo litigator, a small firm or a freelance paralegal.** They usually approve their own software purchases and bill the time this job takes.
- **It is the fastest demo.** [Legal Binder](../../Apps/LegalBinder/PRODUCT.md) already assembles a Bates-numbered exhibit PDF with bookmarks, so Stage C needs a demo script and synthetic exhibits, not new engineering.
- **It is a portfolio anchor.** The same buyer is the target for [document compare](document-compare.md), [email-to-PDF archive](../LEDGER.md#email-to-pdf-archive) and, later, redaction. One audience, one channel, several jobs (§6).

## Offer to test

| Item | Hypothesis |
|---|---|
| Product | Exhibit binder: folder of PDFs → one Bates-numbered, exhibit-stamped, bookmarked, indexed binder; originals untouched |
| Price | Specialist Core **$79.99 once** (test against $49.99). No subscription for local functionality. |
| Founding offer | 40% off, refundable if not delivered by the agreed date or if it fails the acceptance criterion |
| Acceptance criterion | Buyer's own (redacted or synthetic) 20-exhibit set produces a binder they would file, in under 2 minutes |

Economics at $79.99 (`python3 scripts/strategy.py economics --price 79.99`): contribution before ads $64.95, target CAC $45.47, and target CPC $1.36 at 3% conversion. Legal search clicks may cost far more. Actual CPC is **unknown** until Keyword Planner is checked, and this is the main distribution risk.

## Demo

1. Use 12 synthetic exhibits: mixed page sizes, one scanned image PDF, one landscape page, one password-free PDF with existing bookmarks.
2. Drop the folder, set the prefix `SMITH` and start at `000001`, reorder two exhibits, export.
3. Show the result: continuous Bates numbers, an "Exhibit A–L" stamp on each first page, bookmarks per exhibit, and an index page.
4. Say what it does not do: no court-rule compliance claim, no redaction, and no e-filing size optimisation yet.

Before any prospect sees it, run the Legal Binder build and walk this script on the exact build. Record what fails in the app's `RELEASE-EVIDENCE.md`, not here.

## Prospects (10–20)

Sources to qualify, without bulk-scraping personal data:
- Solo and small-firm practitioner communities and state-bar solo/small-firm sections.
- Freelance and virtual-paralegal directories.
- Reviewers of LIT SUITE and Bundle Builder: people who already pay and say what is missing.

Keyword phrases to size in Keyword Planner (volumes unknown): see the ledger entry.

## Stop or reframe

- No paid commitment after 10 qualified conversations at both prices → test one materially different offer (e.g. "trial binder in 2 minutes" as a per-matter credit) before dropping it.
- Prospects require court-specific formatting we cannot verify → narrow to one jurisdiction or stop.
- Keyword Planner shows top-of-page bids far above $1.36 with no organic route → organic and community channels only, or reframe.
