import XCTest
@testable import Draw

final class CheckTests: XCTestCase {
    private func has(_ prefix: String, _ job: Job, _ index: Int = 0) -> Bool {
        Checks.run(job, applicationIndex: index).contains { $0.id.hasPrefix(prefix) }
    }

    func testCleanJobHasNoFindings() {
        let job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: 1_000_000])
        let findings = Checks.run(job, applicationIndex: 0)
        XCTAssertEqual(findings, [])
        XCTAssertEqual(Verdict(findings).level, .clean)
    }

    func testOverBilledLineIsAnErrorWithTheAmountOver() {
        let job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.mobilization: 600_000])
        let finding = Checks.run(job, applicationIndex: 0).first { $0.id.hasPrefix("over-") }
        XCTAssertEqual(finding?.severity, .error)
        XCTAssertEqual(finding?.lineID, Fixture.mobilization)
        XCTAssertTrue(finding?.detail.contains("$1,000.00") == true, finding?.detail ?? "")
    }

    func testOverBillingAcrossApplicationsIsCaught() {
        var job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.mobilization: 400_000])
        job.addApplication()
        job = Fixture.billed(job, app: 1, work: [Fixture.mobilization: 200_000])
        XCTAssertTrue(has("over-", job, 1))
        XCTAssertFalse(has("over-", job, 0))
    }

    func testStoredMaterialsCountTowardTheLimit() {
        let job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.mobilization: 400_000], stored: [Fixture.mobilization: 200_000])
        XCTAssertTrue(has("over-", job))
    }

    func testContractSumMismatchBlocksAndSaysBy_How_Much() {
        var job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: 1])
        job.contractSumCents = 10_100_000
        let finding = Checks.run(job, applicationIndex: 0).first { $0.id == "contract-sum-mismatch" }
        XCTAssertEqual(finding?.severity, .error)
        XCTAssertTrue(finding?.detail.contains("under by $1,000.00") == true, finding?.detail ?? "")
        job.contractSumCents = 9_900_000
        XCTAssertTrue(Checks.run(job, applicationIndex: 0).first { $0.id == "contract-sum-mismatch" }?.detail.contains("over by $1,000.00") == true)
    }

    func testMissingContractSumIsOnlyACheck() {
        var job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: 1])
        job.contractSumCents = 0
        XCTAssertEqual(Checks.run(job, applicationIndex: 0).map(\.id), ["contract-sum-missing"])
        XCTAssertEqual(Verdict(Checks.run(job, applicationIndex: 0)).level, .review)
    }

    func testUnapprovedChangeOrderBilledIsAnError() {
        var job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.change: 10_000])
        job.lines[3].approved = false
        XCTAssertTrue(has("unapproved-", job))
        job.lines[3].approved = true
        XCTAssertFalse(has("unapproved-", job))
    }

    func testNegativeAmounts() {
        var job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: -100])
        XCTAssertTrue(has("negative-completed-", job), "billed below zero")
        job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: 1_000])
        job.addApplication()
        job = Fixture.billed(job, app: 1, work: [Fixture.piping: -200])
        XCTAssertTrue(has("credit-", job, 1))
        XCTAssertFalse(has("negative-completed-", job, 1))
        job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: 100], stored: [Fixture.piping: -1])
        XCTAssertTrue(has("negative-stored-", job))
    }

    func testStructuralFindings() {
        var empty = Job(name: "x")
        empty.addApplication()
        XCTAssertEqual(Checks.run(empty, applicationIndex: 0).map(\.id), ["no-lines"])
        var job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: 1])
        job.setRetainage(12_000)
        XCTAssertTrue(has("retainage-range", job))
        job.setRetainage(-1)
        XCTAssertTrue(has("retainage-range", job))
        job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: 1])
        job.lines[1].number = "1"
        job.lines[0].title = "  "
        job.lines[2].scheduledCents = -5
        job.contractSumCents = 0
        XCTAssertTrue(has("duplicate-1", job))
        XCTAssertTrue(has("no-title-", job))
        XCTAssertTrue(has("negative-scheduled-", job))
    }

    func testNothingBilledAndCreditDue() {
        XCTAssertTrue(has("nothing-billed", Fixture.job()))
        var job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: 1_000])
        job.addApplication()
        job = Fixture.billed(job, app: 1, work: [Fixture.piping: -500])
        XCTAssertTrue(has("negative-due", job, 1))
        XCTAssertFalse(has("nothing-billed", job, 1))
    }

    func testErrorsSortBeforeChecksAndOutOfRangeIsEmpty() {
        var job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.mobilization: 600_000])
        job.contractSumCents = 0
        let findings = Checks.run(job, applicationIndex: 0)
        XCTAssertEqual(findings.first?.severity, .error)
        XCTAssertEqual(findings.last?.severity, .check)
        XCTAssertEqual(Checks.run(job, applicationIndex: 4), [])
    }

    func testVerdictHeadlines() {
        let one = Finding(id: "a", severity: .error, lineID: nil, title: "t", detail: "d")
        let check = Finding(id: "b", severity: .check, lineID: nil, title: "t", detail: "d")
        XCTAssertEqual(Verdict([one]).headline, "1 problem to fix before this can be sent")
        XCTAssertEqual(Verdict([one, one]).headline, "2 problems to fix before this can be sent")
        XCTAssertEqual(Verdict([check]).headline, "1 thing to look at; the arithmetic is sound")
        XCTAssertEqual(Verdict([check, check]).headline, "2 things to look at; the arithmetic is sound")
        XCTAssertEqual(Verdict([]).headline, "No problems found by Draw's checks")
    }
}
