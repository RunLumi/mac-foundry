import Foundation
import FoundryDocuments

/// Go to Bates Number (⌘L): reads what a person types and maps Bates numbers to exhibit pages, and back.
/// Pure functions, so the parsing and the page arithmetic are testable without a window.
enum BatesLookup {
    /// Longest digit run accepted. Binder numbers stay below 1,000,000 by design, so longer input is a typo.
    static let maxDigits = 9

    /// A page inside the binder: the exhibit's position in the plan and the 0-based page within that exhibit.
    struct Location: Equatable {
        let exhibitIndex: Int
        let page: Int
    }

    /// Accepts digits alone ("123", "000123") or the binder prefix followed by digits ("SMITH000123"). The prefix is
    /// matched case-insensitively. Whitespace around the input is ignored. Anything else, or more than `maxDigits`
    /// digits, is nil.
    static func parse(_ text: String, prefix: String) -> Int? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        // Digits-only wins, so a numeric prefix can never hide a plain number.
        let digits: String
        if isDigits(trimmed) {
            digits = trimmed
        } else if !prefix.isEmpty, let range = trimmed.range(of: prefix, options: [.anchored, .caseInsensitive]),
                  isDigits(String(trimmed[range.upperBound...])) {
            digits = String(trimmed[range.upperBound...])
        } else {
            return nil
        }
        guard digits.count <= maxDigits else { return nil }
        return Int(digits)
    }

    /// The exhibit and 0-based page holding a Bates number, or nil when no planned range covers it.
    static func locate(_ number: Int, in ranges: [ExhibitRange]) -> Location? {
        for (index, range) in ranges.enumerated() where number >= range.firstNumber && number <= range.lastNumber {
            return Location(exhibitIndex: index, page: number - range.firstNumber)
        }
        return nil
    }

    /// The Bates number of a 0-based page in an exhibit, or nil when the exhibit or page is out of range.
    static func number(exhibitIndex: Int, page: Int, in ranges: [ExhibitRange]) -> Int? {
        guard ranges.indices.contains(exhibitIndex) else { return nil }
        let range = ranges[exhibitIndex]
        guard page >= 0, page < range.pages else { return nil }
        return range.firstNumber + page
    }

    /// Non-empty and made only of ASCII digits. `Character.isNumber` is too broad: it accepts other scripts' numerals.
    private static func isDigits(_ value: String) -> Bool {
        !value.isEmpty && value.allSatisfy { ("0"..."9").contains($0) }
    }
}
