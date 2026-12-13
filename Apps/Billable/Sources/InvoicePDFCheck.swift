import PDFKit
import FoundryInvoice

/// Re-opens a rendered invoice PDF before the save panel is offered. Pure and callable from any isolation.
/// It checks what the renderer must have drawn (page count, number, client name, total due); it does not
/// judge whether the invoice is legally valid.
nonisolated enum InvoicePDFCheck {
    struct Report: Equatable, Sendable {
        let pageCount: Int
    }

    enum Problem: Error, Equatable, LocalizedError {
        case unreadable
        case pageCount(expected: Int, found: Int)
        case missing([String])

        var errorDescription: String? {
            switch self {
            case .unreadable:
                String(localized: "The invoice PDF could not be opened after rendering.")
            case .pageCount(let expected, let found):
                expected == 1
                    ? String(localized: "The invoice PDF has \(BillableCount.pages(found)); 1 was expected.")
                    : String(localized: "The invoice PDF has \(BillableCount.pages(found)); \(expected) were expected.")
            case .missing(let names):
                String(localized: "The invoice PDF is missing: \(names.joined(separator: ", ")).")
            }
        }
    }

    static func verify(_ data: Data, invoice: Invoice, expectedPages: Int) throws -> Report {
        guard let document = PDFDocument(data: data) else { throw Problem.unreadable }
        let found = document.pageCount
        guard expectedPages > 0, found == expectedPages else {
            throw Problem.pageCount(expected: expectedPages, found: found)
        }
        let haystack = normalised(document.string ?? "")
        let needles: [(name: String, text: String)] = [
            (String(localized: "number"), invoice.number),
            (String(localized: "client name"), invoice.clientName),
            (String(localized: "total due"), invoice.currency.format(invoice.totals.total)),
        ]
        let missing = needles.filter { !haystack.contains(normalised($0.text)) }.map(\.name)
        guard missing.isEmpty else { throw Problem.missing(missing) }
        return Report(pageCount: found)
    }

    /// Page count of PDF bytes that have already been checked, or nil if they do not parse.
    static func pageCount(of data: Data) -> Int? {
        PDFDocument(data: data)?.pageCount
    }

    /// Collapses every whitespace run (including newlines, no-break spaces U+00A0 and narrow no-break spaces U+202F)
    /// to one ASCII space, so text extraction differences in line breaks or spacing do not fail the check.
    static func normalised(_ text: String) -> String {
        text.split(whereSeparator: { $0.isWhitespace || $0 == "\u{00A0}" || $0 == "\u{202F}" })
            .joined(separator: " ")
    }
}
