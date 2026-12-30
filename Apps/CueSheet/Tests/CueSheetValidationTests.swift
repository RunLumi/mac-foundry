import XCTest
@testable import CueSheet

final class CueSheetValidationTests: XCTestCase {
    private func cue(_ number: String, _ title: String, start: Int, end: Int?) -> Cue {
        Cue(
            number: number,
            title: title,
            start: Timecode.fromSeconds(Double(start), rate: .fps24),
            end: end.map { Timecode.fromSeconds(Double($0), rate: .fps24) }
        )
    }

    private func party(_ name: String, _ role: PartyRole, _ basisPoints: Int, society: String = "") -> Party {
        Party(name: name, role: role, society: society, shareBasisPoints: basisPoints)
    }

    private func sheet(cues: [Cue], parties: [Party] = [Party(name: "Ada Lindqvist", role: .composer, society: "ASCAP", shareBasisPoints: 10_000)]) -> CueSheet {
        CueSheet(production: "Harbor Lights", episode: "104", rate: .fps24, cues: cues, parties: parties)
    }

    private func messages(_ sheet: CueSheet) -> [String] {
        CueSheetValidator.cueIssues(sheet).map(\.message)
    }

    // MARK: - Happy path

    func testValidSheetIsReadyToExport() {
        let sheet = sheet(cues: [cue("1M1", "Cold Open", start: 0, end: 10), cue("1M2", "Wrong Turn", start: 10, end: 20)])
        XCTAssertTrue(CueSheetValidator.cueIssues(sheet).isEmpty)
        XCTAssertTrue(CueSheetValidator.sheetIssues(sheet).isEmpty)
        XCTAssertTrue(CueSheetValidator.isReadyToExport(sheet))
    }

    // MARK: - Cue issues

    func testMissingEndAndTitleReportedInKindOrder() {
        let sheet = sheet(cues: [cue("1M1", "", start: 0, end: nil)])
        let issues = CueSheetValidator.cueIssues(sheet)
        XCTAssertEqual(issues.map(\.kind), [.missingEnd, .missingTitle])
        XCTAssertEqual(issues.first?.message, "1M1 has no out point. Set where it ends.")
        XCTAssertFalse(CueSheetValidator.isReadyToExport(sheet))
    }

    func testEndBeforeStart() {
        let sheet = sheet(cues: [cue("1M3", "Late", start: 30, end: 20)])
        XCTAssertEqual(CueSheetValidator.cueIssues(sheet).map(\.kind), [.endBeforeStart])
        XCTAssertEqual(messages(sheet), ["1M3 ends before it starts."])
    }

    func testOverlapWithNextCue() {
        let sheet = sheet(cues: [cue("1M1", "First", start: 0, end: 15), cue("1M2", "Second", start: 10, end: 20)])
        XCTAssertEqual(CueSheetValidator.cueIssues(sheet).map(\.kind), [.overlapsNext])
        XCTAssertEqual(messages(sheet), ["1M1 overlaps 1M2."])
    }

    func testCueTouchingNextIsNotOverlap() {
        let sheet = sheet(cues: [cue("1M1", "First", start: 0, end: 10), cue("1M2", "Second", start: 10, end: 20)])
        XCTAssertTrue(CueSheetValidator.cueIssues(sheet).isEmpty)
    }

    func testDuplicateNumberFlagsLaterCueOnly() {
        let sheet = sheet(cues: [cue("1M1", "First", start: 0, end: 10), cue("1M1", "Again", start: 20, end: 30)])
        let issues = CueSheetValidator.cueIssues(sheet)
        XCTAssertEqual(issues.map(\.kind), [.duplicateNumber])
        XCTAssertEqual(issues.first?.cueID, sheet.cues[1].id)
        XCTAssertEqual(messages(sheet), ["Cue number 1M1 is used more than once."])
    }

    func testMissingTitleUsesNumberInMessage() {
        let sheet = sheet(cues: [cue("2M1", "  ", start: 0, end: 10)])
        XCTAssertEqual(CueSheetValidator.cueIssues(sheet).map(\.kind), [.missingTitle])
        XCTAssertEqual(messages(sheet), ["2M1 has no title. Add the title that appears on the cue sheet."])
    }

    func testIssuesFollowCueOrderThenKindOrder() {
        let sheet = sheet(cues: [cue("1M1", "", start: 0, end: nil), cue("1M2", "Bad", start: 10, end: 5)])
        XCTAssertEqual(CueSheetValidator.cueIssues(sheet).map(\.kind), [.missingEnd, .missingTitle, .endBeforeStart])
    }

    func testUnnumberedCueFallsBackToTitleThenPosition() {
        let sheet = sheet(cues: [cue("", "", start: 0, end: nil)])
        XCTAssertEqual(messages(sheet).first, "Cue 1 has no out point. Set where it ends.")
    }

    // MARK: - Sheet issues

    func testNoCuesBlocksExport() {
        let sheet = sheet(cues: [])
        XCTAssertEqual(CueSheetValidator.sheetIssues(sheet).map(\.kind), [.noCues])
        XCTAssertFalse(CueSheetValidator.isReadyToExport(sheet))
    }

    func testNoComposer() {
        let sheet = sheet(cues: [cue("1M1", "A", start: 0, end: 10)], parties: [])
        XCTAssertEqual(CueSheetValidator.sheetIssues(sheet).map(\.kind), [.noComposer])
    }

    func testComposerSharesNotSummingTo100() {
        let parties = [party("Ada", .composer, 4_500), party("Bo", .composer, 4_500)]
        let sheet = sheet(cues: [cue("1M1", "A", start: 0, end: 10)], parties: parties)
        XCTAssertEqual(CueSheetValidator.sheetIssues(sheet).map(\.kind), [.composerSharesNot100(total: 9_000)])
        XCTAssertEqual(CueSheetValidator.sheetIssues(sheet).first?.message,
                       "Composer shares add up to 90%. They must add up to 100%.")
    }

    func testThirdsSumToExactly100() {
        let parties = [party("A", .composer, 3_333), party("B", .composer, 3_333), party("C", .composer, 3_334)]
        let sheet = sheet(cues: [cue("1M1", "A", start: 0, end: 10)], parties: parties)
        XCTAssertTrue(CueSheetValidator.sheetIssues(sheet).isEmpty)
    }

    func testPublisherSharesOnlyCheckedWhenListed() {
        let withoutPublishers = sheet(cues: [cue("1M1", "A", start: 0, end: 10)])
        XCTAssertTrue(CueSheetValidator.sheetIssues(withoutPublishers).isEmpty)

        let parties = [party("Ada", .composer, 10_000), party("Northwind", .publisher, 5_000, society: "BMI")]
        let withPublisher = sheet(cues: [cue("1M1", "A", start: 0, end: 10)], parties: parties)
        XCTAssertEqual(CueSheetValidator.sheetIssues(withPublisher).map(\.kind), [.publisherSharesNot100(total: 5_000)])
        XCTAssertEqual(CueSheetValidator.sheetIssues(withPublisher).first?.message,
                       "Publisher shares add up to 50%. They must add up to 100%.")
    }

    func testPartyWithoutNameIsFlagged() {
        let parties = [party("   ", .composer, 10_000)]
        let sheet = sheet(cues: [cue("1M1", "A", start: 0, end: 10)], parties: parties)
        XCTAssertEqual(CueSheetValidator.sheetIssues(sheet).map(\.kind), [.partyMissingName])
    }

    // MARK: - Percent parsing and formatting

    func testBasisPointsFromPercentText() {
        XCTAssertEqual(Party.basisPoints(fromPercentText: "50"), 5_000)
        XCTAssertEqual(Party.basisPoints(fromPercentText: "33.33"), 3_333)
        XCTAssertEqual(Party.basisPoints(fromPercentText: "33,33"), 3_333)
        XCTAssertEqual(Party.basisPoints(fromPercentText: "50%"), 5_000)
        XCTAssertEqual(Party.basisPoints(fromPercentText: " 0.5 "), 50)
        XCTAssertEqual(Party.basisPoints(fromPercentText: "100"), 10_000)
        XCTAssertEqual(Party.basisPoints(fromPercentText: "50.00"), 5_000)
    }

    func testBasisPointsRejectsInvalidText() {
        for text in ["100.01", "101", "-5", "33.333", "abc", "", "%", "50.", "1e2", "99999999999999999999"] {
            XCTAssertNil(Party.basisPoints(fromPercentText: text), "Accepted \(text)")
        }
    }

    func testPercentTextFormatting() {
        XCTAssertEqual(Party.formatPercent(5_000), "50")
        XCTAssertEqual(Party.formatPercent(3_333), "33.33")
        XCTAssertEqual(Party.formatPercent(3_330), "33.3")
        XCTAssertEqual(Party.formatPercent(5), "0.05")
        XCTAssertEqual(party("A", .composer, 2_500).percentText, "25")
    }
}

final class CueEndsBeforeStartTests: XCTestCase {
    private func cue(start: Int, end: Int?) -> Cue {
        Cue(number: "1M1", title: "T",
            start: Timecode.fromSeconds(Double(start), rate: .fps24),
            end: end.map { Timecode.fromSeconds(Double($0), rate: .fps24) })
    }

    func testOutEarlierThanInEndsBeforeStartAndHasNoDuration() {
        let c = cue(start: 30, end: 20)
        XCTAssertTrue(c.endsBeforeStart)
        XCTAssertNil(c.duration)
    }

    func testMissingOutIsNotEndsBeforeStart() {
        XCTAssertFalse(cue(start: 30, end: nil).endsBeforeStart)
    }

    func testEqualAndLaterOutAreNotEndsBeforeStart() {
        XCTAssertFalse(cue(start: 10, end: 10).endsBeforeStart)
        XCTAssertFalse(cue(start: 10, end: 20).endsBeforeStart)
    }
}
