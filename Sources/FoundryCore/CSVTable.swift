import Foundation

/// A header-plus-rows table read from RFC 4180 CSV: quoted fields, doubled quotes, embedded newlines.
/// Used by Form Merge (rows → PDFs) and Billable (time entries → invoices).
public struct CSVTable: Sendable, Equatable {
    public let headers: [String]
    /// Every row has exactly `headers.count` values; short rows are padded with "".
    public let rows: [[String]]

    public static let maxBytes = 20_000_000
    public static let maxRows = 100_000
    public static let maxColumns = 500

    public init(headers: [String], rows: [[String]]) {
        self.headers = headers
        self.rows = rows
    }

    /// Index of the first header equal to `name`, ignoring case, spaces, underscores and hyphens.
    public func column(_ name: String) -> Int? {
        let key = Self.normalize(name)
        return headers.firstIndex { Self.normalize($0) == key }
    }

    public static func normalize(_ header: String) -> String {
        header.lowercased().filter { $0.isLetter || $0.isNumber }
    }

    public static func read(_ url: URL) throws -> CSVTable {
        let data = try LocalFiles.withAccess(to: url) { try Data(contentsOf: $0, options: .mappedIfSafe) }
        guard data.count <= maxBytes else { throw CSVError.tooLarge }
        guard let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .windowsCP1252) else {
            throw CSVError.unreadableEncoding
        }
        return try parse(text)
    }

    /// Parses text whose first non-empty record is the header. The delimiter is the first of
    /// comma, semicolon or tab found outside quotes in the header line.
    public static func parse(_ input: String, delimiter explicit: Character? = nil) throws -> CSVTable {
        var text = input
        if text.hasPrefix("\u{FEFF}") { text.removeFirst() }
        let delimiter = explicit ?? detectDelimiter(text)
        var records: [[String]] = [], row: [String] = [], field = ""
        var quoted = false, closed = false, line = 1
        var iterator = text.makeIterator()
        var pending: Character? = nil
        func next() -> Character? {
            if let p = pending { pending = nil; return p }
            return iterator.next()
        }
        func endRecord() throws {
            row.append(field); field = ""; closed = false
            if !(row.count == 1 && row[0].isEmpty) {
                guard row.count <= maxColumns else { throw CSVError.tooManyColumns }
                records.append(row)
                guard records.count <= maxRows + 1 else { throw CSVError.tooManyRows }
            }
            row = []
        }
        while let c = next() {
            if quoted {
                if c == "\"" {
                    if let following = next() {
                        if following == "\"" { field.append("\"") } else { quoted = false; closed = true; pending = following }
                    } else { quoted = false; closed = true }
                } else {
                    if c == "\n" || c == "\r\n" || c == "\r" { line += 1 }
                    field.append(c)
                }
            } else if c == delimiter {
                row.append(field); field = ""; closed = false
            } else if c == "\n" || c == "\r\n" || c == "\r" {
                try endRecord(); line += 1
            } else if c == "\"" && field.isEmpty && !closed {
                quoted = true
            } else if closed {
                throw CSVError.malformedQuote(line: line)
            } else {
                field.append(c)
            }
        }
        guard !quoted else { throw CSVError.malformedQuote(line: line) }
        if !field.isEmpty || !row.isEmpty || closed { try endRecord() }
        guard let header = records.first else { throw CSVError.empty }
        let headers = header.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        guard headers.contains(where: { !$0.isEmpty }) else { throw CSVError.empty }
        var rows: [[String]] = []
        rows.reserveCapacity(records.count - 1)
        for (offset, record) in records.dropFirst().enumerated() {
            guard record.count <= headers.count else { throw CSVError.extraFields(row: offset + 2) }
            rows.append(record + Array(repeating: "", count: headers.count - record.count))
        }
        return CSVTable(headers: headers, rows: rows)
    }

    static func detectDelimiter(_ text: String) -> Character {
        var quoted = false
        var sawContent = false
        for c in text {
            if c == "\"" { quoted.toggle(); sawContent = true; continue }
            if quoted { continue }
            if c == "\n" || c == "\r\n" || c == "\r" {
                if sawContent { break }
                continue
            }
            if c == "," || c == ";" || c == "\t" { return c }
            sawContent = true
        }
        return ","
    }

    /// Writes RFC 4180 CSV, quoting any field that needs it. Text that a spreadsheet would run as a
    /// formula (leading `=`, `+`, `-`, `@`, tab, CR or LF, including after leading whitespace) gets
    /// a leading apostrophe; plain decimal numbers such as "-342.75" are left as they are.
    public static func encode(headers: [String], rows: [[String]], neutralizeFormulas: Bool = true) -> String {
        func quote(_ raw: String) -> String {
            let value = neutralizeFormulas ? neutralized(raw) : raw
            guard value.contains(where: { $0 == "," || $0 == "\"" || $0 == "\n" || $0 == "\r" || $0 == "\r\n" }) else { return value }
            return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return ([headers] + rows).map { $0.map(quote).joined(separator: ",") }.joined(separator: "\r\n") + "\r\n"
    }

    static func neutralized(_ value: String) -> String {
        guard let first = value.unicodeScalars.first else { return value }
        let leading = value.unicodeScalars.drop(while: { $0 == " " || $0 == "\t" || $0 == "\r" || $0 == "\n" })
        let dangerousFirst = "=+-@\t\r\n".unicodeScalars.contains(first)
        let dangerousAfterWhitespace = leading.first.map { "=+-@".unicodeScalars.contains($0) } ?? false
        guard dangerousFirst || dangerousAfterWhitespace else { return value }
        if isPlainDecimal(value) { return value }
        return "'" + value
    }

    private static func isPlainDecimal(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return false }
        var index = trimmed.startIndex
        if trimmed[index] == "+" || trimmed[index] == "-" {
            trimmed.formIndex(after: &index)
            guard index < trimmed.endIndex else { return false }
        }
        var digits = 0
        while index < trimmed.endIndex, trimmed[index].isASCII, trimmed[index].isNumber {
            digits += 1
            trimmed.formIndex(after: &index)
        }
        if index < trimmed.endIndex, trimmed[index] == "." {
            trimmed.formIndex(after: &index)
            while index < trimmed.endIndex, trimmed[index].isASCII, trimmed[index].isNumber {
                digits += 1
                trimmed.formIndex(after: &index)
            }
        }
        return digits > 0 && index == trimmed.endIndex
    }
}

public enum CSVError: Error, LocalizedError, Equatable {
    case empty, tooLarge, tooManyRows, tooManyColumns, unreadableEncoding
    case malformedQuote(line: Int)
    case extraFields(row: Int)

    public var errorDescription: String? {
        switch self {
        case .empty: "The CSV has no header row."
        case .tooLarge: "The CSV is larger than 20 MB."
        case .tooManyRows: "The CSV has more than 100,000 rows."
        case .tooManyColumns: "The CSV has more than 500 columns."
        case .unreadableEncoding: "The CSV is not UTF-8 or Windows Latin-1 text."
        case .malformedQuote(let line): "Malformed quoted field near line \(line)."
        case .extraFields(let row): "Row \(row) has more fields than the header."
        }
    }
}
