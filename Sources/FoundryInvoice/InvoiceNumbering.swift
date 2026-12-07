import Foundation

/// Invoice numbers from a pattern such as "INV-{yyyy}-{seq:3}".
///
/// Tokens: {yyyy} {yy} {MM} {dd} (from the issue date), {seq} or {seq:N} (sequence zero-padded
/// to N digits, 1–9). {seq} must appear exactly once so every number is unique. Literal text may
/// use letters, digits, space and - _ / . #.
public enum InvoiceNumberPattern {
    public static let defaultPattern = "INV-{yyyy}-{seq:3}"

    enum Piece: Equatable {
        case literal(String), year4, year2, month, day, sequence(width: Int)
    }

    static func pieces(_ pattern: String) throws -> [Piece] {
        guard !pattern.isEmpty, pattern.count <= 40 else { throw InvoiceError.invalidPattern("use 1–40 characters") }
        var pieces: [Piece] = [], rest = Substring(pattern)
        while !rest.isEmpty {
            if rest.first == "{" {
                guard let close = rest.firstIndex(of: "}") else { throw InvoiceError.invalidPattern("a { has no matching }") }
                pieces.append(try token(String(rest[rest.index(after: rest.startIndex)..<close])))
                rest = rest[rest.index(after: close)...]
            } else {
                let end = rest.firstIndex(of: "{") ?? rest.endIndex
                let text = String(rest[..<end])
                guard text.allSatisfy({ $0.isLetter || $0.isNumber || " -_/.#".contains($0) }), !text.contains("}") else {
                    throw InvoiceError.invalidPattern("\"\(text)\" contains unsupported characters")
                }
                pieces.append(.literal(text))
                rest = rest[end...]
            }
        }
        let sequences = pieces.filter { if case .sequence = $0 { true } else { false } }.count
        guard sequences == 1 else { throw InvoiceError.invalidPattern("include {seq} exactly once") }
        return pieces
    }

    static func token(_ name: String) throws -> Piece {
        switch name {
        case "yyyy": return .year4
        case "yy": return .year2
        case "MM": return .month
        case "dd": return .day
        case "seq": return .sequence(width: 1)
        default:
            guard name.hasPrefix("seq:"), let width = Int(name.dropFirst(4)), (1...9).contains(width) else {
                throw InvoiceError.invalidPattern("unknown token {\(name)}")
            }
            return .sequence(width: width)
        }
    }

    public static func validate(_ pattern: String) throws {
        _ = try pieces(pattern)
    }

    public static func format(_ pattern: String, sequence: Int, date: DayDate) throws -> String {
        guard sequence >= 1 else { throw InvoiceError.invalidPattern("the sequence starts at 1") }
        return try pieces(pattern).map { piece in
            switch piece {
            case .literal(let text): text
            case .year4: String(format: "%04d", date.year)
            case .year2: String(format: "%02d", date.year % 100)
            case .month: String(format: "%02d", date.month)
            case .day: String(format: "%02d", date.day)
            case .sequence(let width): String(format: "%0\(width)d", sequence)
            }
        }.joined()
    }
}
