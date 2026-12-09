// FoundryInvoice: the Billable engine (decision 0002). Turns a time-tracker CSV export into an
// invoice with exact Decimal money, a persistent issued-invoice ledger and PDF/CSV/JSON exports.
//
// Files:
//   DayDate, Money            calendar days and Decimal rounding/formatting
//   ColumnRoles, ImportPresets header-role detection and best-effort tracker presets
//   ValueParsing              durations, dates, billable flags, decimal numbers
//   TimeImporter, TimeEntry   CSV rows → entries plus a row-by-row problem report
//   Rates, Rounding           rate card precedence and time rounding rules
//   InvoiceBuilder            filtering, grouping and totals (all money math lives here)
//   InvoiceNumbering, Issue   number patterns, issue/due dates, double-billing checks
//   BillableStore             Codable profile, rate card, preferences and issued-invoice ledger
//   InvoiceExport, InvoicePDF CSV lines, JSON snapshot and CoreText PDF
