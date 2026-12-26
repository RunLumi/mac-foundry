import Foundation
import XCTest
@testable import CueSheet

/// Per-cue credits editor: row building, the override commit, the CSV round-trip and Use Sheet Credits.
@MainActor
final class CueSheetCreditsEditorTests: XCTestCase {
    private let rate = FrameRate.fps24
    private let cueAID = UUID(uuidString: "00000000-0000-0000-0000-0000000000A1")!
    private let cueBID = UUID(uuidString: "00000000-0000-0000-0000-0000000000B1")!

    /// Stored with fixed IDs so that values taken from different calls compare equal.
    private let sheetComposer = Party(
        id: UUID(uuidString: "00000000-0000-0000-0000-0000000000F1")!,
        name: "Ada Lindqvist", role: .composer, society: "ASCAP", shareBasisPoints: 10_000
    )
    private let sheetPublisher = Party(
        id: UUID(uuidString: "00000000-0000-0000-0000-0000000000F2")!,
        name: "Northwind Music", role: .publisher, society: "BMI", shareBasisPoints: 10_000
    )

    private let duetOverride: [Party] = [
        Party(id: UUID(uuidString: "00000000-0000-0000-0000-0000000000E1")!, name: "Ada Lindqvist", role: .composer, society: "ASCAP", shareBasisPoints: 6_000),
        Party(id: UUID(uuidString: "00000000-0000-0000-0000-0000000000E2")!, name: "Bo Marin", role: .composer, society: "", shareBasisPoints: 4_000),
        Party(id: UUID(uuidString: "00000000-0000-0000-0000-0000000000E3")!, name: "Harbor Press", role: .publisher, society: "", shareBasisPoints: 10_000)
    ]

    private func tc(_ seconds: Int) -> Timecode {
        Timecode.fromSeconds(Double(seconds), rate: rate)
    }

    /// Two cues on a sheet with one composer and one publisher. Cue B takes `override` when given.
    private func sheet(cueBOverride override: [Party]? = nil) -> CueSheet {
        let cues = [
            Cue(id: cueAID, number: "1M1", title: "Cold Open", start: tc(0), end: tc(10)),
            Cue(id: cueBID, number: "1M2", title: "Duet", start: tc(10), end: tc(20), partiesOverride: override)
        ]
        return CueSheet(production: "Harbor Lights", episode: "104", rate: rate, cues: cues, parties: [sheetComposer, sheetPublisher])
    }

    // MARK: - Row building

    func testSheetRowsKeepSheetIDsWhenNoCueIsGiven() {
        let rows = CreditsEditor.rows(for: nil, in: sheet())
        XCTAssertEqual(rows.map(\.id), [sheetComposer.id, sheetPublisher.id])
        XCTAssertEqual(rows.map(\.name), ["Ada Lindqvist", "Northwind Music"])
    }

    func testCueWithoutOverrideStartsFromSheetCreditsWithFreshIDs() {
        let sheet = sheet()
        let rows = CreditsEditor.rows(for: sheet.cues[0], in: sheet)

        XCTAssertEqual(rows.map(\.name), ["Ada Lindqvist", "Northwind Music"])
        XCTAssertEqual(rows.map(\.role), [.composer, .publisher])
        XCTAssertEqual(rows.map(\.society), ["ASCAP", "BMI"])
        XCTAssertEqual(rows.map(\.shareBasisPoints), [10_000, 10_000])

        let ids = Set(rows.map(\.id))
        XCTAssertEqual(ids.count, rows.count, "fresh IDs must be unique")
        XCTAssertFalse(ids.contains(sheetComposer.id), "an override must not reuse a sheet party's ID")
        XCTAssertFalse(ids.contains(sheetPublisher.id))

        let again = CreditsEditor.rows(for: sheet.cues[0], in: sheet)
        XCTAssertTrue(Set(again.map(\.id)).isDisjoint(with: ids), "each editor session gets its own IDs")
    }

    func testCueWithOverrideUsesItsOwnRowsAndIDs() {
        let sheet = sheet(cueBOverride: duetOverride)
        let rows = CreditsEditor.rows(for: sheet.cues[1], in: sheet)

        XCTAssertEqual(rows.map(\.id), duetOverride.map(\.id))
        XCTAssertEqual(rows.map(\.name), ["Ada Lindqvist", "Bo Marin", "Harbor Press"])
        XCTAssertEqual(rows.map(\.shareBasisPoints), [6_000, 4_000, 10_000])
    }

    func testTitleNamesTheCueNumberInCueMode() {
        let sheet = sheet()
        XCTAssertEqual(CreditsEditor.title(for: nil), "Credits")
        XCTAssertEqual(CreditsEditor.title(for: sheet.cues[1]), "Credits for cue 1M2")
    }

    // MARK: - Store overrides

    func testSetOverrideThenHasOverrideAffectsOnlyThatCue() {
        let store = SheetStore(sheet: sheet())
        XCTAssertFalse(store.hasOverride(cueBID))

        store.setOverride(duetOverride, for: cueBID)

        XCTAssertTrue(store.hasOverride(cueBID))
        XCTAssertFalse(store.hasOverride(cueAID))
        XCTAssertEqual(store.sheet.effectiveParties(for: store.sheet.cues[1]), duetOverride)
        XCTAssertEqual(store.sheet.effectiveParties(for: store.sheet.cues[0]), [sheetComposer, sheetPublisher])
    }

    func testCommittingRowsWritesOverrideThatShowsInCSV() {
        let store = SheetStore(sheet: sheet())
        let cueAFieldsBefore = CueSheetCSV.fields(for: store.sheet.cues[0], in: store.sheet)
        let composersIndex = CueSheetCSV.header.firstIndex(of: "Composers")

        // Start from the sheet credits, as the editor does, then change them the way a user would.
        var rows = CreditsEditor.rows(for: store.sheet.cues[1], in: store.sheet)
        rows[0].shareText = "60"
        rows.append(CreditRow(role: .composer))
        rows[2].name = "Bo Marin"
        rows[2].shareText = "40"

        store.setOverride(rows.compactMap(\.party), for: cueBID)

        let cueBComposers = store.sheet.composers(for: store.sheet.cues[1]).map(\.name)
        XCTAssertEqual(cueBComposers, ["Ada Lindqvist", "Bo Marin"])
        XCTAssertEqual(store.sheet.parties, [sheetComposer, sheetPublisher], "sheet-level credits are unchanged")

        let cueBFields = CueSheetCSV.fields(for: store.sheet.cues[1], in: store.sheet)
        let cueAFields = CueSheetCSV.fields(for: store.sheet.cues[0], in: store.sheet)
        guard let composersIndex else { return XCTFail("CSV header has no Composers column") }
        XCTAssertTrue(cueBFields[composersIndex].contains("Bo Marin"))
        XCTAssertEqual(cueAFields, cueAFieldsBefore, "the other cue keeps the sheet credits in CSV")
        XCTAssertFalse(String(decoding: store.csvData(), as: UTF8.self).isEmpty)
    }

    func testUseSheetCreditsClearsOverride() {
        let store = SheetStore(sheet: sheet(cueBOverride: duetOverride))
        XCTAssertTrue(store.hasOverride(cueBID))

        store.setOverride(nil, for: cueBID)

        XCTAssertFalse(store.hasOverride(cueBID))
        XCTAssertEqual(store.sheet.effectiveParties(for: store.sheet.cues[1]), [sheetComposer, sheetPublisher])
    }
}
