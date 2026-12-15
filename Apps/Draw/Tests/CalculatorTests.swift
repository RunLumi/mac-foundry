import XCTest
@testable import Draw

final class CalculatorTests: XCTestCase {
    func testFirstApplicationSummaryAndRetainage() {
        let job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.mobilization: 500_000, Fixture.piping: 1_000_000], stored: [Fixture.equipment: 200_000])
        let sheet = Calculator.sheet(job, applicationIndex: 0)
        XCTAssertEqual(sheet.summary.originalContract, 10_000_000)
        XCTAssertEqual(sheet.summary.netChangeOrders, 250_000)
        XCTAssertEqual(sheet.summary.contractToDate, 10_250_000)
        XCTAssertEqual(sheet.summary.completedAndStored, 1_700_000)
        XCTAssertEqual(sheet.summary.retainage, 170_000)
        XCTAssertEqual(sheet.summary.earnedLessRetainage, 1_530_000)
        XCTAssertEqual(sheet.summary.previousCertificates, 0)
        XCTAssertEqual(sheet.summary.currentDue, 1_530_000)
        XCTAssertEqual(sheet.summary.balanceToFinish, 10_250_000 - 1_530_000)
    }

    func testCarryForwardComesFromEarlierApplications() {
        var job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: 1_000_000])
        job.addApplication()
        job = Fixture.billed(job, app: 1, work: [Fixture.piping: 500_000, Fixture.mobilization: 100_000])
        let second = Calculator.sheet(job, applicationIndex: 1)
        let piping = second.lines.first { $0.id == Fixture.piping }!
        XCTAssertEqual(piping.previous, 1_000_000)
        XCTAssertEqual(piping.work, 500_000)
        XCTAssertEqual(piping.completed, 1_500_000)
        XCTAssertEqual(piping.balance, 3_000_000)
        XCTAssertEqual(piping.percentBP, 3333)
        XCTAssertEqual(second.summary.previousCertificates, 900_000, "1,000,000 less 10% retainage")
        XCTAssertEqual(second.summary.currentDue, (1_600_000 - 160_000) - 900_000)
    }

    func testStoredMaterialsAreABalanceNotCarriedAsWork() {
        var job = Fixture.billed(Fixture.job(), app: 0, work: [:], stored: [Fixture.equipment: 1_000_000])
        job.addApplication()
        // Installed: work this period replaces the stored balance.
        job = Fixture.billed(job, app: 1, work: [Fixture.equipment: 1_000_000], stored: [Fixture.equipment: 0])
        let second = Calculator.sheet(job, applicationIndex: 1).lines.first { $0.id == Fixture.equipment }!
        XCTAssertEqual(second.previous, 0)
        XCTAssertEqual(second.completed, 1_000_000, "installed material is not billed twice")
    }

    func testPercentMeansCompleteToDate() {
        var job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: 1_350_000])   // 30%
        job.addApplication()
        job = job.settingWork(.percentBP(6000), line: Fixture.piping, applicationIndex: 1)!
        let row = Calculator.sheet(job, applicationIndex: 1).lines.first { $0.id == Fixture.piping }!
        XCTAssertEqual(row.completed, 2_700_000)
        XCTAssertEqual(row.work, 1_350_000)
        XCTAssertEqual(row.percentBP, 6000)
    }

    func testPercentAccountsForStoredMaterials() {
        var job = Fixture.job()
        job = job.settingStored(500_000, line: Fixture.equipment, applicationIndex: 0)!
        job = job.settingWork(.percentBP(2000), line: Fixture.equipment, applicationIndex: 0)!   // 20% of 50,000.00 = 10,000.00
        let row = Calculator.sheet(job, applicationIndex: 0).lines.first { $0.id == Fixture.equipment }!
        XCTAssertEqual(row.completed, 1_000_000)
        XCTAssertEqual(row.work, 500_000)
    }

    func testEmptyCellClearsWorkAndEditsRespectEditability() {
        var job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: 100])
        XCTAssertEqual(job.settingWork(.empty, line: Fixture.piping, applicationIndex: 0)?.applications[0].entry(for: Fixture.piping).workCents, 0)
        job.addApplication()
        XCTAssertNil(job.settingWork(.amount(1), line: Fixture.piping, applicationIndex: 0), "a sent application is read-only")
        XCTAssertNil(job.settingStored(1, line: Fixture.piping, applicationIndex: 0))
        XCTAssertNil(job.settingWork(.amount(1), line: UUID(), applicationIndex: 1), "unknown line")
        XCTAssertNil(job.settingStored(1, line: UUID(), applicationIndex: 1))
        XCTAssertNil(job.settingWork(.amount(1), line: Fixture.piping, applicationIndex: 7))
    }

    func testRetainageIsSummedPerLineSoTheTotalsAgree() {
        // Three lines of $0.05 at 10% each round to $0.01 (0.5 → 1): the total follows the lines.
        var job = Fixture.job()
        for id in [Fixture.mobilization, Fixture.piping, Fixture.equipment] { job = job.settingWork(.amount(5), line: id, applicationIndex: 0)! }
        let sheet = Calculator.sheet(job, applicationIndex: 0)
        XCTAssertEqual(sheet.summary.retainage, 3)
        XCTAssertEqual(Calculator.totals(sheet).retainage, sheet.summary.retainage)
        XCTAssertEqual(Calculator.totals(sheet).completed, sheet.summary.completedAndStored)
    }

    func testUnapprovedChangeOrderDoesNotCountTowardTheContract() {
        var job = Fixture.job()
        job.lines[3].approved = false
        let summary = Calculator.sheet(job, applicationIndex: 0).summary
        XCTAssertEqual(summary.netChangeOrders, 0)
        XCTAssertEqual(summary.contractToDate, 10_000_000)
    }

    func testOutOfRangeApplicationIndexIsEmpty() {
        let sheet = Calculator.sheet(Fixture.job(), applicationIndex: 3)
        XCTAssertEqual(sheet.lines, [])
        XCTAssertEqual(sheet.summary, Calculator.zero)
    }

    func testRetainageChangeAppliesToWholeJob() {
        var job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: 1_000_000])
        job.setRetainage(500)
        XCTAssertEqual(Calculator.sheet(job, applicationIndex: 0).summary.retainage, 50_000)
    }
}

final class CalculatorCarryForwardTests: XCTestCase {
    /// Previous certificates must equal the earlier application's own "earned less retainage" at every step.
    func testPreviousCertificatesChainAcrossManyApplications() {
        var job = Fixture.job()
        for month in 0..<6 {
            if month > 0 { job.addApplication() }
            job = Fixture.billed(job, app: month, work: [Fixture.piping: Cents(100_000 + month * 7_001), Fixture.equipment: 50_003], stored: [Fixture.mobilization: Cents(month * 11)])
        }
        for month in 1..<6 {
            let earlier = Calculator.sheet(job, applicationIndex: month - 1).summary.earnedLessRetainage
            let now = Calculator.sheet(job, applicationIndex: month).summary
            XCTAssertEqual(now.previousCertificates, earlier, "month \(month)")
            XCTAssertEqual(now.currentDue, now.earnedLessRetainage - earlier)
        }
    }

    func testDuplicateEntriesInOneApplicationUseTheLastOne() {
        var job = Fixture.job()
        job.applications[0].entries = [Entry(lineID: Fixture.piping, workCents: 5, storedCents: 0), Entry(lineID: Fixture.piping, workCents: 9, storedCents: 0)]
        XCTAssertEqual(Calculator.sheet(job, applicationIndex: 0).lines.first { $0.id == Fixture.piping }?.work, 9)
    }
}

final class SentApplicationTests: XCTestCase {
    /// Changing the retainage rate after an application was sent must not change that application, or the
    /// previous certificates the next one deducts.
    func testChangingRetainageLeavesSentApplicationsAlone() {
        var job = Fixture.billed(Fixture.job(), app: 0, work: [Fixture.piping: Cents(5_000_000)])   // $50,000.00
        let before = Calculator.sheet(job, applicationIndex: 0).summary
        job.addApplication()
        job.setRetainage(500)
        job = Fixture.billed(job, app: 1, work: [Fixture.piping: 100_000])
        XCTAssertEqual(Calculator.sheet(job, applicationIndex: 0).summary, before, "application 1 is unchanged")
        let second = Calculator.sheet(job, applicationIndex: 1)
        XCTAssertEqual(second.retainageBP, 500)
        XCTAssertEqual(second.summary.previousCertificates, before.earnedLessRetainage, "deducts what was certified at 10%")
        XCTAssertEqual(second.summary.retainage, Money.share(of: 5_100_000, bp: 500))
    }

    func testNewApplicationsStartAtTheJobRate() {
        var job = Fixture.job()
        job.setRetainage(750)
        job.addApplication()
        XCTAssertEqual(job.applications.map(\.retainageBP), [750, 750])
        job.setRetainage(250)
        XCTAssertEqual(job.applications.map(\.retainageBP), [750, 250], "only the newest application takes the new rate")
    }
}
