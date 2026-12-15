import Foundation

/// Decimal rounding used for every money and hours figure.
///
/// Rounding mode: **half-up** (`NSDecimalNumber.RoundingMode.plain`, ties round away from zero).
/// Every figure on an invoice is non-negative, so this is the familiar "0.005 → 0.01" rule.
public enum DecimalMath {
    public static func round(_ value: Decimal, scale: Int) -> Decimal {
        var input = value
        var output = Decimal()
        NSDecimalRound(&output, &input, scale, .plain)
        return output
    }

    /// Seconds → hours rounded to two decimals (the hours printed on the invoice).
    public static func hours(seconds: Int) -> Decimal {
        round(Decimal(seconds) / 3600, scale: 2)
    }

    /// Exact hours without display rounding (for comparisons and notes).
    public static func exactHours(seconds: Int) -> Decimal {
        Decimal(seconds) / 3600
    }

    /// Plain machine-readable text ("1234.5"), independent of the user's locale.
    public static func plain(_ value: Decimal) -> String {
        NSDecimalNumber(decimal: value).description(withLocale: Locale(identifier: "en_US_POSIX"))
    }

    /// Fixed-scale machine text, e.g. scale 2 → "1234.50".
    public static func plain(_ value: Decimal, scale: Int) -> String {
        let rounded = round(value, scale: scale)
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = false
        formatter.minimumFractionDigits = scale
        formatter.maximumFractionDigits = scale
        formatter.generatesDecimalNumbers = true
        return formatter.string(from: NSDecimalNumber(decimal: rounded)) ?? plain(rounded)
    }
}

/// An ISO 4217 currency plus the locale used to format it.
public struct CurrencyFormat: Sendable, Hashable, Codable {
    public let code: String
    public let localeIdentifier: String

    public init(code: String, localeIdentifier: String = Locale.current.identifier) throws {
        let upper = code.uppercased()
        guard upper.count == 3, upper.allSatisfy({ $0.isASCII && $0.isLetter }),
              Locale.commonISOCurrencyCodes.contains(upper) else {
            throw InvoiceError.unknownCurrency(code)
        }
        self.code = upper
        self.localeIdentifier = localeIdentifier
    }

    /// Minor-unit digits from Foundation's ISO currency data (USD 2, JPY 0, BHD 3).
    public var minorUnits: Int {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.currencyCode = code
        return max(0, min(4, formatter.maximumFractionDigits))
    }

    public func round(_ amount: Decimal) -> Decimal {
        DecimalMath.round(amount, scale: minorUnits)
    }

    /// Locale-formatted amount, e.g. "$1,234.50" or "1.234,50 €".
    public func format(_ amount: Decimal) -> String {
        amount.formatted(.currency(code: code)
            .locale(Locale(identifier: localeIdentifier))
            .precision(.fractionLength(minorUnits)))
    }

    /// Locale-formatted hours with exactly two decimals.
    public func formatHours(_ hours: Decimal) -> String {
        hours.formatted(.number.locale(Locale(identifier: localeIdentifier)).precision(.fractionLength(2)))
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(code: try container.decode(String.self, forKey: .code),
                      localeIdentifier: try container.decode(String.self, forKey: .localeIdentifier))
    }

    private init(knownCode: String, localeIdentifier: String) {
        self.code = knownCode
        self.localeIdentifier = localeIdentifier
    }

    public static let usd = CurrencyFormat(knownCode: "USD", localeIdentifier: "en_US")
}
