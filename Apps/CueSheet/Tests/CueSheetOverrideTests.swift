import XCTest
@testable import CueSheet

/// Per-cue credit overrides: model helpers, project coding, validation, CSV and PDF layout.
final class CueSheetOverrideTests: XCTestCase {
    private let rate = FrameRate.fps24

    private func tc(_ seconds: Int) -> Timecode {
        Timecode.fromSeconds(Double(seconds), rate: rate)
    }

    private func party(_ name: String, _ role: PartyRole, _ basisPoints: Int, society: String = "") -> Party {
        Party(name: name, role: role, society: society, shareBasisPoints: basisPoints)
    }

    private let sheetComposer = Party(name: "Ada Lindqvist", role: .composer, society: "ASCAP", shareBasisPoints: 10_000)
    private let sheetPublisher = Party(name: "Northwind Music", role: .publisher, society: "BMI", shareBasisPoints: 10_000)

    /// Stored with fixed IDs so that values taken from different calls compare equal.
    private let overrideParties: [Party] = [
        Party(id: UUID(uuidString: "00000000-0000-0000-0000-0000000000E1")!, name: "Ada Lindqvist", role: .composer, society: "ASCAP", shareBasisPoints: 6_000),
        Party(id: UUID(uuidString: "00000000-0000-0000-0000-0000000000E2")!, name: "Bo Marin", role: .composer, society: "", shareBasisPoints: 4_000),
        Party(id: UUID(uuidString: "00000000-0000-0000-0000-0000000000E3")!, name: "Harbor Press", role: .publisher, society: "", shareBasisPoints: 10_000)
    ]

    /// Two cues. The second has a co-writer override: Ada 60% and Bo 40%, with the publisher at 100%.
    private func coWrittenSheet() -> CueSheet {
        let cues = [
            Cue(number: "1M1", title: "Cold Open", start: tc(0), end: tc(10)),
            Cue(number: "1M2", title: "Duet", start: tc(10), end: tc(20), partiesOverride: overrideParties)
        ]
        return CueSheet(production: "Harbor Lights", episode: "104", rate: rate, cues: cues, parties: [sheetComposer, sheetPublisher])
    }

    private func sheetIssueKinds(_ sheet: CueSheet) -> [SheetIssue.Kind] {
        CueSheetValidator.sheetIssues(sheet).map(\.kind)
    }

    // MARK: - Model helpers

    func testCueWithoutOverrideUsesSheetParties() {
        let sheet = coWrittenSheet()
        let plain = sheet.cues[0]
        XCTAssertEqual(sheet.effectiveParties(for: plain), [sheetComposer, sheetPublisher])
        XCTAssertEqual(sheet.composers(for: plain), [sheetComposer])
        XCTAssertEqual(sheet.publishers(for: plain), [sheetPublisher])
    }

    func testCueWithOverrideUsesItsOwnParties() {
        let sheet = coWrittenSheet()
        let duet = sheet.cues[1]
        XCTAssertEqual(sheet.effectiveParties(for: duet), duet.partiesOverride)
        XCTAssertEqual(sheet.composers(for: duet).map(\.name), ["Ada Lindqvist", "Bo Marin"])
        XCTAssertEqual(sheet.publishers(for: duet).map(\.name), ["Harbor Press"])
    }

    func testEmptyOverrideIsNotTheSameAsNoOverride() {
        var sheet = coWrittenSheet()
        sheet.cues[1].partiesOverride = []
        XCTAssertEqual(sheet.effectiveParties(for: sheet.cues[1]), [])
        XCTAssertEqual(sheet.composers(for: sheet.cues[1]), [])
        XCTAssertEqual(sheet.effectiveParties(for: sheet.cues[0]), [sheetComposer, sheetPublisher])
    }

    func testSheetLevelPropertiesIgnoreOverrides() {
        let sheet = coWrittenSheet()
        XCTAssertEqual(sheet.composers, [sheetComposer])
        XCTAssertEqual(sheet.publishers, [sheetPublisher])
    }

    func testOverrideDefaultsToNilInInitializer() {
        let cue = Cue(title: "A", start: tc(0))
        XCTAssertNil(cue.partiesOverride)
    }

    // MARK: - Project coding

    func testOverrideSurvivesRoundTrip() throws {
        let project = CueSheetProject(formatVersion: CueSheetProject.currentVersion, sheet: coWrittenSheet(), sourceText: nil)
        let decoded = try CueSheetProjectCoder.decode(CueSheetProjectCoder.encode(project))
        XCTAssertEqual(decoded.sheet.cues[1].partiesOverride, coWrittenSheet().cues[1].partiesOverride)
        XCTAssertNil(decoded.sheet.cues[0].partiesOverride)
        XCTAssertEqual(decoded.formatVersion, CueSheetProject.currentVersion)
    }

    func testCueWithoutOverrideOmitsTheKeyWhenEncoded() throws {
        let data = try CueSheetProjectCoder.encode(CueSheetProject(formatVersion: 2, sheet: coWrittenSheet(), sourceText: nil))
        let object = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        let sheet = try XCTUnwrap(object["sheet"] as? [String: Any])
        let cues = try XCTUnwrap(sheet["cues"] as? [[String: Any]])
        XCTAssertNil(cues[0]["partiesOverride"])
        XCTAssertNotNil(cues[1]["partiesOverride"])
    }

    func testLegacyCueWithoutOverrideKeyDecodesAsNil() throws {
        let json = #"""
        {
          "formatVersion": 1,
          "sheet": {
            "production": "P",
            "episode": "",
            "rate": "24",
            "cues": [
              {
                "id": "00000000-0000-0000-0000-00000000000A",
                "number": "1M1",
                "title": "Opening",
                "start": { "frames": 0, "rate": "24" },
                "end": { "frames": 240, "rate": "24" },
                "usage": "MT"
              }
            ],
            "parties": []
          }
        }
        """#
        let project = try CueSheetProjectCoder.decode(Data(json.utf8))
        XCTAssertEqual(project.sheet.cues.count, 1)
        XCTAssertNil(project.sheet.cues[0].partiesOverride)
    }

    func testBadOverrideValueIsUnreadable() throws {
        let data = try CueSheetProjectCoder.encode(CueSheetProject(formatVersion: 2, sheet: coWrittenSheet(), sourceText: nil))
        var object = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        var sheet = try XCTUnwrap(object["sheet"] as? [String: Any])
        var cues = try XCTUnwrap(sheet["cues"] as? [[String: Any]])
        cues[1]["partiesOverride"] = "not a list"
        sheet["cues"] = cues
        object["sheet"] = sheet
        let broken = try JSONSerialization.data(withJSONObject: object)
        XCTAssertThrowsError(try CueSheetProjectCoder.decode(broken)) { error in
            XCTAssertEqual(error as? CueSheetProjectError, .unreadable)
        }
    }

    // MARK: - Validation

    func testValidOverrideAddsNoIssues() {
        let sheet = coWrittenSheet()
        XCTAssertTrue(CueSheetValidator.cueIssues(sheet).isEmpty)
        XCTAssertTrue(CueSheetValidator.isReadyToExport(sheet))
    }

    func testOverrideComposerSharesNotSummingTo100NamesCue() {
        var sheet = coWrittenSheet()
        sheet.cues[1].partiesOverride = [party("Ada", .composer, 6_000), party("Bo", .composer, 3_000)]
        let issues = CueSheetValidator.cueIssues(sheet)
        XCTAssertEqual(issues.map(\.kind), [.overrideComposerSharesNot100(total: 9_000)])
        XCTAssertEqual(issues.first?.cueID, sheet.cues[1].id)
        XCTAssertEqual(issues.first?.message, "1M2 composer shares add up to 90%. They must add up to 100%.")
        XCTAssertFalse(CueSheetValidator.isReadyToExport(sheet))
    }

    func testOverridePublisherSharesNotSummingTo100NamesCueByTitleWhenUnnumbered() {
        var sheet = coWrittenSheet()
        sheet.cues[1].number = ""
        sheet.cues[1].partiesOverride = [party("Ada", .composer, 10_000), party("Harbor", .publisher, 5_000)]
        let issues = CueSheetValidator.cueIssues(sheet)
        XCTAssertEqual(issues.map(\.kind), [.overridePublisherSharesNot100(total: 5_000)])
        XCTAssertEqual(issues.first?.message, "Duet publisher shares add up to 50%. They must add up to 100%.")
    }

    func testOverrideWithBothRolesBadReportsComposerThenPublisher() {
        var sheet = coWrittenSheet()
        sheet.cues[1].partiesOverride = [party("Ada", .composer, 5_000), party("Harbor", .publisher, 2_500)]
        XCTAssertEqual(
            CueSheetValidator.cueIssues(sheet).map(\.kind),
            [.overrideComposerSharesNot100(total: 5_000), .overridePublisherSharesNot100(total: 2_500)]
        )
    }

    func testOverrideWithNoComposersReportsZeroPercent() {
        var sheet = coWrittenSheet()
        sheet.cues[1].partiesOverride = [party("Harbor", .publisher, 10_000)]
        let issues = CueSheetValidator.cueIssues(sheet)
        XCTAssertEqual(issues.map(\.kind), [.overrideComposerSharesNot100(total: 0)])
        XCTAssertEqual(issues.first?.message, "1M2 composer shares add up to 0%. They must add up to 100%.")
    }

    func testOverrideWithNoPublishersIsNotAnIssue() {
        var sheet = coWrittenSheet()
        sheet.cues[1].partiesOverride = [party("Ada", .composer, 10_000)]
        XCTAssertTrue(CueSheetValidator.cueIssues(sheet).isEmpty)
    }

    func testOverrideThirdsSumToExactly100() {
        var sheet = coWrittenSheet()
        sheet.cues[1].partiesOverride = [party("A", .composer, 3_333), party("B", .composer, 3_333), party("C", .composer, 3_334)]
        XCTAssertTrue(CueSheetValidator.cueIssues(sheet).isEmpty)
    }

    func testSheetLevelSharesStillCheckedAndOverrideDoesNotHideThem() {
        var sheet = coWrittenSheet()
        sheet.parties[0].shareBasisPoints = 5_000
        XCTAssertEqual(sheetIssueKinds(sheet), [.composerSharesNot100(total: 5_000)])
        XCTAssertTrue(CueSheetValidator.cueIssues(sheet).isEmpty, "The override on cue 2 is valid, so only the sheet-level issue remains")
    }

    func testSheetLevelIssueDoesNotRepeatPerCue() {
        var sheet = coWrittenSheet()
        sheet.parties[0].shareBasisPoints = 5_000
        sheet.cues[0].partiesOverride = [party("Ada", .composer, 5_000)]
        // Cue 1 has a bad override of its own. Cue 2 has its own valid override, so it reports nothing.
        // The sheet-level composer issue is reported once, by the sheet checks.
        let issues = CueSheetValidator.cueIssues(sheet)
        XCTAssertEqual(issues.map(\.kind), [.overrideComposerSharesNot100(total: 5_000)])
        XCTAssertEqual(sheetIssueKinds(sheet), [.composerSharesNot100(total: 5_000)])
    }

    // MARK: - CSV

    func testCSVUsesOverrideCreditsOnlyForItsCue() {
        let csv = String(decoding: CueSheetCSV.data(for: coWrittenSheet()), as: UTF8.self)
        let lines = csv.components(separatedBy: "\r\n")
        XCTAssertEqual(lines[1], "1M1,Cold Open,BI,00:00:00:00,00:00:10:00,0:10,10,Ada Lindqvist (ASCAP) 100%,Northwind Music (BMI) 100%,")
        XCTAssertEqual(lines[2], "1M2,Duet,BI,00:00:10:00,00:00:20:00,0:10,10,Ada Lindqvist (ASCAP) 60%; Bo Marin 40%,Harbor Press 100%,")
    }

    func testCSVHeaderWithOverrides() {
        let csv = String(decoding: CueSheetCSV.data(for: coWrittenSheet()), as: UTF8.self)
        XCTAssertTrue(csv.hasPrefix("Cue,Title,Usage,In,Out,Duration,Seconds,Composers,Publishers,Library\r\n"))
    }

    func testCSVFieldsForOverrideCueMatchHeaderColumns() {
        let sheet = coWrittenSheet()
        XCTAssertEqual(CueSheetCSV.fields(for: sheet.cues[1], in: sheet).count, CueSheetCSV.header.count)
    }

    // MARK: - PDF layout

    func testPDFRowsCarryPerCueCredits() {
        let blocks = CueSheetPDF.layoutPages(for: coWrittenSheet()).flatMap { $0 }
        let rows = blocks.compactMap { block -> [String]? in
            if case .row(let cells) = block { return cells }
            return nil
        }
        XCTAssertEqual(rows.count, 2)
        XCTAssertEqual(rows[0][7], "Ada Lindqvist (ASCAP) 100%")
        XCTAssertEqual(rows[1][7], "Ada Lindqvist (ASCAP) 60%; Bo Marin 40%")
        XCTAssertEqual(rows[1][8], "Harbor Press 100%")
    }

    func testPDFSheetCreditsSectionStillListsSheetParties() {
        let blocks = CueSheetPDF.layoutPages(for: coWrittenSheet()).flatMap { $0 }
        let credits = blocks.compactMap { block -> String? in
            if case .credit(let text) = block { return text }
            return nil
        }
        XCTAssertEqual(credits, [
            "Composer: Ada Lindqvist  ·  ASCAP  100%",
            "Publisher: Northwind Music  ·  BMI  100%"
        ])
    }
}
