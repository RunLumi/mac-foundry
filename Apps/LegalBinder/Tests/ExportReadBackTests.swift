import PDFKit
import XCTest
import FoundryUI
@testable import LegalBinder

/// Read-back of a saved binder. Synthetic PDFs only; each test gets a private temp folder.
@MainActor
final class ExportReadBackTests: XCTestCase {
    private var folder = URL(fileURLWithPath: "/")

    override func setUp() async throws { folder = try makeFolder() }

    private func save(_ data: Data, as name: String = "Binder.pdf") throws -> URL {
        let url = folder.appendingPathComponent(name)
        try data.write(to: url)
        return url
    }

    /// A model with a finished build of two exhibits, so the output carries bookmarks.
    private func builtModel() async throws -> BinderModel {
        let model = BinderModel()
        model.add(try ["Alpha.pdf", "Beta.pdf"].map { try Fixtures.write(["Page one", "Page two"], named: $0, in: folder) })
        model.scan()
        await settle { model.busy }
        model.prefix = "SMITH-"
        model.start = 10
        model.acknowledged = true
        model.build()
        await settle { model.busy }
        XCTAssertNil(model.error)
        return model
    }

    // MARK: ExportReadBack

    func testIdenticalFileMatchesAndReportsCounts() throws {
        let data = Fixtures.pdf(["a", "b"])
        let record = ExportReadBack.check(saved: try save(data), built: data)
        XCTAssertTrue(record.matches)
        XCTAssertNil(record.problem)
        XCTAssertEqual(record.pages, 2)
        XCTAssertEqual(record.bookmarks, 0)
        XCTAssertEqual(record.fileName, "Binder.pdf")
        XCTAssertTrue(record.summary.contains("2 pages"), record.summary)
        XCTAssertTrue(record.summary.contains("0 bookmarks"), record.summary)
        XCTAssertTrue(record.summary.contains("matches the built binder"), record.summary)
        for word in ["verified", "redact", "secure", "compliant"] {
            XCTAssertFalse(record.summary.lowercased().contains(word), "summary must not claim \(word)")
        }
    }

    func testSingularCountsUseSingularNouns() throws {
        let data = Fixtures.pdf(["only"])
        let record = ExportReadBack.check(saved: try save(data), built: data)
        XCTAssertEqual(record.pages, 1)
        XCTAssertTrue(record.summary.contains("1 page ·"), record.summary)
        XCTAssertTrue(record.summary.contains("0 bookmarks"), record.summary)
    }

    func testAlteredBytesReportADifference() throws {
        let built = Fixtures.pdf(["a", "b"])
        var altered = built
        altered.append(Data("\n".utf8))
        let record = ExportReadBack.check(saved: try save(altered), built: built)
        XCTAssertFalse(record.matches)
        XCTAssertEqual(record.problem, "The saved file differs from the binder Legal Binder built. Build and save again.")
        XCTAssertTrue(record.summary.hasPrefix("Saved Binder.pdf · check failed: "), record.summary)
    }

    func testDifferentPDFReportsADifferenceWithItsOwnCounts() throws {
        let built = Fixtures.pdf(["a", "b"])
        let record = ExportReadBack.check(saved: try save(Fixtures.pdf(["x", "y", "z"])), built: built)
        XCTAssertFalse(record.matches)
        XCTAssertEqual(record.pages, 3, "counts describe the saved file")
        XCTAssertEqual(record.problem, "The saved file differs from the binder Legal Binder built. Build and save again.")
    }

    func testMissingFileReportsReadBackFailure() {
        let missing = folder.appendingPathComponent("missing.pdf")
        let record = ExportReadBack.check(saved: missing, built: Fixtures.pdf(["a"]))
        XCTAssertFalse(record.matches)
        XCTAssertEqual(record.pages, 0)
        XCTAssertEqual(record.bookmarks, 0)
        XCTAssertTrue(record.problem?.hasPrefix("The saved file could not be read back: ") == true, record.problem ?? "nil")
    }

    func testNonPDFBytesAreNotAReadablePDF() throws {
        let data = Data("not a pdf".utf8)
        let record = ExportReadBack.check(saved: try save(data), built: data)
        XCTAssertFalse(record.matches)
        XCTAssertEqual(record.problem, "The saved file is not a readable PDF.")
        XCTAssertTrue(record.summary.contains("check failed: The saved file is not a readable PDF."), record.summary)
    }

    // MARK: BinderModel

    func testEngineBuiltBinderReadsBackWithBookmarks() async throws {
        let model = try await builtModel()
        let data = try XCTUnwrap(model.output?.data)
        model.exportFinished(.success(try save(data)))
        let record = try XCTUnwrap(model.lastExport)
        XCTAssertTrue(record.matches, record.problem ?? "")
        XCTAssertEqual(record.pages, 5, "index page plus four exhibit pages")
        XCTAssertEqual(record.bookmarks, 3)
        XCTAssertNil(model.output, "output is discarded after the save")
        XCTAssertNil(model.error)
    }

    func testSuccessfulSaveOfBuiltOutputRecordsAMatch() throws {
        let model = BinderModel()
        let data = Fixtures.pdf(["Page one"])
        model.output = ExportDocument(data: data)
        model.exportFinished(.success(try save(data)))
        XCTAssertEqual(model.lastExport?.matches, true)
        XCTAssertNil(model.output)
    }

    func testChangedFileOnDiskRecordsAMismatch() throws {
        let model = BinderModel()
        model.output = ExportDocument(data: Fixtures.pdf(["Page one"]))
        model.exportFinished(.success(try save(Fixtures.pdf(["Other page"]))))
        XCTAssertEqual(model.lastExport?.matches, false)
        XCTAssertNil(model.error, "a read-back mismatch is a status, not an error alert")
    }

    func testFailedSaveKeepsErrorBehaviourAndRecordsNothing() {
        struct Boom: LocalizedError { var errorDescription: String? { "Synthetic save failure" } }
        let model = BinderModel()
        model.output = ExportDocument(data: Data([1]))
        model.exportFinished(.failure(Boom()))
        XCTAssertNil(model.lastExport)
        XCTAssertEqual(model.error, "Synthetic save failure")
    }

    func testChangingInputsClearsTheExportStatus() throws {
        let model = BinderModel()
        let data = Fixtures.pdf(["Page one"])
        model.output = ExportDocument(data: data)
        model.exportFinished(.success(try save(data)))
        XCTAssertNotNil(model.lastExport)
        model.add([try Fixtures.write(["Gamma"], named: "Gamma.pdf", in: folder)])
        XCTAssertNil(model.lastExport, "the status no longer describes the current binder")
    }

    func testScanClearsTheExportStatus() async throws {
        let model = BinderModel()
        model.add([try Fixtures.write(["Alpha"], named: "Alpha.pdf", in: folder)])
        let data = Fixtures.pdf(["Page one"])
        model.output = ExportDocument(data: data)
        model.exportFinished(.success(try save(data)))
        XCTAssertNotNil(model.lastExport)
        model.scan()
        XCTAssertNil(model.lastExport)
        await settle { model.busy }
    }
}
