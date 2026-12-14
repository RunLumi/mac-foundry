import XCTest
@testable import Draw

final class FixtureTests: XCTestCase {
    private func fixture(_ name: String) -> URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Fixtures/\(name)")
    }

    func testSyntheticScheduleImportsToTheSampleContractSum() throws {
        let imported = try ScheduleImport.load(fixture("riverside-schedule.csv"))
        XCTAssertEqual(imported.lines.count, 12)
        XCTAssertEqual(imported.totalCents, SampleJob.make().contractSumCents)
        XCTAssertEqual(imported.skipped.count, 1, "the spreadsheet's Total row")
        XCTAssertEqual(imported.lines[2].title, "Above-ceiling piping, levels 1–2")
    }

    func testImportedScheduleBecomesAJobThatChecksClean() throws {
        let imported = try ScheduleImport.load(fixture("riverside-schedule.csv"))
        var job = Job(name: "Riverside Clinic", contractSumCents: imported.totalCents, retainageBP: 1000, lines: imported.lines)
        job.addApplication()
        job = try XCTUnwrap(job.settingWork(.percentBP(2500), line: job.lines[1].id, applicationIndex: 0))
        XCTAssertEqual(Checks.run(job, applicationIndex: 0), [])
        XCTAssertEqual(Calculator.sheet(job, applicationIndex: 0).summary.currentDue, 1_440_000, "25% of $64,000 less 10% retainage")
    }

    func testDamagedFilesAreRefusedWithAMessage() throws {
        XCTAssertThrowsError(try JobFile.decode(Data(contentsOf: fixture("not-a-job.drawjob")))) { XCTAssertEqual($0 as? JobFile.Failure, .unreadable) }
        XCTAssertThrowsError(try ScheduleImport.load(fixture("truncated.csv"))) { XCTAssertEqual($0 as? ScheduleImport.Failure, .noLines) }
    }

    func testImportNeverModifiesTheOriginal() throws {
        let url = fixture("riverside-schedule.csv")
        let before = try Data(contentsOf: url)
        let date = try FileManager.default.attributesOfItem(atPath: url.path)[.modificationDate] as? Date
        _ = try ScheduleImport.load(url)
        XCTAssertEqual(try Data(contentsOf: url), before)
        XCTAssertEqual(try FileManager.default.attributesOfItem(atPath: url.path)[.modificationDate] as? Date, date)
    }
}
