import Foundation
import XCTest
@testable import CueSheet

@MainActor
final class SheetStoreOverrideTests: XCTestCase {
    private let cueA = UUID(uuidString: "00000000-0000-0000-0000-0000000000A1")!
    private let cueB = UUID(uuidString: "00000000-0000-0000-0000-0000000000B1")!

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

    /// Stored, with fixed IDs, so repeated reads compare equal.
    private let coWriters: [Party] = [
        Party(id: UUID(uuidString: "00000000-0000-0000-0000-0000000000D1")!, name: "Ada Lindqvist", role: .composer, society: "ASCAP", shareBasisPoints: 6_000),
        Party(id: UUID(uuidString: "00000000-0000-0000-0000-0000000000D2")!, name: "Bo Marin", role: .composer, shareBasisPoints: 4_000)
    ]

    // MARK: - Setting and reading overrides

    func testNewStoreHasNoOverrides() {
        let store = store()
        XCTAssertFalse(store.hasOverride(cueA))
        XCTAssertFalse(store.hasOverride(cueB))
    }

    func testSetOverrideAppliesOnlyToThatCue() {
        let store = store()
        store.setOverride(coWriters, for: cueB)
        XCTAssertTrue(store.hasOverride(cueB))
        XCTAssertFalse(store.hasOverride(cueA))
        XCTAssertEqual(store.sheet.cues[1].partiesOverride, coWriters)
        XCTAssertNil(store.sheet.cues[0].partiesOverride)
    }

    func testSetNilClearsOverride() {
        let store = store()
        store.setOverride(coWriters, for: cueB)
        store.setOverride(nil, for: cueB)
        XCTAssertFalse(store.hasOverride(cueB))
    }

    func testSetOverrideForUnknownCueChangesNothing() {
        let store = store()
        let before = store.sheet
        store.setOverride(coWriters, for: UUID())
        XCTAssertEqual(store.sheet, before)
        XCTAssertFalse(store.hasOverride(UUID()))
    }

    func testEmptyOverrideCountsAsAnOverride() {
        let store = store()
        store.setOverride([], for: cueA)
        XCTAssertTrue(store.hasOverride(cueA))
        XCTAssertEqual(store.issueCount, 1, "An empty override has no composers, so the cue has one issue")
    }

    // MARK: - Edited state

    func testSetOverrideMarksSheetEdited() {
        let store = store()
        XCTAssertFalse(store.hasUnsavedChanges)
        store.setOverride(coWriters, for: cueB)
        XCTAssertTrue(store.hasUnsavedChanges)
    }

    func testClearingOverrideBackToSavedValueIsNotEdited() {
        let store = store()
        store.setOverride(coWriters, for: cueB)
        store.setOverride(nil, for: cueB)
        XCTAssertFalse(store.hasUnsavedChanges)
    }

    func testOverrideChangeAsksBeforeImportDiscardsIt() throws {
        let store = store()
        store.markSaved(to: URL(fileURLWithPath: "Harbor.cuesheet"))
        XCTAssertFalse(store.importWouldDiscardEdits)
        store.setOverride(coWriters, for: cueB)
        XCTAssertTrue(store.importWouldDiscardEdits)
    }

    // MARK: - Validation and status

    func testOverrideWithBadSharesShowsInIssues() {
        let store = store()
        store.setOverride([Party(name: "Ada", role: .composer, shareBasisPoints: 5_000)], for: cueB)
        XCTAssertEqual(store.issues(for: cueB).map(\.kind), [.overrideComposerSharesNot100(total: 5_000)])
        XCTAssertTrue(store.issues(for: cueA).isEmpty)
        XCTAssertTrue(store.statusText.contains("1M2 composer shares add up to 50%"))
    }

    func testFixingOverrideClearsIssue() {
        let store = store()
        store.setOverride([Party(name: "Ada", role: .composer, shareBasisPoints: 5_000)], for: cueB)
        store.setOverride(coWriters, for: cueB)
        XCTAssertEqual(store.issueCount, 0)
    }

    // MARK: - Other edits keep the override

    func testSetTitleKeepsOverride() {
        let store = store()
        store.setOverride(coWriters, for: cueB)
        store.setTitle("Duet (Reprise)", for: cueB)
        XCTAssertEqual(store.sheet.cues[1].title, "Duet (Reprise)")
        XCTAssertEqual(store.sheet.cues[1].partiesOverride, coWriters)
    }

    func testSetUsageKeepsOverride() {
        let store = store()
        store.setOverride(coWriters, for: cueB)
        store.setUsage(.lo, for: cueB)
        XCTAssertEqual(store.sheet.cues[1].usage, .lo)
        XCTAssertEqual(store.sheet.cues[1].partiesOverride, coWriters)
    }

    func testRateChangeReimportKeepsOverrideOnMatchingCue() throws {
        let store = SheetStore(sheet: CueSheet(production: "P", rate: .fps24))
        store.importText("Name,Start,End\nA,0:00,0:05\nB,0:10,0:30\n")
        XCTAssertNil(store.errorMessage)
        store.setOverride(coWriters, for: store.sheet.cues[1].id)
        let overriddenID = store.sheet.cues[1].id
        store.setRate(.fps25)
        XCTAssertEqual(store.sheet.cues.count, 2)
        XCTAssertEqual(store.sheet.cues[1].id, overriddenID)
        XCTAssertEqual(store.sheet.cues[1].partiesOverride, coWriters)
        XCTAssertNil(store.sheet.cues[0].partiesOverride)
    }

    func testReconciledKeepsOverrideFromPreviousCue() {
        let rate = FrameRate.fps24
        let previous = [Cue(id: cueA, number: "1M1", title: "Open", start: Timecode.fromSeconds(0, rate: rate), end: nil, usage: .mt, partiesOverride: coWriters)]
        let fresh = [Cue(title: "", start: Timecode.fromSeconds(1, rate: rate), end: Timecode.fromSeconds(5, rate: rate))]
        let merged = SheetStore.reconciled(fresh, previous: previous)
        XCTAssertEqual(merged.first?.id, cueA)
        XCTAssertEqual(merged.first?.partiesOverride, coWriters)
        XCTAssertEqual(merged.first?.usage, .mt)
        XCTAssertEqual(merged.first?.start, Timecode.fromSeconds(1, rate: rate))
    }

    // MARK: - Saving

    func testProjectDataCarriesOverride() throws {
        let store = store()
        store.setOverride(coWriters, for: cueB)
        let project = try CueSheetProjectCoder.decode(store.projectData())
        XCTAssertEqual(project.sheet.cues[1].partiesOverride, coWriters)
        XCTAssertEqual(project.formatVersion, CueSheetProject.currentVersion)
    }

    func testCSVFromStoreUsesOverride() {
        let store = store()
        store.setOverride(coWriters, for: cueB)
        let csv = String(decoding: store.csvData(), as: UTF8.self)
        XCTAssertTrue(csv.contains("Ada Lindqvist (ASCAP) 60%; Bo Marin 40%"))
    }
}
