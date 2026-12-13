import Foundation

/// An inline tag inside a segment (`<g id="1">`, `<x/>`, `<ph>`, `<pc>` …), compared by kind and id.
struct InlineTag: Hashable, Sendable, CustomStringConvertible {
    var kind: String
    var id: String

    /// How Parity shows the tag in text: `⟨1⟩`, or `⟨g⟩` when the tag has no id.
    var description: String { "⟨\(id.isEmpty ? kind : id)⟩" }
}

/// One run of segment content: translatable text or an inline tag.
enum Piece: Hashable, Sendable {
    case text(String)
    case tag(InlineTag)
}

/// Segment content as a sequence of text and tags.
struct SegmentText: Hashable, Sendable {
    var pieces: [Piece]

    init(_ pieces: [Piece] = []) { self.pieces = Self.merged(pieces) }

    /// Translatable text only, tags removed. Used by every text check.
    var plain: String {
        pieces.reduce(into: "") { result, piece in
            if case .text(let text) = piece { result += text }
        }
    }

    /// Text with tags drawn as `⟨id⟩`, for display and reports.
    var display: String {
        pieces.reduce(into: "") { result, piece in
            switch piece {
            case .text(let text): result += text
            case .tag(let tag): result += tag.description
            }
        }
    }

    var tags: [InlineTag] {
        pieces.compactMap { if case .tag(let tag) = $0 { tag } else { nil } }
    }

    var isBlank: Bool { plain.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && tags.isEmpty }

    /// Joins adjacent text runs in one pass (the parser delivers text in many small chunks).
    private static func merged(_ pieces: [Piece]) -> [Piece] {
        var out: [Piece] = []
        var buffer = ""
        for piece in pieces {
            switch piece {
            case .text(let text):
                buffer += text
            case .tag:
                if !buffer.isEmpty { out.append(.text(buffer)); buffer = "" }
                out.append(piece)
            }
        }
        if !buffer.isEmpty { out.append(.text(buffer)) }
        return out
    }
}

/// One translatable segment: a source and, if the translator wrote one, a target.
struct Segment: Identifiable, Hashable, Sendable {
    /// Unique within a check, even when a file repeats a unit id: `<file>#<index>:<unit>/<segment>`.
    var id: String { "\(fileName)#\(index):\(label)" }
    var fileName: String
    var unitID: String
    /// Segment id inside the unit (XLIFF 2.0 `segment@id`, 1.2 `mrk@mid`); empty when the unit is the segment.
    var segmentID: String
    /// 1-based position of the segment in its file.
    var index: Int
    var source: SegmentText
    var target: SegmentText?

    /// The id a translator searches for in the CAT tool.
    var label: String { segmentID.isEmpty ? unitID : "\(unitID)/\(segmentID)" }
}

/// A parsed bilingual file. The original file is never modified.
struct BilingualFile: Hashable, Sendable {
    var name: String
    var version: String
    var sourceLanguage: String
    var targetLanguage: String
    var segments: [Segment]
    /// Units marked `translate="no"`, skipped by every check.
    var skippedUnits: Int
}
