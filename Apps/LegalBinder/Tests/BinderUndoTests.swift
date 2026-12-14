import XCTest
@testable import LegalBinder

/// Undo and redo for reorder and remove. Synthetic PDFs only; each test gets a private UndoManager.
@MainActor
final class BinderUndoTests: XCTestCase {
    private var folder = URL(fileURLWithPath: "/")
    private var undo = UndoManager()

    override func setUp() async throws {
        folder = try makeFolder()
        undo = UndoManager()
        undo.groupsByEvent = false
    }

    private func makeModel(_ names: [String] = ["A.pdf", "B.pdf", "C.pdf"]) throws -> BinderModel {
        let model = BinderModel()
        model.undoManager = undo
        model.add(try names.map { try Fixtures.write(["Page one", "Page two"], named: $0, in: folder) })
        return model
    }

    private func scannedModel() async throws -> BinderModel {
        let model = try makeModel()
        model.scan()
        await settle { model.busy }
        XCTAssertNil(model.error)
        XCTAssertTrue(model.scanned)
        return model
    }

    /// Runs one user action as a single undo group, as the window's event loop would.
    private func action(_ body: () -> Void) {
        undo.beginUndoGrouping()
        body()
        undo.endUndoGrouping()
    }

    func testMoveSelectedUndoAndRedoRestoreExactOrder() throws {
        let model = try makeModel()
        let ids = model.exhibits.map(\.id)
        model.selection = ids[2]
        action { model.moveSelected(by: -1) }
        XCTAssertEqual(model.exhibits.map(\.id), [ids[0], ids[2], ids[1]])
        XCTAssertEqual(undo.undoActionName, "Move Exhibit")

        undo.undo()
        XCTAssertEqual(model.exhibits.map(\.id), ids)
        XCTAssertEqual(undo.redoActionName, "Move Exhibit")

        undo.redo()
        XCTAssertEqual(model.exhibits.map(\.id), [ids[0], ids[2], ids[1]])
    }

    func testMoveFromOffsetUndoAndRedo() throws {
        let model = try makeModel()
        let ids = model.exhibits.map(\.id)
        action { model.move(from: IndexSet(integer: 0), to: 3) }
        XCTAssertEqual(model.exhibits.map(\.id), [ids[1], ids[2], ids[0]])

        undo.undo()
        XCTAssertEqual(model.exhibits.map(\.id), ids)

        undo.redo()
        XCTAssertEqual(model.exhibits.map(\.id), [ids[1], ids[2], ids[0]])
    }

    func testNoOpMoveNamesNoActionAndUndoChangesNothing() throws {
        let model = try makeModel()
        let ids = model.exhibits.map(\.id)
        action { model.move(from: IndexSet(integer: 1), to: 1) }
        XCTAssertEqual(undo.undoActionName, "", "an unchanged order registers no named action")
        undo.undo()
        XCTAssertEqual(model.exhibits.map(\.id), ids)
    }

    func testReorderUndoAfterRescanKeepsTheNewScanNotTheSnapshot() async throws {
        let model = try await scannedModel()
        action { model.moveSelected(by: 1) }
        model.scan()
        await settle { model.busy }
        let fresh = Dictionary(uniqueKeysWithValues: model.exhibits.map { ($0.id, $0.scan?.id) })
        undo.undo()
        XCTAssertTrue(model.scanned)
        for exhibit in model.exhibits {
            XCTAssertEqual(exhibit.scan?.id, fresh[exhibit.id], "undo restores order only, never an older scan")
        }
    }

    func testReorderKeepsScansWhileUndoing() async throws {
        let model = try await scannedModel()
        action { model.moveSelected(by: 1) }
        undo.undo()
        XCTAssertTrue(model.scanned, "a pure reorder never needs a rescan, including on undo")
    }

    func testRemoveUndoRestoresOrderAndRequiresRescan() async throws {
        let model = try await scannedModel()
        let ids = model.exhibits.map(\.id)
        action { model.remove([ids[1]]) }
        XCTAssertEqual(model.exhibits.map(\.id), [ids[0], ids[2]])
        XCTAssertEqual(undo.undoActionName, "Remove Exhibit")

        undo.undo()
        XCTAssertEqual(model.exhibits.map(\.id), ids, "the same exhibits return in their original order")
        XCTAssertTrue(model.exhibits.allSatisfy { $0.scan == nil }, "restored exhibits must be rescanned")
        XCTAssertFalse(model.canBuild)

        undo.redo()
        XCTAssertEqual(model.exhibits.map(\.id), [ids[0], ids[2]])
        XCTAssertEqual(undo.undoActionName, "Remove Exhibit")
    }

    func testRestoredExhibitsRescanCleanly() async throws {
        let model = try await scannedModel()
        let ids = model.exhibits.map(\.id)
        action { model.remove([ids[0], ids[2]]) }
        undo.undo()
        model.scan()
        await settle { model.busy }
        XCTAssertNil(model.error)
        XCTAssertTrue(model.scanned)
        XCTAssertEqual(model.exhibits.map(\.id), ids)
    }

    func testRemovingSeveralExhibitsNamesTheActionPlurally() throws {
        let model = try makeModel()
        let ids = model.exhibits.map(\.id)
        action { model.remove([ids[0], ids[1]]) }
        XCTAssertEqual(undo.undoActionName, "Remove Exhibits")
        undo.undo()
        XCTAssertEqual(model.exhibits.map(\.id), ids)
    }

    func testUndoWhileBusyLeavesExhibitsUnchanged() throws {
        let model = try makeModel()
        let ids = model.exhibits.map(\.id)
        model.selection = ids[0]
        action { model.moveSelected(by: 1) }
        let moved = model.exhibits.map(\.id)

        model.busy = true
        undo.undo()
        XCTAssertEqual(model.exhibits.map(\.id), moved, "undo is refused while a job runs")
        model.busy = false
    }

    func testRemoveNeverDeletesFilesOnRemoveUndoOrRedo() throws {
        let model = try makeModel(["Keep.pdf"])
        let url = model.exhibits[0].url
        action { model.remove([model.exhibits[0].id]) }
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
        undo.undo()
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
        undo.redo()
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
    }

    func testAddingFilesClearsUndoSoAnUndoCannotDropThem() throws {
        let model = try makeModel()
        let ids = model.exhibits.map(\.id)
        action { model.remove([ids[0]]) }
        model.add([try Fixtures.write(["Late"], named: "Late.pdf", in: folder)])
        XCTAssertFalse(undo.canUndo, "undo history is cleared when new exhibits arrive")
        XCTAssertEqual(model.exhibits.count, 3)
    }
}
