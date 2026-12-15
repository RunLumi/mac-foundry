# Stage C brief — PDF form mail merge

Ledger entry: [`pdf-mail-merge`](../LEDGER.md#pdf-mail-merge) · desk score 52/100, tied 2nd · paid commitments: 0

## Why this one (over the other ties)

Five niches tie on score. This one is the third test for these reasons:

- **Unmet need for years.** An Adobe Community thread asking for PDF mail merge was opened in 2017 and still had replies on 2026-12-07. Acrobat has no native merge for individual users, and a 2019 thread notes the Windows-only plugins had no Mac equivalent.
- **Narrow, complete job.** Spreadsheet plus fillable PDF in, one finished PDF per row out. No sync and no account; offline-first.
- **Horizontal buyer inside the ICP.** Consultants, bookkeepers, HR and admin freelancers, and small agencies doing certificates, onboarding packs and client forms.
- **Weak direct competition on Mac.** Mergeform ($29.99 lifetime) fills DOCX templates, not existing fillable PDFs.

Why not the other ties: font management faces two established incumbents and carries a licence-data support burden. Time-to-invoice scored 1 on competitive weakness, against Timing, Harvest's free tier and GrandTotal.

## Offer to test

| Item | Hypothesis |
|---|---|
| Product | Map CSV/Numbers/Excel columns to a fillable PDF's fields → batch export, file names from columns, optional flattening; originals untouched |
| Price | Professional Core **$29.99 once** (test $39.99) |
| Acceptance criterion | Buyer's own form and a 50-row sheet produce 50 correct PDFs that open in Preview and Acrobat, with fields filled and the chosen file names |

Economics at $29.99: contribution before ads $23.73, target CAC $16.61, and target CPC $0.50 at 3% conversion.

## Demo

Build a thin vertical slice only after the first paid commitment, since PDFKit form-field filling is well-trodden. Before that, show a recorded demonstration on a synthetic W-9-style form and a 20-row CSV.

## Stop or reframe

- Buyers mostly need DOCX templates → Mergeform already serves them; stop.
- The job is rare (fewer than a few times a year) → low pain; stop or bundle into a document toolkit later.
