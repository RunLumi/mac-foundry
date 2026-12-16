import Foundation
import XCTest
@testable import Billable

/// Undo and redo for journal include and exclude changes. Every change goes through one choke point in the model.
@MainActor
final class JournalUndoTests: XCTestCase {
    private func northwindModel() async throws -> (BillableModel, [String]) {
        let (model, _) = try await Support.importedModel(self)
        model.select(Support.northwind)
        return (model, model.visibleEntryIDs)
    }

    /// A manager that records each change as one undo step, without needing a run loop.
    /// With groupsByEvent off, every registration must sit inside a group, so each change is wrapped in `grouped`.
    private func attachUndo(_ model: BillableModel) -> UndoManager {
        let manager = UndoManager()
        manager.groupsByEvent = false
        model.undoManager = manager
        return manager
    }

    private func grouped(_ manager: UndoManager, _ change: () -> Void) {
        manager.beginUndoGrouping()
        change()
        manager.endUndoGrouping()
    }

    func testExcludeSelectedUndoRestoresAndRedoReappliesTheChange() async throws {
        let (model, ids) = try await northwindModel()
        let manager = attachUndo(model)
        model.journalSelection = [ids[0]]
        grouped(manager) { model.excludeSelected() }
        XCTAssertEqual(model.excluded, [ids[0]])

        manager.undo()
        XCTAssertTrue(model.excluded.isEmpty)

        manager.redo()
        XCTAssertEqual(model.excluded, [ids[0]])
    }

    func testRowCheckboxChangesAreNamedUndoSteps() async throws {
        let (model, ids) = try await northwindModel()
        let manager = attachUndo(model)
        grouped(manager) { model.setIncluded(ids[0], false) }
        XCTAssertEqual(model.excluded, [ids[0]])
        XCTAssertEqual(manager.undoActionName, "Exclude Entry")
        grouped(manager) { model.setIncluded(ids[0], true) }
        XCTAssertTrue(model.excluded.isEmpty)
        XCTAssertEqual(manager.undoActionName, "Include Entry")
        manager.undo()
        XCTAssertEqual(model.excluded, [ids[0]])
        grouped(manager) { model.setIncluded(ids[1], true) }
        XCTAssertEqual(model.excluded, [ids[0]], "including an included entry changes nothing")
    }

    func testIncludeSelectedUndoRestoresTheExcludedEntry() async throws {
        let (model, ids) = try await northwindModel()
        let manager = attachUndo(model)
        model.excluded = Set(ids)
        model.journalSelection = [ids[1]]
        grouped(manager) { model.includeSelected() }
        XCTAssertEqual(model.excluded, [ids[0]])

        manager.undo()
        XCTAssertEqual(model.excluded, Set(ids))
    }

    func testIncludeAllVisibleUndoRestoresTheExclusions() async throws {
        let (model, ids) = try await northwindModel()
        let manager = attachUndo(model)
        model.excluded = Set(ids)
        grouped(manager) { model.includeAllVisible() }
        XCTAssertTrue(model.excluded.isEmpty)

        manager.undo()
        XCTAssertEqual(model.excluded, Set(ids))
    }

    func testToggleSelectedUndoRestoresThePreviousState() async throws {
        let (model, ids) = try await northwindModel()
        let manager = attachUndo(model)
        model.excluded = []
        model.journalSelection = Set(ids)
        grouped(manager) { model.toggleSelected() }
        XCTAssertEqual(model.excluded, Set(ids))

        manager.undo()
        XCTAssertTrue(model.excluded.isEmpty)
        manager.redo()
        XCTAssertEqual(model.excluded, Set(ids))
    }

    func testExcludeBilledVisibleUndoRestoresTheExclusions() async throws {
        let (model, ids) = try await northwindModel()
        try Support.issueAndSave(model)
        model.excluded = []
        let manager = attachUndo(model)
        grouped(manager) { model.excludeBilledVisible() }
        XCTAssertEqual(model.excluded, Set(ids))

        manager.undo()
        XCTAssertTrue(model.excluded.isEmpty)
    }

    func testANoOpChangeRegistersNothing() async throws {
        let (model, ids) = try await northwindModel()
        let manager = attachUndo(model)
        model.journalSelection = []
        model.excludeSelected()
        model.includeAllVisible()
        model.excluded = []
        XCTAssertFalse(manager.canUndo)

        model.excluded = [ids[0]]
        model.journalSelection = [ids[0]]
        model.excludeSelected()
        XCTAssertFalse(manager.canUndo)
    }

    func testEachIntentNamesItsUndoAction() async throws {
        let (model, ids) = try await northwindModel()
        let manager = attachUndo(model)

        model.journalSelection = [ids[0]]
        grouped(manager) { model.excludeSelected() }
        XCTAssertEqual(manager.undoActionName, "Exclude Entries")

        grouped(manager) { model.includeSelected() }
        XCTAssertEqual(manager.undoActionName, "Include Entries")

        grouped(manager) { model.toggleSelected() }
        XCTAssertEqual(manager.undoActionName, "Toggle Entries")

        grouped(manager) { model.includeAllVisible() }
        XCTAssertEqual(manager.undoActionName, "Include All")

        try Support.issueAndSave(model)
        model.excluded = []
        grouped(manager) { model.excludeBilledVisible() }
        XCTAssertEqual(manager.undoActionName, "Exclude Already Billed")
    }

    func testAcceptingAnImportClearsTheUndoHistory() async throws {
        let (model, dir) = try await Support.importedModel(self)
        model.select(Support.northwind)
        let manager = attachUndo(model)
        model.journalSelection = Set(model.visibleEntryIDs.prefix(1))
        grouped(manager) { model.excludeSelected() }
        XCTAssertTrue(manager.canUndo)

        model.read(try Support.writeCSV(in: dir, name: "next.csv"))
        await model.readTask?.value
        let pending = try XCTUnwrap(model.pending)
        model.accept(try model.preview(pending).get(), from: pending)

        XCTAssertFalse(manager.canUndo)
        XCTAssertTrue(model.excluded.isEmpty)
    }

    func testRecordingAnInvoiceClearsTheUndoHistory() async throws {
        let (model, ids) = try await northwindModel()
        let manager = attachUndo(model)
        model.journalSelection = [ids[1]]
        grouped(manager) { model.excludeSelected() }
        XCTAssertTrue(manager.canUndo)

        model.excluded = []
        try Support.issueAndSave(model)

        XCTAssertFalse(manager.canUndo)
    }

    func testIntentsStillWorkWithoutAnUndoManager() async throws {
        let (model, ids) = try await northwindModel()
        model.undoManager = nil
        model.journalSelection = [ids[0]]
        model.excludeSelected()
        XCTAssertEqual(model.excluded, [ids[0]])
        model.includeAllVisible()
        XCTAssertTrue(model.excluded.isEmpty)
        model.clearJournalUndo()
    }
}
