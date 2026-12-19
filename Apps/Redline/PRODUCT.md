# Redline

Status: Stage C demonstration build ([decision 0002](../../strategy/decisions/0002-build-top-five-before-gate.md)). Not released, not signed, no paid commitments. Validation brief: [document-compare](../../strategy/validation/document-compare.md).

Job: compare two versions of a contract (PDF, Word or text) and produce a clean redline locally.

- **Buyer and payer:** solo lawyers, contract managers and consultants who negotiate on their own Mac and pay for their own tools. Hypothesis, not yet interviewed.
- **Expensive recurring job:** checking what the other side changed between drafts, often when one draft arrives as a PDF and the other is in Word. Missing a changed clause costs far more than the tool.
- **Current alternatives:** Word's built-in Compare (free, but Word to Word only); Draftable ($129/yr Basic Compare, $261/yr with redlining; its pricing page says Mac support is "coming late 2027", checked 2026-12-07); DocCompare ($59.99 lifetime, 5 ratings averaging 3.4). Source: the validation brief.
- **Wedge:** PDF ↔ PDF and PDF ↔ Word comparison, a clean redline PDF export, and local processing of confidential drafts.
- **Frequency and cost of failure:** each negotiation round. The worst failure is a false "no changes"; the engine is built to over-report rather than hide a change (see Limits).
- **Target price and willingness-to-pay evidence:** Professional Core **$49.99 one-time** (test $39.99). No subscription. Willingness to pay is untested: 0 paid commitments in [LEDGER.md](../../strategy/LEDGER.md).

## Narrow MVP (implemented in this build)

- Two slots, Original and Revised, with drag and drop and file pickers; two files dropped at once fill both (older = Original). Reads .pdf, .docx, .doc, .rtf, .txt and .md.
- Normalises ligatures, soft hyphens, zero-width characters, odd spaces and line endings; curly vs straight quotes fold by default (toggle).
- Word-level, paragraph-aware comparison: unchanged paragraphs are anchors; exact moved paragraphs are one "move"; everything else is a word and punctuation diff. Paragraph breaks and whitespace are not compared, so reflowed PDF text creates no noise.
- Numbered changes (insertion, deletion, replacement, move) with original/revised paragraph and, for PDFs, page.
- In-app redline with strikethrough and underline, numbered margin notes, click to scroll, ⌘] / ⌘[, "Change n of N" status; show one kind of change at a time (⌘1–⌘5) with stable numbers; Find in changes (⌘F) by text; Copy Change List (⇧⌘C), one change (⌥⌘C) or only the shown changes (⇧⌥⌘C) as plain text; Go to Change (⌘L) by number; Export Change List as CSV (⇧⌘E), one row per change, formula-like cells neutralised; a slip's shortcut menu shows the file in Finder or opens it.
- Slips show size and modification date and warn (without blocking) when the Original is newer than the Revised. A refused export (draft changed or missing) offers Compare Again.
- Refuses to compare a file with itself. Interface in English plus de, es, fr, it, ja, ko, pt-BR, vi, zh-Hans, zh-Hant, nl, pl, tr, sv, id, da, fi, nb, cs (not native-reviewed); the PDF export stays English.
- Redline PDF export (refused if either source changed or went missing after Compare): cover with file names, SHA-256, date, counts and legend; the redlined body; a numbered change list; page numbers.
- Rejects locked PDFs, PDFs without a text layer ("needs OCR"), empty, unsupported and over-limit files (2,000 pages, 2M characters, 200 MB).

## Excluded scope

OCR; formatting, tables-as-tables, images, headers/footers as structure, footnotes, comments and tracked changes inside the files; moved-and-edited paragraphs or moved sentences as moves (shown as deletion plus insertion); clause-level legal analysis or AI review; Word (.docx) redline output; batch or folder comparison; cloud anything.

## Limits that matter to the buyer

- Page headers and footers in a PDF are compared as text, except a bare page number on the first or last line of a page.
- PDF paragraphs are rebuilt from lines by a heuristic; a wrong guess changes only where breaks fall, never which words differ.
- A very large changed region with no unique words in common is shown as fully replaced (bounded memory), which over-reports.

## Acceptance tests

- Engine: `swift test --filter FoundryCompareTests` (37 tests, synthetic fixtures only). Covers the four change kinds, zero changes for identical, reflowed and quote-only differences, PDF pages, DOCX/RTF reading, error cases, cancellation, PDF export content and pagination, and 20k-word performance.
- Brief criterion: on the buyer's own synthetic or redacted contract pair, every inserted, deleted and moved clause they would check by hand is shown, with no false "no changes". Not yet run with a buyer.

## Stop conditions

- Prospects say Word Compare is good enough: stop (free equivalent, strategy §5.5).
- Interest only in clause-level legal analysis: outside this offer; stop.
- Fewer than 3 independent paid commitments: no engineering beyond defect fixes (decision 0002).
- Buyers' real PDF pairs produce false "no changes" or unusable noise that the heuristics cannot fix: stop or reframe.
