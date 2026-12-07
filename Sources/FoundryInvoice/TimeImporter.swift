import Foundation
import FoundryCore

/// Turns a CSVTable into time entries and a row-by-row problem report.
public enum TimeImporter {
    /// Reads and parses a CSV file using CSVTable (UTF-8 or Windows Latin-1, ≤ 20 MB).
    public static func read(_ url: URL) throws -> CSVTable {
        try CSVTable.read(url)
    }

    /// Scans the date column only, so the mapping sheet can ask for an order before importing.
    public static func dateReport(_ table: CSVTable, mapping: ColumnMapping) -> DateOrderReport {
        var report = DateOrderReport()
        guard let column = mapping[.date] else { return report }
        for (offset, row) in table.rows.enumerated() where row.indices.contains(column) {
            report.record(DateParser.read(row[column]), row: offset + 2)
        }
        return report
    }

    public static func run(_ table: CSVTable, mapping: ColumnMapping,
                           options: ImportOptions = ImportOptions()) throws -> ImportResult {
        let missing = mapping.missingRequirements
        guard missing.isEmpty else { throw InvoiceError.missingRequiredColumn(missing.joined(separator: ", ")) }
        var entries: [TimeEntry] = [], issues: [ImportIssue] = [], nonBillable = 0
        var seen: [String: (count: Int, firstRow: Int)] = [:]
        for (offset, values) in table.rows.enumerated() {
            if offset % 256 == 0 { try Task.checkCancellation() }
            let rowNumber = offset + 2
            switch parseRow(values, row: rowNumber, mapping: mapping, options: options) {
            case .nonBillable:
                nonBillable += 1
            case .failure(let reason):
                issues.append(ImportIssue(row: rowNumber, reason: reason, severity: .skipped))
            case .parsed(let fields, let warnings):
                issues += warnings.map { ImportIssue(row: rowNumber, reason: $0, severity: .warning) }
                let identity = [fields.user, mapping[.startTime].flatMap { values.indices.contains($0) ? values[$0] : nil } ?? ""]
                    .map { $0.trimmingCharacters(in: .whitespaces) }
                let key = TimeEntry.canonicalText(date: fields.date, client: fields.client, project: fields.project,
                                                  description: fields.description, seconds: fields.seconds, rawRow: identity)
                let prior = seen[key]
                seen[key] = (count: (prior?.count ?? 0) + 1, firstRow: prior?.firstRow ?? rowNumber)
                if let prior {
                    issues.append(ImportIssue(row: rowNumber, reason: "identical to row \(prior.firstRow); kept as a separate entry",
                                              severity: .warning))
                }
                entries.append(fields.entry(rawRow: identity, occurrence: (prior?.count ?? 0) + 1))
            }
        }
        var notices: [String] = []
        if mapping[.client] == nil { notices.append("No client column is mapped: project names are used as clients.") }
        return ImportResult(entries: entries, issues: issues, nonBillableSkipped: nonBillable,
                            dateReport: dateReport(table, mapping: mapping), mapping: mapping,
                            totalRows: table.rows.count, notices: notices)
    }

    // MARK: - Rows

    enum RowOutcome {
        case parsed(RowFields, warnings: [String])
        case nonBillable
        case failure(String)
    }

    struct RowFields {
        let row: Int, date: DayDate, client: String, project: String, description: String
        let seconds: Int, user: String, rate: Decimal?

        func entry(rawRow: [String], occurrence: Int) -> TimeEntry {
            let id = TimeEntry.fingerprint(date: date, client: client, project: project, description: description,
                                           seconds: seconds, rawRow: rawRow, occurrence: occurrence)
            return TimeEntry(id: id, row: row, date: date, client: client, project: project,
                             description: description, seconds: seconds, user: user, csvRate: rate)
        }
    }

    static func parseRow(_ values: [String], row: Int, mapping: ColumnMapping, options: ImportOptions) -> RowOutcome {
        func cell(_ role: ColumnRole) -> String {
            guard let index = mapping[role], values.indices.contains(index) else { return "" }
            return values[index].trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if mapping[.billable] != nil {
            switch BillableFlag.parse(cell(.billable)) {
            case .success(false): return .nonBillable
            case .failure(let failure): return .failure(failure.reason)
            case .success(true): break
            }
        }
        let date: DayDate
        switch DateParser.resolve(cell(.date), order: options.dateOrder) {
        case .success(let day): date = day
        case .failure(let failure): return .failure(failure.reason)
        }
        let seconds: Int
        switch duration(cell) {
        case .success(let value): seconds = value
        case .failure(let failure): return .failure(failure.reason)
        }
        let project = cell(.project)
        let client = mapping[.client] == nil ? project : cell(.client)
        guard !client.isEmpty else { return .failure("client is empty; set a client in the tracker or map another column") }
        var warnings: [String] = []
        var rate: Decimal?
        let rateText = cell(.rate)
        if !rateText.isEmpty {
            switch DecimalParser.parse(rateText, allowCurrency: true) {
            case .success(let value) where value >= 0: rate = value
            case .success: warnings.append("negative rate \"\(rateText)\" ignored")
            case .failure(let failure): warnings.append("rate ignored: \(failure.reason)")
            }
        }
        let fields = RowFields(row: row, date: date, client: client, project: project, description: cell(.description),
                               seconds: seconds, user: cell(.user), rate: rate)
        return .parsed(fields, warnings: warnings)
    }

    /// Duration column first; otherwise end − start. ISO date-times use their dates (multi-day spans);
    /// bare times treat an end before the start as crossing midnight once.
    static func duration(_ cell: (ColumnRole) -> String) -> Result<Int, ValueFailure> {
        let text = cell(.duration)
        if !text.isEmpty { return DurationParser.seconds(text) }
        let start = cell(.startTime), end = cell(.endTime)
        guard !start.isEmpty, !end.isEmpty else { return .failure(ValueFailure("duration is empty")) }
        return TimeOfDayParser.seconds(start).flatMap { from in
            TimeOfDayParser.seconds(end).flatMap { to in span(from: from, to: to, start: start, end: end) }
        }
    }

    static func span(from: Int, to: Int, start: String, end: String) -> Result<Int, ValueFailure> {
        if let startDay = DateParser.iso(start), let endDay = DateParser.iso(end) {
            let days = Calendar(identifier: .gregorian).dateComponents([.day], from: startDay.date, to: endDay.date).day ?? 0
            let span = days * 24 * 3600 + to - from
            return span > 0 ? .success(span) : .failure(ValueFailure("end \"\(end)\" is not after start \"\(start)\""))
        }
        let startDate = start.split(separator: " ").first.map(String.init) ?? ""
        let endDate = end.split(separator: " ").first.map(String.init) ?? ""
        if startDate.contains("/") || endDate.contains("/"), startDate != endDate {
            return .failure(ValueFailure("start and end are on different days; map a duration column"))
        }
        let span = to >= from ? to - from : to + 24 * 3600 - from
        return span > 0 ? .success(span) : .failure(ValueFailure("start and end times are equal"))
    }
}
