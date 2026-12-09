import Foundation

/// All invoice arithmetic. Pure functions over value types; unit-tested in FoundryInvoiceTests.
///
/// Per line: billed seconds (after rounding) → hours rounded half-up to 2 decimals →
/// amount = hours × rate rounded half-up to the currency's minor units.
/// Totals: subtotal = Σ line amounts; discount (percent of subtotal, rounded to minor units, or a
/// fixed amount ≤ subtotal); taxable = subtotal − discount; tax = taxable × percent rounded to
/// minor units; total = taxable + tax.
public enum InvoiceBuilder {
    /// Entries for `client` inside `period`, oldest first. Exclusions are not applied here.
    public static func candidates(_ entries: [TimeEntry], client: String, period: DayRange) -> [TimeEntry] {
        let key = RateCard.key(client)
        return entries
            .filter { RateCard.key($0.client) == key && period.contains($0.date) }
            .sorted { ($0.date, $0.row) < ($1.date, $1.row) }
    }

    public static func build(entries: [TimeEntry], request: InvoiceRequest, rates: RateCard) throws -> InvoiceDraft {
        try rates.validate()
        let included = candidates(entries, client: request.client, period: request.period)
            .filter { !request.excluded.contains($0.id) }
        guard !included.isEmpty else { throw InvoiceError.noEntries(client: request.client) }
        let lines = makeLines(included, request: request, rates: rates)
        guard lines.count <= InvoiceLimits.maxLines else { throw InvoiceError.tooManyLines(lines.count) }
        let totals = try computeTotals(lines, discount: request.discount, tax: request.tax, currency: request.currency)
        var notices: [String] = []
        let zero = lines.filter { $0.rate == 0 }.count
        if zero > 0 { notices.append("\(zero) \(zero == 1 ? "line has" : "lines have") a zero hourly rate. Set rates in Settings.") }
        return InvoiceDraft(request: request, lines: lines, totals: totals, entries: included, notices: notices)
    }

    /// The subtotal an invoice for exactly these entries would have, using the same line grouping,
    /// rounding and per-line arithmetic as `build`, so a summary never disagrees with the invoice.
    /// Ignores the request's client, period and exclusions; the caller chooses the entries.
    public static func estimatedSubtotal(_ entries: [TimeEntry], request: InvoiceRequest, rates: RateCard) -> Decimal {
        makeLines(entries.sorted { ($0.date, $0.row) < ($1.date, $1.row) }, request: request, rates: rates)
            .reduce(Decimal(0)) { $0 + $1.amount }
    }

    // MARK: Lines

    struct GroupKey: Hashable {
        let project: String, description: String, entry: String, rate: Decimal, source: RateSource
    }

    static func makeLines(_ entries: [TimeEntry], request: InvoiceRequest, rates: RateCard) -> [InvoiceLine] {
        var order: [GroupKey] = [], groups: [GroupKey: [TimeEntry]] = [:]
        for entry in entries {
            let (rate, source) = rates.resolve(entry, useCSVRates: request.useCSVRates)
            let key = GroupKey(project: RateCard.key(entry.project),
                               description: request.grouping == .project ? "" : RateCard.key(entry.description),
                               entry: request.grouping == .perEntry ? entry.id : "", rate: rate, source: source)
            if groups[key] == nil { order.append(key) }
            groups[key, default: []].append(entry)
        }
        return order.compactMap { key in
            groups[key].map { line(for: $0, key: key, request: request) }
        }
    }

    static func line(for group: [TimeEntry], key: GroupKey, request: InvoiceRequest) -> InvoiceLine {
        let first = group[0], last = group[group.count - 1]
        let tracked = group.reduce(0) { $0 + $1.seconds }
        let billed = request.rounding.billed(group.map(\.seconds))
        let hours = DecimalMath.hours(seconds: billed)
        let project = first.project.isEmpty ? "(no project)" : first.project
        let title: String
        switch request.grouping {
        case .project: title = project
        case .projectAndDescription: title = first.description.isEmpty ? project : "\(project) — \(first.description)"
        case .perEntry: title = first.description.isEmpty ? project : first.description
        }
        let dates = first.date == last.date ? first.date.iso : "\(first.date.iso) – \(last.date.iso)"
        let count = group.count == 1 ? "1 entry" : "\(group.count) entries"
        let detail = request.grouping == .perEntry ? "\(dates) · \(project)" : "\(dates) · \(count)"
        let id = [key.project, key.description, key.entry, DecimalMath.plain(key.rate), key.source.rawValue]
            .joined(separator: "|")
        return InvoiceLine(id: id, project: first.project, title: title, detail: detail,
                           firstDate: first.date, lastDate: last.date, entryIDs: group.map(\.id),
                           trackedSeconds: tracked, billedSeconds: billed, hours: hours, rate: key.rate,
                           rateSource: key.source, amount: request.currency.round(hours * key.rate))
    }

    // MARK: Totals

    public static func computeTotals(_ lines: [InvoiceLine], discount: Discount?, tax: TaxLine?,
                                     currency: CurrencyFormat) throws -> InvoiceTotals {
        let subtotal = lines.reduce(Decimal(0)) { $0 + $1.amount }
        let discountAmount = try discountValue(discount, subtotal: subtotal, currency: currency)
        let taxable = subtotal - discountAmount
        let taxAmount = try taxValue(tax, taxable: taxable, currency: currency)
        let atTracked = lines.reduce(Decimal(0)) {
            $0 + currency.round(DecimalMath.hours(seconds: $1.trackedSeconds) * $1.rate)
        }
        return InvoiceTotals(subtotal: subtotal, discount: discountAmount, taxable: taxable, tax: taxAmount,
                             total: taxable + taxAmount,
                             trackedSeconds: lines.reduce(0) { $0 + $1.trackedSeconds },
                             billedSeconds: lines.reduce(0) { $0 + $1.billedSeconds },
                             billedHours: lines.reduce(Decimal(0)) { $0 + $1.hours },
                             roundingAmount: subtotal - atTracked)
    }

    static func discountValue(_ discount: Discount?, subtotal: Decimal, currency: CurrencyFormat) throws -> Decimal {
        switch discount {
        case nil:
            return 0
        case .percent(let percent):
            guard percent >= 0, percent <= 100 else { throw InvoiceError.invalidDiscount("percent must be 0–100") }
            return currency.round(subtotal * percent / 100)
        case .fixed(let amount):
            guard amount >= 0 else { throw InvoiceError.invalidDiscount("amount cannot be negative") }
            guard amount <= subtotal else {
                throw InvoiceError.invalidDiscount("\(currency.format(amount)) exceeds the subtotal \(currency.format(subtotal))")
            }
            return currency.round(amount)
        }
    }

    static func taxValue(_ tax: TaxLine?, taxable: Decimal, currency: CurrencyFormat) throws -> Decimal {
        guard let tax else { return 0 }
        let label = tax.label.trimmingCharacters(in: .whitespaces)
        guard !label.isEmpty, label.count <= 40 else { throw InvoiceError.invalidTax("label must be 1–40 characters") }
        guard tax.percent >= 0, tax.percent <= 100 else { throw InvoiceError.invalidTax("percent must be 0–100") }
        return currency.round(taxable * tax.percent / 100)
    }
}
