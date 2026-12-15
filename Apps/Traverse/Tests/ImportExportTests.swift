import XCTest
import PDFKit
@testable import Traverse

final class ImportExportTests: XCTestCase {
    private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("TraverseTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: directory)
    }

    func testImportsPlainTextAndLeavesSourceUnchanged() throws {
        let url = directory.appendingPathComponent("deed.txt")
        try Fixtures.harrowCreek.write(to: url, atomically: true, encoding: .utf8)
        let before = try Data(contentsOf: url)
        let text = try DescriptionImport.text(from: url)
        XCTAssertEqual(text, Fixtures.harrowCreek)
        XCTAssertEqual(try Data(contentsOf: url), before)
    }

    func testImportsRTF() throws {
        let url = directory.appendingPathComponent("deed.rtf")
        let attributed = NSAttributedString(string: Fixtures.rectangle)
        let data = try attributed.data(from: NSRange(location: 0, length: attributed.length),
                                       documentAttributes: [.documentType: NSAttributedString.DocumentType.rtf])
        try data.write(to: url)
        XCTAssertEqual(try DescriptionImport.text(from: url), Fixtures.rectangle)
    }

    func testImportsPDFTextLayer() throws {
        let url = directory.appendingPathComponent("deed.pdf")
        let check = try DescriptionCheck.run(Fixtures.rectangle, threshold: 10_000)
        try ClosureReport.pdfData(for: check, title: "Rectangle", source: Fixtures.rectangle).write(to: url)
        let text = try DescriptionImport.text(from: url)
        XCTAssertTrue(text.contains("200.00"))
    }

    func testMissingFileFails() {
        XCTAssertThrowsError(try DescriptionImport.text(from: directory.appendingPathComponent("nope.txt"))) { error in
            XCTAssertEqual(error as? DescriptionImport.Failure, .unreadable)
        }
    }

    func testMalformedPDFFails() throws {
        let url = directory.appendingPathComponent("broken.pdf")
        try Data("%PDF-1.7 not really".utf8).write(to: url)
        XCTAssertThrowsError(try DescriptionImport.text(from: url)) { error in
            XCTAssertEqual(error as? DescriptionImport.Failure, .unreadable)
        }
    }

    func testImageOnlyPDFExplainsMissingTextLayer() throws {
        let url = directory.appendingPathComponent("scan.pdf")
        let data = NSMutableData()
        var box = CGRect(x: 0, y: 0, width: 200, height: 200)
        let consumer = CGDataConsumer(data: data as CFMutableData)!
        let context = CGContext(consumer: consumer, mediaBox: &box, nil)!
        context.beginPDFPage(nil); context.setFillColor(gray: 0.5, alpha: 1); context.fill(box); context.endPDFPage()
        context.closePDF()
        try (data as Data).write(to: url)
        XCTAssertThrowsError(try DescriptionImport.text(from: url)) { error in
            XCTAssertEqual(error as? DescriptionImport.Failure, .noTextLayer)
        }
    }

    func testPasswordProtectedPDFSaysSo() throws {
        let url = directory.appendingPathComponent("locked.pdf")
        let check = try DescriptionCheck.run(Fixtures.rectangle, threshold: 10_000)
        let source = try XCTUnwrap(PDFDocument(data: ClosureReport.pdfData(for: check, title: "R", source: Fixtures.rectangle)))
        XCTAssertTrue(source.write(to: url, withOptions: [.userPasswordOption: "synthetic", .ownerPasswordOption: "synthetic-owner"]))
        XCTAssertThrowsError(try DescriptionImport.text(from: url)) { error in
            XCTAssertEqual(error as? DescriptionImport.Failure, .locked)
        }
    }

    func testOversizedWordFileIsRejectedAtTheLowerLimit() throws {
        let url = directory.appendingPathComponent("big.docx")
        try Data(count: DescriptionImport.maximumStyledBytes + 1).write(to: url)
        XCTAssertThrowsError(try DescriptionImport.text(from: url)) { error in
            XCTAssertEqual(error as? DescriptionImport.Failure, .tooLarge)
        }
    }

    func testOversizedFileIsRejectedBeforeReading() throws {
        let url = directory.appendingPathComponent("big.txt")
        try Data(count: DescriptionImport.maximumBytes + 1).write(to: url)
        XCTAssertThrowsError(try DescriptionImport.text(from: url)) { error in
            XCTAssertEqual(error as? DescriptionImport.Failure, .tooLarge)
        }
    }

    func testUnsupportedTypeFails() throws {
        let url = directory.appendingPathComponent("deed.jpg")
        try Data([0xFF, 0xD8, 0xFF]).write(to: url)
        XCTAssertThrowsError(try DescriptionImport.text(from: url)) { error in
            XCTAssertEqual(error as? DescriptionImport.Failure, .unsupportedType)
        }
    }

    func testReportPDFIsReadBackAndContainsTheNumbers() throws {
        let check = try DescriptionCheck.run(Fixtures.harrowCreek, threshold: 10_000)
        let data = try ClosureReport.pdfData(for: check, title: "Harrow Creek Tract", source: Fixtures.harrowCreek)
        let verified = try ClosureReport.verify(pdf: data, check: check)
        XCTAssertTrue(verified)
        let text = try XCTUnwrap(PDFDocument(data: data)?.string)
        XCTAssertTrue(text.contains("Harrow Creek Tract"))
        let closure = try XCTUnwrap(check.closure)
        XCTAssertTrue(text.contains(Format.acres(closure.acres)), "area in acres")
        XCTAssertTrue(text.contains(Format.ratio(closure.precision)), "precision ratio")
        XCTAssertTrue(text.contains("Not checked"), "the report states its limits")
    }

    func testVerifyRejectsAReportForADifferentCheck() throws {
        let a = try DescriptionCheck.run(Fixtures.harrowCreek, threshold: 10_000)
        let b = try DescriptionCheck.run(Fixtures.rectangle, threshold: 10_000)
        let data = try ClosureReport.pdfData(for: a, title: "A", source: Fixtures.harrowCreek)
        XCTAssertFalse(try ClosureReport.verify(pdf: data, check: b))
        XCTAssertThrowsError(try ClosureReport.verify(pdf: Data("junk".utf8), check: a))
    }

    func testCSVHasOneRowPerCallWithCoordinates() throws {
        let check = try DescriptionCheck.run(Fixtures.harrowCreek, threshold: 10_000)
        let csv = ClosureReport.csv(for: check)
        let lines = csv.split(separator: "\n")
        XCTAssertEqual(lines.first, "call,role,bearing,distance,unit,distance_ft,northing_ft,easting_ft")
        XCTAssertEqual(lines.count, 1 + 6)
        XCTAssertTrue(lines[1].hasPrefix("T1,tie,"))
        XCTAssertTrue(lines[2].hasPrefix("1,boundary,\"N 05°16'48\"\" E\""))
    }

    func testCSVNeutralisesFormulaLikeCells() {
        XCTAssertEqual(ClosureReport.csvField("=HYPERLINK(1)"), "\"'=HYPERLINK(1)\"")
        XCTAssertEqual(ClosureReport.csvField("plain"), "plain")
    }
}
