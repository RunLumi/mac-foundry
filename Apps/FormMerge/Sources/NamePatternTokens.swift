import Foundation

/// Builds file-name pattern tokens that `NamePattern` reads back exactly.
nonisolated enum NamePatternTokens {
    /// Columns that can be inserted into a pattern: unique (first occurrence order kept), non-empty after
    /// trimming, and free of braces, which cannot round-trip through the pattern syntax. A column named
    /// "row" is also left out, because the engine reads `{row}` as the row number, not as that column.
    static func insertableColumns(_ headers: [String]) -> [String] {
        var seen = Set<String>()
        return headers.filter { header in
            guard !header.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  !header.contains("{"), !header.contains("}"),
                  header.trimmingCharacters(in: .whitespaces).lowercased() != "row",
                  seen.insert(header).inserted
            else { return false }
            return true
        }
    }

    /// The token for a column, such as `{Last Name}`.
    static func token(for column: String) -> String {
        "{\(column)}"
    }

    /// The row-number token, read by the engine as the 1-based data row number.
    static let rowToken = "{row}"

    /// Appends `token` to `pattern`, joined by " - " unless the pattern already ends with a separator.
    static func inserting(_ token: String, into pattern: String) -> String {
        var base = pattern
        while let last = base.last, last.isWhitespace { base.removeLast() }
        guard let last = base.last else { return token }
        switch last {
        case "-":
            return base + " " + token
        case "_", ".":
            return base + token
        default:
            return base + " - " + token
        }
    }
}
