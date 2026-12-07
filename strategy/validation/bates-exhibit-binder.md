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

1. Generate the synthetic exhibit set: `FOUNDRY_DEMO_OUTPUT=~/Desktop/bates-demo swift test --filter demoBinder`. It contains 12 exhibits (25 pages): mixed letter, legal, A4 and landscape pages, plus one text-less "scanned" page. All names and content are fictitious. The command also writes the expected binder, so you can show a finished result first.
2. In Legal Binder: Add PDFs → select the 12 → Scan text → set the prefix `SMITH`, start `1` → leave "Stamp Exhibit A, B, C…" and "Index page" on → tick the review box → Build exhibit PDF.
3. Show the result: an index page listing each exhibit's Bates range, continuous Bates numbers SMITH000001–SMITH000025, "EXHIBIT A–L" on each first page in a margin that never covers content, and bookmarks per exhibit.
4. Say what it does not do: no court-rule compliance claim, no redaction, no e-filing size optimisation, and interactive form fields and signatures are flattened away.

Engine-level evidence (tests, defect fixed, visual check) is in [Legal Binder RELEASE-EVIDENCE.md](../../Apps/LegalBinder/RELEASE-EVIDENCE.md#primary-workflow). Before a prospect sees it, walk steps 2–3 by hand in the built app once. That walkthrough has not been done yet.

## Landing page (draft)

[landing/bates/index.html](landing/bates/index.html) answers the six §10 questions using the real demo output. Its images were rendered from the synthetic binder, and it makes no testimonial, logo or court-compliance claim. It is not published. Before it goes live, the founder sets the delivery date and points the dashed `todo` checkout button at a compliant checkout, with a UTM per keyword cluster. Checked for overflow at 320, 375, 768, 1024, 1440 and 1920 px in headless Chrome. Not yet checked: Safari, Firefox, screen readers.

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
