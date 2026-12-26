import Foundation
import XCTest
@testable import CueSheet

@MainActor
final class EditHistoryTests: XCTestCase {
    private func snap(_ production: String) -> EditSnapshot {
        EditSnapshot(sheet: CueSheet(production: production), sourceText: nil, importNote: nil)
    }

    func testUndoAndRedoRoundTrip() {
        var history = EditHistory()
        history.record(snap("A"))
        XCTAssertTrue(history.canUndo)
        XCTAssertFalse(history.canRedo)
        XCTAssertEqual(history.undo(current: snap("B"))?.sheet.production, "A")
        XCTAssertTrue(history.canRedo)
        XCTAssertEqual(history.redo(current: snap("A"))?.sheet.production, "B")
        XCTAssertFalse(history.canRedo)
    }

    func testNewChangeClearsRedo() {
        var history = EditHistory()
        history.record(snap("A"))
        _ = history.undo(current: snap("B"))
        history.record(snap("A"))
        XCTAssertFalse(history.canRedo)
    }

    func testEmptyHistoryReturnsNil() {
        var history = EditHistory()
        XCTAssertNil(history.undo(current: snap("A")))
        XCTAssertNil(history.redo(current: snap("A")))
    }

    func testLimitDropsOldest() {
        var history = EditHistory()
        for i in 0..<(EditHistory.limit + 5) { history.record(snap("\(i)")) }
        XCTAssertEqual(history.undoStack.count, EditHistory.limit)
        XCTAssertEqual(history.undoStack.first?.sheet.production, "5")
    }

    func testStoreUndoRedoEdit() {
        let store = SheetStore()
        store.setProduction("Harbor")
        store.setProduction("Lights")
        store.undo()
        XCTAssertEqual(store.sheet.production, "Harbor")
        store.redo()
        XCTAssertEqual(store.sheet.production, "Lights")
        store.undo(); store.undo()
        XCTAssertEqual(store.sheet.production, "")
        XCTAssertFalse(store.canUndo)
    }

    func testNoOpEditRecordsNothing() {
        let store = SheetStore()
        store.setProduction("")
        XCTAssertFalse(store.canUndo)
    }

    func testUndoImportRestoresSourceText() {
        let store = SheetStore()
        store.importText("Name,Start\nA,0:00\nB,0:10\n")
        let imported = store.sheet.cues.count
        if imported == 0 { return XCTFail("fixture did not import") }
        store.undo()
        XCTAssertTrue(store.sheet.cues.isEmpty)
        XCTAssertNil(store.sourceText)
        store.redo()
        XCTAssertEqual(store.sheet.cues.count, imported)
    }

    func testOpenProjectClearsHistory() {
        let store = SheetStore()
        store.setProduction("X")
        store.openProject(CueSheetProject(formatVersion: CueSheetProject.currentVersion, sheet: CueSheet(production: "Y"), sourceText: nil), from: URL(fileURLWithPath: "/tmp/a.cuesheet"))
        XCTAssertFalse(store.canUndo)
        XCTAssertEqual(store.sheet.production, "Y")
    }
}
