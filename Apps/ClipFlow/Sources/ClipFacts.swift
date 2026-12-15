import Foundation

/// Pure facts about a clip's text for the reading pane. No UI and no storage.
struct ClipFacts: Equatable {
    enum Kind: Equatable {
        case link
        case emailAddress
        case number
        case multiline
        case text

        var title: String {
            switch self {
            case .link: String(localized: "Link")
            case .emailAddress: String(localized: "Email address")
            case .number: String(localized: "Number")
            case .multiline: String(localized: "Multi-line text")
            case .text: String(localized: "Text")
            }
        }

        var systemImage: String {
            switch self {
            case .link: "link"
            case .emailAddress: "envelope"
            case .number: "number"
            case .multiline: "text.alignleft"
            case .text: "text.quote"
            }
        }
    }

    private static let emailPattern = #"^[^@\s]+@[^@\s]+\.[^@\s]+$"#
    private static let numberPattern = #"^[+-]?\d+([.,' ]\d+)*$"#

    let kind: Kind
    let characters: Int
    let words: Int
    let lines: Int
    let edgeWhitespaceNote: String?

    init(text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        kind = Self.classify(trimmed)
        characters = text.count
        words = Self.countWords(in: text)
        lines = Self.countLines(in: text)
        edgeWhitespaceNote = Self.edgeNote(for: text)
    }

    /// For example "42 characters · 7 words · 2 lines".
    var summary: String {
        [ClipCount.characters(characters), ClipCount.words(words), ClipCount.lines(lines)]
            .joined(separator: " · ")
    }

    private static func classify(_ trimmed: String) -> Kind {
        if isSingleToken(trimmed), isWebLink(trimmed) { return .link }
        if isSingleToken(trimmed), matches(trimmed, pattern: emailPattern) { return .emailAddress }
        if matches(trimmed, pattern: numberPattern) { return .number }
        if trimmed.contains(where: { $0.isNewline }) { return .multiline }
        return .text
    }

    private static func isSingleToken(_ text: String) -> Bool {
        !text.isEmpty && !text.contains(where: { $0.isWhitespace })
    }

    private static func isWebLink(_ text: String) -> Bool {
        guard let url = URL(string: text),
              let scheme = url.scheme?.lowercased(),
              ["http", "https"].contains(scheme) else { return false }
        return !(url.host ?? "").isEmpty
    }

    private static func matches(_ text: String, pattern: String) -> Bool {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return false }
        return regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil
    }

    private static func countWords(in text: String) -> Int {
        var count = 0
        text.enumerateSubstrings(in: text.startIndex..<text.endIndex, options: .byWords) { _, _, _, _ in
            count += 1
        }
        return count
    }

    /// A trailing line break ends the last line and does not start a new one.
    private static func countLines(in text: String) -> Int {
        var body = Substring(text)
        if body.last?.isNewline == true { body = body.dropLast() }
        return 1 + body.filter { $0.isNewline }.count
    }

    private static func edgeNote(for text: String) -> String? {
        if let last = text.last {
            if last.isNewline { return String(localized: "Ends with a line break.") }
            if last.isWhitespace { return String(localized: "Ends with spaces.") }
        }
        if let first = text.first, first.isWhitespace {
            return String(localized: "Starts with spaces or a line break.")
        }
        return nil
    }
}
