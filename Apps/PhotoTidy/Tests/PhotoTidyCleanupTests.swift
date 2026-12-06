import CryptoKit
import Foundation
import FoundryCore
import XCTest
@testable import PhotoTidy

final class PhotoTidyCleanupTests: XCTestCase {
    func testUnconfirmedCandidateNeverCallsTrashMover() throws {
        let fixture = try duplicateFixture()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = RecordingTrashMover()
        let candidate = fixture.group.files[0]

        let result = try PhotoTidyCleanup.moveToTrash(
            candidate,
            accessRoot: fixture.root,
            expectedSHA256: fixture.group.id,
            duplicateGroupCount: fixture.group.files.count,
            confirmed: false,
            coordinator: InlinePhotoTidyMoveCoordinator(),
            mover: mover
        )

        XCTAssertNil(result)
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertEqual(SHA256.hash(data: try Data(contentsOf: candidate.url)), SHA256.hash(data: fixture.bytes))
        XCTAssertTrue(FileManager.default.fileExists(atPath: candidate.url.path))
    }

    func testChangedSourceIsRejectedBeforeTrashMoverRuns() throws {
        let fixture = try duplicateFixture()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = RecordingTrashMover()
        let candidate = fixture.group.files[0]
        let changed = Data("changed-photo-bytes-123".utf8)
        XCTAssertEqual(changed.count, fixture.bytes.count)
        try changed.write(to: candidate.url)

        XCTAssertThrowsError(try PhotoTidyCleanup.moveToTrash(
            candidate,
            accessRoot: fixture.root,
            expectedSHA256: fixture.group.id,
            duplicateGroupCount: fixture.group.files.count,
            confirmed: true,
            coordinator: InlinePhotoTidyMoveCoordinator(),
            mover: mover
        )) { error in
            XCTAssertEqual(error as? PhotoTidyCleanupError, PhotoTidyCleanupError.changedSinceScan)
        }
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertEqual(try Data(contentsOf: candidate.url), changed)
    }

    func testConfirmedCandidateCallsOnlyTheInjectedMoverAndLeavesFixtureUntouched() throws {
        let fixture = try duplicateFixture()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = RecordingTrashMover()
        let candidate = fixture.group.files[0]
        let originalHash = SHA256.hash(data: try Data(contentsOf: candidate.url))

        let result = try PhotoTidyCleanup.moveToTrash(
            candidate,
            accessRoot: fixture.root,
            expectedSHA256: fixture.group.id,
            duplicateGroupCount: fixture.group.files.count,
            confirmed: true,
            coordinator: InlinePhotoTidyMoveCoordinator(),
            mover: mover
        )

        XCTAssertEqual(result?.fileName, candidate.url.lastPathComponent)
        XCTAssertEqual(mover.movedURLs, [candidate.url.standardizedFileURL])
        XCTAssertTrue(FileManager.default.fileExists(atPath: candidate.url.path), "The fake mover must not alter the synthetic source.")
        XCTAssertEqual(SHA256.hash(data: try Data(contentsOf: candidate.url)), originalHash)
    }

    func testTrashMoverFailureLeavesSourceUntouched() throws {
        let fixture = try duplicateFixture()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let candidate = fixture.group.files[0]
        let mover = FailingTrashMover()

        XCTAssertThrowsError(try PhotoTidyCleanup.moveToTrash(
            candidate,
            accessRoot: fixture.root,
            expectedSHA256: fixture.group.id,
            duplicateGroupCount: fixture.group.files.count,
            confirmed: true,
            coordinator: InlinePhotoTidyMoveCoordinator(),
            mover: mover
        ))
        XCTAssertTrue(FileManager.default.fileExists(atPath: candidate.url.path))
        XCTAssertEqual(try Data(contentsOf: candidate.url), fixture.bytes)
    }

    func testLastMemberCannotBeMovedFromAnExactDuplicateGroup() throws {
        let fixture = try duplicateFixture()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = RecordingTrashMover()
        let candidate = fixture.group.files[0]

        XCTAssertThrowsError(try PhotoTidyCleanup.moveToTrash(
            candidate,
            accessRoot: fixture.root,
            expectedSHA256: fixture.group.id,
            duplicateGroupCount: 1,
            confirmed: true,
            coordinator: InlinePhotoTidyMoveCoordinator(),
            mover: mover
        )) { error in
            XCTAssertEqual(error as? PhotoTidyCleanupError, PhotoTidyCleanupError.notAnExactDuplicateGroup)
        }
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertTrue(FileManager.default.fileExists(atPath: candidate.url.path))
    }

    func testCandidateOutsideSelectedFolderIsRejected() throws {
        let fixture = try duplicateFixture()
        let otherRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("PhotoTidy-OtherRoot-\(UUID().uuidString)", isDirectory: true)
        defer {
            try? FileManager.default.removeItem(at: fixture.root)
            try? FileManager.default.removeItem(at: otherRoot)
        }
        try FileManager.default.createDirectory(at: otherRoot, withIntermediateDirectories: false)
        let candidate = fixture.group.files[0]
        let mover = RecordingTrashMover()

        XCTAssertThrowsError(try PhotoTidyCleanup.moveToTrash(
            candidate,
            accessRoot: otherRoot,
            expectedSHA256: fixture.group.id,
            duplicateGroupCount: fixture.group.files.count,
            confirmed: true,
            coordinator: InlinePhotoTidyMoveCoordinator(),
            mover: mover
        )) { error in
            XCTAssertEqual(error as? PhotoTidyCleanupError, PhotoTidyCleanupError.unsupportedFile)
        }
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertTrue(FileManager.default.fileExists(atPath: candidate.url.path))
    }

    func testParentSymlinkCannotRedirectCleanupOutsideSelectedFolder() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("PhotoTidy-SymlinkRoot-\(UUID().uuidString)", isDirectory: true)
        let outside = FileManager.default.temporaryDirectory
            .appendingPathComponent("PhotoTidy-SymlinkTarget-\(UUID().uuidString)", isDirectory: true)
        defer {
            try? FileManager.default.removeItem(at: root)
            try? FileManager.default.removeItem(at: outside)
        }
        let reviewedFolder = root.appendingPathComponent("reviewed", isDirectory: true)
        try FileManager.default.createDirectory(at: reviewedFolder, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: outside, withIntermediateDirectories: false)
        let bytes = Data("parent-link-photo".utf8)
        try bytes.write(to: reviewedFolder.appendingPathComponent("a.png"))
        try bytes.write(to: reviewedFolder.appendingPathComponent("b.png"))
        let group = try XCTUnwrap(UtilityFiles.exactImageDuplicates(in: root).first)
        let candidate = try XCTUnwrap(group.files.first { $0.url.lastPathComponent == "a.png" })
        try bytes.write(to: outside.appendingPathComponent("a.png"))
        try FileManager.default.removeItem(at: reviewedFolder)
        try FileManager.default.createSymbolicLink(at: reviewedFolder, withDestinationURL: outside)
        let mover = RecordingTrashMover()

        XCTAssertThrowsError(try PhotoTidyCleanup.moveToTrash(
            candidate,
            accessRoot: root,
            expectedSHA256: group.id,
            duplicateGroupCount: group.files.count,
            confirmed: true,
            coordinator: InlinePhotoTidyMoveCoordinator(),
            mover: mover
        )) { error in
            XCTAssertEqual(error as? PhotoTidyCleanupError, PhotoTidyCleanupError.unsupportedFile)
        }
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertTrue(FileManager.default.fileExists(atPath: outside.appendingPathComponent("a.png").path))
    }

    func testSymlinkCandidateIsRejected() throws {
        let fixture = try duplicateFixture()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let candidate = fixture.group.files[0]
        try FileManager.default.removeItem(at: candidate.url)
        try FileManager.default.createSymbolicLink(at: candidate.url, withDestinationURL: fixture.group.files[1].url)
        let mover = RecordingTrashMover()

        XCTAssertThrowsError(try PhotoTidyCleanup.moveToTrash(
            candidate,
            accessRoot: fixture.root,
            expectedSHA256: fixture.group.id,
            duplicateGroupCount: fixture.group.files.count,
            confirmed: true,
            coordinator: InlinePhotoTidyMoveCoordinator(),
            mover: mover
        )) { error in
            XCTAssertEqual(error as? PhotoTidyCleanupError, PhotoTidyCleanupError.unsupportedFile)
        }
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertEqual(try FileManager.default.destinationOfSymbolicLink(atPath: candidate.url.path), fixture.group.files[1].url.path)
    }

    private func duplicateFixture() throws -> (root: URL, group: DuplicateGroup, bytes: Data) {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("PhotoTidy-CleanupTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        let bytes = Data("same-size-photo-fixture".utf8)
        try bytes.write(to: root.appendingPathComponent("a.png"))
        try bytes.write(to: root.appendingPathComponent("b.png"))
        let group = try XCTUnwrap(UtilityFiles.exactImageDuplicates(in: root).first)
        return (root, group, bytes)
    }
}

private final class RecordingTrashMover: PhotoTidyTrashMoving, @unchecked Sendable {
    private let lock = NSLock()
    private var urls: [URL] = []

    var movedURLs: [URL] {
        lock.lock()
        defer { lock.unlock() }
        return urls
    }

    func moveToTrash(_ url: URL) throws {
        lock.lock()
        defer { lock.unlock() }
        urls.append(url)
    }
}

private struct FailingTrashMover: PhotoTidyTrashMoving {
    func moveToTrash(_ url: URL) throws {
        throw TrashTestError.simulatedFailure
    }
}

private enum TrashTestError: Error {
    case simulatedFailure
}

private struct InlinePhotoTidyMoveCoordinator: PhotoTidyMoveCoordinating {
    func coordinateMove(at url: URL, operation: (URL) throws -> Void) throws {
        try operation(url)
    }
}
