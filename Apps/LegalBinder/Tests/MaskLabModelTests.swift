import PDFKit
import XCTest
import FoundryDocuments
import FoundryUI
@testable import LegalBinder

@MainActor
final class MaskLabModelTests: XCTestCase {
    private var folder = URL(fileURLWithPath: "/")

    override func setUp() async throws { folder = try makeFolder() }

    private func source(pages: [String?] = ["Secret 123-45-6789", "Second page", "Third page"]) throws -> URL {
        try Fixtures.write(pages, named: "Source.pdf", in: folder)
    }

    private func loaded(pages: [String?] = ["Secret 123-45-6789", "Second page", "Third page"]) async throws -> MaskLabModel {
        let model = MaskLabModel()
        model.load(try source(pages: pages))
        await settle { model.busy }
        XCTAssertNil(model.error)
        return model
    }

    private func viewAll(_ model: MaskLabModel) async {
        for page in 1..<model.pageCount {
            model.show(page)
            await settle { model.busy }
        }
    }

    // MARK: Geometry

    func testClippedNormalisesDragDirectionAndClampsToImage() {
        let r = MaskLabModel.clipped(CGPoint(x: 50, y: 40), CGPoint(x: 10, y: 20), 100, 80)
        XCTAssertEqual(r, CGRect(x: 10, y: 20, width: 40, height: 20))
        let out = MaskLabModel.clipped(CGPoint(x: -30, y: -5), CGPoint(x: 400, y: 500), 100, 80)
        XCTAssertEqual(out, CGRect(x: 0, y: 0, width: 100, height: 80), "a drag outside the page is clamped, never extended")
        let beyond = MaskLabModel.clipped(CGPoint(x: 150, y: 90), CGPoint(x: 200, y: 95), 100, 80)
        XCTAssertEqual(beyond, CGRect(x: 100, y: 80, width: 0, height: 0))
    }

    func testAddMaskStoresNormalisedRegionOnCurrentPage() async throws {
        let model = try await loaded()
        model.addMask(from: CGPoint(x: 20, y: 10), to: CGPoint(x: 60, y: 30), width: 200, height: 100)
        let mask = try XCTUnwrap(model.currentMasks.first)
        XCTAssertEqual(mask.x, 0.1, accuracy: 1e-9)
        XCTAssertEqual(mask.y, 0.1, accuracy: 1e-9)
        XCTAssertEqual(mask.width, 0.2, accuracy: 1e-9)
        XCTAssertEqual(mask.height, 0.2, accuracy: 1e-9)
        XCTAssertTrue(mask.valid)
        XCTAssertEqual(model.maskSummary, "1 mask on page • 1/3 pages viewed")
    }

    func testAddMaskIgnoresTinyEmptyBusyAndInvalidDrags() async throws {
        let model = try await loaded()
        model.addMask(from: .zero, to: CGPoint(x: 2, y: 50), width: 100, height: 100)
        model.addMask(from: .zero, to: CGPoint(x: 50, y: 2), width: 100, height: 100)
        model.addMask(from: .zero, to: CGPoint(x: 50, y: 50), width: 0, height: 100)
        model.addMask(from: .zero, to: CGPoint(x: 50, y: 50), width: 100, height: 0)
        model.addMask(from: .zero, to: CGPoint(x: 50, y: 50), width: .nan, height: 100)
        model.addMask(from: .zero, to: CGPoint(x: 50, y: 50), width: .infinity, height: .infinity)
        XCTAssertTrue(model.currentMasks.isEmpty)
        model.busy = true
        model.addMask(from: .zero, to: CGPoint(x: 50, y: 50), width: 100, height: 100)
        model.busy = false
        XCTAssertTrue(model.currentMasks.isEmpty)
    }

    func testEveryMaskChangeWithdrawsTheReviewConfirmation() async throws {
        let model = try await loaded()
        await viewAll(model)
        model.show(0)
        await settle { model.busy }
        model.reviewed = true
        model.addMask(from: .zero, to: CGPoint(x: 50, y: 50), width: 100, height: 100)
        XCTAssertFalse(model.reviewed, "adding a mask requires a fresh review")
        model.reviewed = true
        model.undoLastMask()
        XCTAssertFalse(model.reviewed, "undo requires a fresh review")
        XCTAssertTrue(model.currentMasks.isEmpty)
        model.reviewed = true
        model.clearPageMasks()
        XCTAssertFalse(model.reviewed, "clear requires a fresh review")
    }

    func testUndoRemovesOnlyTheLastMaskAndEmptyUndoKeepsReview() async throws {
        let model = try await loaded()
        model.reviewed = true
        model.undoLastMask()
        XCTAssertTrue(model.reviewed, "nothing to undo, nothing changed")
        model.addMask(from: .zero, to: CGPoint(x: 10, y: 10), width: 100, height: 100)
        model.addMask(from: CGPoint(x: 20, y: 20), to: CGPoint(x: 40, y: 40), width: 100, height: 100)
        model.undoLastMask()
        XCTAssertEqual(model.currentMasks.count, 1)
        XCTAssertEqual(model.currentMasks[0].width, 0.1, accuracy: 1e-9)
        XCTAssertTrue(model.canEditMasks)
        model.clearPageMasks()
        XCTAssertFalse(model.canEditMasks)
    }

    // MARK: Loading and navigation

    func testLoadOpensDocumentShowsFirstPageAndResetsState() async throws {
        let model = try await loaded()
        XCTAssertEqual(model.pageCount, 3)
        XCTAssertEqual(model.index, 0)
        XCTAssertNotNil(model.image)
        XCTAssertEqual(model.visited, [0])
        XCTAssertEqual(model.pageLabel, "Page 1 of 3")
        model.addMask(from: .zero, to: CGPoint(x: 50, y: 50), width: 100, height: 100)
        model.reviewed = true
        model.load(try source(pages: ["Only page"]))
        XCTAssertTrue(model.busy)
        XCTAssertNil(model.image)
        XCTAssertTrue(model.masks.isEmpty, "masks belong to the previous document")
        XCTAssertFalse(model.reviewed)
        await settle { model.busy }
        XCTAssertEqual(model.pageCount, 1)
    }

    func testLoadFailureReportsErrorAndLeavesNoDocument() async throws {
        let model = MaskLabModel()
        let bad = folder.appendingPathComponent("bad.pdf")
        try Data("nope".utf8).write(to: bad)
        model.load(bad)
        await settle { model.busy }
        XCTAssertEqual(model.error, ReportError.invalidInput.errorDescription)
        XCTAssertEqual(model.pageCount, 0)
        XCTAssertNil(model.image)
        XCTAssertEqual(model.pageLabel, "No document")
        XCTAssertFalse(model.canExport)
        model.load(folder.appendingPathComponent("missing.pdf"))
        await settle { model.busy }
        XCTAssertNotNil(model.error)
    }

    func testLoadIsIgnoredWhileBusyAndCancelLeavesNoError() async throws {
        let model = MaskLabModel()
        model.busy = true
        model.load(try source())
        XCTAssertNil(model.image)
        XCTAssertEqual(model.pageCount, 0)
        model.busy = false
        model.load(try source())
        model.cancel()
        await settle { model.busy }
        XCTAssertNil(model.error)
        XCTAssertNil(model.image, "a cancelled load shows nothing")
        XCTAssertEqual(model.pageCount, 0)
    }

    func testShowNavigatesTracksVisitsAndEnforcesBounds() async throws {
        let model = try await loaded()
        XCTAssertFalse(model.canGoBack)
        XCTAssertTrue(model.canGoForward)
        model.show(1)
        XCTAssertTrue(model.busy)
        XCTAssertFalse(model.canGoForward, "navigation is disabled while a page renders")
        await settle { model.busy }
        XCTAssertEqual(model.index, 1)
        XCTAssertEqual(model.visited, [0, 1])
        XCTAssertEqual(model.pageLabel, "Page 2 of 3")
        XCTAssertTrue(model.canGoBack)
        model.show(3)
        model.show(-1)
        XCTAssertFalse(model.busy)
        XCTAssertEqual(model.index, 1)
        model.show(2)
        await settle { model.busy }
        XCTAssertFalse(model.canGoForward)
        XCTAssertEqual(model.maskSummary, "0 masks on page • 3/3 pages viewed")
    }

    func testShowIsIgnoredWhileBusyAndCancelKeepsCurrentPage() async throws {
        let model = try await loaded()
        model.busy = true
        model.show(1)
        model.busy = false
        XCTAssertEqual(model.index, 0)
        model.show(1)
        model.cancel()
        await settle { model.busy }
        XCTAssertNil(model.error)
        XCTAssertEqual(model.index, 0)
        XCTAssertEqual(model.visited, [0])
    }

    func testMasksAreKeptPerPage() async throws {
        let model = try await loaded()
        model.addMask(from: .zero, to: CGPoint(x: 50, y: 50), width: 100, height: 100)
        model.show(1)
        await settle { model.busy }
        XCTAssertTrue(model.currentMasks.isEmpty)
        model.addMask(from: .zero, to: CGPoint(x: 20, y: 20), width: 100, height: 100)
        model.show(0)
        await settle { model.busy }
        XCTAssertEqual(model.currentMasks.count, 1)
        XCTAssertEqual(model.currentMasks[0].width, 0.5, accuracy: 1e-9)
    }

    // MARK: Review gating and export

    func testReviewConfirmationRequiresEveryPageViewed() async throws {
        let model = MaskLabModel()
        XCTAssertFalse(model.canConfirmReview, "no document")
        let loadedModel = try await loaded()
        XCTAssertFalse(loadedModel.canConfirmReview, "1 of 3 pages viewed")
        await viewAll(loadedModel)
        XCTAssertTrue(loadedModel.canConfirmReview)
        loadedModel.busy = true
        XCTAssertFalse(loadedModel.canConfirmReview)
        loadedModel.busy = false
    }

    func testExportIsBlockedUntilReviewedAllViewedAndMasked() async throws {
        let model = try await loaded()
        model.addMask(from: .zero, to: CGPoint(x: 50, y: 50), width: 100, height: 100)
        XCTAssertFalse(model.canExport, "not confirmed and pages unviewed")
        model.reviewed = true
        XCTAssertFalse(model.canExport, "unviewed pages block export")
        await viewAll(model)
        model.show(0)
        await settle { model.busy }
        XCTAssertTrue(model.canExport)
        model.busy = true
        XCTAssertFalse(model.canExport)
        model.busy = false
        model.clearPageMasks()
        model.reviewed = true
        XCTAssertFalse(model.canExport, "no masks, nothing to export")
        model.masks = [:]
        XCTAssertFalse(model.canExport)
    }

    func testExportIsImageOnlyWithNoExtractableText() async throws {
        let model = try await loaded()
        await viewAll(model)
        model.show(0)
        await settle { model.busy }
        model.addMask(from: .zero, to: CGPoint(x: 100, y: 100), width: 200, height: 200)
        model.reviewed = true
        XCTAssertTrue(model.canExport)
        model.export()
        XCTAssertTrue(model.busy)
        await settle { model.busy }
        XCTAssertNil(model.error)
        XCTAssertTrue(model.exporting)
        let doc = try XCTUnwrap(PDFDocument(data: try XCTUnwrap(model.output?.data)))
        XCTAssertEqual(doc.pageCount, 3)
        for index in 0..<doc.pageCount {
            let page = try XCTUnwrap(doc.page(at: index))
            XCTAssertTrue((page.string ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                          "original text must not survive masking (page \(index + 1))")
            XCTAssertTrue(page.annotations.isEmpty)
        }
    }

    func testExportWithoutMasksFailsWithErrorAndProducesNothing() async throws {
        let model = try await loaded()
        model.export()
        await settle { model.busy }
        XCTAssertEqual(model.error, ReportError.invalidInput.errorDescription)
        XCTAssertNil(model.output)
        XCTAssertFalse(model.exporting)
    }

    func testCancelledExportProducesNothing() async throws {
        let model = try await loaded()
        model.addMask(from: .zero, to: CGPoint(x: 50, y: 50), width: 100, height: 100)
        model.export()
        model.cancel()
        await settle { model.busy }
        XCTAssertNil(model.error)
        XCTAssertNil(model.output)
        XCTAssertFalse(model.exporting)
    }

    func testSummaryPluralisation() async throws {
        let model = try await loaded()
        XCTAssertEqual(model.maskSummary, "0 masks on page • 1/3 pages viewed")
        model.addMask(from: .zero, to: CGPoint(x: 50, y: 50), width: 100, height: 100)
        model.addMask(from: .zero, to: CGPoint(x: 60, y: 60), width: 100, height: 100)
        XCTAssertEqual(model.maskSummary, "2 masks on page • 1/3 pages viewed")
    }

    // MARK: Panel outcomes and drag preview

    private struct Boom: LocalizedError { var errorDescription: String? { "Synthetic panel failure" } }

    func testImportFinishedLoadsOrReportsFailure() async throws {
        let model = MaskLabModel()
        model.importFinished(.success(try source()))
        await settle { model.busy }
        XCTAssertEqual(model.pageCount, 3)
        model.importFinished(.failure(Boom()))
        XCTAssertEqual(model.error, "Synthetic panel failure")
        XCTAssertEqual(model.pageCount, 3, "a failed pick keeps the open document")
    }

    func testExportFinishedDropsOutputAndReportsFailureOnly() {
        let model = MaskLabModel()
        model.output = ExportDocument(data: Data([1]))
        model.exportFinished(.success(folder))
        XCTAssertNil(model.output)
        XCTAssertNil(model.error)
        model.output = ExportDocument(data: Data([1]))
        model.exportFinished(.failure(Boom()))
        XCTAssertNil(model.output)
        XCTAssertEqual(model.error, "Synthetic panel failure")
    }

    func testErrorShownDismissalClearsMessage() {
        let model = MaskLabModel()
        XCTAssertFalse(model.errorShown)
        model.error = "x"
        XCTAssertTrue(model.errorShown)
        model.errorShown = false
        XCTAssertNil(model.error)
    }

    func testDragPreviewIsClampedAndSuppressedWhileBusy() {
        let model = MaskLabModel()
        XCTAssertEqual(model.dragPreview(from: CGPoint(x: -5, y: 10), to: CGPoint(x: 50, y: 500), width: 100, height: 80),
                       CGRect(x: 0, y: 10, width: 50, height: 70))
        model.busy = true
        XCTAssertNil(model.dragPreview(from: .zero, to: CGPoint(x: 5, y: 5), width: 100, height: 80))
        model.busy = false
    }
}
