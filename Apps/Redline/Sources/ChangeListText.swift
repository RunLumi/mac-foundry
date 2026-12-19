import AppKit
import FoundryCompare

/// Plain-text change list for email and chat. Numbers match the galley and the PDF.
enum ChangeListText {
    /// The header, one block per change in id order, and a scope note.
    static func text(for result: CompareResult) -> String {
        let summary = result.isIdentical
            ? String(localized: "No differences were found in the compared text.")
            : RedlineText.counts(result.summary)
        let header = "\(title(for: result))\n\(summary)"
        let blocks = [header] + result.changes.map(block)
        return blocks.joined(separator: "\n\n") + "\n\n" + scopeNote
    }

    /// The change list for what the window shows: a title, how many changes are shown, the filter and search
    /// that narrow them (each only when applied), the shown blocks in order, and the scope note.
    /// Each block is byte-identical to `text(for:)`'s block for that change.
    static func text(for result: CompareResult, shown: [Change], filter: ChangeFilter, query: String) -> String {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        var header = [
            title(for: result),
            String(localized: "\(shown.count) of \(result.changes.count) changes shown"),
        ]
        if filter != .all { header.append(String(localized: "Showing: \(filter.title)")) }
        if !trimmedQuery.isEmpty { header.append(String(localized: "Containing: “\(trimmedQuery)”")) }
        let paragraphs = [header.joined(separator: "\n")] + shown.map(block) + [scopeNote]
        return paragraphs.joined(separator: "\n\n")
    }

    /// Replaces the pasteboard contents with the change list as plain text.
    @MainActor
    static func copy(_ result: CompareResult, to pasteboard: NSPasteboard = .general) {
        pasteboard.clearContents()
        pasteboard.setString(text(for: result), forType: .string)
    }

    /// Replaces the pasteboard contents with the shown changes as plain text.
    @MainActor
    static func copy(_ result: CompareResult, shown: [Change], filter: ChangeFilter, query: String,
                     to pasteboard: NSPasteboard = .general) {
        pasteboard.clearContents()
        pasteboard.setString(text(for: result, shown: shown, filter: filter, query: query), forType: .string)
    }

    private static func title(for result: CompareResult) -> String {
        String(localized: "Redline: \(result.original.name) → \(result.revised.name)")
    }

    /// One change's block, byte-identical to that change's block in `text(for:)`.
    static func text(for change: Change) -> String {
        block(change)
    }

    /// Replaces the pasteboard contents with one change's block as plain text.
    @MainActor
    static func copy(change: Change, to pasteboard: NSPasteboard = .general) {
        pasteboard.clearContents()
        pasteboard.setString(text(for: change), forType: .string)
    }

    private static var scopeNote: String {
        String(localized: "Text comparison only; formatting, tables and images were not compared.")
    }

    private static func block(_ change: Change) -> String {
        let location = RedlineText.location(change)
        let locationPart = location.isEmpty ? "" : " — \(location)"
        var lines = ["[\(change.id)] \(RedlineText.kind(change.kind))\(locationPart)"]
        if !change.deletedText.isEmpty { lines.append("  − \(change.deletedText)") }
        if !change.insertedText.isEmpty { lines.append("  + \(change.insertedText)") }
        if !change.movedText.isEmpty { lines.append("  ⇅ \(change.movedText)") }
        return lines.joined(separator: "\n")
    }
}
