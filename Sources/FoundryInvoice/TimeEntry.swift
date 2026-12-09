import FoundryCore
import Foundation
import CryptoKit

/// One billable time entry read from a CSV row.
public struct TimeEntry: Sendable, Hashable, Codable, Identifiable {
    /// The entry fingerprint (see `TimeEntry.fingerprint`). Stable across re-imports of the same row.
    public let id: String
    /// CSV record number; the header is record 1.
    public let row: Int
    public let date: DayDate
    public let client: String
    public let project: String
    public let description: String
    /// Tracked duration in whole seconds, before rounding.
    public let seconds: Int
    public let user: String
    /// Rate from the CSV rate column, used only when the user opts in.
    public let csvRate: Decimal?

    public init(id: String, row: Int, date: DayDate, client: String, project: String, description: String,
                seconds: Int, user: String = "", csvRate: Decimal? = nil) {
        self.id = id
        self.row = row
        self.date = date
        self.client = client
        self.project = project
        self.description = description
        self.seconds = seconds
        self.user = user
        self.csvRate = csvRate
    }

    public var fingerprint: String { id }

    /// SHA-256 over date + client + project + description + duration + stable identity fields
    /// (user and start time). Volatile export columns (invoiced flags, amounts, tags, column order)
    /// are deliberately excluded so re-exporting the same entry gives the same fingerprint.
    /// `occurrence` separates identical entries inside one file (the 2nd copy gets "#2").
    public static func fingerprint(date: DayDate, client: String, project: String, description: String,
                                   seconds: Int, rawRow: [String], occurrence: Int = 1) -> String {
        let canonical = canonicalText(date: date, client: client, project: project, description: description,
                                      seconds: seconds, rawRow: rawRow)
        let digest = SHA256.hash(data: Data(canonical.utf8)).map { String(format: "%02x", $0) }.joined()
        return occurrence > 1 ? digest + "#\(occurrence)" : digest
    }

    static func canonicalText(date: DayDate, client: String, project: String, description: String,
                              seconds: Int, rawRow: [String]) -> String {
        let fields = [date.iso, client, project, description, String(seconds)]
        return (fields + [rawRow.joined(separator: "\u{1F}")]).joined(separator: "\u{1E}")
    }
}

/// One row-level problem found during import.
public struct ImportIssue: Sendable, Equatable, Hashable, Identifiable {
    public enum Severity: String, Sendable, Codable {
        /// The row was not imported.
        case skipped
        /// The row was imported; something about it needs a look.
        case warning
    }
    public let row: Int
    public let reason: String
    public let severity: Severity
    public var id: String { "\(row)|\(severity.rawValue)|\(reason)" }

    public init(row: Int, reason: String, severity: Severity) {
        self.row = row
        self.reason = reason
        self.severity = severity
    }

    public var message: String { "Row \(row): \(reason)" }
}

public struct ImportOptions: Sendable, Equatable {
    /// User-selected order for numeric dates. nil: ambiguous dates are reported, never guessed.
    public var dateOrder: DateOrder?
    public init(dateOrder: DateOrder? = nil) { self.dateOrder = dateOrder }
}

public struct ImportResult: Sendable, Equatable {
    public let entries: [TimeEntry]
    public let issues: [ImportIssue]
    public let nonBillableSkipped: Int
    public let dateReport: DateOrderReport
    public let mapping: ColumnMapping
    public let totalRows: Int
    /// File-level notes, e.g. "No client column: project names are used as clients."
    public let notices: [String]

    public var skippedRows: [ImportIssue] { issues.filter { $0.severity == .skipped } }
    public var warnings: [ImportIssue] { issues.filter { $0.severity == .warning } }

    public var summary: String {
        "\(entries.count) of \(counted(totalRows, "row")) imported · \(nonBillableSkipped) non-billable skipped · "
            + "\(skippedRows.count) could not be read · \(counted(warnings.count, "warning"))"
    }
}
