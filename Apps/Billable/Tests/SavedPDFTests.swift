import XCTest
import FoundryInvoice
@testable import Billable

/// Records reveal and open calls instead of touching Finder or the default app.
@MainActor
final class SpyRevealer: FileRevealer {
    private(set) var revealed: [URL] = []
    private(set) var opened: [URL] = []

    func reveal(_ url: URL) { revealed.append(url) }

    func open(_ url: URL) { opened.append(url) }
}

@MainActor
final class SavedPDFTests: XCTestCase {
    /// Issues a Northwind invoice and returns the PDF save destination the panel would report.
    private func issueNorthwind(_ model: BillableModel, in dir: URL) throws -> URL {
        model.select(Support.northwind)
        model.issue(on: try Support.day(2026, 11, 30), clientAddress: "", acknowledgeRebilling: false)
        let item = try XCTUnwrap(model.exportItem)
        guard case .invoicePDF = item.kind else { throw XCTSkip("not a PDF item") }
        return dir.appendingPathComponent(item.fileName)
    }

    func testSavingThePDFRecordsTheExactURL() async throws {
        let (model, dir) = try await Support.importedModel(self)
        let url = try issueNorthwind(model, in: dir)
        model.finishExport(.success(url))
        XCTAssertEqual(model.lastSavedPDF, url)
        XCTAssertTrue(model.canRevealSavedPDF)
    }

    func testCancelledPDFSaveLeavesNothingRecorded() async throws {
        let (model, dir) = try await Support.importedModel(self)
        _ = try issueNorthwind(model, in: dir)
        model.finishExport(.failure(CocoaError(.userCancelled)))
        XCTAssertNil(model.lastSavedPDF)
        XCTAssertFalse(model.canRevealSavedPDF)
    }

    func testFailedLedgerCommitDoesNotRecordTheSavedPDF() async throws {
        let (model, dir) = try await Support.importedModel(self)
        let url = try issueNorthwind(model, in: dir)
        let folder = dir.appendingPathComponent("Billable")
        try FileManager.default.removeItem(at: folder)
        try Data().write(to: folder)
        model.finishExport(.success(url))
        XCTAssertNotNil(model.error)
        XCTAssertNil(model.lastSavedPDF)
        XCTAssertFalse(model.canRevealSavedPDF)
    }

    func testSavingLinesCSVAfterIssueDoesNotChangeTheSavedPDF() async throws {
        let (model, dir) = try await Support.importedModel(self)
        let pdfURL = try issueNorthwind(model, in: dir)
        model.finishExport(.success(pdfURL))

        model.exportLines()
        let csv = try XCTUnwrap(model.exportItem)
        model.finishExport(.success(dir.appendingPathComponent(csv.fileName)))
        XCTAssertEqual(model.lastSavedPDF, pdfURL)

        model.exportSnapshot()
        let json = try XCTUnwrap(model.exportItem)
        model.finishExport(.success(dir.appendingPathComponent(json.fileName)))
        XCTAssertEqual(model.lastSavedPDF, pdfURL)
    }

    func testRevealAndOpenCallTheRevealerWithTheExactURL() async throws {
        let (model, dir) = try await Support.importedModel(self)
        let url = try issueNorthwind(model, in: dir)
        model.finishExport(.success(url))
        let spy = SpyRevealer()
        model.revealer = spy
        model.fileExists = { $0 == url }

        model.revealSavedPDF()
        model.openSavedPDF()

        XCTAssertEqual(spy.revealed, [url])
        XCTAssertEqual(spy.opened, [url])
        XCTAssertNil(model.error)
    }

    func testRevealAndOpenReportAMissingFileInsteadOfCallingTheRevealer() async throws {
        let (model, dir) = try await Support.importedModel(self)
        let url = try issueNorthwind(model, in: dir)
        model.finishExport(.success(url))
        let spy = SpyRevealer()
        model.revealer = spy
        model.fileExists = { _ in false }
        let expected = "\(url.lastPathComponent) is no longer where it was saved. It may have been moved or deleted; the ledger still records the invoice."

        model.revealSavedPDF()
        XCTAssertEqual(model.error, expected)

        model.error = nil
        model.openSavedPDF()
        XCTAssertEqual(model.error, expected)

        XCTAssertTrue(spy.revealed.isEmpty)
        XCTAssertTrue(spy.opened.isEmpty)
    }

    func testRevealAndOpenDoNothingWithoutASavedPDF() async throws {
        let (model, _) = try await Support.importedModel(self)
        let spy = SpyRevealer()
        model.revealer = spy
        model.fileExists = { _ in true }

        model.revealSavedPDF()
        model.openSavedPDF()

        XCTAssertTrue(spy.revealed.isEmpty)
        XCTAssertTrue(spy.opened.isEmpty)
        XCTAssertNil(model.error)
    }

    func testANewImportClearsTheSavedPDF() async throws {
        let (model, dir) = try await Support.importedModel(self)
        let url = try issueNorthwind(model, in: dir)
        model.finishExport(.success(url))
        XCTAssertTrue(model.canRevealSavedPDF)

        model.read(try Support.writeCSV(in: dir, name: "second.csv"))
        await model.readTask?.value
        let pending = try XCTUnwrap(model.pending)
        model.accept(try model.preview(pending).get(), from: pending)

        XCTAssertNil(model.lastSavedPDF)
        XCTAssertFalse(model.canRevealSavedPDF)
    }

    func testCanRevealFollowsTheSavedPDF() async throws {
        let (model, dir) = try await Support.importedModel(self)
        XCTAssertFalse(model.canRevealSavedPDF)
        let url = try issueNorthwind(model, in: dir)
        XCTAssertFalse(model.canRevealSavedPDF, "nothing is saved until the panel reports success")
        model.finishExport(.success(url))
        XCTAssertTrue(model.canRevealSavedPDF)
    }
}
