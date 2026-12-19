import Foundation
import FoundryCore
import FoundryInvoice

/// Spoken text for the ledger desk. Pure functions, so the wording and the announcement rules can be tested.
enum LedgerAccessibility {
    /// "INV-2026-003, Northwind, 1234.00 USD, issued Nov 30, 2026"
    static func issuedRow(_ issued: IssuedInvoice) -> String {
        let amount = DecimalMath.plain(issued.total, scale: 2)
        return String(localized: "\(issued.number), \(issued.client), \(amount) \(issued.currencyCode), issued \(Ledger.day(issued.issueDate))")
    }

    /// "Northwind, 2:30 hours unbilled, about $250.00", plus ", 2 entries already billed" when any are billed.
    static func clientRow(name: String, unbilledSeconds: Int, amount: String, billedEntries: Int) -> String {
        let hours = Ledger.hours(unbilledSeconds)
        guard billedEntries > 0 else {
            return String(localized: "\(name), \(hours) hours unbilled, about \(amount)")
        }
        return String(localized: "\(name), \(hours) hours unbilled, about \(amount), \(BillableCount.entries(billedEntries)) already billed")
    }

    /// "Subtotal $1,000.00, discount $100.00, VAT 20% $180.00, total due $1,080.00". Discount and tax appear
    /// only when given; each case is a whole sentence so translators keep the word order.
    static func totalsSummary(subtotal: String, discount: String?, taxTitle: String?, tax: String?, total: String) -> String {
        switch (discount, taxTitle, tax) {
        case let (discount?, taxTitle?, tax?):
            return String(localized: "Subtotal \(subtotal), discount \(discount), \(taxTitle) \(tax), total due \(total)")
        case let (discount?, _, _):
            return String(localized: "Subtotal \(subtotal), discount \(discount), total due \(total)")
        case let (_, taxTitle?, tax?):
            return String(localized: "Subtotal \(subtotal), \(taxTitle) \(tax), total due \(total)")
        default:
            return String(localized: "Subtotal \(subtotal), total due \(total)")
        }
    }

    static func announcement(for message: String) -> String {
        message.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// True when a status or error message has changed to something non-empty and should be spoken.
    static func shouldAnnounce(old: String?, new: String?) -> Bool {
        guard let new, !announcement(for: new).isEmpty else { return false }
        return new != old
    }
}
