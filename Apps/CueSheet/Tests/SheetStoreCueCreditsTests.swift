import Foundation
import XCTest
@testable import CueSheet

@MainActor
final class SheetStoreCueCreditsTests: XCTestCase {
    private let cueA = UUID(uuidString: "00000000-0000-0000-0000-0000000000A1")!
    private let cueB = UUID(uuidString: "00000000-0000-0000-0000-0000000000B1")!
    private let sheetComposer = UUID(uuidString: "00000000-0000-0000-0000-0000000000C1")!
    private let sheetPublisher = UUID(uuidString: "00000000-0000-0000-0000-0000000000E1")!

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
            parties: [
                Party(id: sheetComposer, name: "Ada Lindqvist", role: .composer, society: "ASCAP", shareBasisPoints: 10_000),
                Party(id: sheetPublisher, name: "Test Publishing", role: .publisher, shareBasisPoints: 10_000)
            ]
        ))
    }

    /// Stored, with fixed IDs, so repeated reads compare equal.
    private let cueComposers: [Party] = [
        Party(id: UUID(uuidString: "00000000-0000-0000-0000-0000000000D1")!, name: "Bo Marin", role: .composer, society: "BMI", shareBasisPoints: 6_000),
        Party(id: UUID(uuidString: "00000000-0000-0000-0000-0000000000D2")!, name: "Cy Vale", role: .composer, shareBasisPoints: 4_000)
    ]

    // MARK: - Enable rules

    func testEditSelectedCueCreditsNeedsASelectedCue() {
        let store = store()
        XCTAssertFalse(store.canEditSelectedCueCredits, "No selection, nothing to edit")
        store.selection = cueA
        XCTAssertTrue(store.canEditSelectedCueCredits)
        XCTAssertEqual(store.selectedCue?.id, cueA)
    }

    func testSelectionOfMissingCueDisablesEditing() {
        let store = store()
        store.selection = UUID()
        XCTAssertNil(store.selectedCue)
        XCTAssertFalse(store.canEditSelectedCueCredits)
        XCTAssertFalse(store.canClearSelectedCueCredits)
    }

    func testClearCreditsNeedsAnOverrideOnTheSelectedCue() {
        let store = store()
        store.selection = cueA
        XCTAssertFalse(store.canClearSelectedCueCredits, "A cue without an override has nothing to clear")
        store.setOverride(cueComposers, for: cueA)
        XCTAssertTrue(store.canClearSelectedCueCredits)
        store.selection = cueB
        XCTAssertFalse(store.canClearSelectedCueCredits, "The override belongs to cue A, not the selected cue B")
    }

    func testClearCreditsDisabledWithoutSelection() {
        let store = store()
        store.setOverride(cueComposers, for: cueA)
        XCTAssertNil(store.selection)
        XCTAssertFalse(store.canClearSelectedCueCredits)
    }

    // MARK: - Commit round trip and clearing

    func testCommittedOverrideIsReadBackForThatCueOnly() {
        let store = store()
        store.selection = cueB
        store.setOverride(cueComposers, for: cueB)
        XCTAssertTrue(store.hasOverride(cueB))
        XCTAssertEqual(store.sheet.cues[1].partiesOverride, cueComposers)
        XCTAssertEqual(store.effectiveParties(for: cueB), cueComposers)
        XCTAssertFalse(store.hasOverride(cueA))
        XCTAssertEqual(store.effectiveParties(for: cueA), store.sheet.parties)
    }

    func testCommitLeavesSheetLevelCreditsUntouched() {
        let store = store()
        let sheetParties = store.sheet.parties
        store.setOverride(cueComposers, for: cueA)
        XCTAssertEqual(store.sheet.parties, sheetParties)
    }

    func testClearingOverrideRestoresSheetCredits() {
        let store = store()
        store.selection = cueA
        store.setOverride(cueComposers, for: cueA)
        store.setOverride(nil, for: cueA)
        XCTAssertFalse(store.hasOverride(cueA))
        XCTAssertNil(store.sheet.cues[0].partiesOverride)
        XCTAssertEqual(store.effectiveParties(for: cueA), store.sheet.parties)
        XCTAssertFalse(store.canClearSelectedCueCredits)
    }

    func testEffectivePartiesForMissingCueIsNil() {
        XCTAssertNil(store().effectiveParties(for: UUID()))
    }

    func testEditorRowsRoundTripAPartyWithItsShare() {
        let party = cueComposers[0]
        let row = CreditRow(party: party)
        XCTAssertEqual(row.shareText, Party.formatPercent(6_000))
        XCTAssertEqual(row.party, party)
    }

    // MARK: - Effective composers and publishers

    func testEffectiveComposersUseTheOverrideAfterCommit() {
        let store = store()
        let cue = store.sheet.cues[0]
        XCTAssertEqual(store.sheet.composers(for: cue).map(\.name), ["Ada Lindqvist"])

        store.setOverride(cueComposers, for: cueA)
        let updated = store.sheet.cues[0]
        XCTAssertEqual(store.sheet.composers(for: updated).map(\.name), ["Bo Marin", "Cy Vale"])
        XCTAssertEqual(store.sheet.composers(for: updated).map(\.shareBasisPoints), [6_000, 4_000])
        XCTAssertEqual(store.sheet.composers.map(\.name), ["Ada Lindqvist"], "Sheet-level composers do not change")
    }

    func testOverrideWithoutPublishersHasNoEffectivePublishers() {
        let store = store()
        store.setOverride(cueComposers, for: cueA)
        let cue = store.sheet.cues[0]
        XCTAssertTrue(store.sheet.publishers(for: cue).isEmpty)
        XCTAssertEqual(store.sheet.publishers.map(\.name), ["Test Publishing"])
    }
}
