import FoundryDocuments
import XCTest
@testable import LegalBinder

/// Synthetic PDFs only: every name and number is invented. Files live in a per-test temp folder.
@MainActor
final class ReviewLogTests: XCTestCase {
    private var folder = URL(fileURLWithPath: "/")

    override func setUp() async throws { folder = try makeFolder() }

    private func pdf(_ name: String, _ pages: [String?] = ["Plain synthetic page"]) throws -> URL {
        try Fixtures.write(pages, named: name, in: folder)
    }

    private func scanned(_ model: BinderModel) async {
        model.scan()
        await settle { model.busy }
    }

    private func row(file: String = "Alpha.pdf", label: String? = "A", reviewed: Bool = false) -> ReviewLog.Row {
        ReviewLog.Row(position: 1, label: label, fileName: file, page: 2, kind: "No text layer", reviewed: reviewed)
    }

    /// The whole log for one row, so quoting that spans a line break is checked as a unit.
    private func output(_ rows: ReviewLog.Row...) -> String {
        ReviewLog.csv(rows: rows)
    }

    private func dataLine(_ line: String) -> String {
        ReviewLog.note + "\n" + ReviewLog.header + "\n" + line + "\n"
    }

    // MARK: Header and layout

    func testHeaderLinesAreExact() {
        XCTAssertEqual(ReviewLog.csv(rows: []), """
        # Legal Binder review log. A flag is a review aid, not a determination. The binder is not redacted.
        Position,Exhibit,File,Page,Finding,Review state

        """)
    }

    func testOutputUsesLFLineEndingsEndsWithNewlineAndHasNoBOM() {
        let text = ReviewLog.csv(rows: [row(file: "Café.pdf")])
        XCTAssertFalse(text.contains("\r"))
        XCTAssertTrue(text.hasSuffix("\n"))
        let bytes = Data(text.utf8)
        XCTAssertNotEqual(Array(bytes.prefix(3)), [0xEF, 0xBB, 0xBF], "no byte order mark")
        XCTAssertNotNil(String(data: bytes, encoding: .utf8))
        XCTAssertTrue(text.contains("Café.pdf"), "non-ASCII names stay as UTF-8 text")
    }

    func testReviewStateWordsMapFromTheFlag() {
        XCTAssertEqual(ReviewLog.csv(rows: [row(reviewed: true)]),
                       dataLine("1,A,Alpha.pdf,2,No text layer,reviewed"))
        XCTAssertEqual(ReviewLog.csv(rows: [row(reviewed: false)]),
                       dataLine("1,A,Alpha.pdf,2,No text layer,not reviewed"))
    }

    func testMissingLabelLeavesExhibitColumnEmpty() {
        XCTAssertEqual(ReviewLog.csv(rows: [row(label: nil)]),
                       dataLine("1,,Alpha.pdf,2,No text layer,not reviewed"))
    }

    func testRowsKeepTheirOrderAndPositions() {
        let rows = [
            ReviewLog.Row(position: 2, label: "B", fileName: "B.pdf", page: 1, kind: "Possible identifier", reviewed: true),
            ReviewLog.Row(position: 1, label: "A", fileName: "A.pdf", page: 4, kind: "No text layer", reviewed: false),
        ]
        XCTAssertEqual(ReviewLog.csv(rows: rows), ReviewLog.note + "\n" + ReviewLog.header + "\n"
                       + "2,B,B.pdf,1,Possible identifier,reviewed\n"
                       + "1,A,A.pdf,4,No text layer,not reviewed\n")
    }

    func testDefaultFileName() {
        XCTAssertEqual(ReviewLog.defaultFileName(prefix: "SMITH"), "SMITH Review Log.csv")
        XCTAssertEqual(ReviewLog.defaultFileName(prefix: "EX-"), "EX- Review Log.csv")
    }

    // MARK: RFC 4180 quoting

    func testFileNameWithCommaAndQuoteIsQuotedAndDoubled() {
        XCTAssertEqual(ReviewLog.csv(rows: [row(file: "Smith, \"Q\" 2026.pdf")]),
                       dataLine("1,A,\"Smith, \"\"Q\"\" 2026.pdf\",2,No text layer,not reviewed"))
    }

    func testFileNameWithLineFeedIsQuotedAsOneField() {
        XCTAssertEqual(output(row(file: "first\nsecond.pdf")),
                       dataLine("1,A,\"first\nsecond.pdf\",2,No text layer,not reviewed"))
    }

    func testFileNameWithCarriageReturnIsQuoted() {
        XCTAssertEqual(output(row(file: "a\rb.pdf")),
                       dataLine("1,A,\"a\rb.pdf\",2,No text layer,not reviewed"))
    }

    func testPlainNamesAreNotQuoted() {
        XCTAssertEqual(output(row(file: "Plain Name-2.pdf")),
                       dataLine("1,A,Plain Name-2.pdf,2,No text layer,not reviewed"))
    }

    // MARK: Spreadsheet formula neutralisation

    func testFormulaLeadingNamesGetASingleQuotePrefix() {
        XCTAssertEqual(output(row(file: "=cmd.pdf")), dataLine("1,A,'=cmd.pdf,2,No text layer,not reviewed"))
        XCTAssertEqual(output(row(file: "+1 Notice.pdf")), dataLine("1,A,'+1 Notice.pdf,2,No text layer,not reviewed"))
        XCTAssertEqual(output(row(file: "-2026.pdf")), dataLine("1,A,'-2026.pdf,2,No text layer,not reviewed"))
        XCTAssertEqual(output(row(file: "@SUM.pdf")), dataLine("1,A,'@SUM.pdf,2,No text layer,not reviewed"))
    }

    func testTabLeadingNameGetsPrefixWithoutQuoting() {
        XCTAssertEqual(output(row(file: "\tTabbed.pdf")), dataLine("1,A,'\tTabbed.pdf,2,No text layer,not reviewed"))
    }

    func testCarriageReturnLeadingNameIsPrefixedAndQuoted() {
        XCTAssertEqual(output(row(file: "\rLead.pdf")), dataLine("1,A,\"'\rLead.pdf\",2,No text layer,not reviewed"))
    }

    func testFormulaPrefixIsAppliedBeforeQuoting() {
        XCTAssertEqual(output(row(file: "=HYPERLINK(\"x\",\"y\")")),
                       dataLine("1,A,\"'=HYPERLINK(\"\"x\"\",\"\"y\"\")\",2,No text layer,not reviewed"))
    }

    func testFormulaCharactersInsideTheNameAreLeftAlone() {
        XCTAssertEqual(output(row(file: "Case-=+@.pdf")), dataLine("1,A,Case-=+@.pdf,2,No text layer,not reviewed"))
    }

    func testFormulaNeutralisationAlsoCoversTheExhibitColumn() {
        XCTAssertEqual(output(row(file: "A.pdf", label: "=A")), dataLine("1,'=A,A.pdf,2,No text layer,not reviewed"))
    }

    // MARK: Rows from a model

    func testRowsFollowFindingOrderWithExhibitLabelsAndReviewState() async throws {
        let model = BinderModel()
        model.add([try pdf("Alpha.pdf", ["Clean page", "Ref \(Fixtures.ssn) filed"]), try pdf("Beta.pdf", [nil])])
        await scanned(model)
        XCTAssertNil(model.error)
        model.toggleReviewed(model.findings[1])

        XCTAssertEqual(ReviewLog.rows(for: model), [
            ReviewLog.Row(position: 1, label: "A", fileName: "Alpha.pdf", page: 2, kind: "Possible identifier", reviewed: false),
            ReviewLog.Row(position: 2, label: "B", fileName: "Beta.pdf", page: 1, kind: "No text layer", reviewed: true),
        ])
        XCTAssertEqual(ReviewLog.csv(rows: ReviewLog.rows(for: model)), ReviewLog.note + "\n" + ReviewLog.header + "\n"
                       + "1,A,Alpha.pdf,2,Possible identifier,not reviewed\n"
                       + "2,B,Beta.pdf,1,No text layer,reviewed\n")
    }

    func testRowsOmitLabelsWhenLabellingIsOffAndNumberFromPosition() async throws {
        let model = BinderModel()
        model.add([try pdf("Alpha.pdf", [nil]), try pdf("Beta.pdf", [nil])])
        await scanned(model)
        model.options = BinderOptions(labelExhibits: false, includeIndex: true, labelStyle: .letters)
        XCTAssertEqual(ReviewLog.rows(for: model).map(\.label), [nil, nil])
        XCTAssertEqual(ReviewLog.rows(for: model).map(\.position), [1, 2])
    }

    func testRowsFollowAReorderAndRelabelByNewPosition() async throws {
        let model = BinderModel()
        model.add([try pdf("Alpha.pdf", [nil]), try pdf("Beta.pdf", [nil])])
        await scanned(model)
        model.move(from: IndexSet(integer: 0), to: 2)
        XCTAssertEqual(ReviewLog.rows(for: model).map(\.fileName), ["Beta.pdf", "Alpha.pdf"])
        XCTAssertEqual(ReviewLog.rows(for: model).map(\.label), ["A", "B"], "labels follow the binder order")
        XCTAssertEqual(ReviewLog.rows(for: model).map(\.position), [1, 2])
    }

    func testRowsQuoteAFileNameWithCommaAndQuoteEndToEnd() async throws {
        let model = BinderModel()
        model.add([try pdf("Smith, \"Q\" 2026.pdf", [nil])])
        await scanned(model)
        XCTAssertEqual(ReviewLog.rows(for: model).map(\.fileName), ["Smith, \"Q\" 2026.pdf"])
        XCTAssertTrue(ReviewLog.csv(rows: ReviewLog.rows(for: model))
            .contains("1,A,\"Smith, \"\"Q\"\" 2026.pdf\",1,No text layer,not reviewed\n"))
    }

    func testRowsAreEmptyBeforeScanningOrWithoutFindings() async throws {
        let model = BinderModel()
        model.add([try pdf("Clean.pdf", ["Plain page"])])
        XCTAssertTrue(ReviewLog.rows(for: model).isEmpty, "unscanned exhibits have no findings")
        await scanned(model)
        XCTAssertTrue(ReviewLog.rows(for: model).isEmpty, "a clean scan has no rows")
        XCTAssertEqual(ReviewLog.csv(rows: ReviewLog.rows(for: model)), ReviewLog.note + "\n" + ReviewLog.header + "\n")
    }
}
