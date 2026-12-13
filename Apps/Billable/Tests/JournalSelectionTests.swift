import Foundation
import XCTest
@testable import Billable

/// The keyboard journal: selection-driven include and exclude intents, limited to the entries on screen.
@MainActor
final class JournalSelectionTests: XCTestCase {
    private func northwindModel() async throws -> (BillableModel, [String]) {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        return (model, model.visibleEntryIDs)
    }

    private func bluebirdEntryID(_ model: BillableModel) throws -> String {
        try XCTUnwrap(model.imported?.entries.first { $0.client == Support.bluebird }?.id)
    }

    func testIncludeSelectedRemovesOnlyTheSelectedVisibleEntries() async throws {
        let (model, ids) = try await northwindModel()
        model.excluded = Set(ids)
        model.journalSelection = [ids[0]]
        model.includeSelected()
        XCTAssertEqual(model.excluded, [ids[1]])
    }

    func testExcludeSelectedAddsTheSelectedEntries() async throws {
        let (model, ids) = try await northwindModel()
        model.journalSelection = [ids[1]]
        model.excludeSelected()
        XCTAssertEqual(model.excluded, [ids[1]])
    }

    func testToggleExcludesWhenEverySelectedEntryIsIncluded() async throws {
        let (model, ids) = try await northwindModel()
        model.excluded = []
        model.journalSelection = Set(ids)
        model.toggleSelected()
        XCTAssertEqual(model.excluded, Set(ids))
    }

    func testToggleIncludesEverythingWhenTheSelectionIsMixed() async throws {
        let (model, ids) = try await northwindModel()
        model.excluded = [ids[0]]
        model.journalSelection = Set(ids)
        model.toggleSelected()
        XCTAssertTrue(model.excluded.isEmpty)
    }

    func testToggleIncludesWhenEverySelectedEntryIsExcluded() async throws {
        let (model, ids) = try await northwindModel()
        model.excluded = Set(ids)
        model.journalSelection = Set(ids)
        model.toggleSelected()
        XCTAssertTrue(model.excluded.isEmpty)
    }

    func testToggleWithNothingSelectedChangesNothing() async throws {
        let (model, ids) = try await northwindModel()
        model.excluded = [ids[0]]
        model.journalSelection = []
        model.toggleSelected()
        XCTAssertEqual(model.excluded, [ids[0]])
    }

    func testSelectedEntriesOutsideTheTableAreIgnored() async throws {
        let (model, _) = try await northwindModel()
        let bluebird = try bluebirdEntryID(model)
        XCTAssertFalse(model.visibleEntryIDs.contains(bluebird))
        model.journalSelection = [bluebird]
        XCTAssertFalse(model.hasVisibleSelection)
        model.excludeSelected()
        XCTAssertTrue(model.excluded.isEmpty)
        model.journalSelection = [bluebird]
        model.toggleSelected()
        XCTAssertTrue(model.excluded.isEmpty)
    }

    func testIncludeAllVisibleLeavesEntriesOutsideTheTableExcluded() async throws {
        let (model, ids) = try await northwindModel()
        let bluebird = try bluebirdEntryID(model)
        model.excluded = Set(ids + [bluebird])
        model.includeAllVisible()
        XCTAssertEqual(model.excluded, [bluebird])
    }

    func testExcludeBilledVisibleExcludesBothBilledEntries() async throws {
        let (model, ids) = try await northwindModel()
        try Support.issueAndSave(model)
        model.excluded = []
        model.excludeBilledVisible()
        XCTAssertEqual(model.excluded, Set(ids))
    }

    func testExcludeBilledVisibleLeavesUnbilledEntriesIncluded() async throws {
        let (model, ids) = try await northwindModel()
        model.excluded = []
        model.excludeBilledVisible()
        XCTAssertTrue(model.excluded.isEmpty)
        XCTAssertFalse(model.hasBilledVisible)
        XCTAssertEqual(ids.count, 2)
    }

    func testFlagsFollowTheSelectionAndTheBillingState() async throws {
        let (model, _) = try await northwindModel()
        XCTAssertTrue(model.hasVisibleEntries)
        XCTAssertFalse(model.hasVisibleSelection)
        XCTAssertFalse(model.hasBilledVisible)
        model.journalSelection = Set(model.visibleEntryIDs.prefix(1))
        XCTAssertTrue(model.hasVisibleSelection)
        try Support.issueAndSave(model)
        XCTAssertTrue(model.hasBilledVisible)
    }

    func testFlagsAreFalseWithNoClientSelected() throws {
        let model = try Support.makeModel(in: try Support.tempDir(self))
        XCTAssertFalse(model.hasVisibleEntries)
        XCTAssertFalse(model.hasVisibleSelection)
        XCTAssertFalse(model.hasBilledVisible)
        XCTAssertTrue(model.visibleEntryIDs.isEmpty)
    }

    func testSelectionIsClearedWhenTheClientChanges() async throws {
        let (model, ids) = try await northwindModel()
        model.journalSelection = [ids[0]]
        model.select(Support.bluebird)
        XCTAssertTrue(model.journalSelection.isEmpty)
    }

    func testSelectionIsClearedWhenAnImportIsAccepted() async throws {
        let (model, dir) = try await Support.importedModel(self)
        model.journalSelection = [try bluebirdEntryID(model)]
        model.read(try Support.writeCSV(in: dir, name: "next.csv"))
        await model.readTask?.value
        let pending = try XCTUnwrap(model.pending)
        model.accept(try model.preview(pending).get(), from: pending)
        XCTAssertTrue(model.journalSelection.isEmpty)
    }
}
