import Foundation
import FoundryCompare

/// One row per change for a spreadsheet negotiation log. Numbers match the galley, change list and PDF.
enum ChangeListCSV {
    /// Characters that make a spreadsheet treat a cell as a formula; the cell is prefixed with an apostrophe.
    private static let formulaTriggers: Set<Unicode.Scalar> = ["=", "+", "-", "@", "\t", "\r"]
    /// Characters that require RFC 4180 quoting.
    private static let quotingTriggers: Set<Unicode.Scalar> = [",", "\"", "\r", "\n"]

    /// A header row, then one row per change in id order (never filtered). Every row ends with CRLF.
    static func text(for result: CompareResult) -> String {
        let header = [
            String(localized: "Change"),
            String(localized: "Kind"),
            String(localized: "Original location"),
            String(localized: "Revised location"),
            String(localized: "Deleted text"),
            String(localized: "Inserted text"),
            String(localized: "Moved text"),
        ]
        let rows = [header] + result.changes.map(row)
        return rows.map { cells in cells.map(field).joined(separator: ",") + "\r\n" }.joined()
    }

    /// The CSV text as UTF-8 with a byte order mark, so spreadsheet apps read accents correctly.
    static func data(for result: CompareResult) -> Data {
        let byteOrderMark = Data([0xEF, 0xBB, 0xBF])
        return byteOrderMark + Data(text(for: result).utf8)
    }

    /// One cell, escaped for a spreadsheet: formula triggers are neutralised first, then RFC 4180 quoting applies.
    static func field(_ value: String) -> String {
        var cell = value
        if let first = value.unicodeScalars.first, formulaTriggers.contains(first) {
            cell = "'" + value
        }
        guard cell.unicodeScalars.contains(where: { quotingTriggers.contains($0) }) else { return cell }
        return "\"" + cell.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    /// The save panel's file name, without a path. `original` and `revised` are the document names as given.
    static func exportName(original: String, revised: String) -> String {
        "Redline – \(original) vs \(revised).csv"
    }

    private static func row(_ change: Change) -> [String] {
        [
            String(change.id),
            RedlineText.kind(change.kind),
            location(change.original),
            location(change.revised),
            change.deletedText,
            change.insertedText,
            change.movedText,
        ]
    }

    /// The same wording RedlineText uses for a single paragraph: "¶3, p. 2" or "¶3". Empty when nil.
    private static func location(_ location: DocumentLocation?) -> String {
        guard let location else { return "" }
        if let page = location.page { return String(localized: "¶\(location.paragraph), p. \(page)") }
        return String(localized: "¶\(location.paragraph)")
    }
}
