import Foundation
import XCTest
@testable import CueSheet

@MainActor
final class SheetStoreLibraryTests: XCTestCase {
    private let cueA = UUID(uuidString: "00000000-0000-0000-0000-0000000000A3")!
    private let cueB = UUID(uuidString: "00000000-0000-0000-0000-0000000000B3")!

    private func store() -> SheetStore {
        let rate = FrameRate.fps24
        let cues = [
            Cue(id: cueA, number: "1M1", title: "Cold Open", start: Timecode.fromSeconds(0, rate: rate), end: Timecode.fromSeconds(10, rate: rate)),
            Cue(id: cueB, number: "1M2", title: "Duet", start: Timecode.fromSeconds(10, rate: rate), end: Timecode.fromSeconds(20, rate: rate), library: "Old Library")
        ]
        return SheetStore(sheet: CueSheet(
            production: "Harbor Lights", episode: "104", rate: rate, cues: cues,
            parties: [Party(name: "Ada Lindqvist", role: .composer, society: "ASCAP", shareBasisPoints: 10_000)]
        ))
    }

    func testSetLibraryUpdatesOnlyThatCue() {
        let store = store()
        store.setLibrary("Harbor Sound Library", for: cueA)
        XCTAssertEqual(store.sheet.cues[0].library, "Harbor Sound Library")
        XCTAssertEqual(store.sheet.cues[1].library, "Old Library")
        XCTAssertEqual(store.sheet.cues[0].title, "Cold Open")
    }

    func testEmptyTextClearsLibrary() {
        let store = store()
        store.setLibrary("", for: cueB)
        XCTAssertNil(store.sheet.cues[1].library)
    }

    func testTrailingSpaceIsKeptWhileTypingButTrimmedInTheCSV() {
        let store = store()
        store.setLibrary("Harbor ", for: cueA)
        XCTAssertEqual(store.sheet.cues[0].library, "Harbor ")
        XCTAssertEqual(store.sheet.cues[0].libraryText, "Harbor")
        let csv = String(decoding: store.csvData(), as: UTF8.self)
        XCTAssertTrue(csv.contains(",Harbor\r\n"))
    }

    func testLibraryEditIsUndoable() {
        let store = store()
        store.setLibrary("Harbor", for: cueA)
        store.undo()
        XCTAssertNil(store.sheet.cues[0].library)
    }

    func testUnknownCueChangesNothing() {
        let store = store()
        let before = store.sheet
        store.setLibrary("X", for: UUID())
        XCTAssertEqual(store.sheet, before)
    }
}
