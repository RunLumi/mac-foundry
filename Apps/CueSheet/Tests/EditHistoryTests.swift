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

    func testUndoSelectsTheRestoredCue() {
        let store = SheetStore()
        store.importText("Name,Start\nA,0:00\nB,0:10\nC,0:20\n")
        guard store.sheet.cues.count == 3 else { return XCTFail("fixture did not import") }
        let second = store.sheet.cues[1].id
        store.setTitle("Renamed", for: second)
        store.selection = store.sheet.cues[2].id
        store.undo()
        XCTAssertEqual(store.selection, second)
        XCTAssertEqual(store.sheet.cues[1].title, "B")
        store.selection = nil
        store.redo()
        XCTAssertEqual(store.selection, second)
    }

    func testFirstChangedCueIDIgnoresUnchangedAndHandlesAdditions() {
        let a = Cue(title: "A", start: Timecode(frames: 0, rate: .fps24)!)
        var b = a
        XCTAssertNil(SheetStore.firstChangedCueID(from: [a], to: [a]))
        b.title = "B"
        XCTAssertEqual(SheetStore.firstChangedCueID(from: [a], to: [b]), a.id)
        let c = Cue(title: "C", start: Timecode(frames: 24, rate: .fps24)!)
        XCTAssertEqual(SheetStore.firstChangedCueID(from: [a], to: [a, c]), c.id)
        XCTAssertNil(SheetStore.firstChangedCueID(from: [a, c], to: [a]))
    }

    func testOpenProjectClearsHistory() {
        let store = SheetStore()
        store.setProduction("X")
        store.openProject(CueSheetProject(formatVersion: CueSheetProject.currentVersion, sheet: CueSheet(production: "Y"), sourceText: nil), from: URL(fileURLWithPath: "/tmp/a.cuesheet"))
        XCTAssertFalse(store.canUndo)
        XCTAssertEqual(store.sheet.production, "Y")
    }
}
