import Foundation
import XCTest
@testable import CueSheet

@MainActor
final class SheetStoreTimecodeTests: XCTestCase {
    private let cueA = UUID(uuidString: "00000000-0000-0000-0000-0000000000A3")!
    private let cueB = UUID(uuidString: "00000000-0000-0000-0000-0000000000B3")!

    private func store(rate: FrameRate = .fps24) -> SheetStore {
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

    // MARK: - Setting In and Out

    func testSetStartUpdatesOnlyThatCue() {
        let store = store()
        XCTAssertTrue(store.setStart("00:00:05:00", for: cueB))
        XCTAssertEqual(store.sheet.cues[1].start.frames, 5 * 24)
        XCTAssertEqual(store.sheet.cues[1].end?.frames, 20 * 24)
        XCTAssertEqual(store.sheet.cues[0].start.frames, 0)
    }

    func testSetEndUpdatesEndAndKeepsStart() {
        let store = store()
        XCTAssertTrue(store.setEnd(" 00:00:30:12 ", for: cueA))
        XCTAssertEqual(store.sheet.cues[0].end?.frames, 30 * 24 + 12)
        XCTAssertEqual(store.sheet.cues[0].start.frames, 0)
    }

    func testInvalidTimecodeIsRejectedWithoutChangeOrUndoEntry() {
        let store = store()
        let before = store.sheet
        XCTAssertFalse(store.setStart("not a time", for: cueA))
        XCTAssertFalse(store.setStart("00:61:00:00", for: cueA))
        XCTAssertFalse(store.setEnd("12:xx:00:00", for: cueA))
        XCTAssertEqual(store.sheet, before)
        XCTAssertFalse(store.canUndo)
        XCTAssertFalse(store.hasUnsavedChanges)
    }

    func testSameValueIsAcceptedAsNoOp() {
        let store = store()
        XCTAssertTrue(store.setStart("00:00:00:00", for: cueA))
        XCTAssertTrue(store.setEnd("00:00:10:00", for: cueA))
        XCTAssertFalse(store.canUndo)
        XCTAssertFalse(store.hasUnsavedChanges)
    }

    func testEmptyEndClearsOutTimecode() {
        let store = store()
        XCTAssertTrue(store.setEnd("   ", for: cueA))
        XCTAssertNil(store.sheet.cues[0].end)
        XCTAssertNil(store.sheet.cues[0].duration)
        XCTAssertTrue(store.hasUnsavedChanges)
    }

    func testUnknownCueIsRejected() {
        let store = store()
        XCTAssertFalse(store.setStart("00:00:01:00", for: UUID()))
        XCTAssertFalse(store.setEnd("00:00:01:00", for: UUID()))
        XCTAssertFalse(store.canUndo)
    }

    // MARK: - Undo, redo and dirty state

    func testUndoAndRedoRestoreTimecode() {
        let store = store()
        store.setStart("00:00:03:00", for: cueA)
        XCTAssertTrue(store.canUndo)

        store.undo()
        XCTAssertEqual(store.sheet.cues[0].start.frames, 0)
        XCTAssertFalse(store.hasUnsavedChanges)

        XCTAssertTrue(store.canRedo)
        store.redo()
        XCTAssertEqual(store.sheet.cues[0].start.frames, 3 * 24)
        XCTAssertTrue(store.hasUnsavedChanges)
    }

    func testEditMarksSheetDirty() {
        let store = store()
        XCTAssertFalse(store.hasUnsavedChanges)
        store.setEnd("00:00:12:00", for: cueB)
        XCTAssertTrue(store.hasUnsavedChanges)
    }

    // MARK: - Duration, export and saving

    func testDurationIsRecomputedFromEditedTimecodes() {
        let store = store()
        store.setStart("00:00:02:00", for: cueA)
        store.setEnd("00:00:12:00", for: cueA)
        XCTAssertEqual(store.sheet.cues[0].duration?.frames, 10 * 24)
        XCTAssertEqual(store.sheet.cues[0].duration?.mmss, "0:10")
    }

    func testCSVReflectsEditedTimecode() {
        let store = store()
        store.setEnd("00:00:47:05", for: cueB)
        let csv = String(decoding: store.csvData(), as: UTF8.self)
        XCTAssertTrue(csv.contains("00:00:47:05"))
        XCTAssertFalse(csv.contains("00:00:20:00"))
    }

    func testProjectRoundTripKeepsEditedTimecodes() throws {
        let store = store()
        store.setStart("00:00:07:11", for: cueA)
        store.setEnd("", for: cueB)
        let project = try CueSheetProjectCoder.decode(store.projectData())
        XCTAssertEqual(project.sheet.cues[0].start.frames, 7 * 24 + 11)
        XCTAssertNil(project.sheet.cues[1].end)
    }

    // MARK: - Frame rates

    func testNonDropRateCountsLabelFramesDirectly() {
        let store = store(rate: .fps2997)
        XCTAssertTrue(store.setStart("00:01:00;02", for: cueA))
        XCTAssertEqual(store.sheet.cues[0].start.frames, 60 * 30 + 2)
    }

    func testDropFrameRateRejectsDroppedLabelAndAcceptsFirstValidOne() {
        let store = store(rate: .fps2997DF)
        XCTAssertFalse(store.setStart("00:01:00;00", for: cueA))
        XCTAssertFalse(store.canUndo)
        XCTAssertTrue(store.setStart("00:01:00;02", for: cueA))
        XCTAssertEqual(store.sheet.cues[0].start.frames, 1_800)
        XCTAssertEqual(store.sheet.cues[0].start.formatted(), "00:01:00;02")
    }
}
