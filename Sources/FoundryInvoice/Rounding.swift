import Foundation

/// Time rounding applied before hours are priced.
public struct RoundingRule: Sendable, Hashable, Codable {
    public enum Increment: Int, Sendable, Codable, CaseIterable, Hashable {
        case none = 0, six = 6, ten = 10, fifteen = 15
        public var label: String { self == .none ? "No rounding" : "\(rawValue) min" }
    }
    public enum Direction: String, Sendable, Codable, CaseIterable, Hashable {
        /// Any partial increment bills a full increment.
        case up
        /// Half an increment or more rounds up; less rounds down (ties up).
        case nearest
        public var label: String { self == .up ? "Round up" : "Round to nearest" }
    }
    public enum Scope: String, Sendable, Codable, CaseIterable, Hashable {
        /// Each time entry is rounded, then entries are summed.
        case perEntry
        /// Entries are summed, then each invoice-line total is rounded once.
        case perLine
        public var label: String { self == .perEntry ? "Per entry" : "Per invoice line" }
    }

    public var increment: Increment
    public var direction: Direction
    public var scope: Scope

    public init(increment: Increment = .none, direction: Direction = .up, scope: Scope = .perEntry) {
        self.increment = increment
        self.direction = direction
        self.scope = scope
    }

    public static let none = RoundingRule()

    /// Rounds a duration in seconds to the increment.
    public func apply(_ seconds: Int) -> Int {
        let step = increment.rawValue * 60
        guard step > 0, seconds > 0 else { return max(0, seconds) }
        let whole = seconds / step, remainder = seconds % step
        guard remainder > 0 else { return seconds }
        switch direction {
        case .up: return (whole + 1) * step
        case .nearest: return remainder * 2 >= step ? (whole + 1) * step : whole * step
        }
    }

    /// Billed seconds for a group of entry durations under this rule.
    public func billed(_ durations: [Int]) -> Int {
        switch scope {
        case .perEntry: durations.reduce(0) { $0 + apply($1) }
        case .perLine: apply(durations.reduce(0, +))
        }
    }

    /// Plain-language rule for the invoice and the preview.
    public var summary: String {
        guard increment != .none else { return "Tracked time billed as recorded (no rounding)." }
        let how = direction == .up ? "rounded up to" : "rounded to the nearest"
        let scopeText = scope == .perEntry ? "per time entry" : "per invoice line"
        return "Time \(how) \(increment.rawValue)-minute increments \(scopeText)."
    }
}
