# Billable design — The Ledger Desk

Inherits the [Mac Foundry design standard](../../DESIGN.md) and [security contract](../../docs/SECURITY.md). This brief describes the intended experience and what this build implements. It does not certify visual or runtime quality: no screenshots, VoiceOver or keyboard passes have been recorded yet (see RELEASE-EVIDENCE.md).

## Identity brief

- **User and moment:** a consultant at month end, with a tracker export in Downloads, a client waiting for an invoice, and a worry about billing the same hours twice or rounding wrongly.
- **Job:** time entries → one correct, numbered invoice PDF, plus a ledger record of what was billed.
- **Emotional promise:** exact, accountable, unhurried.
- **Working metaphor:** an accountant's ledger desk. Clients are the accounts, entries are the journal, and the invoice is the page being written up and totalled.
- **Signature interaction:** the **billed-entry check**. Every entry carries a fingerprint; entries already on an issued invoice are flagged in the journal ("Billed on INV-2026-003") and on the live invoice, and issuing them again needs an explicit tick. Re-importing last month's export can't silently double-bill.
- **Anti-reference:** a SaaS revenue dashboard (KPI cards, charts, gradients); a time-tracker timer UI; a generic invoice template gallery.
- **Archetype:** a document workbench crossed with a library. Source list → journal table → live invoice inspector.

## Layout

```
[ Import ] [ Issue Invoice ⌘↩ ]
┌──────────────┬────────────────────────────────┬──────────────────────┐
│ UNBILLED     │ From [date]  To [date]          │ Rounding · Lines ·   │
│ Northwind    │ ☑ Nov 3  Website  Wireframes 1:30│ Discount · Tax       │
│  12:30 h $1.5k│ ☐ Nov 4  Audit    Review   0:45 │ ───────────────────  │
│ Bluebird     │   ⚠ Billed on INV-2026-002      │ Invoice   next: INV… │
│ ISSUED (3)   │ 14 of 16 entries · 21:15 h      │ lines … hours rate amt│
│ INV-2026-003 │                                  │ Subtotal / Tax       │
│              │                                  │ Total due ══════     │
└──────────────┴────────────────────────────────┴──────────────────────┘
[ status: 58 of 60 rows imported · 1 non-billable skipped · 1 could not be read ]
```

Default window 1280 × 780; minimum 980 × 560. Native `NavigationSplitView` with resizable columns, a native `Table` for entries, and a single-window app (one store, one ledger).

## Visual fingerprint

- **Ledger paper:** warm cream content surfaces (dark: deep green-black), not white cards.
- **Green ruling:** hairline green rules between invoice lines; an ink-green rule above the total and the accountant's **double rule under the total due**, in both the app and the PDF.
- **Type pairing:** serif (New York, the system serif) for headings and the total; the system sans for text; **tabular (monospaced) digits for every figure** (hours, rates, amounts, invoice numbers) so columns align.
- **Accent:** ledger green, light #2F5D4A / dark #8CC7A8, used for headings, the total and the issued state. It is never used for warnings; already-billed and problem states use the system orange plus a symbol and text.
- **Icon (not yet made):** a ruled ledger page with a double-underlined total. Three silhouettes must be explored per root DESIGN.md §14.

## Commands

| Command | Shortcut |
|---|---|
| Import Time Export… | ⌘O (also drag a CSV onto the window) |
| Issue Invoice… | ⌘↩ |
| Export Lines as CSV… / Export JSON Snapshot… | Invoice menu (after an invoice is issued) |
| Include / Exclude Selected | Entries menu, row context menu; Space toggles the selection in the table |
| Toggle Selected | ⌥⌘T |
| Include All | ⌥⌘A |
| Exclude Already Billed | ⇧⌘B |
| Next Client / Previous Client | ⌘] / ⌘[ (View menu; no wrap-around) |
| Find Entries… | ⌘F (Edit menu): focuses the toolbar search field; the search narrows the journal and the Entries intents, never the invoice |
| Undo / Redo journal changes | ⌘Z / ⇧⌘Z (Edit menu, named actions such as "Undo Exclude Entries"); cleared by a new import and by issuing |
| Show Issued PDF in Finder | ⌥⌘R (Invoice menu); the issued panel also has Show in Finder and Open PDF. Session only: the saved location is kept in memory |
| Billing period | Period pop-up beside From/To: Whole Export, This Month, Last Month, Custom |
| Settings | ⌘, |
| Save Settings | ⌘S in Settings |

## States

| State | Behavior |
|---|---|
| First launch | Centre invitation: "Bring the time export you already have", with a picker button and drop target. No account, no tutorial. |
| Reading | Status line progress with Cancel; the file is read off the main thread. |
| Mapping | Sheet listing roles and the detected preset (marked best-effort), a date-order picker with the ambiguity report, and every problem row. Import is disabled while required columns are missing. |
| Ready | Live invoice with rounding difference, rate source per line and zero-rate notices. |
| Review needed | Already-billed entries flagged in orange; issue requires a confirmation toggle. |
| Issuing | Sheet with number preview, issue and due dates, client address and total. |
| PDF check failed | The rendered PDF is re-opened (PDFKit) before the save panel; if the page count, number, client or total is missing, nothing is issued and the number is unused. Same stack as the renderer, so not an independent check. |
| No search matches | The table is replaced by "No entries match “…”" with Clear Search; the count line reads "n shown of m entries" whenever a search is active. |
| Success | Status line names the invoice, total and saved file and what the PDF check found; Lines CSV / JSON Snapshot exports appear. |
| Cancelled save | "Not issued … number was not used"; ledger unchanged. |
| Store unreadable | Orange status: "Ledger not saved"; saving is blocked so the damaged file is preserved. |

## Accessibility

Native controls throughout. Include checkboxes are labelled with the entry description and date, and invoice lines read as one element ("Website: 2.25 hours at $120.00, $270.00"). Warnings use an orange symbol with primary-colour text (orange text on ledger paper is below 4.5:1). Issued-ledger and client rows read as one sentence; status-line messages are announced to VoiceOver. Ink-on-paper contrast is measured in unit tests (WCAG formula, light and dark). With Increase Contrast, rules use a deeper green (≥ 3:1 on paper; measured 4.3:1 light, 5.3:1 dark) and ink ≥ 7:1 (11.0:1 light, 11.4:1 dark); the default look is unchanged. VoiceOver headings: Unbilled, Issued, Invoice and the client name; the totals block reads as one sentence (subtotal, discount and tax when present, total due). **Not yet verified** with VoiceOver, Full Keyboard Access or Increase Contrast by hand.

## Languages

Interface in English plus de, es, fr, it, ja, ko, pt-BR, zh-Hans, vi, zh-Hant, nl, pl, tr, sv and id (String Catalog, 201 keys, machine-drafted, not native-reviewed; plural forms are fixed, so Polish and other languages can read awkwardly for a count of 1). Labels and messages from the shared FoundryInvoice module and the invoice PDF itself stay English.

## Honest notices (always visible)

- Not tax or legal advice; check invoice requirements in your jurisdiction.
- Billable does not track time.
- Files are read locally; files and invoice data are never uploaded. The only network use is anonymous usage statistics (lifecycle events only); on by default, off in Settings › Privacy ([docs/TELEMETRY.md](../../docs/TELEMETRY.md)).
