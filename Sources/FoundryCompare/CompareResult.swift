import Foundation

public enum ChangeKind: String, Sendable, CaseIterable {
    case insertion, deletion, replacement, move

    public var label: String {
        switch self {
        case .insertion: "Insertion"
        case .deletion: "Deletion"
        case .replacement: "Replacement"
        case .move: "Moved paragraph"
        }
    }
}

/// Where a change sits in one source document. Paragraph is 1-based; page is known for PDFs only.
public struct DocumentLocation: Sendable, Equatable, Hashable {
    public let paragraph: Int
    public let page: Int?

    public init(paragraph: Int, page: Int?) {
        self.paragraph = paragraph
        self.page = page
    }

    public var label: String {
        if let page { return "¶\(paragraph), p. \(page)" }
        return "¶\(paragraph)"
    }
}

public struct Change: Sendable, Equatable, Identifiable {
    /// 1-based change number in reading order; the same number marks the change in the redline.
    public let id: Int
    public let kind: ChangeKind
    public let deletedText: String
    public let insertedText: String
    /// Text of a moved paragraph (moves only).
    public let movedText: String
    /// Location in the original. Nil for a pure insertion.
    public let original: DocumentLocation?
    /// Location in the revised version. Nil for a pure deletion.
    public let revised: DocumentLocation?
    public let contextBefore: String
    public let contextAfter: String
    public let wordsRemoved: Int
    public let wordsAdded: Int
    /// Index into `CompareResult.paragraphs` where the change first appears.
    public let redlineParagraph: Int

    public var locationLabel: String {
        switch (original, revised) {
        case let (old?, new?) where old == new: return old.label
        case let (old?, new?): return "original \(old.label) → revised \(new.label)"
        case let (old?, nil): return "original \(old.label)"
        case let (nil, new?): return "revised \(new.label)"
        case (nil, nil): return ""
        }
    }
}

public enum SegmentKind: String, Sendable {
    /// Text present in both versions.
    case unchanged
    case inserted
    case deleted
    /// A paragraph moved without edits (shown once, at its new position).
    case moved
    /// "[n]" change number placed before each change.
    case marker
    /// Editorial note such as "Moved from original ¶4".
    case note
}

public struct RedlineSegment: Sendable, Equatable {
    public let kind: SegmentKind
    public internal(set) var text: String
    public let changeID: Int?
}

public struct RedlineParagraph: Sendable, Equatable, Identifiable {
    public let id: Int
    public let segments: [RedlineSegment]

    public var hasChanges: Bool { segments.contains { $0.changeID != nil } }
    public var changeIDs: [Int] {
        var seen: [Int] = []
        for id in segments.compactMap(\.changeID) where !seen.contains(id) { seen.append(id) }
        return seen
    }
}

public struct CompareSummary: Sendable, Equatable {
    public let insertions: Int
    public let deletions: Int
    public let replacements: Int
    public let moves: Int
    public let wordsAdded: Int
    public let wordsRemoved: Int

    public var totalChanges: Int { insertions + deletions + replacements + moves }

    init(_ changes: [Change]) {
        insertions = changes.filter { $0.kind == .insertion }.count
        deletions = changes.filter { $0.kind == .deletion }.count
        replacements = changes.filter { $0.kind == .replacement }.count
        moves = changes.filter { $0.kind == .move }.count
        wordsAdded = changes.reduce(0) { $0 + $1.wordsAdded }
        wordsRemoved = changes.reduce(0) { $0 + $1.wordsRemoved }
    }

    /// e.g. "12 changes: 4 insertions, 3 deletions, 5 replacements, 0 moves".
    public var countsLabel: String {
        func count(_ n: Int, _ noun: String) -> String { "\(n) \(noun)\(n == 1 ? "" : "s")" }
        return "\(count(totalChanges, "change")): \(count(insertions, "insertion")), "
            + "\(count(deletions, "deletion")), \(count(replacements, "replacement")), \(count(moves, "move"))"
    }
}

public struct DocumentInfo: Sendable, Equatable {
    public let name: String
    public let format: SourceFormat
    public let sha256: String
    public let pageCount: Int?
    public let paragraphCount: Int
    public let wordCount: Int
}

public struct CompareResult: Sendable, Equatable {
    public let original: DocumentInfo
    public let revised: DocumentInfo
    /// The redline in reading order: revised text with deletions, insertions and move notes inline.
    public let paragraphs: [RedlineParagraph]
    public let changes: [Change]
    public let summary: CompareSummary

    public var isIdentical: Bool { changes.isEmpty }

    public func change(_ id: Int) -> Change? {
        changes.indices.contains(id - 1) ? changes[id - 1] : nil
    }
}
