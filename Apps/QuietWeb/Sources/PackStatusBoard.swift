import Foundation

/// The last Safari-reported state of each pack. It is an immutable value: `updating` returns a new board.
struct PackStatusBoard: Equatable, Sendable {
    private(set) var reports: [RulePack: ExtensionReport]
    private(set) var checkedAt: [RulePack: Date]

    init() {
        reports = [:]
        checkedAt = [:]
    }

    private init(reports: [RulePack: ExtensionReport], checkedAt: [RulePack: Date]) {
        self.reports = reports
        self.checkedAt = checkedAt
    }

    func report(for pack: RulePack) -> ExtensionReport {
        reports[pack] ?? .unknown
    }

    func lastChecked(_ pack: RulePack) -> Date? {
        checkedAt[pack]
    }

    /// Returns a new board with the answer for one pack. An answer asked before the stored one is ignored,
    /// so a late reply never overwrites a newer state.
    func updating(_ pack: RulePack, with report: ExtensionReport, at date: Date) -> PackStatusBoard {
        if let stored = checkedAt[pack], stored > date {
            return self
        }
        return PackStatusBoard(
            reports: reports.merging([pack: report]) { _, new in new },
            checkedAt: checkedAt.merging([pack: date]) { _, new in new })
    }

    func accessibilityLine(for pack: RulePack) -> String {
        String(format: String(localized: "%1$@: %2$@"), pack.title, report(for: pack).title)
    }

    static func checkedLine(_ date: Date?) -> String? {
        guard let date else { return nil }
        return String(
            format: String(localized: "Checked %@"),
            date.formatted(date: .omitted, time: .shortened))
    }
}

/// Decides when returning to QuietWeb should ask Safari again.
enum RecheckPolicy {
    static let minimumInterval: TimeInterval = 2

    static func shouldRecheck(busy: Bool, lastChecked: Date?, now: Date) -> Bool {
        if busy {
            return false
        }
        guard let lastChecked else {
            return true
        }
        return now.timeIntervalSince(lastChecked) >= minimumInterval
    }
}
