import FoundryInvoice

/// The Period menu choices. Ranges come from an injected "today", so they never depend on the clock or locale.
enum PeriodPreset: String, CaseIterable, Identifiable, Sendable {
    /// The first and last entry day of the selected client.
    case wholeExport
    /// The calendar month that contains today.
    case thisMonth
    /// The calendar month before today's.
    case lastMonth
    /// Any range the user typed into the date pickers. Choosing it changes nothing.
    case custom

    var id: String { rawValue }

    var label: String {
        switch self {
        case .wholeExport: String(localized: "Whole Export")
        case .thisMonth: String(localized: "This Month")
        case .lastMonth: String(localized: "Last Month")
        case .custom: String(localized: "Custom")
        }
    }

    /// The inclusive range a preset selects. Nil for `custom`, and for `wholeExport` when there are no entries.
    nonisolated static func range(for preset: PeriodPreset, entryDays: [DayDate], today: DayDate) -> (from: DayDate, to: DayDate)? {
        switch preset {
        case .wholeExport:
            guard let first = entryDays.min(), let last = entryDays.max() else { return nil }
            return (first, last)
        case .thisMonth:
            return monthRange(year: today.year, month: today.month)
        case .lastMonth:
            let previousYear = today.month == 1 ? today.year - 1 : today.year
            let previousMonth = today.month == 1 ? 12 : today.month - 1
            return monthRange(year: previousYear, month: previousMonth)
        case .custom:
            return nil
        }
    }

    /// The first non-custom preset whose range equals `from`…`to` (Whole Export is checked first), else `custom`.
    nonisolated static func matching(from: DayDate, to: DayDate, entryDays: [DayDate], today: DayDate) -> PeriodPreset {
        for preset in [PeriodPreset.wholeExport, .thisMonth, .lastMonth] {
            guard let range = range(for: preset, entryDays: entryDays, today: today) else { continue }
            if range.from == from && range.to == to { return preset }
        }
        return .custom
    }

    /// The first and last day of a month. `DayDate.daysIn` already handles leap years.
    private nonisolated static func monthRange(year: Int, month: Int) -> (from: DayDate, to: DayDate)? {
        guard let first = DayDate(year: year, month: month, day: 1),
              let last = DayDate(year: year, month: month, day: DayDate.daysIn(month: month, year: year))
        else { return nil }
        return (first, last)
    }
}
