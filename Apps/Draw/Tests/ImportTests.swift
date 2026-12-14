import XCTest
@testable import Draw

final class ImportTests: XCTestCase {
    func testReadsHeaderedCSVAndSkipsTotals() throws {
        let csv = "Item No,Description of Work,Scheduled Value\n1,Mobilization,\"$5,000.00\"\n2,\"Piping, rough-in\",45000\nTotal,,50000\n"
        let result = try ScheduleImport.parse(csv)
        XCTAssertEqual(result.lines.map(\.number), ["1", "2"])
        XCTAssertEqual(result.lines.map(\.title), ["Mobilization", "Piping, rough-in"])
        XCTAssertEqual(result.totalCents, 5_000_000)
        XCTAssertEqual(result.skipped.count, 1)
        XCTAssertTrue(result.skipped[0].contains("total row"))
    }

    func testReadsTabAndSemicolonAndHeaderless() throws {
        XCTAssertEqual(try ScheduleImport.parse("No\tDescription\tAmount\n1\tDemo\t100\n").lines.count, 1)
        XCTAssertEqual(try ScheduleImport.parse("No;Description;Amount\n1;Demo;100\n").lines.first?.scheduledCents, 10_000)
        let headerless = try ScheduleImport.parse("1,Demo,100\n2,Frame,250.50\n")
        XCTAssertEqual(headerless.lines.map(\.scheduledCents), [10_000, 25_050])
        XCTAssertEqual(try ScheduleImport.parse("Demo,100\nFrame,200\n").lines.map(\.title), ["Demo", "Frame"])
    }

    func testReportsRowsItCannotUse() throws {
        let csv = "No,Description,Value\n1,Demo,abc\n,,\n2,,50\n3,Frame,75\n"
        let result = try ScheduleImport.parse(csv)
        XCTAssertEqual(result.lines.map(\.title), ["", "Frame"], "a numbered amount with no description is kept; the checks flag it")
        XCTAssertEqual(result.skipped.count, 1)
        XCTAssertTrue(result.skipped[0].contains("Row 2"))
    }

    func testQuotedLineBreaksQuotesAndBOM() throws {
        let csv = "\u{FEFF}No,Description,Value\r\n1,\"Line one\nline two \"\"quoted\"\"\",100\r\n"
        let result = try ScheduleImport.parse(csv)
        XCTAssertEqual(result.lines.first?.title, "Line one\nline two \"quoted\"")
    }

    func testFailures() {
        XCTAssertThrowsError(try ScheduleImport.parse("")) { XCTAssertEqual($0 as? ScheduleImport.Failure, .noLines) }
        XCTAssertThrowsError(try ScheduleImport.parse("No,Description,Value\n1,Demo,abc\n")) { XCTAssertEqual($0 as? ScheduleImport.Failure, .noLines) }
        XCTAssertThrowsError(try ScheduleImport.parse(Data([0x41, 0x00, 0x42]))) { XCTAssertEqual($0 as? ScheduleImport.Failure, .notText) }
        XCTAssertThrowsError(try ScheduleImport.parse(Data(count: ScheduleImport.maxBytes + 1))) { XCTAssertEqual($0 as? ScheduleImport.Failure, .tooLarge) }
        for failure in [ScheduleImport.Failure.tooLarge, .notText, .noLines] { XCTAssertFalse(failure.localizedDescription.isEmpty) }
    }

    func testRowCapIsReported() throws {
        let rows = (1...(ScheduleImport.maxRows + 10)).map { "\($0),Item \($0),1" }.joined(separator: "\n")
        let result = try ScheduleImport.parse(rows)
        XCTAssertEqual(result.lines.count, ScheduleImport.maxRows)
        XCTAssertTrue(result.skipped.contains { $0.contains("first \(ScheduleImport.maxRows) rows") })
    }

    func testLoadsFromDiskAndRefusesOversizedFilesWithoutReadingThemAll() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("draw-import-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let ok = dir.appendingPathComponent("sov.csv")
        try "1,Demo,100\n".write(to: ok, atomically: true, encoding: .utf8)
        XCTAssertEqual(try ScheduleImport.load(ok).lines.count, 1)
        let big = dir.appendingPathComponent("big.csv")
        try Data(count: ScheduleImport.maxBytes + 100).write(to: big)
        XCTAssertThrowsError(try ScheduleImport.load(big)) { XCTAssertEqual($0 as? ScheduleImport.Failure, .tooLarge) }
        XCTAssertThrowsError(try ScheduleImport.load(dir.appendingPathComponent("missing.csv")))
    }
}

final class ImportColumnTests: XCTestCase {
    func testScheduledValueBeatsUnitPriceWhereverItSits() throws {
        let csv = "Item,Description,Unit Price,Qty,Scheduled Value\n1,Pipe,12.50,100,1250\n2,Valve,80,5,400\n"
        let result = try ScheduleImport.parse(csv)
        XCTAssertEqual(result.lines.map(\.scheduledCents), [125_000, 40_000])
        XCTAssertEqual(result.lines.map(\.number), ["1", "2"])
    }

    func testLineItemDescriptionIsTheTitleNotTheNumber() throws {
        let result = try ScheduleImport.parse("Line,Line Item Description,Amount\n7,Demolition,500\n")
        XCTAssertEqual(result.lines.first?.number, "7")
        XCTAssertEqual(result.lines.first?.title, "Demolition")
    }

    func testOnlyRealTotalRowsAreSkipped() throws {
        let result = try ScheduleImport.parse("No,Description,Value\n1,Total station survey,500\n2,Subtotal,500\n3,Grand Total:,1000\n")
        XCTAssertEqual(result.lines.map(\.title), ["Total station survey"])
        XCTAssertEqual(result.skipped.count, 2)
    }

    func testQuoteAfterLeadingSpaceStillQuotes() throws {
        let result = try ScheduleImport.parse("No,Description,Value\n1, \"Frame, wall\",500\n")
        XCTAssertEqual(result.lines.first?.title, "Frame, wall")
    }

    func testHugeCellTextIsShortenedInTheSkippedMessage() throws {
        let result = try ScheduleImport.parse("No,Description,Value\n1,Real,500\n2," + String(repeating: "x", count: 50_000) + ",abc\n")
        XCTAssertLessThan(result.skipped.joined().count, 300)
    }
}
