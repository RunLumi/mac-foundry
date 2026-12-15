import Foundation

/// Your business details printed on every invoice.
public struct BusinessProfile: Sendable, Codable, Hashable {
    public var name: String
    public var address: String
    public var taxID: String
    public var email: String
    public var paymentInstructions: String
    public var footerNote: String

    public init(name: String = "", address: String = "", taxID: String = "", email: String = "",
                paymentInstructions: String = "", footerNote: String = "") {
        self.name = name
        self.address = address
        self.taxID = taxID
        self.email = email
        self.paymentInstructions = paymentInstructions
        self.footerNote = footerNote
    }

    public var isEmpty: Bool { name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    func validate() throws {
        let fields = [("Business name", name), ("Address", address), ("Tax ID", taxID), ("Email", email),
                      ("Payment instructions", paymentInstructions), ("Footer note", footerNote)]
        for (label, value) in fields where value.count > InvoiceLimits.maxBlockCharacters {
            throw InvoiceError.textTooLong(field: label, limit: InvoiceLimits.maxBlockCharacters)
        }
    }
}

/// An issued (numbered) invoice: the draft plus number, dates and both parties.
public struct Invoice: Sendable, Codable, Hashable {
    public let number: String
    public let issueDate: DayDate
    public let dueDate: DayDate
    public let paymentTermsDays: Int
    public let profile: BusinessProfile
    public let clientName: String
    /// Free-text billing address block.
    public let clientAddress: String
    public let draft: InvoiceDraft

    public var currency: CurrencyFormat { draft.request.currency }
    public var totals: InvoiceTotals { draft.totals }
    public var lines: [InvoiceLine] { draft.lines }
}

/// A ledger row: what was billed, to whom, and which entries it covered.
public struct IssuedInvoice: Sendable, Codable, Hashable, Identifiable {
    public let number: String
    public let client: String
    public let total: Decimal
    public let currencyCode: String
    public let issueDate: DayDate
    public let entryFingerprints: [String]
    public var id: String { number }

    public init(number: String, client: String, total: Decimal, currencyCode: String,
                issueDate: DayDate, entryFingerprints: [String]) {
        self.number = number
        self.client = client
        self.total = total
        self.currencyCode = currencyCode
        self.issueDate = issueDate
        self.entryFingerprints = entryFingerprints
    }
}

/// Entries in a draft that already appear on an issued invoice.
public struct DoubleBillingCheck: Sendable, Equatable {
    /// fingerprint → invoice number it was billed on.
    public let conflicts: [String: String]
    public var isClear: Bool { conflicts.isEmpty }
    public var invoiceNumbers: [String] { Array(Set(conflicts.values)).sorted() }

    public var warning: String? {
        guard !isClear else { return nil }
        let count = conflicts.count
        return "\(count) \(count == 1 ? "entry was" : "entries were") already billed on \(invoiceNumbers.joined(separator: ", "))."
    }
}
