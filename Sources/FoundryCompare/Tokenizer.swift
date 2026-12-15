import Foundation

public enum TokenKind: String, Sendable {
    case word, whitespace, punctuation
}

public struct Token: Sendable, Equatable {
    public let text: String
    public let kind: TokenKind

    public init(text: String, kind: TokenKind) {
        self.text = text
        self.kind = kind
    }
}

/// Splits text into words, whitespace runs and single punctuation characters.
/// Apostrophes and hyphens inside a word ("Supplier's", "third-party") and separators inside a
/// number ("10,000.00", "12.3") stay part of the word, so a changed amount is one replaced word.
public enum Tokenizer {
    public static func tokenize(_ text: String) -> [Token] {
        let chars = Array(text)
        var tokens: [Token] = []
        var index = 0
        while index < chars.count {
            let char = chars[index]
            if char.isWhitespace {
                var end = index + 1
                while end < chars.count, chars[end].isWhitespace { end += 1 }
                tokens.append(Token(text: String(chars[index..<end]), kind: .whitespace))
                index = end
            } else if isWordCharacter(char) {
                let end = wordEnd(chars, from: index)
                tokens.append(Token(text: String(chars[index..<end]), kind: .word))
                index = end
            } else {
                tokens.append(Token(text: String(char), kind: .punctuation))
                index += 1
            }
        }
        return tokens
    }

    static func isWordCharacter(_ char: Character) -> Bool {
        char.isLetter || char.isNumber
    }

    static func wordEnd(_ chars: [Character], from start: Int) -> Int {
        var end = start + 1
        while end < chars.count {
            if isWordCharacter(chars[end]) {
                end += 1
            } else if end + 1 < chars.count, joins(chars[end], chars[end - 1], chars[end + 1]) {
                end += 2
            } else {
                break
            }
        }
        return end
    }

    static func joins(_ char: Character, _ before: Character, _ after: Character) -> Bool {
        switch char {
        case "'", "\u{2019}", "-": isWordCharacter(before) && isWordCharacter(after)
        case ".", ",": before.isNumber && after.isNumber
        default: false
        }
    }
}
