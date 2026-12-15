import Foundation
import Testing
import FoundryCore
@testable import FoundryInvoice

// MARK: Durations

@Test(arguments: [
    ("1:30", 5400), ("1:30:00", 5400), ("0:45:30", 2730), ("1.5", 5400), ("1,5", 5400), ("0.25", 900),
    ("90m", 5400), ("90 min", 5400), ("1h 30m", 5400), ("1h30m", 5400), ("2h", 7200), ("1.5h", 5400),
    ("2 hrs 5 mins", 7500), ("45 minutes", 2700)
])
func durationFormats(text: String, seconds: Int) {
    #expect(DurationParser.seconds(text) == .success(seconds))
}

@Test(arguments: ["", "abc", "1:75", "1:5", "-1", "0", "0:00", "1,500", "1.234,5,6", "800"])
func durationRejects(text: String) {
    guard case .failure = DurationParser.seconds(text) else {
        Issue.record("\"\(text)\" should be rejected")
        return
    }
}

@Test func decimalSeparators() {
    #expect(DecimalParser.parse("1,234.50") == .success(Decimal(string: "1234.5") ?? 0))
    #expect(DecimalParser.parse("1.234,50") == .success(Decimal(string: "1234.5") ?? 0))
    #expect(DecimalParser.parse("$150.00", allowCurrency: true) == .success(150))
    guard case .failure(let failure) = DecimalParser.parse("1,500") else { Issue.record("1,500 accepted"); return }
    #expect(failure.reason.contains("thousands"))
}

@Test func timesOfDay() {
    #expect(TimeOfDayParser.seconds("09:15") == .success(9 * 3600 + 900))
    #expect(TimeOfDayParser.seconds("9:15 PM") == .success(21 * 3600 + 900))
    #expect(TimeOfDayParser.seconds("12:30 AM") == .success(1800))
    #expect(TimeOfDayParser.seconds("2026-11-03 17:00") == .success(17 * 3600))
}

// MARK: Dates

@Test func isoDatesAlwaysParse() throws {
    #expect(DateParser.resolve("2026-11-03", order: nil) == .success(try Fixture.day("2026-11-03")))
    #expect(DateParser.resolve("2026-11-03T09:00:00", order: .dayFirst) == .success(try Fixture.day("2026-11-03")))
    guard case .failure = DateParser.resolve("2026-02-30", order: nil) else { Issue.record("Feb 30 accepted"); return }
}

@Test func ambiguousDateIsReportedNotGuessed() throws {
    // Without an order, 03/04/2026 fails with both readings named.
    guard case .failure(let failure) = DateParser.resolve("03/04/2026", order: nil) else {
        Issue.record("ambiguous date was guessed"); return
    }
    #expect(failure.reason.contains("2026-03-04") && failure.reason.contains("2026-04-03"))
    #expect(DateParser.resolve("03/04/2026", order: .monthFirst) == .success(try Fixture.day("2026-03-04")))
    #expect(DateParser.resolve("03/04/2026", order: .dayFirst) == .success(try Fixture.day("2026-04-03")))
    #expect(DateParser.resolve("04/04/2026", order: nil) == .success(try Fixture.day("2026-04-04")))
    // A date only valid in the other order is reported, never flipped.
    guard case .failure = DateParser.resolve("03/25/2026", order: .dayFirst) else { Issue.record("flipped"); return }
}

@Test func dateOrderReportOnImport() throws {
    let csv = "Date,Client,Project,Hours\n03/04/2026,Acme (fictitious),Web,1\n25/03/2026,Acme (fictitious),Web,2\n2026-03-30,Acme (fictitious),Web,1\n"
    let unresolved = try Fixture.importCSV(csv)
    #expect(unresolved.dateReport.ambiguousRows == [2])
    #expect(unresolved.dateReport.dayFirstRows == [3])
    #expect(unresolved.dateReport.suggestedOrder == .dayFirst)
    #expect(unresolved.dateReport.needsChoice && !unresolved.dateReport.isMixed)
    #expect(unresolved.entries.count == 2)
    #expect(unresolved.skippedRows.map(\.row) == [2])
    #expect(unresolved.skippedRows.first?.reason.contains("ambiguous") == true)

    let chosen = try Fixture.importCSV(csv, order: .dayFirst)
    #expect(chosen.entries.map(\.date.iso) == ["2026-04-03", "2026-03-25", "2026-03-30"])
    let wrong = try Fixture.importCSV(csv, order: .monthFirst)
    #expect(wrong.skippedRows.map(\.row) == [3])
}

@Test func mixedDateOrdersAreFlagged() throws {
    let csv = "Date,Client,Hours\n03/25/2026,A (fictitious),1\n25/03/2026,A (fictitious),1\n"
    let report = try Fixture.importCSV(csv).dateReport
    #expect(report.isMixed && report.suggestedOrder == nil)
}

// MARK: Malformed rows

@Test func malformedRowsAreReportedWithRowNumbers() throws {
    let csv = """
    Date,Client,Project,Notes,Hours,Billable,Rate
    2026-11-03,Acme (fictitious),Web,Good row,1.5,Yes,120
    2026-11-03,Acme (fictitious),Web,Bad duration,abc,Yes,
    ,Acme (fictitious),Web,No date,1,Yes,
    2026-11-04,Acme (fictitious),Web,Unclear billable,1,maybe,
    2026-11-04,Acme (fictitious),Web,Internal,2,No,
    2026-11-05,,Web,No client,1,Yes,
    2026-11-05,Acme (fictitious),Web,Thousands?,"1,500",Yes,
    2026-11-06,Acme (fictitious),Web,Odd rate,1,Yes,cheap
    2026-11-06,Acme (fictitious),Web,Zero,0:00,Yes,

    """
    let result = try Fixture.importCSV(csv)
    #expect(result.totalRows == 9)
    #expect(result.entries.map(\.row) == [2, 9])
    #expect(result.nonBillableSkipped == 1)
    #expect(result.skippedRows.map(\.row) == [3, 4, 5, 7, 8, 10])
    let reasons = Dictionary(uniqueKeysWithValues: result.skippedRows.map { ($0.row, $0.reason) })
    #expect(reasons[3]?.contains("abc") == true)
    #expect(reasons[4]?.contains("date is empty") == true)
    #expect(reasons[5]?.contains("maybe") == true)
    #expect(reasons[7]?.contains("client is empty") == true)
    #expect(reasons[8]?.contains("thousands") == true)
    #expect(reasons[10]?.contains("zero") == true)
    #expect(result.warnings.map(\.row) == [9])
    #expect(result.entries.first?.csvRate == 120)
    #expect(result.skippedRows.first?.message.hasPrefix("Row 3:") == true)
}

@Test func duplicateRowsAreKeptAndFlagged() throws {
    let csv = "Date,Client,Hours\n2026-11-03,A (fictitious),1\n2026-11-03,A (fictitious),1\n"
    let result = try Fixture.importCSV(csv)
    #expect(result.entries.count == 2)
    #expect(Set(result.entries.map(\.id)).count == 2)
    #expect(result.warnings.first?.reason.contains("identical to row 2") == true)
}

@Test func startAndEndTimesGiveDuration() throws {
    let csv = "Date,Client,Start time,End time\n2026-11-03,A (fictitious),09:00,10:45\n2026-11-03,A (fictitious),23:30,00:15\n"
    let result = try Fixture.importCSV(csv)
    #expect(result.entries.map(\.seconds) == [6300, 2700])
}

@Test func missingColumnsBlockImport() throws {
    let table = try CSVTable.parse("Client,Hours\nA,1\n")
    #expect(throws: InvoiceError.self) {
        try TimeImporter.run(table, mapping: ColumnDetector.detect(headers: table.headers))
    }
}

@Test func importHonoursCancellation() async throws {
    let table = try CSVTable.parse(Fixture.clockifyCSV(count: 50))
    let mapping = ColumnDetector.detect(headers: table.headers)
    let task = Task {
        withUnsafeCurrentTask { $0?.cancel() }
        return try TimeImporter.run(table, mapping: mapping)
    }
    await #expect(throws: CancellationError.self) { try await task.value }
}

@Test func multiDayStartEndUsesDatesNotMidnightWrap() throws {
    let csv = "Date,Client,Start time,End time\n2026-11-03,A (fictitious),2026-11-03 09:00,2026-11-04 09:30\n"
    #expect(try Fixture.importCSV(csv).entries.map(\.seconds) == [24 * 3600 + 1800])
    let slashes = "Date,Client,Start time,End time\n2026-11-03,A (fictitious),11/03/2026 09:00,11/04/2026 09:30\n"
    let result = try Fixture.importCSV(slashes)
    #expect(result.entries.isEmpty && result.issues.contains { $0.reason.contains("different days") })
}

@Test func fingerprintIgnoresVolatileExportColumns() throws {
    let before = "Date,Client,Project,Description,Hours,Invoiced\n2026-11-03,A (fictitious),Web,Design,1.5,No\n"
    let after = "Date,Client,Project,Description,Hours,Invoiced,Amount\n2026-11-03,A (fictitious),Web,Design,1.5,Yes,150\n"
    let first = try Fixture.importCSV(before).entries.map(\.id)
    let second = try Fixture.importCSV(after).entries.map(\.id)
    #expect(!first.isEmpty && first == second)
}
