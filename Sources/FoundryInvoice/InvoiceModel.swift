import Foundation

public enum LineGrouping: String, Sendable, Codable, CaseIterable, Hashable {
    case project, projectAndDescription, perEntry
    public var label: String {
        switch self {
        case .project: "By project"
        case .projectAndDescription: "By project + description"
        case .perEntry: "One line per entry"
        }
    }
}

public enum Discount: Sendable, Codable, Hashable {
    case percent(Decimal)
    case fixed(Decimal)
}

/// One optional tax line, e.g. label "VAT", percent 20 → "VAT 20%".
public struct TaxLine: Sendable, Codable, Hashable {
    public var label: String
    public var percent: Decimal
    public init(label: String, percent: Decimal) {
        self.label = label
        self.percent = percent
    }
    public var title: String { "\(label) \(DecimalMath.plain(percent))%" }
}

/// Everything that determines an invoice's lines and totals.
public struct InvoiceRequest: Sendable, Codable, Hashable {
    public var client: String
    public var period: DayRange
    public var grouping: LineGrouping
    public var rounding: RoundingRule
    public var useCSVRates: Bool
    /// Entry fingerprints the user unticked.
    public var excluded: Set<String>
    public var discount: Discount?
    public var tax: TaxLine?
    public var currency: CurrencyFormat

    public init(client: String, period: DayRange = DayRange(), grouping: LineGrouping = .project,
                rounding: RoundingRule = .none, useCSVRates: Bool = false, excluded: Set<String> = [],
                discount: Discount? = nil, tax: TaxLine? = nil, currency: CurrencyFormat = .usd) {
        self.client = client
        self.period = period
        self.grouping = grouping
        self.rounding = rounding
        self.useCSVRates = useCSVRates
        self.excluded = excluded
        self.discount = discount
        self.tax = tax
        self.currency = currency
    }
}

public struct InvoiceLine: Sendable, Codable, Hashable, Identifiable {
    public let id: String
    public let project: String
    /// Line text: the project, project + description, or the entry description.
    public let title: String
    /// Secondary text: date or date range and entry count.
    public let detail: String
    public let firstDate: DayDate
    public let lastDate: DayDate
    public let entryIDs: [String]
    public let trackedSeconds: Int
    public let billedSeconds: Int
    /// Billed hours rounded half-up to two decimals; the figure printed on the invoice.
    public let hours: Decimal
    public let rate: Decimal
    public let rateSource: RateSource
    /// hours × rate, rounded half-up to the currency's minor units.
    public let amount: Decimal

    public var roundingSeconds: Int { billedSeconds - trackedSeconds }
}

public struct InvoiceTotals: Sendable, Codable, Hashable {
    public let subtotal: Decimal
    public let discount: Decimal
    public let taxable: Decimal
    public let tax: Decimal
    public let total: Decimal
    public let trackedSeconds: Int
    public let billedSeconds: Int
    /// Sum of the printed line hours.
    public let billedHours: Decimal
    /// Subtotal minus what the same lines would cost at tracked (unrounded) time.
    public let roundingAmount: Decimal

    public var roundingSeconds: Int { billedSeconds - trackedSeconds }
}

/// A computed, not-yet-issued invoice.
public struct InvoiceDraft: Sendable, Codable, Hashable {
    public let request: InvoiceRequest
    public let lines: [InvoiceLine]
    public let totals: InvoiceTotals
    /// Entries on the invoice (after client, period and exclusion filters).
    public let entries: [TimeEntry]
    /// Plain-language warnings, e.g. zero-rate lines.
    public let notices: [String]
}
