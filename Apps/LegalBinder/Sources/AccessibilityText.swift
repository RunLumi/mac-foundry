import Foundation

/// VoiceOver sentences for the navigator and ledger rows. Pure functions, so the wording is testable.
enum AccessibilityText {
    /// One exhibit row: its label (or position when unlabelled), name, then the scan and Bates detail as plain phrases.
    static func exhibitRow(label: String?, position: Int, name: String, detail: String) -> String {
        let spoken = detail
            .replacingOccurrences(of: " · ", with: ", ")
            .replacingOccurrences(of: " – ", with: " to ")
        let head = label.map { String(localized: "Exhibit \($0)") } ?? String(localized: "Position \(position)")
        return String(localized: "\(head), \(name), \(spoken)")
    }

    /// One review finding, with its review state spoken rather than shown only by opacity.
    static func findingRow(kind: String, exhibitName: String, page: Int, reviewed: Bool) -> String {
        let state = reviewed ? String(localized: "reviewed") : String(localized: "not reviewed")
        return String(localized: "\(kind), \(exhibitName), page \(page), \(state)")
    }
}
