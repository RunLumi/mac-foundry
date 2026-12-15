import XCTest
@testable import LegalBinder

/// Keyboard review: the current-page finding, toggle, and review-and-advance. Synthetic PDFs only.
@MainActor
final class ReviewKeyboardTests: XCTestCase {
    private var folder = URL(fileURLWithPath: "/")

    override func setUp() async throws { folder = try makeFolder() }

    /// Alpha p2 (identifier), Beta p1 (identifier), Beta p2 (no text layer): findings in that order.
    private func threeFindingModel() async throws -> BinderModel {
        let model = BinderModel()
        model.add([
            try Fixtures.write(["Clean page", "Ref \(Fixtures.ssn) filed"], named: "Alpha.pdf", in: folder),
            try Fixtures.write(["Ref \(Fixtures.ssn) filed", nil], named: "Beta.pdf", in: folder),
        ])
        model.scan()
        await settle { model.busy }
        XCTAssertNil(model.error)
        XCTAssertEqual(model.findings.count, 3)
        return model
    }

    func testCurrentFindingIsNilBeforeScanning() throws {
        let model = BinderModel()
        model.add([try Fixtures.write(["Ref \(Fixtures.ssn)"], named: "A.pdf", in: folder)])
        model.selection = model.exhibits[0].id
        model.focusedPage = 0
        XCTAssertNil(model.currentFinding)
    }

    func testCurrentFindingIsNilOnPageWithoutFinding() async throws {
        let model = try await threeFindingModel()
        model.selection = model.exhibits[0].id
        model.focusedPage = 0
        XCTAssertNil(model.currentFinding, "Alpha page 1 is clean")
    }

    func testCurrentFindingFollowsJump() async throws {
        let model = try await threeFindingModel()
        model.jump(to: model.findings[1])
        XCTAssertEqual(model.currentFinding, model.findings[1])
        model.jump(to: model.findings[2])
        XCTAssertEqual(model.currentFinding, model.findings[2])
    }

    func testToggleCurrentReviewedFlipsOnlyThatFinding() async throws {
        let model = try await threeFindingModel()
        model.jump(to: model.findings[1])
        model.toggleCurrentReviewed()
        XCTAssertEqual(model.reviewed, [model.findings[1].id])
        model.toggleCurrentReviewed()
        XCTAssertTrue(model.reviewed.isEmpty)
    }

    func testToggleCurrentReviewedDoesNothingWithoutCurrentFinding() async throws {
        let model = try await threeFindingModel()
        model.selection = model.exhibits[0].id
        model.focusedPage = 0
        model.toggleCurrentReviewed()
        XCTAssertTrue(model.reviewed.isEmpty)
    }

    func testReviewAdvancesToNextOpenFinding() async throws {
        let model = try await threeFindingModel()
        model.jump(to: model.findings[0])
        model.reviewCurrentAndAdvance()
        XCTAssertEqual(model.reviewed, [model.findings[0].id])
        XCTAssertEqual(model.selection, model.exhibits[1].id)
        XCTAssertEqual(model.focusedPage, 0)
        XCTAssertEqual(model.currentFinding, model.findings[1])
    }

    func testReviewOnLastOpenFindingWrapsToEarlierOpenOne() async throws {
        let model = try await threeFindingModel()
        model.jump(to: model.findings[2])
        model.reviewCurrentAndAdvance()
        XCTAssertTrue(model.reviewed.contains(model.findings[2].id))
        XCTAssertEqual(model.selection, model.exhibits[0].id, "wraps to the first open finding")
        XCTAssertEqual(model.focusedPage, 1)
        XCTAssertEqual(model.openFindings, 2)
    }

    func testReviewOfFinalOpenFindingStaysPut() async throws {
        let model = try await threeFindingModel()
        model.toggleReviewed(model.findings[0])
        model.toggleReviewed(model.findings[1])
        model.jump(to: model.findings[2])
        model.reviewCurrentAndAdvance()
        XCTAssertEqual(model.openFindings, 0)
        XCTAssertEqual(model.selection, model.exhibits[1].id, "stays on the last finding")
        XCTAssertEqual(model.focusedPage, 1)
    }

    func testReviewNeverUnmarksAFinding() async throws {
        let model = try await threeFindingModel()
        model.jump(to: model.findings[0])
        model.reviewCurrentAndAdvance()
        model.selection = model.exhibits[0].id
        model.focusedPage = 1
        model.reviewCurrentAndAdvance()
        XCTAssertTrue(model.reviewed.contains(model.findings[0].id), "review is one-way")
    }

    func testReviewDoesNothingWithoutCurrentFinding() async throws {
        let model = try await threeFindingModel()
        model.selection = model.exhibits[0].id
        model.focusedPage = 0
        model.reviewCurrentAndAdvance()
        XCTAssertTrue(model.reviewed.isEmpty)
        XCTAssertEqual(model.selection, model.exhibits[0].id)
        XCTAssertEqual(model.focusedPage, 0)
    }

    func testKeyboardReviewIsBlockedWhileBusy() async throws {
        let model = try await threeFindingModel()
        model.jump(to: model.findings[0])
        model.busy = true
        model.toggleCurrentReviewed()
        model.reviewCurrentAndAdvance()
        XCTAssertTrue(model.reviewed.isEmpty)
        XCTAssertEqual(model.selection, model.exhibits[0].id)
        XCTAssertEqual(model.focusedPage, 1)
        model.busy = false
    }
}
