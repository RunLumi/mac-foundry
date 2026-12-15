import Foundation

/// Money is whole cents in a signed 64-bit integer. Nothing in the engine uses floating point for amounts.
typealias Cents = Int64

enum Money {
    /// Largest magnitude accepted from user input: $9,999,999,999.99.
    static let limit: Cents = 999_999_999_999

    /// "$1,234.50"; negatives are accounting style, "($1,234.50)".
    static func format(_ cents: Cents) -> String {
        let magnitude = cents.magnitude
        let text = "$" + group(magnitude / 100) + "." + twoDigits(magnitude % 100)
        return cents < 0 ? "(\(text))" : text
    }

    /// "1234.50" or "-1234.50": no symbol, no grouping, for CSV.
    static func plain(_ cents: Cents) -> String {
        let magnitude = cents.magnitude
        return (cents < 0 ? "-" : "") + String(magnitude / 100) + "." + twoDigits(magnitude % 100)
    }

    /// "1,234.50" without a currency symbol, for table cells.
    static func cell(_ cents: Cents) -> String {
        let magnitude = cents.magnitude
        let text = group(magnitude / 100) + "." + twoDigits(magnitude % 100)
        return cents < 0 ? "(\(text))" : text
    }

    /// Spoken form for VoiceOver.
    static func spoken(_ cents: Cents) -> String {
        let magnitude = cents.magnitude
        let text = "\(group(magnitude / 100)) dollars \(twoDigits(magnitude % 100)) cents"
        return cents < 0 ? "minus \(text)" : text
    }

    /// Parses "$1,234.50", "1234", "(500)", "-500", ".5". At most two decimals; `nil` for anything else.
    static func parse(_ raw: String) -> Cents? {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return nil }
        var negative = false
        if text.hasPrefix("(") && text.hasSuffix(")") {
            negative = true
            text = String(text.dropFirst().dropLast()).trimmingCharacters(in: .whitespaces)
        }
        if text.hasPrefix("-") || text.hasPrefix("−") {
            if negative { return nil }
            negative = true
            text = String(text.dropFirst()).trimmingCharacters(in: .whitespaces)
        } else if text.hasPrefix("+") {
            text = String(text.dropFirst()).trimmingCharacters(in: .whitespaces)
        }
        if text.hasPrefix("$") { text = String(text.dropFirst()).trimmingCharacters(in: .whitespaces) }
        guard let digits = decimalDigits(text, maxFraction: 2) else { return nil }
        let whole = digits.whole, fraction = digits.fraction
        guard whole.count <= 12 else { return nil }
        let padded = fraction + String(repeating: "0", count: 2 - fraction.count)
        guard let value = Cents((whole.isEmpty ? "0" : whole) + padded), value <= limit else { return nil }
        return negative ? -value : value
    }

    /// Parses "45%", "12.5%" or "100 %" into basis points (10000 = 100%). `nil` unless it ends with "%".
    static func parsePercentBP(_ raw: String) -> Int? {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.hasSuffix("%") else { return nil }
        text = String(text.dropLast()).trimmingCharacters(in: .whitespaces)
        var negative = false
        if text.hasPrefix("-") { negative = true; text.removeFirst() }
        guard let digits = decimalDigits(text, maxFraction: 2), digits.whole.count <= 5 else { return nil }
        let padded = digits.fraction + String(repeating: "0", count: 2 - digits.fraction.count)
        guard let value = Int((digits.whole.isEmpty ? "0" : digits.whole) + padded) else { return nil }
        return negative ? -value : value
    }

    /// `base × bp / 10000`, rounded half away from zero, in integer arithmetic.
    static func share(of base: Cents, bp: Int) -> Cents {
        let product = base.multipliedReportingOverflow(by: Cents(bp))
        guard !product.overflow else { return base < 0 ? -limit : limit }
        return roundedDivide(product.partialValue, by: 10_000)
    }

    /// Percent of `scheduled` that `amount` is, in basis points; nil when nothing is scheduled.
    static func basisPoints(of amount: Cents, in scheduled: Cents) -> Int? {
        guard scheduled != 0 else { return nil }
        let product = amount.multipliedReportingOverflow(by: 10_000)
        guard !product.overflow else { return nil }
        return Int(roundedDivide(product.partialValue, by: scheduled))
    }

    /// "45%" or "12.5%".
    static func percentText(_ bp: Int) -> String {
        let magnitude = bp.magnitude
        let whole = magnitude / 100, fraction = magnitude % 100
        let body = fraction == 0 ? "\(whole)" : (fraction % 10 == 0 ? "\(whole).\(fraction / 10)" : "\(whole).\(twoDigits(UInt64(fraction)))")
        return (bp < 0 ? "-" : "") + body + "%"
    }

    // MARK: Internals

    private static func roundedDivide(_ numerator: Int64, by divisor: Int64) -> Int64 {
        let quotient = numerator / divisor, remainder = numerator % divisor
        guard remainder != 0 else { return quotient }
        let twice = remainder.magnitude * 2
        guard twice >= divisor.magnitude else { return quotient }
        return quotient + ((numerator < 0) == (divisor < 0) ? 1 : -1)
    }

    private static func decimalDigits(_ text: String, maxFraction: Int) -> (whole: String, fraction: String)? {
        let parts = text.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count <= 2 else { return nil }
        let whole = parts[0].replacingOccurrences(of: ",", with: "")
        let fraction = parts.count == 2 ? String(parts[1]) : ""
        guard whole.allSatisfy({ $0.isASCII && $0.isNumber }), fraction.allSatisfy({ $0.isASCII && $0.isNumber }),
              fraction.count <= maxFraction, !(whole.isEmpty && fraction.isEmpty) else { return nil }
        // Thousands separators must be well formed: "1,234" yes, "1,23,4" no.
        let groups = parts[0].split(separator: ",", omittingEmptySubsequences: false)
        if groups.count > 1 {
            guard groups[0].count >= 1, groups[0].count <= 3, groups.dropFirst().allSatisfy({ $0.count == 3 }) else { return nil }
        }
        return (String(whole), fraction)
    }

    private static func twoDigits(_ value: UInt64) -> String { value < 10 ? "0\(value)" : "\(value)" }
    private static func twoDigits(_ value: Int64) -> String { value < 10 ? "0\(value)" : "\(value)" }

    private static func group(_ value: UInt64) -> String {
        let digits = Array(String(value))
        var out = ""
        for (offset, digit) in digits.enumerated() {
            if offset > 0 && (digits.count - offset) % 3 == 0 { out.append(",") }
            out.append(digit)
        }
        return out
    }
}

/// What a worksheet cell can hold: nothing, a dollar amount or a percent complete to date.
enum CellValue: Equatable {
    case empty
    case amount(Cents)
    case percentBP(Int)

    /// "" → empty; "45%" → percent; "$1,200" or "(500)" → amount; anything else → nil.
    static func parse(_ text: String) -> CellValue? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return .empty }
        if trimmed.hasSuffix("%") { return Money.parsePercentBP(trimmed).map(CellValue.percentBP) }
        return Money.parse(trimmed).map(CellValue.amount)
    }
}
