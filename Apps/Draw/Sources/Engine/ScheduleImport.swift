import Foundation

/// Reads a schedule of values from CSV (or tab/semicolon separated text) exported from a spreadsheet.
struct ImportedSchedule: Equatable, Sendable {
    var lines: [Line]
    /// Rows that were not imported, each with the reason, for the user to read.
    var skipped: [String]
    var totalCents: Cents { lines.reduce(0) { $0 + $1.scheduledCents } }
}

enum ScheduleImport {
    static let maxBytes = 2 * 1024 * 1024
    static let maxRows = 5_000

    enum Failure: Error, Equatable, LocalizedError {
        case tooLarge
        case notText
        case noLines

        var errorDescription: String? {
            switch self {
            case .tooLarge: "This file is larger than 2 MB, which is too large for a schedule of values."
            case .notText: "Draw could not read this file as text. Export the schedule from your spreadsheet as CSV."
            case .noLines: "Draw found no lines with a description and a dollar amount in this file."
            }
        }
    }

    static func load(_ url: URL) throws -> ImportedSchedule {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        // Read one byte past the limit so an oversized file is rejected without loading all of it.
        let data = try handle.read(upToCount: maxBytes + 1) ?? Data()
        return try parse(data)
    }

    static func parse(_ data: Data) throws -> ImportedSchedule {
        guard data.count <= maxBytes else { throw Failure.tooLarge }
        guard let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .isoLatin1),
              !text.contains("\u{0}") else { throw Failure.notText }
        return try parse(text)
    }

    static func parse(_ text: String) throws -> ImportedSchedule {
        var rows = records(text.replacingOccurrences(of: "\u{FEFF}", with: ""))
        rows.removeAll { $0.allSatisfy { $0.trimmingCharacters(in: .whitespaces).isEmpty } }
        guard !rows.isEmpty else { throw Failure.noLines }
        let columns = columnMap(for: rows[0])
        let body = columns.hasHeader ? Array(rows.dropFirst()) : rows
        var lines: [Line] = []
        var skipped: [String] = []
        for (offset, row) in body.prefix(maxRows).enumerated() {
            let rowNumber = offset + (columns.hasHeader ? 2 : 1)
            let number = cell(row, columns.number)
            let title = cell(row, columns.title)
            let valueText = cell(row, columns.value)
            let label = title.isEmpty ? number : title
            if isTotalRow(label) {
                skipped.append("Row \(rowNumber): “\(shortened(label))” is a total row, so it was left out.")
                continue
            }
            guard let cents = Money.parse(valueText) else {
                if !title.isEmpty || !valueText.isEmpty {
                    skipped.append("Row \(rowNumber): no dollar amount in “\(shortened(valueText.isEmpty ? title : valueText))”.")
                }
                continue
            }
            guard !title.isEmpty || !number.isEmpty else {
                skipped.append("Row \(rowNumber): an amount with no item number or description.")
                continue
            }
            lines.append(Line(number: number, title: title, scheduledCents: cents))
        }
        if body.count > maxRows { skipped.append("Only the first \(maxRows) rows were read.") }
        guard !lines.isEmpty else { throw Failure.noLines }
        return ImportedSchedule(lines: lines, skipped: skipped)
    }

    // MARK: Columns

    private struct Columns {
        var number: Int?
        var title: Int?
        var value: Int?
        var hasHeader: Bool
    }

    private static func columnMap(for first: [String]) -> Columns {
        let names = first.map { $0.lowercased().trimmingCharacters(in: .whitespaces) }
        let looksLikeData = first.contains { Money.parse($0) != nil && $0.contains(where: \.isNumber) }
        /// The first column matching the highest-priority key, so "Scheduled Value" beats "Unit Price" wherever it sits.
        func find(_ keys: [String], excluding taken: Set<Int> = []) -> Int? {
            for key in keys {
                if let index = names.indices.first(where: { !taken.contains($0) && names[$0].contains(key) }) { return index }
            }
            return nil
        }
        let value = find(["scheduled value", "scheduled", "contract value", "contract amount", "value", "amount", "cost", "price", "total"])
        let title = find(["description", "scope", "work", "name", "task"], excluding: Set([value].compactMap { $0 }))
        let numberNames: Set<String> = ["#", "no", "no.", "item", "item no", "item no.", "item #", "item number", "line", "line no", "line no.", "line #", "number", "code", "cost code", "sov", "sov #"]
        let number = names.indices.first { !([value, title].contains($0)) && numberNames.contains(names[$0]) }
        if !looksLikeData, value != nil || title != nil {
            let fallbackTitle = names.indices.first { $0 != number && $0 != value }
            return Columns(number: number, title: title ?? fallbackTitle, value: value ?? names.indices.last, hasHeader: true)
        }
        // No header row: number, description, amount.
        switch first.count {
        case 1: return Columns(number: nil, title: 0, value: nil, hasHeader: false)
        case 2: return Columns(number: nil, title: 0, value: 1, hasHeader: false)
        default: return Columns(number: 0, title: 1, value: first.count - 1, hasHeader: false)
        }
    }

    /// "Total", "Subtotal", "Grand total", "Total contract sum": a spreadsheet's own sum row, not a line of work.
    private static func isTotalRow(_ label: String) -> Bool {
        let text = label.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: " :"))
        return ["total", "subtotal", "sub-total", "grand total", "total contract", "total contract sum", "total contract value", "total contract amount"].contains(text)
    }

    /// Keeps a message readable when a cell holds a huge value.
    private static func shortened(_ text: String) -> String {
        text.count > 60 ? String(text.prefix(60)) + "…" : text
    }

    private static func cell(_ row: [String], _ index: Int?) -> String {
        guard let index, row.indices.contains(index) else { return "" }
        return row[index].trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: CSV records

    /// Splits text into records of fields, honouring quotes and quoted line breaks. The delimiter is
    /// whichever of comma, tab and semicolon the first line uses most.
    static func records(_ text: String) -> [[String]] {
        let firstLine = text.prefix { $0 != "\n" && $0 != "\r" }
        let candidates: [Character] = [",", "\t", ";"]
        let chosen = candidates.max { a, b in firstLine.filter { $0 == a }.count < firstLine.filter { $0 == b }.count } ?? ","
        var rows: [[String]] = []
        var field = "", row: [String] = []
        var quoted = false
        var iterator = text.makeIterator()
        var pending: Character?
        func next() -> Character? { if let p = pending { pending = nil; return p }; return iterator.next() }
        while let character = next() {
            if quoted {
                if character == "\"" {
                    if let following = next() {
                        if following == "\"" { field.append("\"") } else { quoted = false; pending = following }
                    } else { quoted = false }
                } else { field.append(character) }
            } else if character == "\"" && field.trimmingCharacters(in: .whitespaces).isEmpty {
                field = ""
                quoted = true
            } else if character == chosen {
                row.append(field); field = ""
            } else if character == "\n" || character == "\r\n" || character == "\r" {
                row.append(field); field = ""
                rows.append(row); row = []
            } else {
                field.append(character)
            }
            if rows.count > maxRows + 2 { break }
        }
        if !field.isEmpty || !row.isEmpty { row.append(field); rows.append(row) }
        return rows
    }
}
