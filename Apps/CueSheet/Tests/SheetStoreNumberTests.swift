import Foundation
import XCTest
@testable import CueSheet

@MainActor
final class SheetStoreNumberTests: XCTestCase {
    private let cueA = UUID(uuidString: "00000000-0000-0000-0000-0000000000A2")!
    private let cueB = UUID(uuidString: "00000000-0000-0000-0000-0000000000B2")!

    private func store() -> SheetStore {
        let rate = FrameRate.fps24
        let cues = [
            Cue(id: cueA, number: "1M1", title: "Cold Open", start: Timecode.fromSeconds(0, rate: rate), end: Timecode.fromSeconds(10, rate: rate), usage: .bi),
            Cue(id: cueB, number: "1M2", title: "Duet", start: Timecode.fromSeconds(10, rate: rate), end: Timecode.fromSeconds(20, rate: rate), usage: .vv)
        ]
        return SheetStore(sheet: CueSheet(
            production: "Harbor Lights",
            episode: "104",
            rate: rate,
            cues: cues,
            parties: [Party(name: "Ada Lindqvist", role: .composer, society: "ASCAP", shareBasisPoints: 10_000)]
        ))
    }

    // MARK: - Setting the number

    func testSetNumberUpdatesOnlyThatCue() {
        let store = store()
        store.setNumber("2M7", for: cueB)
        XCTAssertEqual(store.sheet.cues[1].number, "2M7")
        XCTAssertEqual(store.sheet.cues[0].number, "1M1")
        XCTAssertEqual(store.sheet.cues[1].title, "Duet")
    }

    func testSetNumberKeepsWhitespaceAsTyped() {
        let store = store()
        store.setNumber(" 3M1 ", for: cueA)
        XCTAssertEqual(store.sheet.cues[0].number, " 3M1 ")
    }

    func testSetNumberMarksSheetEdited() {
        let store = store()
        XCTAssertFalse(store.hasUnsavedChanges)
        store.setNumber("9M9", for: cueA)
        XCTAssertTrue(store.hasUnsavedChanges)
    }

    func testSetNumberToSameValueIsNoOp() {
        let store = store()
        store.setNumber("1M1", for: cueA)
        XCTAssertFalse(store.canUndo)
        XCTAssertFalse(store.hasUnsavedChanges)
    }

    func testSetNumberForUnknownCueChangesNothing() {
        let store = store()
        let before = store.sheet
        store.setNumber("9M9", for: UUID())
        XCTAssertEqual(store.sheet, before)
        XCTAssertFalse(store.canUndo)
    }

    // MARK: - Undo and redo

    func testUndoRestoresOldNumberAndRedoReappliesIt() {
        let store = store()
        store.setNumber("4M4", for: cueA)
        XCTAssertTrue(store.canUndo)

        store.undo()
        XCTAssertEqual(store.sheet.cues[0].number, "1M1")
        XCTAssertFalse(store.hasUnsavedChanges)

        XCTAssertTrue(store.canRedo)
        store.redo()
        XCTAssertEqual(store.sheet.cues[0].number, "4M4")
        XCTAssertTrue(store.hasUnsavedChanges)
    }

    // MARK: - Validation

    func testDuplicateNumberProducesDuplicateIssueOnLaterCue() {
        let store = store()
        store.setNumber("1M1", for: cueB)
        XCTAssertEqual(store.issues(for: cueB).map(\.kind), [.duplicateNumber])
        XCTAssertTrue(store.issues(for: cueA).isEmpty)
    }

    // MARK: - Export and saving

    func testCSVUsesEditedNumber() {
        let store = store()
        store.setNumber("7M3", for: cueB)
        let csv = String(decoding: store.csvData(), as: UTF8.self)
        XCTAssertTrue(csv.contains("7M3"))
        XCTAssertFalse(csv.contains("1M2"))
    }

    func testProjectRoundTripKeepsEditedNumber() throws {
        let store = store()
        store.setNumber("5M5", for: cueA)
        let project = try CueSheetProjectCoder.decode(store.projectData())
        XCTAssertEqual(project.sheet.cues[0].number, "5M5")
        XCTAssertEqual(project.sheet.cues[1].number, "1M2")
    }
}
