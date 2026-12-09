import Foundation

public enum PaperSize: String, Sendable, Codable, CaseIterable, Hashable {
    case letter, a4
    public var label: String { self == .letter ? "US Letter" : "A4" }
    public var points: CGSize { self == .letter ? CGSize(width: 612, height: 792) : CGSize(width: 595, height: 842) }
}

/// Defaults applied to new invoices.
public struct Preferences: Sendable, Codable, Hashable {
    public var currency: CurrencyFormat
    public var rounding: RoundingRule
    public var grouping: LineGrouping
    public var paymentTermsDays: Int
    public var numberPattern: String
    public var dateOrder: DateOrder?
    public var useCSVRates: Bool
    public var defaultTax: TaxLine?
    public var paperSize: PaperSize

    public init(currency: CurrencyFormat = .usd, rounding: RoundingRule = .none, grouping: LineGrouping = .project,
                paymentTermsDays: Int = 30, numberPattern: String = InvoiceNumberPattern.defaultPattern,
                dateOrder: DateOrder? = nil, useCSVRates: Bool = false, defaultTax: TaxLine? = nil,
                paperSize: PaperSize = .letter) {
        self.currency = currency
        self.rounding = rounding
        self.grouping = grouping
        self.paymentTermsDays = paymentTermsDays
        self.numberPattern = numberPattern
        self.dateOrder = dateOrder
        self.useCSVRates = useCSVRates
        self.defaultTax = defaultTax
        self.paperSize = paperSize
    }
}

/// Billable's persistent data, owned by the engine and written to a file URL the app supplies.
/// Holds settings and the issued-invoice ledger; it never stores imported CSV files.
public struct BillableStore: Sendable, Codable, Equatable {
    public static let currentVersion = 1
    public static let maxBytes = 20_000_000

    public var version: Int
    public var profile: BusinessProfile
    public var rates: RateCard
    public var preferences: Preferences
    /// The sequence number the next issued invoice will use.
    public var nextSequence: Int
    public var ledger: [IssuedInvoice]
    /// Billing address blocks keyed by client name.
    public var clientAddresses: [String: String]

    public init(profile: BusinessProfile = BusinessProfile(), rates: RateCard = RateCard(),
                preferences: Preferences = Preferences(), nextSequence: Int = 1,
                ledger: [IssuedInvoice] = [], clientAddresses: [String: String] = [:]) {
        self.version = Self.currentVersion
        self.profile = profile
        self.rates = rates
        self.preferences = preferences
        self.nextSequence = nextSequence
        self.ledger = ledger
        self.clientAddresses = clientAddresses
    }

    // MARK: Double billing

    /// Maps each already-billed fingerprint among `fingerprints` to its invoice number.
    public func billedOn(_ fingerprints: some Sequence<String>) -> [String: String] {
        var index: [String: String] = [:]
        for invoice in ledger { for mark in invoice.entryFingerprints where index[mark] == nil { index[mark] = invoice.number } }
        var result: [String: String] = [:]
        for mark in fingerprints { if let number = index[mark] { result[mark] = number } }
        return result
    }

    public func check(_ draft: InvoiceDraft) -> DoubleBillingCheck {
        DoubleBillingCheck(conflicts: billedOn(draft.entries.map(\.id)))
    }

    // MARK: Issuing

    public func nextNumber(on date: DayDate) throws -> String {
        try InvoiceNumberPattern.format(preferences.numberPattern, sequence: nextSequence, date: date)
    }

    /// Numbers and dates a draft. Refuses to bill already-billed entries unless acknowledged.
    public func prepareInvoice(_ draft: InvoiceDraft, issueDate: DayDate, clientAddress: String,
                               acknowledgeRebilling: Bool = false) throws -> Invoice {
        let check = check(draft)
        if !check.isClear && !acknowledgeRebilling {
            throw InvoiceError.alreadyBilled(entries: check.conflicts.count, invoices: check.invoiceNumbers)
        }
        try profile.validate()
        guard clientAddress.count <= InvoiceLimits.maxBlockCharacters else {
            throw InvoiceError.textTooLong(field: "Client address", limit: InvoiceLimits.maxBlockCharacters)
        }
        let number = try nextNumber(on: issueDate)
        guard !ledger.contains(where: { $0.number == number }) else { throw InvoiceError.numberAlreadyIssued(number) }
        let terms = max(0, min(365, preferences.paymentTermsDays))
        return Invoice(number: number, issueDate: issueDate, dueDate: issueDate.adding(days: terms),
                       paymentTermsDays: terms, profile: profile, clientName: draft.request.client,
                       clientAddress: clientAddress, draft: draft)
    }

    /// A copy of the store with `invoice` in the ledger and the sequence advanced.
    public func recording(_ invoice: Invoice) throws -> BillableStore {
        guard !ledger.contains(where: { $0.number == invoice.number }) else {
            throw InvoiceError.numberAlreadyIssued(invoice.number)
        }
        var copy = self
        copy.ledger.append(IssuedInvoice(number: invoice.number, client: invoice.clientName, total: invoice.totals.total,
                                         currencyCode: invoice.currency.code, issueDate: invoice.issueDate,
                                         entryFingerprints: invoice.draft.entries.map(\.id)))
        copy.nextSequence = nextSequence + 1
        if !invoice.clientAddress.isEmpty { copy.clientAddresses[invoice.clientName] = invoice.clientAddress }
        return copy
    }

    // MARK: Persistence

    /// Loads the store; a missing file yields a fresh store. A damaged file throws and is left untouched.
    public static func load(from url: URL) throws -> BillableStore {
        guard FileManager.default.fileExists(atPath: url.path) else { return BillableStore() }
        let data: Data
        do { data = try Data(contentsOf: url) } catch { throw InvoiceError.storeUnreadable(error.localizedDescription) }
        guard data.count <= maxBytes else { throw InvoiceError.storeTooLarge }
        struct Header: Decodable { let version: Int }
        if let header = try? JSONDecoder().decode(Header.self, from: data), header.version > currentVersion {
            throw InvoiceError.unsupportedStoreVersion(header.version)
        }
        do { return try JSONDecoder().decode(BillableStore.self, from: data) }
        catch { throw InvoiceError.storeUnreadable("unexpected content") }
    }

    /// Writes atomically, creating the parent folder if needed.
    public func save(to url: URL) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(self).write(to: url, options: [.atomic])
    }
}
