# Stage C brief — Contract compare and redline

Ledger entry: [`document-compare`](../LEDGER.md#document-compare) · desk score 52/100, tied 2nd · paid commitments: 0

## Why this one

- **There is a visible Mac gap.** Draftable charges $129/yr (Basic Compare) or $261/yr (Compare with redlining), and its pricing page says "Mac support coming late 2027" (checked 2026-12-07). The only Mac-native entrant found, DocCompare ($59.99 lifetime), has 5 ratings averaging 3.4.
- **It shares a buyer with the exhibit binder.** Lawyers and consultants who negotiate contracts already sit in [bates-exhibit-binder](bates-exhibit-binder.md)'s channel. Validating both together costs little more than validating one.
- **The honest counterweight:** Word's built-in Compare is free and covers Word-to-Word. The wedge is **PDF ↔ PDF and PDF ↔ Word**, a clean redline export, and local processing of confidential drafts.

## Offer to test

| Item | Hypothesis |
|---|---|
| Product | Drop two versions (PDF or DOCX) → side-by-side diff and an exportable redline PDF with a change summary; nothing uploaded |
| Price | Professional Core **$49.99 once** (test $39.99). Compare: Draftable $261/yr. |
| Acceptance criterion | On the buyer's own (synthetic or redacted) contract pair, every inserted, deleted and moved clause they would check by hand is shown, with no false "no changes" |

Economics at $49.99: contribution before ads $40.22, target CAC $28.15, and target CPC $0.84 at 3% conversion. Legal keyword CPC is unknown.

## Demo

There is no existing app. Build only a clickable demonstration: one synthetic contract pair and a pre-rendered redline. Show it, then ask for payment. Do not build a diff engine before three paid commitments: diff correctness on reflowed PDFs is the main technical and support risk (`low_burden` scored 2).

## Stop or reframe

- Prospects say Word Compare is good enough → stop. A free equivalent is a §5.5 stop condition.
- Interest only in clause-level legal analysis → that is AI-assisted review with liability, outside this offer; stop.
