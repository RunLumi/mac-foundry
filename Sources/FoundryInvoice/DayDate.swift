import Foundation

/// A calendar day with no time zone. Time exports describe local working days, so the engine
/// never converts them through `Date` and a time zone.
public struct DayDate: Sendable, Hashable, Comparable, Codable, CustomStringConvertible {
    public let year: Int
    public let month: Int
    public let day: Int

    /// Returns nil when the combination is not a real Gregorian date.
    public init?(year: Int, month: Int, day: Int) {
        guard (1900...2999).contains(year), (1...12).contains(month),
              day >= 1, day <= DayDate.daysIn(month: month, year: year) else { return nil }
        self.year = year
        self.month = month
        self.day = day
    }

    public static func daysIn(month: Int, year: Int) -> Int {
        switch month {
        case 2: return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 ? 29 : 28
        case 4, 6, 9, 11: return 30
        default: return 31
        }
    }

    /// yyyy-MM-dd.
    public var iso: String { String(format: "%04d-%02d-%02d", year, month, day) }
    public var description: String { iso }

    public static func < (lhs: DayDate, rhs: DayDate) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }

    private static var gregorian: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        return calendar
    }

    /// The day as midnight UTC; used only for arithmetic and pickers.
    public var date: Date {
        let parts = DateComponents(year: year, month: month, day: day)
        return DayDate.gregorian.date(from: parts) ?? Date(timeIntervalSince1970: 0)
    }

    /// The calendar day of `date` in `timeZone` (pickers and "today").
    public init(_ date: Date, in timeZone: TimeZone = .current) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        self.year = parts.year ?? 1970
        self.month = parts.month ?? 1
        self.day = parts.day ?? 1
    }

    public func adding(days: Int) -> DayDate {
        guard let moved = DayDate.gregorian.date(byAdding: .day, value: days, to: date) else { return self }
        return DayDate(moved, in: TimeZone(identifier: "UTC") ?? .gmt)
    }

    // Encoded as "yyyy-MM-dd" so snapshots stay readable and time-zone free.
    public init(from decoder: Decoder) throws {
        let text = try decoder.singleValueContainer().decode(String.self)
        guard let value = DateParser.iso(text) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                    debugDescription: "Expected yyyy-MM-dd, found \(text)"))
        }
        self = value
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(iso)
    }
}

/// An inclusive range of days; either end may be open.
public struct DayRange: Sendable, Hashable, Codable {
    public var from: DayDate?
    public var to: DayDate?
    public init(from: DayDate? = nil, to: DayDate? = nil) {
        self.from = from
        self.to = to
    }
    public func contains(_ day: DayDate) -> Bool {
        if let from, day < from { return false }
        if let to, to < day { return false }
        return true
    }
}
