import Foundation

struct ParsedSheet: Equatable, Sendable {
    let number: String
    let revision: Revision?
    let title: String
    /// True when the revision was read from a bare token followed by more words (for example
    /// "A-101 C Wing"), where it may be part of the title. The stager asks the person to confirm.
    var revisionGuessed = false
}

/// Reads sheet number, revision and title from an exported drawing's filename.
///
/// Conservative by design: a name without a recognisable sheet number returns nil rather than a
/// guess, and a bare revision is only read when it is a single letter, a stage code or a short
/// number followed by a separator. Anything it cannot read is left for the person to fill in.
enum SheetNameParser {
    private static let separators = CharacterSet(charactersIn: " _-.")

    // ISO 19650 container names: Project-Originator-Volume-Level-Type-Role-Number.
    private static let iso = #"[A-Z0-9]{2,6}-[A-Z0-9]{2,6}-[A-Z0-9]{1,4}-[A-Z0-9]{1,4}-[A-Z]{2}-[A-Z]{1,2}-\d{4,6}"#
    // Discipline-prefixed numbers: A-101, A101, S.201, A-501.2.
    private static let classic = #"[A-Z]{1,3}[-.]?\d{1,4}(?:\.\d{1,3})?"#
    private static let boundary = #"(?=$|[ _\-.\[(])"#

    private static let numberPattern = regex("^(?:\(iso)|\(classic))\(boundary)")
    private static let keywordRevision = regex(#"^rev(?:ision)?\.?[ _\-]*([PTC]?\d{1,3}|[A-Z]{1,2}|-)(?=$|[ _\-.\])])"#)
    private static let bracketRevision = regex(#"^[\[(]\s*([PTC]?\d{1,3}|[A-Z]{1,2}|-)\s*[\])]"#)
    private static let bareRevision = regex(#"^([PTC]\d{1,3}|\d{1,3}|[A-Z])(?=$|[ _\-.])"#)

    static func parse(filename: String) -> ParsedSheet? {
        let stem = (filename as NSString).deletingPathExtension.trimmingCharacters(in: .whitespaces)
        guard !stem.isEmpty, let (numberRange, _) = firstMatch(numberPattern, in: stem) else { return nil }
        let number = String(stem[numberRange]).uppercased()
        var rest = Substring(stem[numberRange.upperBound...]).trimmingPrefix(separators)

        var revision: Revision?
        var guessed = false
        for pattern in [keywordRevision, bracketRevision, bareRevision] {
            let restString = String(rest)
            if let (whole, captured) = firstMatch(pattern, in: restString), let captured {
                revision = Revision.parse(String(restString[captured]))
                if revision != nil {
                    let after = restString[whole.upperBound...]
                    // "_C_Title" and "-C02 Title" are deliberate fields; "C Wing" may be a title word.
                    let spaced = after.first == " " && !after.trimmingCharacters(in: .whitespaces).isEmpty
                    // Stage codes (P2, C02) are unambiguous; a bare letter or number is not.
                    guessed = pattern === bareRevision && spaced && (revision?.stage.isEmpty ?? true)
                    rest = Substring(after).trimmingPrefix(separators)
                }
                break
            }
        }
        let title = rest.replacingOccurrences(of: "_", with: " ")
            .trimmingCharacters(in: .whitespaces.union(CharacterSet(charactersIn: "-")))
        return ParsedSheet(number: number, revision: revision, title: title, revisionGuessed: guessed)
    }

    private static func regex(_ pattern: String) -> NSRegularExpression {
        // Patterns are compile-time constants; a failure here is a programming error caught by tests.
        // swiftlint:disable:next force_try
        try! NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
    }

    private static func firstMatch(_ regex: NSRegularExpression, in text: String)
        -> (Range<String.Index>, Range<String.Index>?)? {
        let full = NSRange(text.startIndex..., in: text)
        guard let match = regex.firstMatch(in: text, range: full),
              let whole = Range(match.range, in: text) else { return nil }
        let group = match.numberOfRanges > 1 ? Range(match.range(at: 1), in: text) : nil
        return (whole, group)
    }
}

private extension Substring {
    func trimmingPrefix(_ set: CharacterSet) -> Substring {
        var result = self
        while let first = result.unicodeScalars.first, set.contains(first) { result = result.dropFirst() }
        return result
    }
}
