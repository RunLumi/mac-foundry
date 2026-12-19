import Foundation

/// Counts shown under the editable OCR result.
struct OCRTextStats: Equatable, Sendable {
    let characters: Int
    let words: Int
    let lines: Int

    static func make(_ text: String) -> OCRTextStats {
        let words = text.split(whereSeparator: { $0.isWhitespace }).count
        let lines = text.isEmpty ? 0 : text.split(separator: "\n", omittingEmptySubsequences: false).count
        return OCRTextStats(characters: text.count, words: words, lines: lines)
    }
}

/// Reflows OCR output: Vision returns one string per visual line, so wrapped sentences need joining.
enum OCRTextCleanup {
    /// Joins wrapped lines into paragraphs. Blank or whitespace-only lines separate paragraphs, which are
    /// output separated by exactly one blank line. Inside a paragraph, lines join with one space, except:
    /// - `exam-` + `ple` (a lowercase continuation) becomes `example`: the hyphen is a line-break artifact.
    /// - `COVID-` + `19` or `well-` + `Known` keeps the hyphen and joins without a space, because a capital
    ///   or digit after the break suggests a compound word or identifier, not a split word.
    /// - CJK text joins without spaces when both sides of the break are CJK characters.
    static func joinedLines(_ text: String) -> String {
        var paragraphs: [[String]] = []
        var current: [String] = []
        for raw in text.components(separatedBy: .newlines) {
            let line = collapseSpaces(raw.trimmingCharacters(in: .whitespacesAndNewlines))
            if line.isEmpty {
                if !current.isEmpty { paragraphs.append(current) }
                current = []
            } else {
                current.append(line)
            }
        }
        if !current.isEmpty { paragraphs.append(current) }
        return paragraphs.map(joinParagraph).joined(separator: "\n\n")
    }

    private static func collapseSpaces(_ line: String) -> String {
        line.split(whereSeparator: { $0 == " " || $0 == "\t" }).joined(separator: " ")
    }

    private static func joinParagraph(_ lines: [String]) -> String {
        guard var result = lines.first else { return "" }
        for (previous, next) in zip(lines, lines.dropFirst()) {
            guard let first = next.first else { continue }
            if endsWithHyphenatedLetter(previous), first.isLowercase {
                result.removeLast()
                result += next
            } else if endsWithHyphenatedLetter(previous), first.isUppercase || first.isNumber {
                result += next
            } else if let last = previous.last, isCJK(last), isCJK(first) {
                result += next
            } else {
                result += " " + next
            }
        }
        return result
    }

    /// A line such as `exam-` whose hyphen follows a letter.
    private static func endsWithHyphenatedLetter(_ line: String) -> Bool {
        line.last == "-" && line.dropLast().last?.isLetter == true
    }

    private static func isCJK(_ character: Character) -> Bool {
        guard let scalar = character.unicodeScalars.first else { return false }
        switch scalar.value {
        case 0x3040...0x30FF, 0x3400...0x4DBF, 0x4E00...0x9FFF, 0xAC00...0xD7AF, 0xF900...0xFAFF, 0xFF00...0xFFEF:
            return true
        default:
            return false
        }
    }
}

enum ScreenTextText {
    static func statsSummary(_ stats: OCRTextStats) -> String {
        String(
            format: String(localized: "%lld characters · %lld words · %lld lines"),
            Int64(stats.characters), Int64(stats.words), Int64(stats.lines))
    }

    static func copySuccess() -> String { String(localized: "Copied recognized text.") }
    static func copyFailure() -> String { String(localized: "Copy failed; recognized text remains available here.") }
    static var clipboardError: String {
        String(localized: "No stable PNG or TIFF image under 64 MiB in clipboard.")
    }

    /// The default name for a saved text file: the source image's name without its extension,
    /// or "Clipboard text" for a pasted screenshot. Path separators and colons become hyphens.
    static func suggestedTextFileName(source: String, isClipboard: Bool) -> String {
        if isClipboard { return String(localized: "Clipboard text") + ".txt" }
        let trimmed = source.trimmingCharacters(in: .whitespacesAndNewlines)
        // A leading dot is not an extension separator for a name like ".png", so its stem is empty.
        let stem = trimmed.lastIndex(of: ".").map { String(trimmed[..<$0]) } ?? trimmed
        let safe = stem
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: ":", with: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return safe.isEmpty ? "ScreenText.txt" : safe + ".txt"
    }
}
