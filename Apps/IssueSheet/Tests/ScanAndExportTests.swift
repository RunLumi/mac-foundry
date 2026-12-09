import XCTest
import PDFKit
@testable import IssueSheet

final class SetScannerTests: XCTestCase {
    private var folder: URL!

    override func setUpWithError() throws {
        folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("IssueSheetTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: folder)
    }

    @discardableResult
    private func write(_ name: String, _ text: String, in dir: URL? = nil) throws -> URL {
        let url = (dir ?? folder).appendingPathComponent(name)
        try Data(text.utf8).write(to: url)
        return url
    }

    func testScansAFolderFingerprintsSupportedFilesAndReportsSkippedOnes() async throws {
        try write("A-101_A_Plan.pdf", "plan")
        try write("A-102_A_Plan.dwg", "dwg")
        try write("notes.txt", "ignored")
        try write(".hidden.pdf", "hidden")
        let result = try await SetScanner().scan([folder])
        XCTAssertEqual(result.inputs.map(\.filename), ["A-101_A_Plan.pdf", "A-102_A_Plan.dwg"])
        XCTAssertEqual(result.skipped.map(\.filename), ["notes.txt"])
        // SHA-256 of "plan", computed independently with `printf plan | shasum -a 256`.
        XCTAssertEqual(result.inputs.first?.fingerprint,
                       "64879f7d6b960a01909762d911a32d4582c20010c5641ee90278b644a9e3b525")
        XCTAssertEqual(result.inputs.first?.number, "A-101")
    }

    func testIdenticalBytesGiveIdenticalFingerprintsAndOneByteChangesIt() async throws {
        let a = try write("A.pdf", "same")
        let b = try write("B.pdf", "same")
        let c = try write("C.pdf", "samE")
        let fa = try await FileFingerprint.sha256(of: a)
        let fb = try await FileFingerprint.sha256(of: b)
        let fc = try await FileFingerprint.sha256(of: c)
        XCTAssertEqual(fa, fb)
        XCTAssertNotEqual(fa, fc)
        XCTAssertEqual(fa.count, 64)
    }

    func testLargeFileIsHashedInBoundedChunks() async throws {
        let url = folder.appendingPathComponent("big.pdf")
        FileManager.default.createFile(atPath: url.path, contents: nil)
        let handle = try FileHandle(forWritingTo: url)
        try handle.truncate(atOffset: 48 * 1_048_576) // 48 MB sparse file of zeros
        try handle.close()
        var chunks = 0
        let digest = try await FileFingerprint.sha256(of: url, chunkSize: 1_048_576) { _ in chunks += 1 }
        XCTAssertEqual(chunks, 48)
        XCTAssertEqual(digest.count, 64)
    }

    func testCancellationStopsTheScan() async throws {
        for i in 0..<40 { try write(String(format: "A-%03d_A_Sheet.pdf", i), String(repeating: "x", count: 10_000)) }
        let target: URL = folder
        let task = Task { try await SetScanner().scan([target]) }
        task.cancel()
        do {
            _ = try await task.value
            XCTFail("expected cancellation")
        } catch is CancellationError {
            // expected
        }
    }

    func testFileLimitFailsClosedBeforeHashing() async throws {
        for i in 0..<5 { try write("A-10\(i)_A_X.pdf", "x") }
        do {
            _ = try await SetScanner(fileLimit: 4).scan([folder])
            XCTFail("expected limit")
        } catch let error as SetScanner.Failure {
            XCTAssertEqual(error, .tooManyFiles(limit: 4))
        }
    }

    func testMissingFileIsReportedNotThrown() async throws {
        let ghost = folder.appendingPathComponent("A-999_A_Gone.pdf")
        let result = try await SetScanner().scan([ghost])
        XCTAssertTrue(result.inputs.isEmpty)
        XCTAssertEqual(result.skipped.first?.filename, "A-999_A_Gone.pdf")
        XCTAssertEqual(result.skipped.first?.reason, "Could not be read")
    }

    func testScanNeverChangesSourceFiles() async throws {
        let url = try write("A-101_A_Plan.pdf", "original")
        let before = try FileManager.default.attributesOfItem(atPath: url.path)[.modificationDate] as? Date
        _ = try await SetScanner().scan([url])
        let after = try FileManager.default.attributesOfItem(atPath: url.path)[.modificationDate] as? Date
        XCTAssertEqual(before, after)
        XCTAssertEqual(try String(contentsOf: url, encoding: .utf8), "original")
    }
}

final class RegisterExportTests: XCTestCase {
    private func twoIssues() throws -> Register {
        let first = try SyntheticSet.firstIssue()
        let draft = IssueStager.stage([
            SyntheticSet.file("A-101_B_Ground Floor Plan.pdf", "h101b"),
            SyntheticSet.file("A-301_A_Sections, \"Long\".pdf", "h301a"),
        ], against: first)
        return try first.issuing(draft, date: SyntheticSet.noon.addingTimeInterval(86_400 * 14),
                                 purpose: "For Tender", recipients: "QS; Structural engineer")
    }

    func testIssueSheetCSVIsAMatrixWithQuotedCells() throws {
        let csv = RegisterExport.issueSheetCSV(try twoIssues())
        let lines = csv.components(separatedBy: "\r\n").filter { !$0.isEmpty }
        XCTAssertEqual(lines.count, 1 + 4)
        XCTAssertTrue(lines[0].hasPrefix("Sheet,Title,"))
        XCTAssertTrue(lines[0].contains("For Planning"))
        XCTAssertTrue(lines.contains("A-101,Ground Floor Plan,A,B"))
        XCTAssertTrue(lines.contains("A-201,Elevations,A,"))
        XCTAssertTrue(lines.contains(#"A-301,"Sections, ""Long""",,A"#))
    }

    func testCSVNeutralisesSpreadsheetFormulaInjection() throws {
        let draft = IssueStager.stage([SyntheticSet.file("A-101_A_=HYPERLINK(1).pdf", "x")], against: Register(project: "P"))
        let register = try draft.committing(to: Register(project: "=cmd"))
        let csv = RegisterExport.issueSheetCSV(register)
        XCTAssertFalse(csv.contains(",=HYPERLINK"))
        XCTAssertTrue(csv.contains("'=HYPERLINK(1)"))
    }

    func testTransmittalPDFIsIndependentlyReadableAndListsEverySheet() throws {
        let register = try twoIssues()
        let issue = try XCTUnwrap(register.issues.last)
        let data = try RegisterExport.transmittalPDF(register, issueID: issue.id)
        let pdf = try XCTUnwrap(PDFDocument(data: data))
        XCTAssertGreaterThanOrEqual(pdf.pageCount, 1)
        let text = pdf.string ?? ""
        for token in ["Harbour House", "For Tender", "A-101", "A-301", "QS; Structural engineer"] {
            XCTAssertTrue(text.contains(token), "missing \(token)")
        }
        XCTAssertEqual(ExportVerifier.verify(pdf: data, mustContain: ["A-101", "A-301"]), .verified(pages: pdf.pageCount))
    }

    func testIssueSheetPDFPaginatesLongRegisters() throws {
        let inputs = (1...120).map { SyntheticSet.file(String(format: "A-%03d_A_Sheet %d.pdf", $0, $0), "h\($0)") }
        let register = try IssueStager.stage(inputs, against: Register(project: "Tower")).committing(to: Register(project: "Tower"))
        let data = try RegisterExport.issueSheetPDF(register)
        let pdf = try XCTUnwrap(PDFDocument(data: data))
        XCTAssertGreaterThan(pdf.pageCount, 1)
        XCTAssertEqual(ExportVerifier.verify(pdf: data, mustContain: ["A-001", "A-060", "A-120"]),
                       .verified(pages: pdf.pageCount))
    }

    func testVerifierFailsClosedOnMissingTokensAndGarbage() {
        XCTAssertEqual(ExportVerifier.verify(pdf: Data("nope".utf8), mustContain: ["A"]), .unreadable)
        let register = Register(project: "P")
        let data = try? RegisterExport.issueSheetPDF(register)
        XCTAssertEqual(ExportVerifier.verify(pdf: data ?? Data(), mustContain: ["Z-999"]), .missing(["Z-999"]))
    }

    func testTransmittalForUnknownIssueThrows() {
        XCTAssertThrowsError(try RegisterExport.transmittalPDF(Register(project: "P"), issueID: UUID()))
    }
}

/// End to end on the committed synthetic fixtures: open the register, read the second issue's
/// folder from disk, check every finding, issue it, export and independently re-read the PDF.
final class FixtureWorkflowTests: XCTestCase {
    private let fixtures = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .deletingLastPathComponent().appendingPathComponent("Fixtures")

    func testSecondIssueFromDiskEndToEnd() async throws {
        let data = try Data(contentsOf: fixtures.appendingPathComponent("Harbour House.issuesheet"))
        let register = try RegisterCoding.decode(data)
        XCTAssertEqual(register.issues.count, 1)

        let scan = try await SetScanner().scan([fixtures.appendingPathComponent("Issue-02 For Planning")])
        var draft = IssueStager.stage(scan.inputs, against: register)
        XCTAssertEqual(draft.row(number: "A-101")?.finding, .revised(from: Revision.parse("A")!))
        XCTAssertEqual(draft.row(number: "A-102")?.finding, .reissued)
        XCTAssertEqual(draft.row(number: "A-103")?.finding, .changedWithoutRevision(Revision.parse("A")!))
        XCTAssertEqual(draft.row(number: "A-301")?.finding, .new)
        XCTAssertEqual(draft.row(number: "A-302")?.finding, .missingRevision)
        XCTAssertEqual(draft.rows.first { $0.filename == "Site photo.pdf" }?.finding, .missingNumber)
        XCTAssertEqual(draft.notIncluded, ["A-201"])
        XCTAssertFalse(draft.canIssue)

        // The person's decisions: type A-302's revision, drop the photo, accept the A-103 change.
        let stair = try XCTUnwrap(draft.row(number: "A-302"))
        draft = draft.editing(stair.id, number: "A-302", revision: Revision.parse("A"), against: register)
        let photo = try XCTUnwrap(draft.rows.first { $0.filename == "Site photo.pdf" })
        draft = draft.removing(photo.id, against: register)
        draft = draft.acknowledging(try XCTUnwrap(draft.row(number: "A-103")).id)
        XCTAssertTrue(draft.canIssue)

        let issued = try register.issuing(draft, date: SyntheticSet.noon, purpose: "For Planning", recipients: "Council")
        XCTAssertEqual(issued.sheets.map(\.number), ["A-101", "A-102", "A-103", "A-201", "A-301", "A-302"])
        let pdf = try RegisterExport.transmittalPDF(issued, issueID: try XCTUnwrap(issued.issues.last?.id))
        XCTAssertEqual(ExportVerifier.verify(pdf: pdf, mustContain: ["A-101", "A-302", "For Planning"]), .verified(pages: 1))
        XCTAssertEqual(try RegisterCoding.decode(try RegisterCoding.encode(issued)), issued)
    }
}
