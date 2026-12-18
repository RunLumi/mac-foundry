import Foundation

/// Which rows the row stack shows, independent of the text query.
enum RowScope: String, CaseIterable, Identifiable {
    case all, problems, excluded

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: String(localized: "All")
        case .problems: String(localized: "Problems")
        case .excluded: String(localized: "Excluded")
        }
    }
}

/// Pure filtering and labelling for the row stack. Holds no state, so it runs off the main actor.
enum RowFilter {
    /// Rows in original order that are in `scope` and match `query`.
    nonisolated static func matching(_ items: [RowItem], query: String, scope: RowScope,
                                     problemRows: Set<Int>, excludedRows: Set<Int>) -> [RowItem] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return items.filter { item in
            inScope(item.id, scope: scope, problemRows: problemRows, excludedRows: excludedRows)
                && matchesQuery(item, needle: needle)
        }
    }

    /// VoiceOver text for one row in the stack, for example "Row 3, excluded, has problems".
    nonisolated static func accessibilitySummary(row: Int, isIncluded: Bool, hasProblems: Bool, isOnProof: Bool) -> String {
        var parts = [String(localized: "Row \(row)"),
                     isIncluded ? String(localized: "included") : String(localized: "excluded")]
        if hasProblems { parts.append(String(localized: "has problems")) }
        if isOnProof { parts.append(String(localized: "on the proof")) }
        return parts.joined(separator: ", ")
    }

    private nonisolated static func inScope(_ row: Int, scope: RowScope,
                                            problemRows: Set<Int>, excludedRows: Set<Int>) -> Bool {
        switch scope {
        case .all: return true
        case .problems: return problemRows.contains(row)
        case .excluded: return excludedRows.contains(row)
        }
    }

    /// An empty needle matches everything. An all-digit needle also matches the row whose id it names.
    private nonisolated static func matchesQuery(_ item: RowItem, needle: String) -> Bool {
        guard !needle.isEmpty else { return true }
        if isDigits(needle), let number = Int(needle), number == item.id { return true }
        return item.values.contains { contains($0, needle: needle) }
    }

    private nonisolated static func isDigits(_ text: String) -> Bool {
        text.allSatisfy { $0.isASCII && $0.isNumber }
    }

    private nonisolated static func contains(_ cell: String, needle: String) -> Bool {
        cell.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil
    }
}
