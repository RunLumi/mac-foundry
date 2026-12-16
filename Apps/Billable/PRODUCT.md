# Billable

Status: Stage C demonstration build ([decision 0002](../../strategy/decisions/0002-build-top-five-before-gate.md)). Not released, not paid for, not validated with buyers. Niche: [`time-to-invoice`](../../strategy/LEDGER.md#time-to-invoice) (desk score 52, 0 paid commitments). There is no validation brief for this niche yet.

**Job:** turn tracked client hours into an accurate invoice, fully on this Mac.

**Buyer:** consultants, freelancers and agency principals who already track time in Toggl Track, Clockify, Harvest or Timing and approve their own tool purchases.

**Wedge:** bring the time export you already have and get a correct invoice in about a minute, with no subscription. Timing puts invoicing in its top Connect tier, Harvest is a per-seat subscription and GrandTotal is a separate app. Billable does **not** track time.

## Price hypothesis

$39.99 one-time Professional Core (a strategy §7 price test; $29.99 is the default to compare against). No subscription: nothing here is a recurring service. This is a hypothesis to test with buyers, not a decided price. Only the founder quotes prices to named people.

## MVP scope (implemented in this build)

- Import a CSV time export by drop or file picker (CSVTable: UTF-8 or Windows Latin-1, ≤ 20 MB, ≤ 100,000 rows).
- Auto-detect column roles from header synonyms, with best-effort presets for Toggl Track, Clockify, Harvest and Timing. **Preset header names are unverified reconstructions; verify against real exports.** Every role can be reassigned by hand.
- Durations: `1:30`, `1:30:00`, `1.5`, `1,5`, `90m`, `1h 30m`. `1,500` is reported as unclear, not guessed. Start/end times are used when there is no duration column.
- Dates: ISO always. For numeric dates the user chooses Month/Day or Day/Month; ambiguous rows are reported (with both readings) and skipped until an order is chosen. Mixed-order files are flagged.
- Every unreadable row is listed with its row number and reason. Rows whose billable column says no/false/0 are skipped and counted.
- Rate card: default → client → project (most specific wins); CSV rate column only when the user opts in. Lines never mix rates.
- Rounding: none, or up/nearest to 6, 10 or 15 minutes, per entry or per invoice line; the difference is shown in hours and money.
- Grouping by project, project + description, or one line per entry. Filter by client and date range; tick entries in or out.
- Totals: hours to 2 decimals; amount = hours × rate rounded half-up to the currency's minor units; subtotal; percent or fixed discount; one tax line; total. All in `Decimal`.
- Invoice number from a pattern (default `INV-{yyyy}-{seq:3}`); due date from payment terms.
- Issue (⌘↩): numbers the invoice, saves the PDF via the save panel, and only then records it in the ledger. Cancelling uses no number.
- **Double-billing warning:** every entry has a fingerprint (SHA-256 of date, client, project, description, duration and row content). Entries already on an issued invoice are flagged in the table and preview. Issuing them again requires an explicit confirmation.
- Exports: invoice PDF (CoreText, system fonts, multi-page, page numbers), CSV of lines, JSON snapshot that rebuilds the same lines and totals.
- Settings (⌘,): business profile, rate card, currency/locale, terms, number pattern and sequence, default rounding/grouping/tax, paper size.
- Local store in Application Support (`Billable/store.json`): profile, rates, preferences, sequence and the issued-invoice ledger. Imported CSVs are not stored. A damaged or newer store file is never overwritten.

## Added 2026-12-13 (mac-improve run, unit-tested only)

- Select entries in the journal; Space, the context menu or the Entries menu include or exclude them.
- Period presets (whole export, this month, last month) and Next/Previous Client commands.
- The invoice PDF is re-opened and checked for page count, number, client and total before the save panel appears.
- VoiceOver sentences and announcements; warning text readable on ledger paper.
- Interface in nine more languages (invoice PDF still English).

## Added 2026-12-16 (mac-improve run, unit-tested only)

- Find Entries (⌘F): search the journal by description, project or date; Entries intents act on the matching rows only; the invoice is unaffected.
- Undo and Redo for every include/exclude change.
- Show in Finder / Open PDF for the invoice saved in this session (⌥⌘R).
- Increase Contrast ledger colours, VoiceOver headings and a spoken totals summary.
- Interface in fifteen languages besides English (invoice PDF still English).

## Excluded scope

Automatic time tracking, timers, calendar import; sync, accounts, multi-user; sending email or payment links; payment tracking, reminders, partial payments, credit notes; multiple tax lines, compound or per-line tax, reverse-charge wording; expenses; multi-currency conversion; jurisdiction-specific invoice templates (e-invoicing, Peppol, ZUGFeRD); custom PDF branding or logos; editing an issued invoice.

**Not tax or legal advice.** The user is responsible for checking invoice requirements in their jurisdiction.

## Acceptance tests

Automated (`swift test --filter FoundryInvoiceTests`, synthetic data only):

1. Each duration format parses to the exact seconds; malformed durations are rejected.
2. An ambiguous date (03/04/2026) is reported with both readings and never guessed. The chosen order is applied, and a contradicting row is reported.
3. Header detection works for each preset (Toggl, Clockify, Harvest, Timing) and for generic synonyms; manual override works.
4. Rate precedence: project, then client, then default; the CSV rate is used only on opt-in.
5. Every rounding mode, plus a per-entry vs per-line case where the totals differ.
6. Exact Decimal totals with percent and fixed discounts and a tax line.
7. All three grouping modes; different rates never share a line.
8. Number pattern formatting and validation; the sequence advances after recording; a duplicate number is refused.
9. Re-importing the same export flags already-billed entries; issuing is blocked until the user confirms.
10. The PDF opens in PDFKit and contains the number, total and client; 80 lines make 2 pages; long descriptions wrap.
11. The CSV export round-trips through CSVTable, including commas, quotes and newlines.
12. The store save/load round-trips exactly; damaged and newer files are refused and left unchanged.
13. Malformed rows are reported with row numbers and reasons.
14. Import honours cancellation.

Manual (not yet run): import → map → select → issue → reopen the saved PDF in Preview; keyboard-only walkthrough; VoiceOver pass; light/dark and Increase Contrast.

## Stop conditions

- Founder demos to 10–20 qualified buyers produce fewer than 3 independent paid commitments: stop further feature work (decision 0002) and keep only defect fixes.
- Buyers say the free Harvest tier or their tracker's built-in invoicing already does the job: reframe or park.
- Real exports from the four trackers cannot be mapped reliably without per-vendor maintenance the business cannot afford: stop.
- Buyers require automatic tracking, sync or e-invoicing formats to pay: out of scope for this wedge; park rather than expand.
- Any confirmed incorrect total or missed double-billing case: block demos until fixed and covered by a test.
