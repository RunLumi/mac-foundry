import XCTest
@testable import CueSheet

final class CueSheetExportTests: XCTestCase {
    private func tc(_ text: String) -> Timecode {
        guard let timecode = Timecode.parse(text, rate: .fps24) else {
            XCTFail("Could not parse \(text)")
            return Timecode.fromSeconds(0, rate: .fps24)
        }
        return timecode
    }

    private func csv(_ sheet: CueSheet) -> String {
        String(decoding: CueSheetCSV.data(for: sheet), as: UTF8.self)
    }

    private func fixtureSheet() -> CueSheet {
        let parties = [
            Party(name: "Ada Lindqvist", role: .composer, society: "ASCAP", shareBasisPoints: 5_000),
            Party(name: "Bo Marin", role: .composer, society: "", shareBasisPoints: 5_000),
            Party(name: "Northwind Music", role: .publisher, society: "BMI", shareBasisPoints: 10_000)
        ]
        let cues = [
            Cue(number: "1M1", title: "Cold Open", start: tc("01:00:00:00"), end: tc("01:01:02:12"), usage: .bi),
            Cue(number: "2M03A", title: "Chase, \"Night\" Edition", start: tc("01:01:02:12"), end: nil, usage: .vv),
            Cue(number: "", title: "=SUM(A1)", start: tc("01:02:00:00"), end: tc("01:02:10:00"), usage: .lo)
        ]
        return CueSheet(production: "Harbor Lights", episode: "104", rate: .fps24, cues: cues, parties: parties)
    }

    func testExactCSVOutput() {
        let expected = [
            "Cue,Title,Usage,In,Out,Duration,Seconds,Composers,Publishers,Library",
            "1M1,Cold Open,BI,01:00:00:00,01:01:02:12,1:03,63,Ada Lindqvist (ASCAP) 50%; Bo Marin 50%,Northwind Music (BMI) 100%,",
            "2M03A,\"Chase, \"\"Night\"\" Edition\",VV,01:01:02:12,,,,Ada Lindqvist (ASCAP) 50%; Bo Marin 50%,Northwind Music (BMI) 100%,",
            ",'=SUM(A1),LO,01:02:00:00,01:02:10:00,0:10,10,Ada Lindqvist (ASCAP) 50%; Bo Marin 50%,Northwind Music (BMI) 100%,"
        ].map { $0 + "\r\n" }.joined()
        XCTAssertEqual(csv(fixtureSheet()), expected)
    }

    func testLibraryColumnCarriesTrimmedNameAndIsFormulaGuarded() {
        var sheet = fixtureSheet()
        sheet.cues[0].library = "  Northwind, Vol. 2 "
        sheet.cues[1].library = "=HYPERLINK(1)"
        let lines = csv(sheet).components(separatedBy: "\r\n")
        XCTAssertTrue(lines[1].hasSuffix("Northwind Music (BMI) 100%,\"Northwind, Vol. 2\""))
        XCTAssertTrue(lines[2].hasSuffix(",'=HYPERLINK(1)"))
        XCTAssertTrue(lines[3].hasSuffix("100%,"))
    }

    func testEmptySheetIsHeaderOnly() {
        XCTAssertEqual(csv(CueSheet()), "Cue,Title,Usage,In,Out,Duration,Seconds,Composers,Publishers,Library\r\n")
    }

    func testFormulaGuardAppliesToCreditCells() {
        let sheet = CueSheet(
            production: "P",
            cues: [Cue(title: "A", start: tc("01:00:00:00"), end: tc("01:00:02:00"))],
            parties: [Party(name: "+Plus Music", role: .composer, society: "", shareBasisPoints: 10_000)]
        )
        XCTAssertTrue(csv(sheet).contains(",'+Plus Music 100%,"))
    }

    func testFormulaGuardOnlyForLeadingCharacters() {
        XCTAssertEqual(CueSheetCSV.guardAgainstFormula("-Bridge"), "'-Bridge")
        XCTAssertEqual(CueSheetCSV.guardAgainstFormula("@home"), "'@home")
        XCTAssertEqual(CueSheetCSV.guardAgainstFormula("Track = 2"), "Track = 2")
        XCTAssertEqual(CueSheetCSV.guardAgainstFormula("\tTab"), "'\tTab")
    }

    func testQuotedMultilineTitle() {
        let sheet = CueSheet(
            cues: [Cue(title: "Line one\nLine two", start: tc("01:00:00:00"), end: tc("01:00:01:00"))],
            parties: [Party(name: "Ada", role: .composer, shareBasisPoints: 10_000)]
        )
        XCTAssertTrue(csv(sheet).contains("\"Line one\nLine two\""))
    }

    func testSuggestedFileNames() {
        XCTAssertEqual(CueSheetCSV.suggestedFileName(for: fixtureSheet(), ext: "csv"), "Harbor Lights 104 Cue Sheet.csv")
        let slashed = CueSheet(production: "Night/Day: Pilot", episode: "", rate: .fps24)
        XCTAssertEqual(CueSheetCSV.suggestedFileName(for: slashed, ext: "pdf"), "Night-Day- Pilot Cue Sheet.pdf")
        XCTAssertEqual(CueSheetCSV.suggestedFileName(for: CueSheet(), ext: "csv"), "Cue Sheet.csv")
    }

    func testCueWithoutDurationLeavesDurationCellsBlank() {
        let sheet = CueSheet(cues: [Cue(title: "Open", start: tc("01:00:00:00"))])
        let fields = CueSheetCSV.fields(for: sheet.cues[0], in: sheet)
        XCTAssertEqual(fields[4], "")
        XCTAssertEqual(fields[5], "")
        XCTAssertEqual(fields[6], "")
    }
}
