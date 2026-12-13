import Foundation
import XCTest
import FoundryInvoice
@testable import Billable

/// Pure preset ranges with an explicit "today". No MainActor and no clock.
final class BillingPeriodRangeTests: XCTestCase {
    private func day(_ y: Int, _ m: Int, _ d: Int) throws -> DayDate {
        try XCTUnwrap(DayDate(year: y, month: m, day: d))
    }

    private func range(_ preset: PeriodPreset, days: [DayDate] = [], today: DayDate) throws -> [String] {
        let r = try XCTUnwrap(PeriodPreset.range(for: preset, entryDays: days, today: today))
        return [r.from.iso, r.to.iso]
    }

    func testThisMonthCoversTheWholeMonthMidMonth() throws {
        let today = try day(2026, 12, 13)
        XCTAssertEqual(try range(.thisMonth, today: today), ["2026-12-01", "2026-12-31"])
    }

    func testThisMonthOnTheThirtyFirstIsStillTheWholeMonth() throws {
        XCTAssertEqual(try range(.thisMonth, today: try day(2026, 10, 31)), ["2026-10-01", "2026-10-31"])
    }

    func testLastMonthInJanuaryIsDecemberOfThePreviousYear() throws {
        XCTAssertEqual(try range(.lastMonth, today: try day(2027, 1, 5)), ["2026-12-01", "2026-12-31"])
    }

    func testLastMonthInMarchOfALeapYearEndsOnTheTwentyNinth() throws {
        XCTAssertEqual(try range(.lastMonth, today: try day(2028, 3, 10)), ["2028-02-01", "2028-02-29"])
    }

    func testLastMonthInMarchOfANonLeapYearEndsOnTheTwentyEighth() throws {
        XCTAssertEqual(try range(.lastMonth, today: try day(2027, 3, 10)), ["2027-02-01", "2027-02-28"])
    }

    func testLastMonthUsesMonthLengthsForThirtyDayMonths() throws {
        XCTAssertEqual(try range(.lastMonth, today: try day(2026, 12, 15)), ["2026-11-01", "2026-11-30"])
        XCTAssertEqual(try range(.lastMonth, today: try day(2026, 5, 1)), ["2026-04-01", "2026-04-30"])
    }

    func testWholeExportUsesTheFirstAndLastEntryDay() throws {
        let days = [try day(2026, 11, 10), try day(2026, 11, 3), try day(2026, 11, 4)]
        XCTAssertEqual(try range(.wholeExport, days: days, today: try day(2026, 12, 13)), ["2026-11-03", "2026-11-10"])
    }

    func testWholeExportIsNilWithoutEntries() throws {
        XCTAssertNil(PeriodPreset.range(for: .wholeExport, entryDays: [], today: try day(2026, 12, 13)))
    }

    func testCustomHasNoRange() throws {
        let days = [try day(2026, 11, 3)]
        XCTAssertNil(PeriodPreset.range(for: .custom, entryDays: days, today: try day(2026, 12, 13)))
    }

    func testMatchingRecognisesEachPreset() throws {
        let today = try day(2026, 12, 13)
        let days = [try day(2026, 11, 3), try day(2026, 11, 4)]
        XCTAssertEqual(PeriodPreset.matching(from: try day(2026, 11, 3), to: try day(2026, 11, 4),
                                             entryDays: days, today: today), .wholeExport)
        XCTAssertEqual(PeriodPreset.matching(from: try day(2026, 12, 1), to: try day(2026, 12, 31),
                                             entryDays: days, today: today), .thisMonth)
        XCTAssertEqual(PeriodPreset.matching(from: try day(2026, 11, 1), to: try day(2026, 11, 30),
                                             entryDays: days, today: today), .lastMonth)
    }

    func testMatchingReturnsCustomForAnyOtherRange() throws {
        let today = try day(2026, 12, 13)
        let days = [try day(2026, 11, 3), try day(2026, 11, 4)]
        XCTAssertEqual(PeriodPreset.matching(from: try day(2026, 11, 3), to: try day(2026, 11, 3),
                                             entryDays: days, today: today), .custom)
    }

    func testMatchingPrefersWholeExportWhenItAlsoCoversAMonth() throws {
        let days = [try day(2026, 12, 1), try day(2026, 12, 31)]
        XCTAssertEqual(PeriodPreset.matching(from: try day(2026, 12, 1), to: try day(2026, 12, 31),
                                             entryDays: days, today: try day(2026, 12, 13)), .wholeExport)
    }

    func testMatchingWithoutEntriesDoesNotReportWholeExport() throws {
        XCTAssertEqual(PeriodPreset.matching(from: try day(2026, 12, 1), to: try day(2026, 12, 31),
                                             entryDays: [], today: try day(2026, 12, 13)), .thisMonth)
        XCTAssertEqual(PeriodPreset.matching(from: try day(2026, 11, 3), to: try day(2026, 11, 4),
                                             entryDays: [], today: try day(2026, 12, 13)), .custom)
    }
}

/// Period presets and client stepping on the model. Uses the synthetic Northwind and Bluebird fixtures.
@MainActor
final class BillingPeriodModelTests: XCTestCase {
    func testWholeExportRestoresTheClientRangeAfterManualEdits() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        model.periodFrom = Date(timeIntervalSince1970: 0)
        model.applyPeriod(.wholeExport)
        XCTAssertEqual(DayDate(model.periodFrom), try Support.day(2026, 11, 3))
        XCTAssertEqual(DayDate(model.periodTo), try Support.day(2026, 11, 4))
    }

    func testLastMonthAppliesTheRangeForTheGivenToday() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        model.applyPeriod(.lastMonth, today: try Support.day(2026, 12, 15))
        XCTAssertEqual(DayDate(model.periodFrom), try Support.day(2026, 11, 1))
        XCTAssertEqual(DayDate(model.periodTo), try Support.day(2026, 11, 30))
    }

    func testCustomChangesNothing() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        let before = (model.periodFrom, model.periodTo)
        model.applyPeriod(.custom)
        XCTAssertEqual(model.periodFrom, before.0)
        XCTAssertEqual(model.periodTo, before.1)
    }

    func testPresetWithoutAClientChangesNothing() throws {
        let model = try Support.makeModel(in: try Support.tempDir(self))
        let before = (model.periodFrom, model.periodTo)
        model.applyPeriod(.wholeExport)
        XCTAssertEqual(model.periodFrom, before.0)
        XCTAssertEqual(model.periodTo, before.1)
    }

    func testCurrentPresetFollowsTheDatePickers() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        XCTAssertEqual(model.currentPreset, .wholeExport)
        model.periodTo = Self.localDate(try Support.day(2026, 11, 3))
        XCTAssertEqual(model.currentPreset, .custom)
    }

    func testNextAndPreviousClientStepThroughTheSortedList() async throws {
        let (model, _) = try await Support.importedModel(self)
        XCTAssertEqual(model.selectedClient, Support.bluebird)
        XCTAssertTrue(model.canSelectNextClient)
        XCTAssertFalse(model.canSelectPreviousClient)

        model.selectAdjacentClient(offset: 1)
        XCTAssertEqual(model.selectedClient, Support.northwind)
        XCTAssertFalse(model.canSelectNextClient)
        XCTAssertTrue(model.canSelectPreviousClient)

        model.selectAdjacentClient(offset: 1)
        XCTAssertEqual(model.selectedClient, Support.northwind)

        model.selectAdjacentClient(offset: -1)
        XCTAssertEqual(model.selectedClient, Support.bluebird)
    }

    func testSteppingWithNoClientSelectedStartsAtTheFirstClient() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.select(nil)
        XCTAssertTrue(model.canSelectNextClient)
        XCTAssertFalse(model.canSelectPreviousClient)

        model.selectAdjacentClient(offset: -1)
        XCTAssertNil(model.selectedClient)

        model.selectAdjacentClient(offset: 1)
        XCTAssertEqual(model.selectedClient, Support.bluebird)
    }

    func testSteppingClearsTheJournalSelection() async throws {
        let (model, _) = try await Support.importedModel(self)
        model.journalSelection = Set(model.imported?.entries.map(\.id) ?? [])
        model.selectAdjacentClient(offset: 1)
        XCTAssertTrue(model.journalSelection.isEmpty)
    }

    /// The same calendar-day conversion the model uses for its pickers.
    private static func localDate(_ day: DayDate) -> Date {
        BillableModel.localDate(day)
    }
}
