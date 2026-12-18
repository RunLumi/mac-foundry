import PDFKit
import XCTest
@testable import LegalBinder

/// Find-in-exhibit: pure hit stepping and summaries, plus document search over synthetic PDFs.
@MainActor
final class CanvasSearchTests: XCTestCase {
    private func document(_ pages: [String?]) throws -> PDFDocument {
        try XCTUnwrap(PDFDocument(data: Fixtures.pdf(pages)))
    }

    // MARK: Stepping

    func testStepForwardWrapsToFirstHit() {
        var search = CanvasSearch(query: "beta", hitPages: [0, 2, 4], current: 2)
        search.step(1)
        XCTAssertEqual(search.current, 0)
        XCTAssertEqual(search.currentPage, 0)
    }

    func testStepBackwardWrapsToLastHit() {
        var search = CanvasSearch(query: "beta", hitPages: [0, 2, 4], current: 0)
        search.step(-1)
        XCTAssertEqual(search.current, 2)
        XCTAssertEqual(search.currentPage, 4)
    }

    func testStepMovesOneHitAtATimeInBothDirections() {
        var search = CanvasSearch(query: "beta", hitPages: [0, 2, 4], current: 0)
        search.step(1)
        XCTAssertEqual(search.current, 1)
        search.step(1)
        XCTAssertEqual(search.current, 2)
        search.step(-1)
        XCTAssertEqual(search.current, 1)
    }

    func testStepFromNoCurrentHitGoesToFirstOnForwardAndLastOnBackward() {
        var forward = CanvasSearch(query: "beta", hitPages: [0, 2, 4], current: nil)
        forward.step(1)
        XCTAssertEqual(forward.current, 0)

        var backward = CanvasSearch(query: "beta", hitPages: [0, 2, 4], current: nil)
        backward.step(-1)
        XCTAssertEqual(backward.current, 2)
    }

    func testStepWithNoHitsIsANoOp() {
        var search = CanvasSearch(query: "missing", hitPages: [], current: nil)
        search.step(1)
        XCTAssertNil(search.current)
        search.step(-1)
        XCTAssertNil(search.current)
        XCTAssertNil(search.currentPage)
    }

    // MARK: Summary

    func testSummaryIsEmptyForBlankQuery() {
        XCTAssertEqual(CanvasSearch(query: "   ", hitPages: [], current: nil).summary, "")
        XCTAssertEqual(CanvasSearch(query: "", hitPages: [0], current: 0).summary, "")
    }

    func testSummaryReportsNoMatches() {
        XCTAssertEqual(CanvasSearch(query: "zebra", hitPages: [], current: nil).summary, "No matches")
    }

    func testSummaryReportsPositionAndOneBasedPage() {
        let search = CanvasSearch(query: "beta", hitPages: [0, 4, 4], current: 1)
        XCTAssertEqual(search.summary, "2 of 3 · page 5")
    }

    func testSummaryWithHitsButNoCurrentHitCountsMatches() {
        XCTAssertEqual(CanvasSearch(query: "beta", hitPages: [0, 4], current: nil).summary, "2 matches")
    }

    // MARK: Document search

    func testHitPagesFindsWordOnEachPageCaseInsensitively() throws {
        let doc = try document(["Alpha beta", nil, "BETA gamma", "Delta", "more Beta here"])
        XCTAssertEqual(CanvasSearch.hitPages(in: doc, query: "beta"), [0, 2, 4])
    }

    func testHitPagesOneEntryPerHitOnTheSamePage() throws {
        let doc = try document(["beta and beta again", "none"])
        XCTAssertEqual(CanvasSearch.hitPages(in: doc, query: "beta"), [0, 0])
    }

    func testHitPagesIgnoresDiacritics() throws {
        let doc = try document(["Café menu"])
        XCTAssertEqual(CanvasSearch.hitPages(in: doc, query: "cafe"), [0])
    }

    func testMissingWordReturnsNoHits() throws {
        let doc = try document(["Alpha", "Beta"])
        XCTAssertEqual(CanvasSearch.hitPages(in: doc, query: "zebra"), [])
    }

    func testBlankQueryReturnsNoHits() throws {
        let doc = try document(["Alpha"])
        XCTAssertEqual(CanvasSearch.hitPages(in: doc, query: "  "), [])
    }

    // MARK: Controller

    func testSubmitSearchesThenReturnAgainStepsToNextHit() throws {
        let doc = try document(["beta", "x", "beta"])
        let find = CanvasFindController()
        find.draft = "beta"
        find.submit(document: doc)
        XCTAssertEqual(find.search.hitPages, [0, 2])
        XCTAssertEqual(find.search.current, 0)
        XCTAssertEqual(find.hits.count, 2)

        let revision = find.revision
        find.submit(document: doc)
        XCTAssertEqual(find.search.current, 1)
        XCTAssertEqual(find.search.currentPage, 2)
        XCTAssertGreaterThan(find.revision, revision)
    }

    func testChangedQueryRunsANewSearch() throws {
        let doc = try document(["beta", "gamma"])
        let find = CanvasFindController()
        find.draft = "beta"
        find.submit(document: doc)
        find.draft = "gamma"
        find.submit(document: doc)
        XCTAssertEqual(find.search.query, "gamma")
        XCTAssertEqual(find.search.hitPages, [1])
        XCTAssertEqual(find.search.current, 0)
    }

    func testCloseClearsResultsAndHighlights() throws {
        let doc = try document(["beta"])
        let find = CanvasFindController()
        find.open()
        XCTAssertTrue(find.isOpen)
        find.draft = "beta"
        find.submit(document: doc)
        find.close()
        XCTAssertFalse(find.isOpen)
        XCTAssertTrue(find.hits.isEmpty)
        XCTAssertEqual(find.search, CanvasSearch())
        XCTAssertEqual(find.draft, "beta", "the draft is kept for the next time the bar opens")
    }

    func testOpenRequestsFieldFocus() {
        let find = CanvasFindController()
        let before = find.focusRequests
        find.open()
        XCTAssertGreaterThan(find.focusRequests, before)
    }

    func testSubmitWithoutDocumentClearsResults() {
        let find = CanvasFindController()
        find.draft = "beta"
        find.submit(document: nil)
        XCTAssertEqual(find.search, CanvasSearch())
        XCTAssertTrue(find.hits.isEmpty)
    }

    func testStepWithoutHitsDoesNotBumpRevision() {
        let find = CanvasFindController()
        let before = find.revision
        find.next()
        find.previous()
        XCTAssertEqual(find.revision, before)
    }

    // MARK: Shared document

    /// The canvas shows and searches the same instance, so the selections it highlights belong to that view.
    func testDocumentIsLoadedOncePerExhibitAndHitsBelongToIt() throws {
        let folder = try Fixtures.folder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let first = try Fixtures.write(["alpha", "beta alpha"], named: "One.pdf", in: folder)
        let second = try Fixtures.write(["gamma"], named: "Two.pdf", in: folder)
        let find = CanvasFindController()
        let shown = try XCTUnwrap(find.document(for: first))
        XCTAssertTrue(find.document(for: first) === shown)
        find.draft = "alpha"
        find.submit(document: find.document(for: first))
        XCTAssertEqual(find.hits.count, 2)
        XCTAssertTrue(find.hits.allSatisfy { $0.pages.first?.document === shown })
        XCTAssertFalse(find.document(for: second) === shown)
        XCTAssertNil(find.document(for: folder.appendingPathComponent("Missing.pdf")))
    }
}
