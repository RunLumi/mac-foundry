import XCTest
@testable import Draw

final class JobFileTests: XCTestCase {
    func testRoundTrip() throws {
        let job = Fixture.billed(Fixture.job(applications: 2), app: 1, work: [Fixture.piping: 12_345], stored: [Fixture.equipment: 99])
        XCTAssertEqual(try JobFile.decode(JobFile.encode(job)), job)
    }

    func testRejectsGarbageOversizeAndNewerVersions() throws {
        XCTAssertThrowsError(try JobFile.decode(Data("not json".utf8))) { XCTAssertEqual($0 as? JobFile.Failure, .unreadable) }
        XCTAssertThrowsError(try JobFile.decode(Data(count: JobFile.maxBytes + 1))) { XCTAssertEqual($0 as? JobFile.Failure, .tooLarge) }
        var newer = Fixture.job(); newer.version = 99
        XCTAssertThrowsError(try JobFile.decode(JobFile.encode(newer))) { XCTAssertEqual($0 as? JobFile.Failure, .newerVersion(99)) }
        var duplicate = Fixture.job(); duplicate.lines[1].id = duplicate.lines[0].id
        XCTAssertThrowsError(try JobFile.decode(JobFile.encode(duplicate))) { XCTAssertEqual($0 as? JobFile.Failure, .unreadable) }
        var gap = Fixture.job(applications: 2); gap.applications[1].number = 5
        XCTAssertThrowsError(try JobFile.decode(JobFile.encode(gap))) { XCTAssertEqual($0 as? JobFile.Failure, .unreadable) }
        for failure in [JobFile.Failure.tooLarge, .unreadable, .newerVersion(2)] { XCTAssertFalse(failure.localizedDescription.isEmpty) }
    }

    func testNewApplicationsAdvanceByMonthEnd() {
        var job = Job()
        job.applications = [Application(number: 1, periodTo: "2026-01-31", entries: [])]
        job.addApplication()
        XCTAssertEqual(job.applications.last?.periodTo, "2026-02-28")
        XCTAssertEqual(job.applications.last?.number, 2)
        job.applications[1].periodTo = "2028-01-31"
        job.addApplication()
        XCTAssertEqual(job.applications.last?.periodTo, "2028-02-29", "leap year")
        var fresh = Job(); fresh.addApplication()
        XCTAssertEqual(fresh.applications.count, 1)
        XCTAssertNotNil(PeriodDate.date(from: fresh.applications[0].periodTo))
    }

    func testPeriodDates() {
        XCTAssertNil(PeriodDate.date(from: "2026-02-30"))
        XCTAssertNil(PeriodDate.date(from: "nope"))
        XCTAssertEqual(PeriodDate.display("2026-11-30"), "November 30, 2026")
        XCTAssertEqual(PeriodDate.display("garbage"), "garbage")
        XCTAssertEqual(PeriodDate.endOfNextMonth(after: "garbage").count, 10)
        XCTAssertEqual(PeriodDate.endOfNextMonth(after: "2026-12-15"), "2027-01-31")
    }

    func testEditability() {
        let job = Fixture.job(applications: 3)
        XCTAssertFalse(job.isEditable(0)); XCTAssertFalse(job.isEditable(1)); XCTAssertTrue(job.isEditable(2))
        XCTAssertFalse(job.isEditable(3))
        XCTAssertTrue(Job().isEmpty); XCTAssertFalse(job.isEmpty)
    }
}

/// A hostile or damaged .drawjob must be refused on open, never trap or hang.
final class HostileFileTests: XCTestCase {
    private func refused(_ mutate: (inout Job) -> Void, file: StaticString = #filePath, line: UInt = #line) {
        var job = Fixture.billed(Fixture.job(applications: 2), app: 1, work: [Fixture.piping: 100])
        mutate(&job)
        XCTAssertThrowsError(try JobFile.decode(JobFile.encode(job)), file: file, line: line) {
            XCTAssertEqual($0 as? JobFile.Failure, .unreadable, file: file, line: line)
        }
    }

    func testAmountsThatCouldOverflowAreRefused() {
        refused { $0.lines[0].scheduledCents = Cents.max }
        refused { $0.lines[0].scheduledCents = Cents.min }
        refused { $0.contractSumCents = Cents.max }
        refused { $0.applications[1].entries[0].workCents = Cents.max }
        refused { $0.applications[1].entries[0].storedCents = Cents.min }
        refused { $0.lines[0].scheduledCents = Money.limit + 1 }
    }

    func testRetainageOutsideZeroToHundredPercentIsRefused() {
        refused { $0.retainageBP = Int.min }
        refused { $0.retainageBP = -1 }
        refused { $0.retainageBP = 10_001 }
        XCTAssertEqual(Money.percentText(Int.min).last, "%", "formatting never traps")
    }

    func testBadStructureIsRefused() {
        refused { $0.applications[1].periodTo = "not a date" }
        refused { $0.applications[0].periodTo = "9999-01-01" }
        refused { $0.applications[0].entries.append($0.applications[0].entries.first ?? Entry(lineID: Fixture.piping, workCents: 1, storedCents: 0)); $0.applications[0].entries.append(Entry(lineID: Fixture.piping, workCents: 1, storedCents: 0)) }
        refused { $0.applications[1].entries.append(Entry(lineID: UUID(), workCents: 5, storedCents: 0)) }
    }

    func testTooManyLinesOrApplicationsIsRefused() {
        refused { $0.lines = (0...JobFile.maxLines).map { Line(number: "\($0)", title: "x", scheduledCents: 1) } }
        refused { while $0.applications.count <= JobFile.maxApplications { $0.addApplication() } }
    }

    func testOrphanZeroEntriesAreDroppedButOrphanBillingIsNot() throws {
        var job = Fixture.job()
        job.applications[0].entries = [Entry(lineID: UUID(), workCents: 0, storedCents: 0)]
        let decoded = try JobFile.decode(JobFile.encode(job))
        XCTAssertEqual(decoded.applications[0].entries, [])
    }

    func testSizeBoundedCalculationOnTheLargestAcceptedJob() throws {
        var job = Job(name: "big", contractSumCents: 0, retainageBP: 1000)
        job.lines = (0..<400).map { Line(number: "\($0)", title: "Item", scheduledCents: 1_000_000) }
        for _ in 0..<100 { job.addApplication() }
        for index in job.applications.indices {
            job.applications[index].entries = job.lines.map { Entry(lineID: $0.id, workCents: 100, storedCents: 0) }
        }
        let started = Date()
        let sheet = Calculator.sheet(job, applicationIndex: 99)
        XCTAssertEqual(sheet.lines.count, 400)
        XCTAssertEqual(sheet.lines[0].previous, 99 * 100)
        XCTAssertLessThan(Date().timeIntervalSince(started), 5, "linear, not quadratic")
        XCTAssertEqual(try JobFile.decode(JobFile.encode(job)).applications.count, 100)
    }
}
