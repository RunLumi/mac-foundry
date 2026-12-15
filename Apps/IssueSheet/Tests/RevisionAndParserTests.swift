import XCTest
@testable import IssueSheet

final class RevisionTests: XCTestCase {
    func testLetterRevisionsOrderAlphabeticallyIncludingDoubleLetters() throws {
        let a = try XCTUnwrap(Revision.parse("A"))
        let z = try XCTUnwrap(Revision.parse("z"))
        let aa = try XCTUnwrap(Revision.parse("AA"))
        XCTAssertEqual(a.step(to: z), .advanced)
        XCTAssertEqual(z.step(to: aa), .advanced)
        XCTAssertEqual(aa.step(to: a), .backwards)
        XCTAssertEqual(z.text, "Z")
    }

    func testPaddedAndUnpaddedNumbersAreTheSameRevision() throws {
        let p1 = try XCTUnwrap(Revision.parse("P1"))
        let p01 = try XCTUnwrap(Revision.parse("p01"))
        XCTAssertEqual(p1, p01)
        XCTAssertEqual(p1.step(to: p01), .same)
        XCTAssertEqual(try XCTUnwrap(Revision.parse("03")).step(to: try XCTUnwrap(Revision.parse("3"))), .same)
    }

    func testStageCodesAdvanceFromPreliminaryToTenderToConstruction() throws {
        let p3 = try XCTUnwrap(Revision.parse("P3"))
        let t1 = try XCTUnwrap(Revision.parse("T1"))
        let c1 = try XCTUnwrap(Revision.parse("C01"))
        XCTAssertEqual(p3.step(to: t1), .advanced)
        XCTAssertEqual(p3.step(to: c1), .advanced)
        XCTAssertEqual(c1.step(to: p3), .backwards)
    }

    func testMixingLettersAndNumbersIsASchemeChangeNotAnOrdering() throws {
        let c = try XCTUnwrap(Revision.parse("C"))
        let two = try XCTUnwrap(Revision.parse("2"))
        XCTAssertEqual(c.step(to: two), .schemeChanged)
    }

    func testInitialDashIssueAdvancesToAnyRevision() throws {
        let dash = try XCTUnwrap(Revision.parse("-"))
        XCTAssertEqual(dash.step(to: try XCTUnwrap(Revision.parse("A"))), .advanced)
        XCTAssertEqual(dash.step(to: dash), .same)
    }

    func testRejectsTextThatIsNotARevision() {
        XCTAssertNil(Revision.parse(""))
        XCTAssertNil(Revision.parse("ABC"))
        XCTAssertNil(Revision.parse("P0A"))
        XCTAssertEqual(Revision.parse("P")?.style, .letter) // a bare P is revision P, not a stage code
        XCTAssertNil(Revision.parse("1234"))
        XCTAssertNil(Revision.parse("A1"))
    }

    func testRevisionRoundTripsThroughJSON() throws {
        let revision = try XCTUnwrap(Revision.parse("C02"))
        let data = try JSONEncoder().encode(revision)
        let decoded = try JSONDecoder().decode(Revision.self, from: data)
        XCTAssertEqual(decoded, revision)
        XCTAssertEqual(decoded.text, "C02")
    }
}

final class SheetNameParserTests: XCTestCase {
    private func parse(_ name: String) -> ParsedSheet? { SheetNameParser.parse(filename: name) }

    func testUnderscoreSeparatedNumberRevisionTitle() throws {
        let sheet = try XCTUnwrap(parse("A-101_C_Ground Floor Plan.pdf"))
        XCTAssertEqual(sheet.number, "A-101")
        XCTAssertEqual(sheet.revision?.text, "C")
        XCTAssertEqual(sheet.title, "Ground Floor Plan")
    }

    func testRevKeywordAndDashBeforeTitle() throws {
        let sheet = try XCTUnwrap(parse("A101 rev C - Ground Floor Plan.pdf"))
        XCTAssertEqual(sheet.number, "A101")
        XCTAssertEqual(sheet.revision?.text, "C")
        XCTAssertEqual(sheet.title, "Ground Floor Plan")
    }

    func testBracketedStageRevision() throws {
        let sheet = try XCTUnwrap(parse("S-201 [P2] Foundations.pdf"))
        XCTAssertEqual(sheet.number, "S-201")
        XCTAssertEqual(sheet.revision?.text, "P2")
        XCTAssertEqual(sheet.title, "Foundations")
    }

    func testISO19650ContainerNameWithSuitabilityRevision() throws {
        let sheet = try XCTUnwrap(parse("HOU-ARC-ZZ-00-DR-A-1001-C02 Site Plan.pdf"))
        XCTAssertEqual(sheet.number, "HOU-ARC-ZZ-00-DR-A-1001")
        XCTAssertEqual(sheet.revision?.text, "C02")
        XCTAssertEqual(sheet.title, "Site Plan")
    }

    func testTitleStartingWithACapitalIsNotMistakenForARevision() throws {
        let sheet = try XCTUnwrap(parse("A-102 Ground Floor Plan.pdf"))
        XCTAssertNil(sheet.revision)
        XCTAssertEqual(sheet.title, "Ground Floor Plan")
        let dashed = try XCTUnwrap(parse("A-104 - Elevations.pdf"))
        XCTAssertNil(dashed.revision)
        XCTAssertEqual(dashed.title, "Elevations")
    }

    func testLowercaseNumberIsNormalisedAndDottedRevKeywordRead() throws {
        let sheet = try XCTUnwrap(parse("a-103_rev.03_Roof.pdf"))
        XCTAssertEqual(sheet.number, "A-103")
        XCTAssertEqual(sheet.revision?.text, "03")
        XCTAssertEqual(sheet.title, "Roof")
    }

    func testSubSheetNumberWithParenthesisedRevision() throws {
        let sheet = try XCTUnwrap(parse("A-501.2 (B) Details.pdf"))
        XCTAssertEqual(sheet.number, "A-501.2")
        XCTAssertEqual(sheet.revision?.text, "B")
        XCTAssertEqual(sheet.title, "Details")
    }

    func testNumberOnlyFilename() throws {
        let sheet = try XCTUnwrap(parse("M-301.pdf"))
        XCTAssertEqual(sheet.number, "M-301")
        XCTAssertNil(sheet.revision)
        XCTAssertEqual(sheet.title, "")
    }

    func testFilenamesWithoutASheetNumberAreNotGuessed() {
        XCTAssertNil(parse("Meeting notes.pdf"))
        XCTAssertNil(parse("2026 report.pdf"))
        XCTAssertNil(parse(".pdf"))
    }
}
