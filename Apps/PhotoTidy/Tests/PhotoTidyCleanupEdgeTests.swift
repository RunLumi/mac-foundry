import CoreGraphics
import Foundation
import XCTest
@testable import FoundryCore
@testable import PhotoTidy

final class PhotoTidyCleanupEdgeTests: XCTestCase {
    func testEveryErrorHasAnActionableMessage() {
        XCTAssertEqual(PhotoTidyCleanupError.notAnExactDuplicateGroup.errorDescription,
                       "Move to Trash is available only for a file in a group of exact matches.")
        XCTAssertEqual(PhotoTidyCleanupError.unsupportedFile.errorDescription,
                       "The selected item is no longer a regular image inside the scanned folder.")
        XCTAssertEqual(PhotoTidyCleanupError.changedSinceScan.errorDescription,
                       "A file in this exact-duplicate group changed after the scan. Scan the folder again before moving it.")
        XCTAssertEqual(PhotoTidyCleanupError.couldNotVerify.errorDescription,
                       "PhotoTidy could not verify this image before moving it.")
    }

    // MARK: Group identity

    func testMalformedGroupIdentifiersAreRejectedBeforeAnythingMoves() throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()

        for badID in ["abc", String(repeating: "g", count: 64), String(repeating: "a", count: 65), ""] {
            assertCleanupError(.notAnExactDuplicateGroup) { try fixture.trash(groupID: badID, mover: mover) }
        }
        XCTAssertEqual(mover.movedURLs, [])
    }

    func testUppercaseHexGroupIdentifierIsAcceptedWhenItMatchesTheBytes() throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()

        let result = try fixture.trash(groupID: fixture.group.id.uppercased(), mover: mover)

        XCTAssertEqual(result?.fileName, fixture.first.url.lastPathComponent)
        XCTAssertEqual(mover.movedURLs, [fixture.first.url.standardizedFileURL])
    }

    func testWrongHashInAWellFormedIdentifierIsTreatedAsChanged() throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()

        assertCleanupError(.changedSinceScan) {
            try fixture.trash(groupID: String(repeating: "0", count: 64), mover: mover)
        }
        XCTAssertEqual(mover.movedURLs, [])
    }

    func testFileThatIsNotAMemberOfTheGroupIsRejected() throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()
        let stranger = ScannedFile(url: fixture.root.appendingPathComponent("stranger.png"), bytes: fixture.first.bytes)
        let wrongSize = ScannedFile(url: fixture.first.url, bytes: fixture.first.bytes + 1)

        assertCleanupError(.notAnExactDuplicateGroup) { try fixture.trash(stranger, mover: mover) }
        assertCleanupError(.notAnExactDuplicateGroup) { try fixture.trash(wrongSize, mover: mover) }
        XCTAssertEqual(mover.movedURLs, [])
    }

    // MARK: Unsupported inputs

    func testNonFileURLsAndOutOfRangeSizesAreUnsupported() throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()
        let remote = ScannedFile(url: URL(string: "https://example.com/a.png")!, bytes: fixture.first.bytes)
        assertCleanupError(.unsupportedFile) {
            try fixture.trash(remote, files: [remote, fixture.second], mover: mover)
        }
        assertCleanupError(.unsupportedFile) {
            try fixture.trash(root: URL(string: "https://example.com/folder")!, mover: mover)
        }
        let negative = ScannedFile(url: fixture.first.url, bytes: -1)
        assertCleanupError(.unsupportedFile) {
            try fixture.trash(negative, files: [negative, fixture.second], mover: mover)
        }
        let huge = ScannedFile(url: fixture.first.url, bytes: 256 * 1024 * 1024 + 1)
        assertCleanupError(.unsupportedFile) {
            try fixture.trash(huge, files: [huge, fixture.second], mover: mover)
        }
        XCTAssertEqual(mover.movedURLs, [])
    }

    func testSiblingWithADifferentSizeCannotVouchForTheCandidate() throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()
        let resized = ScannedFile(url: fixture.second.url, bytes: fixture.second.bytes + 10)

        assertCleanupError(.changedSinceScan) {
            try fixture.trash(files: [fixture.first, resized], mover: mover)
        }
        XCTAssertEqual(mover.movedURLs, [])
    }

    func testSiblingThatIsNotAnImageCannotVouchForTheCandidate() throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()
        let text = fixture.root.appendingPathComponent("notes.txt")
        try Data(repeating: 0x41, count: Int(fixture.first.bytes)).write(to: text)
        let impostor = ScannedFile(url: text, bytes: fixture.first.bytes)

        assertCleanupError(.changedSinceScan) {
            try fixture.trash(files: [fixture.first, impostor], mover: mover)
        }
        XCTAssertEqual(mover.movedURLs, [])
    }

    func testRecheckedSiblingThatTurnsOutNotToBeAnImageIsUnsupported() throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()
        let plain = Data(repeating: 0x42, count: Int(fixture.first.bytes))
        let one = fixture.root.appendingPathComponent("one.txt")
        let two = fixture.root.appendingPathComponent("two.txt")
        try plain.write(to: one)
        try plain.write(to: two)

        assertCleanupError(.unsupportedFile) {
            try fixture.trash(
                groupID: sha256Hex(plain),
                coordinator: FxRedirectingCoordinator(selected: one, sibling: two),
                mover: mover)
        }
        XCTAssertEqual(mover.movedURLs, [])
    }

    func testCandidateWithADifferentSizeThanScannedIsRejected() throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()
        try Data(repeating: 1, count: Int(fixture.first.bytes) + 5).write(to: fixture.first.url)

        assertCleanupError(.changedSinceScan) { try fixture.trash(mover: mover) }
        XCTAssertEqual(mover.movedURLs, [])
    }

    func testAccessRootMustBeARealDirectoryNotAFileOrSymlink() throws {
        let fixture = try FxDuplicateFixture.make()
        let linkParent = try makeFixtureFolder("PhotoTidy-Link")
        defer {
            try? FileManager.default.removeItem(at: fixture.root)
            try? FileManager.default.removeItem(at: linkParent)
        }
        let mover = FxTrashMover()
        let link = linkParent.appendingPathComponent("root-link")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: fixture.root)

        assertCleanupError(.unsupportedFile) { try fixture.trash(root: fixture.first.url, mover: mover) }
        assertCleanupError(.unsupportedFile) { try fixture.trash(root: link, mover: mover) }
        XCTAssertEqual(mover.movedURLs, [])
    }

    func testCoordinatedURLOutsideTheSelectedFolderIsRejected() throws {
        let fixture = try FxDuplicateFixture.make()
        let outside = try makeFixtureFolder("PhotoTidy-Outside")
        defer {
            try? FileManager.default.removeItem(at: fixture.root)
            try? FileManager.default.removeItem(at: outside)
        }
        let mover = FxTrashMover()
        let elsewhere = outside.appendingPathComponent("a.png")
        try fixture.bytes.write(to: elsewhere)

        assertCleanupError(.unsupportedFile) {
            try fixture.trash(
                coordinator: FxRedirectingCoordinator(selected: elsewhere, sibling: fixture.second.url),
                mover: mover)
        }
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertTrue(FileManager.default.fileExists(atPath: elsewhere.path))
    }

    // MARK: Coordination, cancellation, mover

    func testCoordinatorThatNeverRunsTheOperationReportsCouldNotVerify() throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()

        assertCleanupError(.couldNotVerify) {
            try fixture.trash(coordinator: FxSilentCoordinator(), mover: mover)
        }
        XCTAssertEqual(mover.movedURLs, [])
    }

    func testCancelledTaskNeverReachesTheTrashMover() async throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()

        let (gate, release) = AsyncStream<Void>.makeStream()
        let task = Task { () -> Result<PhotoTidyTrashResult?, Error> in
            for await _ in gate { break }
            return Result { try fixture.trash(mover: mover) }
        }
        task.cancel()
        release.yield()
        let outcome = await task.value

        guard case .failure(let error) = outcome else { return XCTFail("A cancelled move must not succeed.") }
        XCTAssertTrue(error is CancellationError)
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertTrue(FileManager.default.fileExists(atPath: fixture.first.url.path))
    }

    func testMoverFailureIsPropagatedAndNothingIsReported() throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()
        mover.failure = FxFailure(message: "Trash is full")

        XCTAssertThrowsError(try fixture.trash(mover: mover)) { error in
            XCTAssertEqual(error.localizedDescription, "Trash is full")
        }
        XCTAssertEqual(try Data(contentsOf: fixture.first.url), fixture.bytes)
    }

    func testSystemTrashMoverReportsAMissingFileWithoutTouchingAnythingElse() throws {
        let root = try makeFixtureFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let bystander = root.appendingPathComponent("bystander.png")
        try fixturePNG().write(to: bystander)

        XCTAssertThrowsError(try SystemPhotoTidyTrashMover().moveToTrash(root.appendingPathComponent("missing.png")))
        XCTAssertTrue(FileManager.default.fileExists(atPath: bystander.path))
    }

    // MARK: Candidate wrapper

    func testCandidateMovesItsFileThroughTheInjectedMover() throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()
        let candidate = PhotoTidyCleanupCandidate(
            file: fixture.second, groupID: fixture.group.id, groupFiles: fixture.group.files, accessRoot: fixture.root)

        let result = try candidate.moveToTrash(coordinator: FxInlineCoordinator(), mover: mover)

        XCTAssertEqual(result.fileName, fixture.second.url.lastPathComponent)
        XCTAssertEqual(mover.movedURLs, [fixture.second.url.standardizedFileURL])
    }

    func testCandidateRefusesWhenTheGroupHasNoSurvivor() throws {
        let fixture = try FxDuplicateFixture.make()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = FxTrashMover()
        let candidate = PhotoTidyCleanupCandidate(
            file: fixture.first, groupID: fixture.group.id, groupFiles: [fixture.first], accessRoot: fixture.root)

        XCTAssertThrowsError(try candidate.moveToTrash(coordinator: FxInlineCoordinator(), mover: mover)) { error in
            XCTAssertEqual(error as? PhotoTidyCleanupError, .notAnExactDuplicateGroup)
        }
        XCTAssertEqual(mover.movedURLs, [])
    }
}
