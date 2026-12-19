import XCTest
import CryptoKit
import PDFKit
import FoundryDocuments
@testable import PrintPreflight

final class PageGeometryTests: XCTestCase {
    private var directory: URL!

    /// 3 mm in PDF points.
    private let threeMM: CGFloat = 3 * 72 / 25.4
    private let media = CGRect(x: 0, y: 0, width: 612, height: 792)
    private lazy var trim = CGRect(x: 100, y: 100, width: 412, height: 592)
    /// Decimal separator of the host locale, which `GeometryText` uses for every millimetre value.
    private let separator = Locale.current.decimalSeparator ?? "."

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("PageGeometryTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: directory)
    }

    /// Writes a one-page synthetic PDF. Boxes passed as nil are left unwritten.
    private func fixture(media: CGRect?, trim: CGRect?, bleed: CGRect?) throws -> URL {
        let source = try ReportPDF.make(title: "Synthetic geometry fixture", lines: ["Generated test data"])
        let document = try XCTUnwrap(PDFDocument(data: source))
        let page = try XCTUnwrap(document.page(at: 0))
        if let media { page.setBounds(media, for: .mediaBox) }
        if let trim { page.setBounds(trim, for: .trimBox) }
        if let bleed { page.setBounds(bleed, for: .bleedBox) }
        let url = directory.appendingPathComponent("fixture-\(UUID().uuidString).pdf")
        try XCTUnwrap(document.dataRepresentation()).write(to: url)
        return url
    }

    /// Bleed extends 3 mm beyond the trim on all sides.
    private func fullBleedURL() throws -> URL {
        try fixture(media: media, trim: trim, bleed: trim.insetBy(dx: -threeMM, dy: -threeMM))
    }

    /// Bleed of 3 mm plus a 2 pt margin. Exactly 3 mm sits on the engine's boundary and can fail
    /// `BleedCheck.meets` after the PDF round trip, so agreement is checked with a clear margin.
    private func comfortableBleedURL() throws -> URL {
        try fixture(media: media, trim: trim, bleed: trim.insetBy(dx: -(threeMM + 2), dy: -(threeMM + 2)))
    }

    /// Bleed is missing on the top edge: bleed.maxY equals trim.maxY.
    private func missingTopBleedURL() throws -> URL {
        let bleed = CGRect(x: trim.minX - threeMM, y: trim.minY - threeMM,
                           width: trim.width + 2 * threeMM, height: trim.height + threeMM)
        return try fixture(media: media, trim: trim, bleed: bleed)
    }

    func testFullBleedOnAllSidesMeetsRequirement() throws {
        let geometry = try PageGeometry.read(url: try fullBleedURL(), page: 1)
        XCTAssertEqual(geometry.page, 1)
        XCTAssertEqual(geometry.edges.left, 3.0, accuracy: 0.01)
        XCTAssertEqual(geometry.edges.right, 3.0, accuracy: 0.01)
        XCTAssertEqual(geometry.edges.top, 3.0, accuracy: 0.01)
        XCTAssertEqual(geometry.edges.bottom, 3.0, accuracy: 0.01)
        // An exact 3 mm bleed sits on the boundary after the PDF round trip, so 2.99 mm is the clear check;
        // the boundary itself is covered by testExactBoundaryAgreesWithTheEngine.
        XCTAssertEqual(geometry.shortEdges(requiredMM: 2.99), [])
        XCTAssertTrue(geometry.trimExplicit)
        XCTAssertTrue(geometry.bleedExplicit)
        XCTAssertEqual(geometry.trimSizeMM.width, 412 * 25.4 / 72, accuracy: 0.01)
        XCTAssertEqual(geometry.trimSizeMM.height, 592 * 25.4 / 72, accuracy: 0.01)
    }

    func testMissingTopBleedIsTheOnlyShortEdge() throws {
        let geometry = try PageGeometry.read(url: try missingTopBleedURL(), page: 1)
        XCTAssertEqual(geometry.edges.top, 0, accuracy: 0.01)
        XCTAssertEqual(geometry.edges.left, 3.0, accuracy: 0.01)
        XCTAssertEqual(geometry.shortEdges(requiredMM: 2.99), [.top])
    }

    /// At exactly the required bleed the PDF round trip can leave an edge a hair short. Whatever the
    /// engine decides there, the inspector must agree with it, so a warned page always shows a short edge.
    func testExactBoundaryAgreesWithTheEngine() throws {
        let geometry = try PageGeometry.read(url: try fullBleedURL(), page: 1)
        let meets = BleedCheck.meets(trim: geometry.trim, bleed: geometry.bleed, requiredPoints: threeMM)
        XCTAssertEqual(geometry.shortEdges(requiredMM: 3).isEmpty, meets)
    }

    func testMissingBoxesAreReportedAsNotExplicit() throws {
        let url = try fixture(media: media, trim: nil, bleed: nil)
        let geometry = try PageGeometry.read(url: url, page: 1)
        XCTAssertFalse(geometry.trimExplicit)
        XCTAssertFalse(geometry.bleedExplicit)
        XCTAssertEqual(geometry.edges.left, 0, accuracy: 0.01)
        XCTAssertEqual(geometry.edges.right, 0, accuracy: 0.01)
        XCTAssertEqual(geometry.edges.top, 0, accuracy: 0.01)
        XCTAssertEqual(geometry.edges.bottom, 0, accuracy: 0.01)
        XCTAssertEqual(geometry.shortEdges(requiredMM: 3), PageEdge.allCases)
    }

    func testOutOfRangePagesThrowInvalidInput() throws {
        let url = try fullBleedURL()
        for page in [0, 2] {
            XCTAssertThrowsError(try PageGeometry.read(url: url, page: page)) { error in
                XCTAssertEqual(error as? ReportError, .invalidInput)
            }
        }
    }

    func testUnreadableFileThrowsInvalidInput() throws {
        let url = directory.appendingPathComponent("not-a-pdf.pdf")
        try Data("This is not a PDF.".utf8).write(to: url)
        XCTAssertThrowsError(try PageGeometry.read(url: url, page: 1)) { error in
            XCTAssertEqual(error as? ReportError, .invalidInput)
        }
    }

    func testReadNeverWritesToTheFile() throws {
        let url = try fullBleedURL()
        let before = SHA256.hash(data: try Data(contentsOf: url))
        _ = try PageGeometry.read(url: url, page: 1)
        let after = SHA256.hash(data: try Data(contentsOf: url))
        XCTAssertEqual(before, after)
    }

    func testShortEdgesAgreeWithEngineBleedCheck() throws {
        let required = CGFloat(3 * 72 / 25.4)
        let full = try PageGeometry.read(url: try comfortableBleedURL(), page: 1)
        let missing = try PageGeometry.read(url: try missingTopBleedURL(), page: 1)
        XCTAssertTrue(BleedCheck.meets(trim: full.trim, bleed: full.bleed, requiredPoints: required))
        XCTAssertEqual(full.shortEdges(requiredMM: 3).isEmpty,
                       BleedCheck.meets(trim: full.trim, bleed: full.bleed, requiredPoints: required))
        XCTAssertFalse(BleedCheck.meets(trim: missing.trim, bleed: missing.bleed, requiredPoints: required))
        XCTAssertEqual(missing.shortEdges(requiredMM: 3).isEmpty,
                       BleedCheck.meets(trim: missing.trim, bleed: missing.bleed, requiredPoints: required))
    }

    func testEdgesLineNamesTheShortEdge() throws {
        let geometry = try PageGeometry.read(url: try missingTopBleedURL(), page: 1)
        let line = GeometryText.edgesLine(geometry.edges, short: geometry.shortEdges(requiredMM: 3))
        let s = separator
        XCTAssertTrue(line.contains("Top 0\(s)0 mm (short)"), line)
        XCTAssertTrue(line.contains("Left 3\(s)0 mm"), line)
        XCTAssertFalse(line.contains("Left 3\(s)0 mm (short)"), line)
        XCTAssertEqual(line.components(separatedBy: " · ").count, 4)
    }

    func testSentenceDescribesPageTrimBleedAndRequirement() throws {
        let geometry = try PageGeometry.read(url: try missingTopBleedURL(), page: 1)
        let sentence = GeometryText.sentence(geometry, requiredMM: 3)
        let s = separator
        XCTAssertTrue(sentence.hasPrefix("Page 1. Trim 145\(s)3 × 208\(s)8 mm."), sentence)
        XCTAssertTrue(sentence.contains("Top 0\(s)0 mm (short)"), sentence)
        XCTAssertTrue(sentence.hasSuffix("Required 3\(s)0 mm."), sentence)
    }

    func testMillimetreFormattingRoundsNegativeZeroToZero() {
        let s = separator
        XCTAssertEqual(GeometryText.mm(3), "3\(s)0")
        XCTAssertEqual(GeometryText.mm(0), "0\(s)0")
        XCTAssertEqual(GeometryText.mm(-0.04), "0\(s)0")
    }
}
