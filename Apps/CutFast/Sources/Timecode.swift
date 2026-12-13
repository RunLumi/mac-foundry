import Foundation

/// Timecode text for trim times: `m:ss.ff`, or `h:mm:ss.ff` from one hour on. Hundredths, always "." as separator.
enum Timecode {
    /// Largest value formatted; keeps the hundredths count inside `Int`.
    private static let limit = 1e12

    static func string(_ seconds: Double) -> String {
        guard seconds.isFinite, seconds > 0 else { return "0:00.00" }
        let hundredths = Int((min(seconds, limit) * 100).rounded())
        let fraction = hundredths % 100
        let wholeSeconds = hundredths / 100
        let secondsPart = pad(wholeSeconds % 60)
        let minutesPart = (wholeSeconds / 60) % 60
        let fractionText = pad(fraction)
        if wholeSeconds < 3600 {
            return "\(minutesPart):\(secondsPart).\(fractionText)"
        }
        return "\(wholeSeconds / 3600):\(pad(minutesPart)):\(secondsPart).\(fractionText)"
    }

    /// Accepts plain seconds ("83.5", "83", ".5", "83,5") and "m:ss(.f)" or "h:mm:ss(.f)".
    /// Returns nil for anything else, so a field can keep its previous value.
    static func parse(_ text: String) -> Double? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let parts = trimmed.replacingOccurrences(of: ",", with: ".")
            .split(separator: ":", omittingEmptySubsequences: false)
        switch parts.count {
        case 1:
            return decimal(parts[0])
        case 2:
            guard let minutes = integer(parts[0]), let seconds = decimal(parts[1]), seconds < 60 else { return nil }
            return minutes * 60 + seconds
        case 3:
            guard let hours = integer(parts[0]), let minutes = integer(parts[1]), minutes < 60,
                  let seconds = decimal(parts[2]), seconds < 60 else { return nil }
            return hours * 3600 + minutes * 60 + seconds
        default:
            return nil
        }
    }

    private static func pad(_ value: Int) -> String {
        value < 10 ? "0\(value)" : "\(value)"
    }

    /// Digits only.
    private static func integer(_ part: Substring) -> Double? {
        guard !part.isEmpty, part.allSatisfy(isDigit), let value = Double(part), value.isFinite else { return nil }
        return value
    }

    /// Digits with at most one ".", at least one digit in all.
    private static func decimal(_ part: Substring) -> Double? {
        let pieces = part.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false)
        guard pieces.count >= 1 else { return nil }
        let whole = pieces[0]
        let fraction = pieces.count == 2 ? pieces[1] : ""
        guard whole.allSatisfy(isDigit), fraction.allSatisfy(isDigit), !(whole.isEmpty && fraction.isEmpty) else {
            return nil
        }
        let wholeValue = whole.isEmpty ? 0 : Double(whole) ?? 0
        let fractionValue = fraction.isEmpty ? 0 : Double("0." + fraction) ?? 0
        let value = wholeValue + fractionValue
        return value.isFinite ? value : nil
    }

    private static func isDigit(_ character: Character) -> Bool {
        ("0"..."9").contains(character)
    }
}

/// Timecode for the trim fields: shows `m:ss.ff` and reads the same forms back.
struct TimecodeFormat: ParseableFormatStyle, Sendable, Codable, Hashable {
    typealias FormatInput = Double
    typealias FormatOutput = String

    func format(_ value: Double) -> String {
        Timecode.string(value)
    }

    var parseStrategy: Strategy { Strategy() }

    struct Strategy: ParseStrategy, Sendable, Codable, Hashable {
        func parse(_ value: String) throws -> Double {
            guard let seconds = Timecode.parse(value) else { throw CocoaError(.formatting) }
            return seconds
        }
    }
}
