import Foundation
import FoundryCore

/// A file-name pattern such as `{Last Name} - {First Name}` or `Row {row}`.
/// `{row}` is always the 1-based data row number; any other token names a CSV column.
public struct NamePattern: Sendable, Equatable {
    public enum Part: Sendable, Equatable {
        case literal(String)
        case column(String)
        case rowNumber
    }

    public let source: String
    public let parts: [Part]

    public init(_ source: String) {
        self.source = source
        self.parts = Self.parse(source)
    }

    static func parse(_ source: String) -> [Part] {
        var parts: [Part] = []
        var rest = Substring(source)
        while let open = rest.firstIndex(of: "{") {
            guard let close = rest[open...].firstIndex(of: "}") else { break }
            if open > rest.startIndex { parts.append(.literal(String(rest[rest.startIndex..<open]))) }
            let token = rest[rest.index(after: open)..<close].trimmingCharacters(in: .whitespaces)
            parts.append(token.lowercased() == "row" ? .rowNumber : .column(token))
            rest = rest[rest.index(after: close)...]
        }
        if !rest.isEmpty { parts.append(.literal(String(rest))) }
        return parts
    }

    /// Tokens that match no header, exactly or by normalised name.
    public func unknownColumns(in headers: [String]) -> [String] {
        parts.compactMap { part in
            guard case .column(let name) = part else { return nil }
            return Self.index(of: name, in: headers) == nil ? name : nil
        }
    }

    /// Columns the pattern reads.
    public func columns(in headers: [String]) -> [String] {
        parts.compactMap { part in
            guard case .column(let name) = part, let index = Self.index(of: name, in: headers) else { return nil }
            return headers[index]
        }
    }

    /// The raw (unsanitised) name for one row. `row` is 1-based.
    public func render(row: Int, values: [String], headers: [String]) -> String {
        parts.map { part -> String in
            switch part {
            case .literal(let text): return text
            case .rowNumber: return String(row)
            case .column(let name):
                guard let index = Self.index(of: name, in: headers), values.indices.contains(index) else { return "" }
                return values[index]
            }
        }.joined()
    }

    static func index(of name: String, in headers: [String]) -> Int? {
        headers.firstIndex(of: name) ?? CSVTable(headers: headers, rows: []).column(name)
    }
}

public enum FileNaming {
    public static let maxCharacters = 120
    static let maxBytes = 200

    /// Makes a safe base name: `/` and `:` become `-`, control characters become spaces,
    /// whitespace collapses, leading dots go, a trailing `.pdf` is dropped and the length is capped.
    /// Returns "" when nothing usable remains.
    public static func sanitize(_ raw: String) -> String {
        var scalars = String.UnicodeScalarView()
        for scalar in raw.unicodeScalars {
            if scalar == "/" || scalar == ":" { scalars.append("-") }
            else if CharacterSet.controlCharacters.contains(scalar) { scalars.append(" ") }
            else { scalars.append(scalar) }
        }
        var name = String(scalars).split(whereSeparator: \.isWhitespace).joined(separator: " ")
        while name.hasPrefix(".") || name.hasPrefix(" ") { name.removeFirst() }
        if name.lowercased().hasSuffix(".pdf") { name.removeLast(4) }
        name = cap(name)
        while name.hasSuffix(" ") || name.hasSuffix(".") { name.removeLast() }
        return name
    }

    static func cap(_ name: String) -> String {
        var result = ""
        for character in name {
            guard result.count < maxCharacters, result.utf8.count + character.utf8.count <= maxBytes else { break }
            result.append(character)
        }
        return result
    }

    /// `base`, then `base (2)`, `base (3)` …
    public static func candidate(_ base: String, attempt: Int) -> String {
        attempt <= 1 ? base : "\(base) (\(attempt))"
    }

    /// Makes names unique ignoring case and Unicode normalisation, as APFS does by default.
    public static func uniqued(_ names: [String]) -> [String] {
        var taken = Set<String>()
        return names.map { base in
            var attempt = 1
            while taken.contains(key(candidate(base, attempt: attempt))) { attempt += 1 }
            let name = candidate(base, attempt: attempt)
            taken.insert(key(name))
            return name
        }
    }

    static func key(_ name: String) -> String { name.precomposedStringWithCanonicalMapping.lowercased() }
}
