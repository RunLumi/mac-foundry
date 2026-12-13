import Foundation

/// A number as written in a segment, with its digits normalised so that 1,250 / 1.250 / 1 250 / ١٢٥٠ compare equal.
struct NumberToken: Hashable, Sendable {
    var written: String
    var digits: String
}

/// Locale-independent token finders used by the checks.
enum TextTokens {
    // Groups separated by a space only when they are thousands groups ("10 000"), so "3 4" stays two numbers.
    private static let numberPattern = try! NSRegularExpression(
        pattern: #"\d{1,3}(?:[    ]\d{3})+(?:[.,]\d+)?(?!\d)|\d+(?:[.,'   ’]\d+)*"#)
    private static let urlPattern = try! NSRegularExpression(
        // Bounded and anchored to the start of a run, so a long run of letters cannot cause quadratic scanning.
        pattern: #"(?:https?://|www\.)[^\s<>"]{0,2048}[^\s<>".,;:!?)\]]|(?<![A-Za-z0-9._%+-])[A-Za-z0-9._%+-]{1,64}@[A-Za-z0-9.-]{1,253}\.[A-Za-z]{2,24}(?![A-Za-z])"#)

    static func numbers(in text: String) -> [NumberToken] {
        matches(numberPattern, in: text).map { written in
            NumberToken(written: written, digits: String(written.compactMap { $0.wholeNumberValue }.map(String.init).joined()))
        }
    }

    /// URLs and email addresses, which must reach the target unchanged.
    static func links(in text: String) -> [String] { matches(urlPattern, in: text) }

    private static func matches(_ pattern: NSRegularExpression, in text: String) -> [String] {
        let range = NSRange(text.startIndex..., in: text)
        return pattern.matches(in: text, range: range).compactMap { Range($0.range, in: text).map { String(text[$0]) } }
    }

    /// Items in `a` that `b` lacks, counting repeats (multiset difference).
    static func missing<T: Hashable>(_ a: [T], from b: [T]) -> [T] {
        var remaining = Dictionary(b.map { ($0, 1) }, uniquingKeysWith: +)
        var out: [T] = []
        for item in a {
            if let count = remaining[item], count > 0 { remaining[item] = count - 1 } else { out.append(item) }
        }
        return out
    }

    enum Ending: String, Sendable { case stop, question, exclamation, colon, ellipsis, none }

    /// The class of a segment's final punctuation, across scripts (。？！：…).
    static func ending(of text: String) -> Ending {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "\"'“”‘’„‚»«›‹)]）」』"))
        if trimmed.hasSuffix("...") || trimmed.hasSuffix("…") { return .ellipsis }
        guard let last = trimmed.last else { return .none }
        switch last {
        case ".", "。", "．", "।": return .stop
        case "?", "？", "؟": return .question
        case "!", "！": return .exclamation
        case ":", "：": return .colon
        default: return .none
        }
    }

    /// Lowercased, whitespace-collapsed text for consistency comparisons.
    static func normalized(_ text: String) -> String {
        text.lowercased().split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    static func hasLetters(_ text: String) -> Bool {
        text.unicodeScalars.filter { CharacterSet.letters.contains($0) }.count >= 2
    }
}
