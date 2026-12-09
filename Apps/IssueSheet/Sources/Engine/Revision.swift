import Foundation

/// How a sheet's revision moved between two issues.
enum RevisionStep: Equatable, Sendable {
    case same, advanced, backwards, schemeChanged
}

/// A drawing revision as architects write it: `-` (first issue), letters (`A`…`Z`, `AA`),
/// plain numbers (`0`, `03`) or stage codes (`P1`, `T2`, `C02`).
///
/// Equality ignores zero padding: `P1` and `P01` are the same revision. `text` keeps the
/// spelling that was first read so exports match the title block.
struct Revision: Hashable, Codable, Sendable, CustomStringConvertible {
    enum Style: String, Codable, Sendable { case initial, letter, number }

    let style: Style
    /// Stage prefix for stage codes (`P`, `T`, `C`); empty otherwise.
    let stage: String
    let ordinal: Int
    let text: String

    var description: String { text }

    /// Stage codes in the order a project normally moves through them.
    private static let stageOrder = ["P", "T", "C"]

    static func parse(_ raw: String) -> Revision? {
        let value = raw.trimmingCharacters(in: .whitespaces).uppercased()
        guard !value.isEmpty, value.count <= 4 else { return nil }
        if value == "-" { return Revision(style: .initial, stage: "", ordinal: 0, text: "-") }
        if value.allSatisfy(\.isASCIIDigit) {
            guard value.count <= 3, let number = Int(value) else { return nil }
            return Revision(style: .number, stage: "", ordinal: number, text: value)
        }
        if value.allSatisfy(\.isASCIIUppercaseLetter) {
            guard value.count <= 2 else { return nil }
            let ordinal = value.unicodeScalars.reduce(0) { $0 * 26 + Int($1.value) - 64 }
            return Revision(style: .letter, stage: "", ordinal: ordinal, text: value)
        }
        let stage = String(value.prefix(1))
        let digits = value.dropFirst()
        guard stageOrder.contains(stage), !digits.isEmpty, digits.count <= 3,
              digits.allSatisfy(\.isASCIIDigit), let number = Int(digits) else { return nil }
        return Revision(style: .number, stage: stage, ordinal: number, text: value)
    }

    func step(to next: Revision) -> RevisionStep {
        if self == next { return .same }
        if style == .initial { return .advanced }
        if next.style == .initial { return .backwards }
        guard style == next.style else { return .schemeChanged }
        if stage != next.stage {
            guard let from = Self.stageOrder.firstIndex(of: stage),
                  let to = Self.stageOrder.firstIndex(of: next.stage) else { return .schemeChanged }
            return to > from ? .advanced : .backwards
        }
        return next.ordinal > ordinal ? .advanced : .backwards
    }

    static func == (lhs: Revision, rhs: Revision) -> Bool {
        lhs.style == rhs.style && lhs.stage == rhs.stage && lhs.ordinal == rhs.ordinal
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(style)
        hasher.combine(stage)
        hasher.combine(ordinal)
    }

    // Stored as the written text; decoding re-parses so documents cannot smuggle invalid values.
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let text = try container.decode(String.self)
        guard let parsed = Revision.parse(text) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid revision \(text)")
        }
        self = parsed
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(text)
    }

    private init(style: Style, stage: String, ordinal: Int, text: String) {
        self.style = style
        self.stage = stage
        self.ordinal = ordinal
        self.text = text
    }
}

private extension Character {
    var isASCIIDigit: Bool { isASCII && isNumber }
    var isASCIIUppercaseLetter: Bool { isASCII && isUppercase }
}
