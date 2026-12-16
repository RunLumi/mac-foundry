import Foundation
import XCTest
import FoundryInvoice
@testable import Billable

/// Find in the journal: the matching rules, and how the search narrows the table without touching the invoice.
@MainActor
final class JournalSearchTests: XCTestCase {
    private func entry(description: String = "", project: String = "", day: DayDate? = nil) throws -> TimeEntry {
        let date = try day ?? Support.day(2026, 11, 3)
        return TimeEntry(id: "entry", row: 2, date: date, client: Support.northwind, project: project,
                         description: description, seconds: 3600)
    }

    /// Northwind has two entries in the fixture: "Design" on Website and "Review" on Audit.
    private func northwindModel() async throws -> BillableModel {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        return model
    }

    private func entryID(_ model: BillableModel, project: String) throws -> String {
        try XCTUnwrap(model.clientEntries(in: model.period).first { $0.project == project }?.id)
    }

    // MARK: Matcher

    func testEmptyAndWhitespaceQueriesMatchEverything() throws {
        let item = try entry(description: "Design")
        XCTAssertTrue(JournalSearch.matches(item, query: ""))
        XCTAssertTrue(JournalSearch.matches(item, query: "   "))
        XCTAssertTrue(JournalSearch.matches(item, query: "\t\n"))
    }

    func testMatchingIsCaseInsensitive() throws {
        let item = try entry(description: "Design review")
        XCTAssertTrue(JournalSearch.matches(item, query: "DESIGN"))
        XCTAssertTrue(JournalSearch.matches(item, query: "review"))
    }

    func testMatchingIgnoresDiacritics() throws {
        let accented = try entry(description: "Café meeting")
        XCTAssertTrue(JournalSearch.matches(accented, query: "cafe"))
        XCTAssertTrue(JournalSearch.matches(accented, query: "CAFÉ"))
        let plain = try entry(description: "cafe")
        XCTAssertTrue(JournalSearch.matches(plain, query: "Café"))
    }

    func testEveryTermMustMatchSomewhere() throws {
        let item = try entry(description: "Design review", project: "Website")
        XCTAssertTrue(JournalSearch.matches(item, query: "design website"))
        XCTAssertTrue(JournalSearch.matches(item, query: "website review"))
        XCTAssertFalse(JournalSearch.matches(item, query: "design invoice"))
    }

    func testMatchesTheProject() throws {
        let item = try entry(description: "Copy", project: "Website")
        XCTAssertTrue(JournalSearch.matches(item, query: "website"))
        XCTAssertFalse(JournalSearch.matches(item, query: "billing"))
    }

    func testMatchesTheDayTextAndTheISODate() throws {
        let item = try entry(day: Support.day(2026, 11, 3))
        XCTAssertTrue(JournalSearch.matches(item, query: Ledger.day(item.date)))
        XCTAssertTrue(JournalSearch.matches(item, query: "2026-11-03"))
        XCTAssertTrue(JournalSearch.matches(item, query: "2026-11"))
        XCTAssertFalse(JournalSearch.matches(item, query: "2026-11-04"))
    }

    func testNoMatchReturnsFalse() throws {
        let item = try entry(description: "Design", project: "Website")
        XCTAssertFalse(JournalSearch.matches(item, query: "zzz"))
    }

    // MARK: Model

    func testWhitespaceOnlyQueryIsNotAnActiveSearch() async throws {
        let model = try await northwindModel()
        model.journalSearch = "   "
        XCTAssertFalse(model.isJournalSearchActive)
        XCTAssertEqual(model.visibleEntryIDs.count, 2)
        model.journalSearch = " audit "
        XCTAssertTrue(model.isJournalSearchActive)
    }

    func testVisibleEntryIDsNarrowToMatchingEntries() async throws {
        let model = try await northwindModel()
        let audit = try entryID(model, project: "Audit")
        XCTAssertEqual(model.visibleEntryIDs.count, 2)
        model.journalSearch = "audit"
        XCTAssertEqual(model.visibleEntryIDs, [audit])
        XCTAssertEqual(model.searchedEntries.map(\.id), [audit])
    }

    func testIncludeAllVisibleOnlyAffectsMatchingEntries() async throws {
        let model = try await northwindModel()
        let audit = try entryID(model, project: "Audit")
        let design = try entryID(model, project: "Website")
        model.excluded = [audit, design]
        model.journalSearch = "audit"
        model.includeAllVisible()
        XCTAssertEqual(model.excluded, [design])
    }

    func testExcludeSelectedOnlyAffectsMatchingEntries() async throws {
        let model = try await northwindModel()
        let audit = try entryID(model, project: "Audit")
        let design = try entryID(model, project: "Website")
        model.excluded = []
        model.journalSelection = [audit, design]
        model.journalSearch = "audit"
        model.excludeSelected()
        XCTAssertEqual(model.excluded, [audit])
    }

    func testExcludeBilledVisibleOnlyAffectsMatchingEntries() async throws {
        let model = try await northwindModel()
        let audit = try entryID(model, project: "Audit")
        try Support.issueAndSave(model)
        model.excluded = []
        model.journalSearch = "audit"
        model.excludeBilledVisible()
        XCTAssertEqual(model.excluded, [audit])
    }

    func testDraftTotalIsIdenticalWithAndWithoutAQuery() async throws {
        let model = try await northwindModel()
        let plain = try model.draft.get()
        model.journalSearch = "audit"
        let searched = try model.draft.get()
        XCTAssertEqual(searched.totals.total, plain.totals.total)
        XCTAssertEqual(searched.entries.map(\.id), plain.entries.map(\.id))
        XCTAssertEqual(searched.entries.count, 2, "hidden entries that are included stay on the invoice")
    }

    func testDraftIgnoresTheQueryWhileEntriesAreExcluded() async throws {
        let model = try await northwindModel()
        let design = try entryID(model, project: "Website")
        model.excluded = [design]
        let plain = try model.draft.get()
        model.journalSearch = "audit"
        let searched = try model.draft.get()
        XCTAssertEqual(searched.totals.total, plain.totals.total)
        XCTAssertEqual(searched.entries.map(\.id), plain.entries.map(\.id))
        XCTAssertEqual(plain.entries.count, 1)
    }

    func testSelectingAnotherClientClearsTheQuery() async throws {
        let model = try await northwindModel()
        model.journalSearch = "audit"
        model.select(Support.bluebird)
        XCTAssertEqual(model.journalSearch, "")
    }

    func testAcceptingAnImportClearsTheQuery() async throws {
        let (model, dir) = try await Support.importedModel(self)
        model.select(Support.northwind)
        model.journalSearch = "audit"
        model.read(try Support.writeCSV(in: dir, name: "next.csv"))
        await model.readTask?.value
        let pending = try XCTUnwrap(model.pending)
        model.accept(try model.preview(pending).get(), from: pending)
        XCTAssertEqual(model.journalSearch, "")
    }
}

/// Find Entries (⌘F) only raises a focus request while a journal is on screen.
@MainActor final class FindEntriesCommandTests: XCTestCase {
    func testFindEntriesNeedsASelectedClient() throws {
        let model = try Support.makeModel(in: Support.tempDir(self))
        model.selectedClient = nil
        XCTAssertFalse(model.canFindEntries)
        model.findEntries()
        XCTAssertFalse(model.findEntriesRequested)
    }

    func testFindEntriesRequestsFocusWhenAClientIsSelected() throws {
        let model = try Support.makeModel(in: Support.tempDir(self))
        model.selectedClient = Support.northwind
        XCTAssertTrue(model.canFindEntries)
        model.findEntries()
        XCTAssertTrue(model.findEntriesRequested)
    }
}
