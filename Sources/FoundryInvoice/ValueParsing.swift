import Foundation

/// Why one cell could not be read. The message is shown next to the row number.
public struct ValueFailure: Error, Equatable, Sendable {
    public let reason: String
    public init(_ reason: String) { self.reason = reason }
}

// MARK: - Numbers

public enum DecimalParser {
    /// Reads "1.5", "1,5", "1,234.50", "1.234,50" and "$150" (when `allowCurrency`).
    /// A single comma followed by exactly three digits ("1,500") is reported as ambiguous.
    public static func parse(_ raw: String, allowCurrency: Bool = false) -> Result<Decimal, ValueFailure> {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if allowCurrency {
            text = String(text.filter { $0.isNumber || $0 == "." || $0 == "," || $0 == "-" })
        }
        text = text.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "\u{00A0}", with: "")
        guard !text.isEmpty else { return .failure(ValueFailure("empty number")) }
        guard text.allSatisfy({ $0.isASCII && ($0.isNumber || $0 == "." || $0 == ",") }) else {
            return .failure(ValueFailure("\"\(raw)\" is not a number"))
        }
        switch normalized(text) {
        case .success(let plain):
            guard let value = Decimal(string: plain, locale: Locale(identifier: "en_US_POSIX")) else {
                return .failure(ValueFailure("\"\(raw)\" is not a number"))
            }
            return .success(value)
        case .failure(let failure):
            return .failure(ValueFailure("\"\(raw)\": " + failure.reason))
        }
    }

    /// Rewrites grouping/decimal separators into POSIX form ("1234.5").
    static func normalized(_ text: String) -> Result<String, ValueFailure> {
        let dots = text.filter { $0 == "." }.count, commas = text.filter { $0 == "," }.count
        if dots > 0 && commas > 0 {
            guard let last = text.lastIndex(where: { $0 == "." || $0 == "," }) else { return .success(text) }
            let integer = String(text[..<last]), fraction = String(text[text.index(after: last)...])
            let grouping: Character = text[last] == "." ? "," : "."
            guard validGroups(integer, separator: grouping), !fraction.contains(grouping) else {
                return .failure(ValueFailure("mixed separators"))
            }
            return .success(integer.replacingOccurrences(of: String(grouping), with: "") + "." + fraction)
        }
        if commas == 1 {
            let fraction = text.split(separator: ",", omittingEmptySubsequences: false).last ?? ""
            if fraction.count == 3 { return .failure(ValueFailure("unclear whether the comma is a thousands separator")) }
            return .success(text.replacingOccurrences(of: ",", with: "."))
        }
        if commas > 1 {
            return validGroups(text, separator: ",") ? .success(text.replacingOccurrences(of: ",", with: ""))
                : .failure(ValueFailure("unclear separators"))
        }
        if dots > 1 {
            return validGroups(text, separator: ".") ? .success(text.replacingOccurrences(of: ".", with: ""))
                : .failure(ValueFailure("unclear separators"))
        }
        return .success(text)
    }

    private static func validGroups(_ text: String, separator: Character) -> Bool {
        let groups = text.split(separator: separator, omittingEmptySubsequences: false)
        guard let first = groups.first, (1...3).contains(first.count) else { return false }
        return groups.dropFirst().allSatisfy { $0.count == 3 }
    }
}

// MARK: - Durations

public enum DurationParser {
    public static let maxSeconds = 744 * 3600

    /// Accepts "1:30", "1:30:00", "1.5", "1,5", "90m", "1h 30m", "2h", "45 min".
    /// Decimal values are hours. Returns whole seconds (decimal hours round half-up to the second).
    public static func seconds(_ raw: String) -> Result<Int, ValueFailure> {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !text.isEmpty else { return .failure(ValueFailure("duration is empty")) }
        let parsed: Result<Int, ValueFailure>
        if text.contains(":") {
            parsed = clock(text)
        } else if text.contains(where: { $0.isLetter }) {
            parsed = units(text)
        } else {
            parsed = DecimalParser.parse(text).map { hours in
                NSDecimalNumber(decimal: DecimalMath.round(hours * 3600, scale: 0)).intValue
            }
        }
        return parsed.flatMap { seconds in
            if seconds <= 0 { return .failure(ValueFailure("duration \"\(raw)\" is zero")) }
            if seconds > maxSeconds { return .failure(ValueFailure("duration \"\(raw)\" is longer than 744 hours")) }
            return .success(seconds)
        }.mapError { $0.reason.contains(raw) ? $0 : ValueFailure("duration \"\(raw)\": \($0.reason)") }
    }

    /// h:mm or h:mm:ss; minutes and seconds must be below 60.
    static func clock(_ text: String) -> Result<Int, ValueFailure> {
        let parts = text.split(separator: ":", omittingEmptySubsequences: false).map(String.init)
        guard (2...3).contains(parts.count), parts.allSatisfy({ !$0.isEmpty && $0.allSatisfy(\.isASCII) }),
              let hours = Int(parts[0]), let minutes = Int(parts[1]), hours >= 0 else {
            return .failure(ValueFailure("use h:mm or h:mm:ss"))
        }
        let secs = parts.count == 3 ? Int(parts[2]) : 0
        guard let secs, (0..<60).contains(minutes), (0..<60).contains(secs), parts[1].count == 2 else {
            return .failure(ValueFailure("minutes and seconds must be two digits below 60"))
        }
        return .success(hours * 3600 + minutes * 60 + secs)
    }

    /// "1h 30m", "90m", "1.5h", "45 min", "2 hrs 5 mins 10 s".
    static func units(_ text: String) -> Result<Int, ValueFailure> {
        let compact = text.replacingOccurrences(of: " ", with: "")
        let pattern = /^(?:(\d+(?:[.,]\d+)?)h(?:ours?|rs?)?)?(?:(\d+)m(?:in(?:ute)?s?)?)?(?:(\d+)s(?:ec(?:ond)?s?)?)?$/
        guard let match = compact.wholeMatch(of: pattern),
              match.1 != nil || match.2 != nil || match.3 != nil else {
            return .failure(ValueFailure("use a form like 1h 30m or 90m"))
        }
        var total = Decimal(0)
        if let hours = match.1 {
            guard case .success(let value) = DecimalParser.parse(String(hours)) else {
                return .failure(ValueFailure("unreadable hours"))
            }
            total += value * 3600
        }
        if let minutes = match.2, let value = Int(minutes) { total += Decimal(value * 60) }
        if let seconds = match.3, let value = Int(seconds) { total += Decimal(value) }
        return .success(NSDecimalNumber(decimal: DecimalMath.round(total, scale: 0)).intValue)
    }
}

// MARK: - Times of day

public enum TimeOfDayParser {
    /// "09:00", "9:00:00", "9:00 AM", "21:15", or a date-time whose last part is the time.
    /// Returns seconds since midnight.
    public static func seconds(_ raw: String) -> Result<Int, ValueFailure> {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if let tee = text.firstIndex(of: "T"), DateParser.iso(String(text[..<tee])) != nil {
            text = String(text[text.index(after: tee)...])
        }
        var tokens = text.split(separator: " ").map(String.init)
        if tokens.count > 1, DateParser.iso(tokens[0]) != nil || tokens[0].contains("/") { tokens.removeFirst() }
        var meridiem: String?
        if let last = tokens.last, last == "AM" || last == "PM" { meridiem = last; tokens.removeLast() }
        guard tokens.count == 1, case .success(let clock) = DurationParser.clock(tokens[0]) else {
            return .failure(ValueFailure("time \"\(raw)\" is not hh:mm"))
        }
        var value = clock
        if let meridiem {
            guard (3600...(12 * 3600 + 3599)).contains(value) else { return .failure(ValueFailure("time \"\(raw)\" is not a 12-hour time")) }
            if value >= 12 * 3600 { value -= 12 * 3600 }
            if meridiem == "PM" { value += 12 * 3600 }
        }
        guard value < 24 * 3600 else { return .failure(ValueFailure("time \"\(raw)\" is past midnight")) }
        return .success(value)
    }
}

// MARK: - Billable flag

public enum BillableFlag {
    static let yes: Set<String> = ["yes", "y", "true", "1", "billable", "x"]
    static let no: Set<String> = ["no", "n", "false", "0", "nonbillable", "notbillable", "unbillable"]

    /// true = billable, false = explicitly non-billable.
    public static func parse(_ raw: String) -> Result<Bool, ValueFailure> {
        let key = raw.lowercased().filter { $0.isLetter || $0.isNumber }
        if yes.contains(key) { return .success(true) }
        if no.contains(key) { return .success(false) }
        return .failure(ValueFailure(raw.isEmpty ? "billable value is empty" : "billable value \"\(raw)\" is not yes or no"))
    }
}
