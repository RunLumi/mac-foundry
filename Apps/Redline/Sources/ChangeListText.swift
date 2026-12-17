import AppKit
import FoundryCompare

/// Plain-text change list for email and chat. Numbers match the galley and the PDF.
enum ChangeListText {
    /// The header, one block per change in id order, and a scope note.
    static func text(for result: CompareResult) -> String {
        let summary = result.isIdentical
            ? String(localized: "No differences were found in the compared text.")
            : RedlineText.counts(result.summary)
        let title = String(localized: "Redline: \(result.original.name) → \(result.revised.name)")
        let header = "\(title)\n\(summary)"
        let blocks = [header] + result.changes.map(block)
        return blocks.joined(separator: "\n\n") + "\n\n" + scopeNote
    }

    /// Replaces the pasteboard contents with the change list as plain text.
    @MainActor
    static func copy(_ result: CompareResult, to pasteboard: NSPasteboard = .general) {
        pasteboard.clearContents()
        pasteboard.setString(text(for: result), forType: .string)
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
