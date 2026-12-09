import FoundryCore
import Foundation

/// Order of the first two numbers in a numeric date such as 03/04/2026.
public enum DateOrder: String, Sendable, Codable, CaseIterable, Hashable {
    case monthFirst   // MM/dd/yyyy
    case dayFirst     // dd/MM/yyyy

    public var label: String { self == .monthFirst ? "Month/Day/Year" : "Day/Month/Year" }
}

/// How one date cell reads before the user's order is applied.
public enum DateReading: Equatable, Sendable {
    /// ISO, or a numeric date that only one order can produce (or both orders agree).
    case certain(DayDate, impliedOrder: DateOrder?)
    /// Both orders produce different real dates, e.g. 03/04/2026.
    case ambiguous(monthFirst: DayDate, dayFirst: DayDate)
    case invalid(String)
}

public enum DateParser {
    /// yyyy-MM-dd, optionally followed by a time ("2026-11-03T09:00", "2026-11-03 09:00").
    public static func iso(_ raw: String) -> DayDate? {
        let text = raw.trimmingCharacters(in: .whitespaces)
        guard text.count >= 10 else { return nil }
        let head = String(text.prefix(10))
        if text.count > 10 {
            let next = text[text.index(text.startIndex, offsetBy: 10)]
            guard next == "T" || next == " " else { return nil }
        }
        let parts = head.split(separator: "-", omittingEmptySubsequences: false)
        guard parts.count == 3, parts[0].count == 4, parts[1].count == 2, parts[2].count == 2,
              let y = Int(parts[0]), let m = Int(parts[1]), let d = Int(parts[2]) else { return nil }
        return DayDate(year: y, month: m, day: d)
    }

    public static func read(_ raw: String) -> DateReading {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return .invalid("date is empty") }
        if let day = iso(text) { return .certain(day, impliedOrder: nil) }
        let token = String(text.split(separator: " ").first ?? "")
        let parts = token.split(whereSeparator: { $0 == "/" || $0 == "." || $0 == "-" }).map(String.init)
        guard parts.count == 3, parts.allSatisfy({ !$0.isEmpty && $0.allSatisfy(\.isASCII) }),
              let a = Int(parts[0]), let b = Int(parts[1]), let y = Int(parts[2]) else {
            return .invalid("date \"\(raw)\" is not yyyy-MM-dd or a numeric day/month date")
        }
        if parts[0].count == 4, let day = DayDate(year: a, month: b, day: y) {
            return .certain(day, impliedOrder: nil)
        }
        guard parts[2].count == 4 else { return .invalid("date \"\(raw)\" needs a four-digit year") }
        let monthFirst = DayDate(year: y, month: a, day: b), dayFirst = DayDate(year: y, month: b, day: a)
        switch (monthFirst, dayFirst) {
        case let (m?, d?): return m == d ? .certain(m, impliedOrder: nil) : .ambiguous(monthFirst: m, dayFirst: d)
        case let (m?, nil): return .certain(m, impliedOrder: .monthFirst)
        case let (nil, d?): return .certain(d, impliedOrder: .dayFirst)
        case (nil, nil): return .invalid("date \"\(raw)\" is not a real date")
        }
    }

    /// Applies the user's order. With no order an ambiguous date is a failure, never a guess.
    /// With an order, a date that is only valid in the other order is reported, not flipped.
    public static func resolve(_ raw: String, order: DateOrder?) -> Result<DayDate, ValueFailure> {
        switch read(raw) {
        case .invalid(let reason):
            return .failure(ValueFailure(reason))
        case .ambiguous(let monthFirst, let dayFirst):
            guard let order else {
                return .failure(ValueFailure("date \"\(raw)\" is ambiguous (\(monthFirst.iso) or \(dayFirst.iso)); choose the date order"))
            }
            return .success(order == .monthFirst ? monthFirst : dayFirst)
        case .certain(let day, let implied):
            if let order, let implied, implied != order {
                return .failure(ValueFailure("date \"\(raw)\" is not valid as \(order.label)"))
            }
            return .success(day)
        }
    }
}

/// What the date column says about MM/dd vs dd/MM before anything is parsed.
public struct DateOrderReport: Equatable, Sendable {
    /// Rows such as 03/04/2026 that read differently in each order.
    public var ambiguousRows: [Int] = []
    /// Rows such as 03/25/2026 that only work month-first.
    public var monthFirstRows: [Int] = []
    /// Rows such as 25/03/2026 that only work day-first.
    public var dayFirstRows: [Int] = []

    public init() {}

    /// True when some rows cannot be read without the user choosing an order.
    public var needsChoice: Bool { !ambiguousRows.isEmpty }

    /// The order implied by unambiguous rows, when they all agree. A suggestion only.
    public var suggestedOrder: DateOrder? {
        switch (monthFirstRows.isEmpty, dayFirstRows.isEmpty) {
        case (false, true): .monthFirst
        case (true, false): .dayFirst
        default: nil
        }
    }

    /// Both orders appear in the same file: some rows will fail whichever order is chosen.
    public var isMixed: Bool { !monthFirstRows.isEmpty && !dayFirstRows.isEmpty }

    public var summary: String {
        if isMixed {
            return "The file mixes month-first (\(counted(monthFirstRows.count, "row"))) and day-first (\(counted(dayFirstRows.count, "row"))) dates."
        }
        guard needsChoice else { return "Dates are unambiguous." }
        var text = "\(ambiguousRows.count == 1 ? "1 row has" : "\(ambiguousRows.count) rows have") dates that read differently as Month/Day and Day/Month."
        if let suggestedOrder { text += " Other rows suggest \(suggestedOrder.label); confirm before importing." }
        return text
    }

    mutating func record(_ reading: DateReading, row: Int) {
        switch reading {
        case .ambiguous: ambiguousRows.append(row)
        case .certain(_, .monthFirst?): monthFirstRows.append(row)
        case .certain(_, .dayFirst?): dayFirstRows.append(row)
        default: break
        }
    }
}
