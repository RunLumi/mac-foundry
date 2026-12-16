import FoundryCompare

/// User-visible wording for change kinds, locations and counts. The English output matches the engine's
/// `ChangeKind.label`, `Change.locationLabel` and `CompareSummary.countsLabel` exactly (tests pin this);
/// the engine keeps those English labels for the PDF export.
enum RedlineText {
    static func kind(_ kind: ChangeKind) -> String {
        switch kind {
        case .insertion: String(localized: "Insertion")
        case .deletion: String(localized: "Deletion")
        case .replacement: String(localized: "Replacement")
        case .move: String(localized: "Moved paragraph")
        }
    }

    /// Where a change sits: "¶3, p. 2", "original ¶4 → revised ¶5", and so on. Empty when it has no location.
    static func location(_ change: Change) -> String {
        switch (change.original, change.revised) {
        case let (old?, new?) where old == new: return paragraph(old)
        case let (old?, new?): return String(localized: "original \(paragraph(old)) → revised \(paragraph(new))")
        case let (old?, nil): return String(localized: "original \(paragraph(old))")
        case let (nil, new?): return String(localized: "revised \(paragraph(new))")
        case (nil, nil): return ""
        }
    }

    /// "12 changes: 4 insertions, 3 deletions, 5 replacements, 0 moves".
    static func counts(_ summary: CompareSummary) -> String {
        let total = changeCount(summary.totalChanges)
        let insertions = insertionCount(summary.insertions)
        let deletions = deletionCount(summary.deletions)
        let replacements = replacementCount(summary.replacements)
        let moves = moveCount(summary.moves)
        return String(localized: "\(total): \(insertions), \(deletions), \(replacements), \(moves)")
    }

    /// "1 change" or "12 changes".
    static func changeCount(_ count: Int) -> String {
        count == 1 ? String(localized: "1 change") : String(localized: "\(count) changes")
    }

    /// Separates the parts of a spoken sentence; a list separator, so it can be translated.
    static var listSeparator: String { String(localized: ", ") }

    private static func paragraph(_ location: DocumentLocation) -> String {
        if let page = location.page { return String(localized: "¶\(location.paragraph), p. \(page)") }
        return String(localized: "¶\(location.paragraph)")
    }

    private static func insertionCount(_ count: Int) -> String {
        count == 1 ? String(localized: "1 insertion") : String(localized: "\(count) insertions")
    }

    private static func deletionCount(_ count: Int) -> String {
        count == 1 ? String(localized: "1 deletion") : String(localized: "\(count) deletions")
    }

    private static func replacementCount(_ count: Int) -> String {
        count == 1 ? String(localized: "1 replacement") : String(localized: "\(count) replacements")
    }

    private static func moveCount(_ count: Int) -> String {
        count == 1 ? String(localized: "1 move") : String(localized: "\(count) moves")
    }
}
