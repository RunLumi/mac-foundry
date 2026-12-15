import Foundation

/// Removes differences that are artefacts of how a file was produced, not of what it says:
/// ligatures (ﬁ → fi), soft hyphens, zero-width characters, non-breaking and other exotic spaces,
/// line-ending styles and, optionally, curly versus straight quotes.
public enum TextNormalizer {
    static let ligatures: [Unicode.Scalar: String] = [
        "\u{FB00}": "ff", "\u{FB01}": "fi", "\u{FB02}": "fl", "\u{FB03}": "ffi",
        "\u{FB04}": "ffl", "\u{FB05}": "st", "\u{FB06}": "st"
    ]
    static let singleQuotes: Set<Unicode.Scalar> = ["\u{2018}", "\u{2019}", "\u{201A}", "\u{201B}", "\u{2032}"]
    static let doubleQuotes: Set<Unicode.Scalar> = ["\u{201C}", "\u{201D}", "\u{201E}", "\u{201F}", "\u{2033}"]
    /// Soft hyphen, zero-width space/joiners, word joiner, byte-order mark and the attachment character.
    static let invisible: Set<Unicode.Scalar> = ["\u{00AD}", "\u{200B}", "\u{200C}", "\u{200D}", "\u{2060}", "\u{FEFF}", "\u{FFFC}"]
    static let newlines: Set<Unicode.Scalar> = ["\n", "\r", "\u{000B}", "\u{000C}", "\u{0085}", "\u{2028}", "\u{2029}"]

    /// Returns text whose lines are separated by "\n", with runs of spaces collapsed and lines trimmed.
    /// Empty lines are kept so callers can use them as paragraph breaks.
    public static func normalize(_ text: String, options: NormalizationOptions = .init()) -> String {
        var scalars = String.UnicodeScalarView()
        var previousWasCR = false
        for scalar in text.unicodeScalars {
            defer { previousWasCR = scalar == "\r" }
            if scalar == "\n" && previousWasCR { continue }
            if invisible.contains(scalar) { continue }
            if let expansion = ligatures[scalar] {
                scalars.append(contentsOf: expansion.unicodeScalars)
            } else if newlines.contains(scalar) {
                scalars.append("\n")
            } else if scalar.properties.isWhitespace {
                scalars.append(" ")
            } else if options.foldQuotes && singleQuotes.contains(scalar) {
                scalars.append("'")
            } else if options.foldQuotes && doubleQuotes.contains(scalar) {
                scalars.append("\"")
            } else if scalar == "\u{2011}" {
                scalars.append("-")
            } else {
                scalars.append(scalar)
            }
        }
        return collapseSpaces(String(scalars))
    }

    static func collapseSpaces(_ text: String) -> String {
        text.split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.split(separator: " ").joined(separator: " ") }
            .joined(separator: "\n")
    }
}
