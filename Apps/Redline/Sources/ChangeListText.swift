import AppKit
import FoundryCompare

/// Plain-text change list for email and chat. Numbers match the galley and the PDF.
enum ChangeListText {
    /// The header, one block per change in id order, and a scope note.
    static func text(for result: CompareResult) -> String {
        let summary = result.isIdentical
            ? "No differences were found in the compared text."
            : result.summary.countsLabel
        let header = "Redline: \(result.original.name) → \(result.revised.name)\n\(summary)"
        let blocks = [header] + result.changes.map(block)
        return blocks.joined(separator: "\n\n") + "\n\n" + scopeNote
    }

    /// Replaces the pasteboard contents with the change list as plain text.
    @MainActor
    static func copy(_ result: CompareResult, to pasteboard: NSPasteboard = .general) {
        pasteboard.clearContents()
        pasteboard.setString(text(for: result), forType: .string)
    }

    private static let scopeNote = "Text comparison only; formatting, tables and images were not compared."

    private static func block(_ change: Change) -> String {
        let location = change.locationLabel.isEmpty ? "" : " — \(change.locationLabel)"
        var lines = ["[\(change.id)] \(change.kind.label)\(location)"]
        if !change.deletedText.isEmpty { lines.append("  − \(change.deletedText)") }
        if !change.insertedText.isEmpty { lines.append("  + \(change.insertedText)") }
        if !change.movedText.isEmpty { lines.append("  ⇅ \(change.movedText)") }
        return lines.joined(separator: "\n")
    }
}
