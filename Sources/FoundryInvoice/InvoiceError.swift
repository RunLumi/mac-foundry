import Foundation

/// Typed engine errors. Each message names the problem and what the user can do next.
public enum InvoiceError: Error, LocalizedError, Equatable, Sendable {
    case missingRequiredColumn(String)
    case noEntries(client: String)
    case unknownCurrency(String)
    case invalidRate(String)
    case invalidDiscount(String)
    case invalidTax(String)
    case invalidPattern(String)
    case numberAlreadyIssued(String)
    case alreadyBilled(entries: Int, invoices: [String])
    case tooManyLines(Int)
    case textTooLong(field: String, limit: Int)
    case pdfFailed
    case storeTooLarge
    case storeUnreadable(String)
    case unsupportedStoreVersion(Int)

    public var errorDescription: String? {
        switch self {
        case .missingRequiredColumn(let role):
            "No column is mapped to \(role). Choose one in the column mapping."
        case .noEntries(let client):
            "No billable entries are selected for \(client) in this date range."
        case .unknownCurrency(let code):
            "\"\(code)\" is not an ISO 4217 currency code (for example USD, EUR, GBP)."
        case .invalidRate(let detail):
            "Invalid hourly rate: \(detail)."
        case .invalidDiscount(let detail):
            "Invalid discount: \(detail)."
        case .invalidTax(let detail):
            "Invalid tax line: \(detail)."
        case .invalidPattern(let detail):
            "Invalid invoice number pattern: \(detail)."
        case .numberAlreadyIssued(let number):
            "Invoice number \(number) is already in the ledger. Raise the next sequence number in Settings."
        case .alreadyBilled(let count, let invoices):
            "\(count) selected \(count == 1 ? "entry was" : "entries were") already billed on "
                + invoices.joined(separator: ", ") + ". Exclude them or confirm that you mean to bill again."
        case .tooManyLines(let count):
            "This invoice would have \(count) lines; the limit is \(InvoiceLimits.maxLines). Group lines by project."
        case .textTooLong(let field, let limit):
            "\(field) is longer than \(limit) characters."
        case .pdfFailed:
            "Could not draw the invoice PDF."
        case .storeTooLarge:
            "The Billable data file is larger than 20 MB and was not loaded."
        case .storeUnreadable(let detail):
            "The Billable data file could not be read (\(detail)). It was not changed."
        case .unsupportedStoreVersion(let version):
            "The Billable data file is version \(version), newer than this app supports. It was not changed."
        }
    }
}

public enum InvoiceLimits {
    public static let maxLines = 2_000
    public static let maxPages = 200
    public static let maxBlockCharacters = 2_000
}
