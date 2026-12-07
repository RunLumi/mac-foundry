import Foundation
import FoundryCore

/// CSV of invoice lines (via CSVTable.encode). Figures are plain POSIX decimals, not locale text.
public enum InvoiceCSV {
    public static let headers = ["Invoice", "Client", "Line", "Description", "Detail", "Project", "First date",
                                 "Last date", "Entries", "Tracked hours", "Billed hours", "Rate", "Rate source",
                                 "Amount", "Currency"]

    public static func encode(_ invoice: Invoice) -> String {
        let scale = invoice.currency.minorUnits
        let rows = invoice.lines.enumerated().map { index, line in
            [invoice.number, invoice.clientName, String(index + 1), line.title, line.detail, line.project,
             line.firstDate.iso, line.lastDate.iso, String(line.entryIDs.count),
             DecimalMath.plain(DecimalMath.hours(seconds: line.trackedSeconds), scale: 2),
             DecimalMath.plain(line.hours, scale: 2), DecimalMath.plain(line.rate),
             line.rateSource.label, DecimalMath.plain(line.amount, scale: scale), invoice.currency.code]
        }
        return CSVTable.encode(headers: headers, rows: rows)
    }

    public static func data(_ invoice: Invoice) -> Data { Data(encode(invoice).utf8) }
}

/// A self-contained JSON record of an issued invoice: the entries, the request (client, period,
/// rounding, grouping, discount, tax, currency) and the rate card, so the same lines and totals can
/// be rebuilt later with `rebuild()`.
public struct InvoiceSnapshot: Sendable, Codable, Equatable {
    public static let currentSchema = "com.runlumi.billable.invoice/1"

    public let schema: String
    public let invoice: Invoice
    public let rates: RateCard

    public init(invoice: Invoice, rates: RateCard) {
        self.schema = Self.currentSchema
        self.invoice = invoice
        self.rates = rates
    }

    public func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try encoder.encode(self)
    }

    public static func decode(_ data: Data) throws -> InvoiceSnapshot {
        let snapshot = try JSONDecoder().decode(InvoiceSnapshot.self, from: data)
        guard snapshot.schema == currentSchema else { throw InvoiceError.storeUnreadable("unknown snapshot schema") }
        return snapshot
    }

    /// Recomputes the draft from the recorded entries, request and rates.
    public func rebuild() throws -> InvoiceDraft {
        try InvoiceBuilder.build(entries: invoice.draft.entries, request: invoice.draft.request, rates: rates)
    }
}
