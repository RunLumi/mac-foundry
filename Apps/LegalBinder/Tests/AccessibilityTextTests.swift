import XCTest
@testable import LegalBinder

/// VoiceOver wording for exhibit and finding rows. Pure functions, plus one integration check against a
/// scanned synthetic binder. Synthetic PDFs only.
final class AccessibilityTextTests: XCTestCase {
    private var folder = URL(fileURLWithPath: "/")

    override func setUp() async throws { folder = try makeFolder() }

    // MARK: Exhibit rows

    func testLabelledExhibitRowReadsAsOneSentence() {
        let text = AccessibilityText.exhibitRow(label: "B", position: 2, name: "Smith Complaint",
                                                detail: "3 pages · EX-000004 – EX-000006")
        XCTAssertEqual(text, "Exhibit B, Smith Complaint, 3 pages, EX-000004 to EX-000006")
    }

    func testUnlabelledExhibitRowUsesPositionAndScanState() {
        let text = AccessibilityText.exhibitRow(label: nil, position: 3, name: "Smith Complaint", detail: "Not scanned")
        XCTAssertEqual(text, "Position 3, Smith Complaint, Not scanned")
    }

    func testSinglePageRowSaysOnePage() {
        let text = AccessibilityText.exhibitRow(label: "A", position: 1, name: "Receipt",
                                                detail: "1 page · EX-000001 – EX-000001")
        XCTAssertEqual(text, "Exhibit A, Receipt, 1 page, EX-000001 to EX-000001")
        XCTAssertTrue(text.contains("1 page,"))
    }

    func testRangeSeparatorsAreSpokenNotLeftAsSymbols() {
        let text = AccessibilityText.exhibitRow(label: "C", position: 3, name: "Lease",
                                                detail: "2 pages · EX-000001 – EX-000003")
        XCTAssertTrue(text.contains("EX-000001 to EX-000003"), text)
        XCTAssertFalse(text.contains("–"), text)
        XCTAssertFalse(text.contains("·"), text)
    }

    func testOpenFindingsAreSpokenAfterTheDetail() {
        let text = AccessibilityText.exhibitRow(label: "A", position: 1, name: "Smith Complaint",
                                                detail: "3 pages · EX-000001 – EX-000003", openFindings: 2)
        XCTAssertEqual(text, "Exhibit A, Smith Complaint, 3 pages, EX-000001 to EX-000003, 2 to review")
    }

    func testZeroOpenFindingsAddsNothingToTheRow() {
        let text = AccessibilityText.exhibitRow(label: "A", position: 1, name: "Smith Complaint",
                                                detail: "3 pages · EX-000001 – EX-000003", openFindings: 0)
        XCTAssertEqual(text, "Exhibit A, Smith Complaint, 3 pages, EX-000001 to EX-000003")
        XCTAssertFalse(text.contains("to review"), text)
    }

    func testUnlabelledRowWithOpenFindingsKeepsThePosition() {
        let text = AccessibilityText.exhibitRow(label: nil, position: 4, name: "Beta", detail: "Not scanned", openFindings: 1)
        XCTAssertEqual(text, "Position 4, Beta, Not scanned, 1 to review")
    }

    // MARK: Finding rows

    func testFindingRowSpeaksReviewedState() {
        let text = AccessibilityText.findingRow(kind: "Possible identifier", exhibitName: "Smith Complaint",
                                                page: 2, reviewed: true)
        XCTAssertEqual(text, "Possible identifier, Smith Complaint, page 2, reviewed")
    }

    func testFindingRowSpeaksNotReviewedState() {
        let text = AccessibilityText.findingRow(kind: "No text layer", exhibitName: "Beta", page: 1, reviewed: false)
        XCTAssertEqual(text, "No text layer, Beta, page 1, not reviewed")
    }

    // MARK: Integration

    @MainActor
    func testLabelFromScannedBinderCarriesTheBatesSpan() async throws {
        let model = BinderModel()
        model.add([
            try Fixtures.write(["Alpha text", "Alpha more", "Alpha last"], named: "Smith Complaint.pdf", in: folder),
            try Fixtures.write(["Beta text"], named: "Beta.pdf", in: folder),
        ])
        model.scan()
        await settle { model.busy }
        XCTAssertNil(model.error)
        XCTAssertTrue(model.scanned)

        let exhibit = model.exhibits[0]
        let text = AccessibilityText.exhibitRow(label: "A", position: 1, name: exhibit.name,
                                                detail: exhibit.detail(range: model.ranges[0], prefix: model.prefix))
        XCTAssertTrue(text.contains("EX-000001 to"), text)
        XCTAssertEqual(text, "Exhibit A, Smith Complaint, 3 pages, EX-000001 to EX-000003")
    }
}
