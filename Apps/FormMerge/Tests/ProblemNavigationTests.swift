import XCTest
@testable import FormMerge

/// Stepping between rows with problems, and the trays visibility the View menu toggles.
@MainActor
final class ProblemNavigationTests: XCTestCase {
    // Set in setUp/tearDown, which are nonisolated in older XCTest SDKs; XCTest runs them serially with the test.
    nonisolated(unsafe) private var directory: URL!

    override func setUpWithError() throws { directory = try Fixtures.directory() }
    override func tearDownWithError() throws { try? FileManager.default.removeItem(at: directory) }

    // MARK: problemRow

    func testForwardFindsTheNextProblemRowAfterCurrent() {
        XCTAssertEqual(WorkspaceModel.problemRow(in: [2, 5, 9], from: 3, direction: .forward), 5)
    }

    func testForwardWrapsToTheFirstProblemRow() {
        XCTAssertEqual(WorkspaceModel.problemRow(in: [2, 5, 9], from: 9, direction: .forward), 2)
    }

    func testBackwardFindsThePreviousProblemRowBeforeCurrent() {
        XCTAssertEqual(WorkspaceModel.problemRow(in: [2, 5, 9], from: 7, direction: .backward), 5)
    }

    func testBackwardWrapsToTheLastProblemRow() {
        XCTAssertEqual(WorkspaceModel.problemRow(in: [2, 5, 9], from: 2, direction: .backward), 9)
    }

    func testEmptyRowsGiveNil() {
        XCTAssertNil(WorkspaceModel.problemRow(in: [], from: 1, direction: .forward))
        XCTAssertNil(WorkspaceModel.problemRow(in: [], from: 1, direction: .backward))
    }

    func testOnlyTheCurrentRowGivesNil() {
        XCTAssertNil(WorkspaceModel.problemRow(in: [4], from: 4, direction: .forward))
        XCTAssertNil(WorkspaceModel.problemRow(in: [4], from: 4, direction: .backward))
    }

    func testCurrentRowThatIsAProblemMovesToTheFollowingOne() {
        XCTAssertEqual(WorkspaceModel.problemRow(in: [2, 5, 9], from: 5, direction: .forward), 9)
        XCTAssertEqual(WorkspaceModel.problemRow(in: [2, 5, 9], from: 5, direction: .backward), 2)
    }

    func testUnsortedRowsAreSortedBeforeStepping() {
        XCTAssertEqual(WorkspaceModel.problemRow(in: [9, 2, 5], from: 3, direction: .forward), 5)
        XCTAssertEqual(WorkspaceModel.problemRow(in: [9, 2, 5], from: 3, direction: .backward), 2)
        XCTAssertEqual(WorkspaceModel.problemRow(in: [9, 2, 5], from: 1, direction: .backward), 9)
    }

    // MARK: Model

    func testTraysAreShownByDefaultAndToggle() {
        let model = WorkspaceModel()
        XCTAssertTrue(model.showsTrays)
        model.showsTrays.toggle()
        XCTAssertFalse(model.showsTrays)
        model.showsTrays.toggle()
        XCTAssertTrue(model.showsTrays)
    }

    func testAFreshModelHasNoProblemRowsAndStepsNowhere() {
        let model = WorkspaceModel()
        XCTAssertFalse(model.hasProblemRows)
        model.showNextProblemRow()
        model.showPreviousProblemRow()
        XCTAssertEqual(model.previewRow, 1)
    }

    func testNextProblemRowMovesThePreviewToTheFirstProblemRowFromRowOne() async throws {
        let model = try await loadedModel(in: directory)
        // Row 3 is the only row with a problem in the fixture CSV.
        XCTAssertTrue(model.hasProblemRows)
        XCTAssertEqual(model.report?.rowsWithErrors, [3])
        model.showNextProblemRow()
        XCTAssertEqual(model.previewRow, 3)
    }

    func testPreviousProblemRowWrapsBackToTheOnlyProblemRow() async throws {
        let model = try await loadedModel(in: directory)
        model.showPreviousProblemRow()
        XCTAssertEqual(model.previewRow, 3)
    }
}
