import Foundation
import FoundryUI
import XCTest
@testable import FoundryCore
@testable import PhotoTidy

@MainActor
final class DuplicateReviewModelTests: XCTestCase {
    private func makeModel(mover: FxTrashMover = FxTrashMover()) -> DuplicateReviewModel {
        DuplicateReviewModel(coordinator: FxInlineCoordinator(), mover: mover)
    }

    private func waitForIdle(_ model: DuplicateReviewModel) async {
        let end = Date().addingTimeInterval(10)
        while (model.job.busy || model.cleanupJob.busy), Date() < end { try? await Task.sleep(for: .milliseconds(5)) }
    }

    private func scanned(_ model: DuplicateReviewModel, root: URL) async throws -> [DuplicateGroup] {
        model.startScan(root)
        await waitForIdle(model)
        return try XCTUnwrap(model.job.result)
    }

    func testStartsEmptyAndReadyToScan() {
        let model = makeModel()

        XCTAssertEqual(model.subtitle, "Choose a folder of images")
        XCTAssertFalse(model.scanDisabled)
        XCTAssertFalse(model.trashDisabled)
        XCTAssertFalse(model.showsCleanupStatus)
        XCTAssertNil(model.job.result)
        XCTAssertNil(model.selectedGroup(in: []))
    }

    func testScanFindsExactDuplicatesAndNamesTheFolder() async throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        try fixturePNG(left: 0.9, right: 0.1).write(to: fixture.root.appendingPathComponent("unique.png"))
        let model = makeModel()
        model.selection = "stale"

        model.startScan(fixture.root)
        XCTAssertTrue(model.job.busy)
        XCTAssertEqual(model.job.status, "Comparing image sizes and SHA-256 hashes…")
        XCTAssertTrue(model.scanDisabled)
        XCTAssertTrue(model.trashDisabled)
        await waitForIdle(model)

        let groups = try XCTUnwrap(model.job.result)
        XCTAssertEqual(groups.count, 1)
        XCTAssertEqual(groups.first?.files.map(\.url.lastPathComponent), ["a.png", "b.png"])
        XCTAssertEqual(model.subtitle, fixture.root.lastPathComponent)
        XCTAssertEqual(model.scannedFolder, fixture.root)
        XCTAssertNil(model.selection, "A new scan drops the old selection.")
        XCTAssertFalse(model.scanDisabled)
    }

    func testScanOfAFolderWithoutDuplicatesPublishesAnEmptyResult() async throws {
        let root = try makeFixtureFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        try fixturePNG(left: 0.9, right: 0.1).write(to: root.appendingPathComponent("only.png"))
        let model = makeModel()

        let groups = try await scanned(model, root: root)

        XCTAssertTrue(groups.isEmpty)
        XCTAssertNil(model.job.error)
    }

    func testScanFailureIsShownAndLeavesNoResult() async throws {
        let root = try makeFixtureFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appendingPathComponent("not-a-folder.png")
        try fixturePNG().write(to: file)
        let model = makeModel()

        model.startScan(file)
        await waitForIdle(model)

        XCTAssertNil(model.job.result)
        XCTAssertEqual(model.job.error, "Choose a real folder, not a symbolic link.")
        XCTAssertEqual(model.job.status, "Could not complete this job.")
    }

    func testSelectedGroupFollowsTheSelectionIdentifier() async throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let model = makeModel()
        let groups = try await scanned(model, root: fixture.root)

        XCTAssertNil(model.selectedGroup(in: groups))
        model.selection = groups[0].id
        XCTAssertEqual(model.selectedGroup(in: groups)?.id, groups[0].id)
        model.selection = "unknown"
        XCTAssertNil(model.selectedGroup(in: groups))
    }

    // MARK: Trash flow

    func testRequestTrashStagesACandidateButMovesNothing() async throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()
        let model = makeModel(mover: mover)
        let groups = try await scanned(model, root: fixture.root)

        model.requestTrash(of: groups[0].files[0], in: groups[0])

        let pending = try XCTUnwrap(model.pendingCleanup)
        XCTAssertEqual(pending.file.url, groups[0].files[0].url)
        XCTAssertEqual(pending.groupID, groups[0].id)
        XCTAssertEqual(pending.groupFiles.map(\.url), groups[0].files.map(\.url))
        XCTAssertEqual(pending.accessRoot, fixture.root)
        XCTAssertTrue(model.scanDisabled, "Scanning is blocked while a confirmation is open.")
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertEqual(PhotoTidyText.trashDialogTitle(fileName: pending.file.url.lastPathComponent),
                       "Move a.png to Finder Trash?")
    }

    func testRequestTrashBeforeAnyScanStagesNothing() throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let model = makeModel()

        model.requestTrash(of: fixture.first, in: fixture.group)

        XCTAssertNil(model.pendingCleanup)
    }

    func testCancellingTheConfirmationLeavesEveryFileInPlace() async throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()
        let model = makeModel(mover: mover)
        let groups = try await scanned(model, root: fixture.root)
        model.requestTrash(of: groups[0].files[0], in: groups[0])

        model.cancelTrash()
        model.confirmTrash()

        XCTAssertNil(model.pendingCleanup)
        XCTAssertNil(model.cleanupJob.result)
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertFalse(model.cleanupJob.busy)
    }

    func testConfirmedTrashRechecksMovesOnlyTheChosenFileAndInvalidatesTheScan() async throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()
        let model = makeModel(mover: mover)
        let groups = try await scanned(model, root: fixture.root)
        model.selection = groups[0].id
        model.requestTrash(of: groups[0].files[1], in: groups[0])

        model.confirmTrash()
        XCTAssertNil(model.pendingCleanup)
        XCTAssertTrue(model.cleanupJob.busy)
        XCTAssertTrue(model.showsCleanupStatus)
        XCTAssertEqual(model.cleanupJob.status, "Rechecking the chosen image before moving it to Trash…")
        await waitForIdle(model)

        XCTAssertEqual(model.cleanupJob.result, PhotoTidyTrashResult(fileName: "b.png"))
        XCTAssertEqual(mover.movedURLs, [groups[0].files[1].url.standardizedFileURL])
        XCTAssertTrue(model.showsCleanupStatus)
        XCTAssertEqual(PhotoTidyText.trashedMessage(for: try XCTUnwrap(model.cleanupJob.result)),
                       "b.png moved to Finder Trash. Restore it there before emptying the Trash.")

        model.cleanupResultChanged(model.cleanupJob.result?.fileName)
        XCTAssertNil(model.selection)
        XCTAssertNil(model.job.result, "The scanned groups are stale after a move.")
    }

    func testTrashThatFailsRecheckShowsTheReasonAndMovesNothing() async throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()
        let model = makeModel(mover: mover)
        let groups = try await scanned(model, root: fixture.root)
        try Data(repeating: 9, count: 50).write(to: groups[0].files[0].url)
        model.requestTrash(of: groups[0].files[1], in: groups[0])

        model.confirmTrash()
        await waitForIdle(model)

        XCTAssertNil(model.cleanupJob.result)
        XCTAssertEqual(model.cleanupJob.error, PhotoTidyCleanupError.changedSinceScan.errorDescription)
        XCTAssertTrue(model.showsCleanupStatus)
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertNotNil(model.job.result, "A failed move keeps the scan results.")
    }

    func testConfirmWithNothingStagedDoesNothing() {
        let mover = FxTrashMover()
        let model = makeModel(mover: mover)

        model.confirmTrash()

        XCTAssertFalse(model.cleanupJob.busy)
        XCTAssertEqual(mover.movedURLs, [])
    }

    func testCleanupResultChangeWithoutAResultKeepsTheScan() async throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let model = makeModel()
        _ = try await scanned(model, root: fixture.root)
        model.selection = "keep"

        model.cleanupResultChanged(nil)

        XCTAssertEqual(model.selection, "keep")
        XCTAssertNotNil(model.job.result)
    }

    func testNewScanClearsAPreviousCleanupResultAndPendingConfirmation() async throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let model = makeModel()
        var groups = try await scanned(model, root: fixture.root)
        model.requestTrash(of: groups[0].files[1], in: groups[0])
        model.confirmTrash()
        await waitForIdle(model)
        XCTAssertNotNil(model.cleanupJob.result)
        model.requestTrash(of: groups[0].files[0], in: groups[0])

        groups = try await scanned(model, root: fixture.root)

        XCTAssertNil(model.pendingCleanup)
        XCTAssertNil(model.cleanupJob.result)
        XCTAssertFalse(model.showsCleanupStatus)
        XCTAssertFalse(groups.isEmpty)
    }

    func testDisappearingDropsTheConfirmationAndCancelsRunningWork() async throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let model = makeModel()
        let groups = try await scanned(model, root: fixture.root)
        model.requestTrash(of: groups[0].files[0], in: groups[0])

        model.disappear()
        XCTAssertNil(model.pendingCleanup)

        model.startScan(fixture.root)
        model.disappear()
        XCTAssertEqual(model.job.status, "Cancellation requested…")
        await waitForIdle(model)
        XCTAssertNil(model.job.result, "A cancelled scan must not publish a stale result.")
    }

    func testDefaultModelUsesTheSystemCleanupImplementations() {
        let model = DuplicateReviewModel()

        XCTAssertNil(model.pendingCleanup)
        XCTAssertEqual(model.subtitle, "Choose a folder of images")
    }

    func testSummaryTextsUseExactWording() throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        XCTAssertEqual(PhotoTidyText.trashDialogTitle(fileName: nil), "Move this file to Finder Trash?")
        let expected = fixture.group.duplicateBytes.formatted(.byteCount(style: .file))
        XCTAssertEqual(PhotoTidyText.redundantBytesSummary([fixture.group, fixture.group]),
                       "Estimated redundant logical bytes: \(Int64(2 * fixture.group.duplicateBytes).formatted(.byteCount(style: .file)))")
        XCTAssertEqual(PhotoTidyText.redundantBytesSummary([fixture.group]), "Estimated redundant logical bytes: \(expected)")
        XCTAssertEqual(PhotoTidyText.redundantBytesSummary([]), "Estimated redundant logical bytes: \(Int64(0).formatted(.byteCount(style: .file)))")
    }
}

@MainActor
final class SimilarReviewModelTests: XCTestCase {
    private func waitForIdle(_ model: SimilarReviewModel) async {
        let end = Date().addingTimeInterval(10)
        while model.job.busy, Date() < end { try? await Task.sleep(for: .milliseconds(5)) }
    }

    private func similarFolder() throws -> URL {
        let root = try makeFixtureFolder("PhotoTidy-Similar")
        try fixturePNG(left: 0.3, right: 0.3).write(to: root.appendingPathComponent("flat-1.png"))
        try fixturePNG(left: 0.3, right: 0.3, size: 24).write(to: root.appendingPathComponent("flat-2.png"))
        try fixturePNG(left: 1, right: 0).write(to: root.appendingPathComponent("ramp.png"))
        try Data("not an image".utf8).write(to: root.appendingPathComponent("notes.txt"))
        return root
    }

    func testStartsIdleWithTheNormalThreshold() {
        let model = SimilarReviewModel()

        XCTAssertEqual(model.threshold, 6)
        XCTAssertFalse(model.scanDisabled)
        XCTAssertNil(model.job.result)
    }

    func testScanPairsLookalikesSkipsNonImagesAndReportsTheCounts() async throws {
        let root = try similarFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let model = SimilarReviewModel()
        model.selected = "stale"

        model.startScan(root)
        XCTAssertTrue(model.scanDisabled)
        XCTAssertEqual(model.job.status, "Comparing bounded visual fingerprints…")
        XCTAssertNil(model.selected)
        await waitForIdle(model)

        let scan = try XCTUnwrap(model.job.result)
        XCTAssertEqual(scan.examined, 3)
        XCTAssertEqual(scan.skipped, 1)
        XCTAssertEqual(scan.pairs.count, 1)
        XCTAssertEqual(scan.pairs[0].first.file.url.lastPathComponent, "flat-1.png")
        XCTAssertEqual(scan.pairs[0].second.file.url.lastPathComponent, "flat-2.png")
        XCTAssertEqual(scan.pairs[0].distance, 0)
        XCTAssertEqual(PhotoTidyText.similarSummary(scan), "3 examined · 1 skipped · 1 candidate pairs")
    }

    func testSelectedPairFollowsTheSelectionIdentifier() async throws {
        let root = try similarFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let model = SimilarReviewModel()
        model.startScan(root)
        await waitForIdle(model)
        let scan = try XCTUnwrap(model.job.result)

        XCTAssertNil(model.selectedPair(in: scan))
        model.selected = scan.pairs[0].id
        XCTAssertEqual(model.selectedPair(in: scan)?.id, scan.pairs[0].id)
        model.selected = "unknown"
        XCTAssertNil(model.selectedPair(in: scan))
    }

    func testBroadSensitivityAdmitsLooserMatchesThanStrict() async throws {
        let root = try similarFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let model = SimilarReviewModel()

        model.threshold = 3
        model.startScan(root)
        await waitForIdle(model)
        let strict = try XCTUnwrap(model.job.result).pairs.count

        model.thresholdChanged()
        model.threshold = 10
        model.startScan(root)
        await waitForIdle(model)
        let broad = try XCTUnwrap(model.job.result).pairs.count

        XCTAssertGreaterThanOrEqual(broad, strict)
        XCTAssertEqual(strict, 1)
    }

    func testChangingSensitivityDiscardsOldResultsAndSelection() async throws {
        let root = try similarFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let model = SimilarReviewModel()
        model.startScan(root)
        await waitForIdle(model)
        model.selected = "something"

        model.thresholdChanged()

        XCTAssertNil(model.job.result)
        XCTAssertNil(model.selected)
        XCTAssertEqual(model.job.status, "")
    }

    func testUnsupportedThresholdIsReportedAsAnError() async throws {
        let root = try similarFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let model = SimilarReviewModel()
        model.threshold = 13

        model.startScan(root)
        await waitForIdle(model)

        XCTAssertNil(model.job.result)
        XCTAssertEqual(model.job.error, "Unsupported similarity threshold.")
    }

    func testDisappearingCancelsARunningScan() async throws {
        let root = try similarFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let model = SimilarReviewModel()
        model.startScan(root)

        model.disappear()
        await waitForIdle(model)

        XCTAssertNil(model.job.result)
        XCTAssertFalse(model.job.busy)
    }

    func testSummaryMentionsOmittedMatchesWhenTheScanWasTruncated() throws {
        let truncated = VisualScan(pairs: [], examined: 4, skipped: 0, truncated: true)
        XCTAssertEqual(PhotoTidyText.similarSummary(truncated),
                       "4 examined · 0 skipped · 0 candidate pairs · more matches omitted")
    }
}
