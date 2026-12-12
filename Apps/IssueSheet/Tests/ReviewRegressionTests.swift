import XCTest
import PDFKit
@testable import IssueSheet

/// Regressions for findings from the code and security review of 2026-12-09.
final class ReviewRegressionTests: XCTestCase {
    private let isoNumber = "HOU-ARC-ZZ-00-DR-A-1001"

    func testLongISOSheetNumbersSurviveBothPDFsUntruncated() throws {
        var register = Register(project: "Harbour House")
        for i in 1...15 {
            let draft = IssueStager.stage([SyntheticSet.file("\(isoNumber)-C\(String(format: "%02d", i)) Site Plan.pdf", "v\(i)"),
                                           SyntheticSet.file("HOU-ARC-ZZ-01-DR-A-1002-C\(String(format: "%02d", i)) Level 01.pdf", "w\(i)")],
                                          against: register)
            register = try draft.committing(to: register)
        }
        let sheet = try RegisterExport.issueSheetPDF(register)
        XCTAssertEqual(ExportVerifier.verify(pdf: sheet, mustContain: [isoNumber, "HOU-ARC-ZZ-01-DR-A-1002", "Export CSV for all"]),
                       .verified(pages: 1))
        let transmittal = try RegisterExport.transmittalPDF(register, issueID: try XCTUnwrap(register.issues.last?.id))
        XCTAssertEqual(ExportVerifier.verify(pdf: transmittal, mustContain: [isoNumber]), .verified(pages: 1))
    }

    func testLongRecipientListIsWrappedNotCut() throws {
        let recipients = (1...12).map { "Consultant number \($0)" }.joined(separator: "; ")
        let draft = IssueStager.stage([SyntheticSet.file("A-101_A_Plan.pdf", "a")], against: Register(project: "P"))
        let register = try Register(project: "P").issuing(draft, date: SyntheticSet.noon, purpose: "For Tender", recipients: recipients)
        let pdf = try RegisterExport.transmittalPDF(register, issueID: register.issues[0].id)
        let text = (PDFDocument(data: pdf)?.string ?? "").replacingOccurrences(of: "\n", with: " ")
        XCTAssertTrue(text.contains("Consultant number 12"))
    }

    func testAcceptanceDoesNotCarryOverToADifferentReviewFinding() throws {
        let register = try SyntheticSet.firstIssue()
        var draft = IssueStager.stage([SyntheticSet.file("A-101_A_Ground Floor Plan.pdf", "CHANGED")], against: register)
        draft = draft.acknowledging(draft.rows[0].id)
        XCTAssertTrue(draft.rows[0].acknowledged)
        // The register changes underneath (e.g. undo + another issue) so the same file now reads differently.
        let numbered = IssueStager.stage([SyntheticSet.file("A-101_3_Ground Floor Plan.pdf", "n")], against: register)
        let renumbered = try register.issuing(numbered.acknowledging(numbered.rows[0].id),
                                              date: SyntheticSet.noon, purpose: "", recipients: "")
        let rechecked = draft.rechecked(against: renumbered)
        XCTAssertEqual(rechecked.rows[0].finding, .schemeChanged(from: Revision.parse("3")!))
        XCTAssertFalse(rechecked.rows[0].acknowledged)
        XCTAssertFalse(rechecked.canIssue)
    }

    func testBareRevisionBeforeATitleWordMustBeConfirmed() throws {
        let spaced = try XCTUnwrap(SheetNameParser.parse(filename: "A-101 C Wing Plan.pdf"))
        XCTAssertTrue(spaced.revisionGuessed)
        XCTAssertFalse(try XCTUnwrap(SheetNameParser.parse(filename: "A-101_C_Wing Plan.pdf")).revisionGuessed)
        XCTAssertFalse(try XCTUnwrap(SheetNameParser.parse(filename: "A-101 rev C Wing Plan.pdf")).revisionGuessed)
        XCTAssertFalse(try XCTUnwrap(SheetNameParser.parse(filename: "A-101 C02 Wing Plan.pdf")).revisionGuessed)
        XCTAssertFalse(try XCTUnwrap(SheetNameParser.parse(filename: "A-101 C.pdf")).revisionGuessed)

        var draft = IssueStager.stage([SyntheticSet.file("A-101 C Wing Plan.pdf", "x")], against: Register(project: "P"))
        XCTAssertEqual(draft.rows[0].finding, .revisionUnconfirmed(Revision.parse("C")!))
        XCTAssertFalse(draft.canIssue)
        draft = draft.editing(draft.rows[0].id, number: "A-101", revision: Revision.parse("C"), against: Register(project: "P"))
        XCTAssertEqual(draft.rows[0].finding, .new)
    }

    func testHostileRegisterFilesAreRejected() throws {
        let good = try RegisterCoding.encode(try SyntheticSet.firstIssue())
        XCTAssertNoThrow(try RegisterCoding.decode(good))

        var duplicate = try SyntheticSet.firstIssue()
        duplicate.sheets.append(duplicate.sheets[0])
        XCTAssertThrowsError(try RegisterCoding.decode(try RegisterCoding.encode(duplicate)))

        let badHash = String(decoding: good, as: UTF8.self)
            .replacingOccurrences(of: SyntheticSet.file("x", "h101a").fingerprint, with: "not-a-hash")
        XCTAssertThrowsError(try RegisterCoding.decode(Data(badHash.utf8)))

        let huge = Data(repeating: 0x20, count: RegisterCoding.Limits.bytes + 1)
        XCTAssertThrowsError(try RegisterCoding.decode(huge)) { XCTAssertEqual($0 as? RegisterCoding.Failure, .unreadable) }
    }

    func testCSVHasByteOrderMarkForExcel() throws {
        let data = RegisterExport.issueSheetCSVData(try SyntheticSet.firstIssue())
        XCTAssertEqual(Array(data.prefix(3)), [0xEF, 0xBB, 0xBF])
    }

    func testScannedByteCountMatchesBytesHashed() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("IssueSheetBytes-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try Data(repeating: 7, count: 2_500_000).write(to: folder.appendingPathComponent("A-101_A_Plan.pdf"))
        let result = try await SetScanner().scan([folder])
        XCTAssertEqual(result.inputs.first?.byteCount, 2_500_000)
    }
}
