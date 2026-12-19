import CoreGraphics
import CryptoKit
import Foundation
import FoundryCore
import ImageIO
import UniformTypeIdentifiers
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
            groupID: fixture.group.id,
            groupFiles: fixture.group.files,
            accessRoot: fixture.root,
            confirmed: false,
            coordinator: InlinePhotoTidyMoveCoordinator(),
            mover: mover
        )

        XCTAssertNil(result)
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertEqual(try Data(contentsOf: candidate.url), fixture.bytes)
    }

    func testChangedCandidateIsRejectedBeforeTrashMoverRuns() throws {
        let fixture = try duplicateFixture()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = RecordingTrashMover()
        let candidate = fixture.group.files[0]
        let changed = Data(repeating: 0x2A, count: fixture.bytes.count)
        try changed.write(to: candidate.url)

        XCTAssertThrowsError(try PhotoTidyCleanup.moveToTrash(
            candidate,
            groupID: fixture.group.id,
            groupFiles: fixture.group.files,
            accessRoot: fixture.root,
            confirmed: true,
            coordinator: InlinePhotoTidyMoveCoordinator(),
            mover: mover
        )) { error in
            XCTAssertEqual(error as? PhotoTidyCleanupError, PhotoTidyCleanupError.changedSinceScan)
        }
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertEqual(try Data(contentsOf: candidate.url), changed)
    }

    func testChangedSiblingPreventsMovingLastUnchangedCopy() throws {
        let fixture = try duplicateFixture()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = RecordingTrashMover()
        let candidate = fixture.group.files[0]
        let sibling = fixture.group.files[1]
        let changed = Data(repeating: 0x17, count: fixture.bytes.count)
        try changed.write(to: sibling.url)

        XCTAssertThrowsError(try PhotoTidyCleanup.moveToTrash(
            candidate,
            groupID: fixture.group.id,
            groupFiles: fixture.group.files,
            accessRoot: fixture.root,
            confirmed: true,
            coordinator: InlinePhotoTidyMoveCoordinator(),
            mover: mover
        )) { error in
            XCTAssertEqual(error as? PhotoTidyCleanupError, PhotoTidyCleanupError.changedSinceScan)
        }
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertEqual(try Data(contentsOf: candidate.url), fixture.bytes)
        XCTAssertEqual(try Data(contentsOf: sibling.url), changed)
    }

    func testConfirmedCandidateCallsOnlyTheInjectedMoverAndLeavesFixtureUntouched() throws {
        let fixture = try duplicateFixture()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let mover = RecordingTrashMover()
        let candidate = fixture.group.files[0]
        let originalHash = SHA256.hash(data: try Data(contentsOf: candidate.url))

        let result = try PhotoTidyCleanup.moveToTrash(
            candidate,
            groupID: fixture.group.id,
            groupFiles: fixture.group.files,
            accessRoot: fixture.root,
            confirmed: true,
            coordinator: InlinePhotoTidyMoveCoordinator(),
            mover: mover
        )

        XCTAssertEqual(result?.fileName, candidate.url.lastPathComponent)
        XCTAssertEqual(result?.url, candidate.url)
        XCTAssertEqual(mover.movedURLs, [candidate.url.standardizedFileURL])
        XCTAssertTrue(FileManager.default.fileExists(atPath: candidate.url.path))
        XCTAssertEqual(SHA256.hash(data: try Data(contentsOf: candidate.url)), originalHash)
    }

    func testSystemCoordinatorMovesOnlyChosenSyntheticFileIntoTestTrash() throws {
        let fixture = try duplicateFixture()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let testTrash = fixture.root.appendingPathComponent("TestTrash", isDirectory: true)
        try FileManager.default.createDirectory(at: testTrash, withIntermediateDirectories: false)
        let candidate = fixture.group.files[0]
        let sibling = fixture.group.files[1]

        let result = try PhotoTidyCleanup.moveToTrash(
            candidate,
            groupID: fixture.group.id,
            groupFiles: fixture.group.files,
            accessRoot: fixture.root,
            confirmed: true,
            mover: TestDirectoryTrashMover(destinationDirectory: testTrash)
        )

        let movedURL = testTrash.appendingPathComponent(candidate.url.lastPathComponent)
        XCTAssertEqual(result?.fileName, candidate.url.lastPathComponent)
        XCTAssertFalse(FileManager.default.fileExists(atPath: candidate.url.path))
        XCTAssertEqual(try Data(contentsOf: movedURL), fixture.bytes)
        XCTAssertEqual(try Data(contentsOf: sibling.url), fixture.bytes)
    }

#if PHOTOTIDY_REAL_TRASH_TEST
    func testSystemTrashMovesAndRestoresOnlySyntheticDuplicate() throws {
        let fileManager = FileManager.default
        let fixtureID = UUID().uuidString
        let root = fileManager.temporaryDirectory
            .appendingPathComponent("PhotoTidy-RealTrash-\(fixtureID)", isDirectory: true)
        try fileManager.createDirectory(at: root, withIntermediateDirectories: false)
        let imageBytes = try XCTUnwrap(Data(base64Encoded:
            "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAAAAAA6fptVAAAACklEQVR4nGNgAAAAAgABSK+kcQAAAABJRU5ErkJggg=="
        ))
        let selectedURL = root.appendingPathComponent("selected-\(fixtureID).png")
        let retainedURL = root.appendingPathComponent("retained-\(fixtureID).png")
        try imageBytes.write(to: selectedURL)
        try imageBytes.write(to: retainedURL)

        let group = try XCTUnwrap(UtilityFiles.exactImageDuplicates(in: root).first)
        XCTAssertEqual(group.files.count, 2)
        let selected = try XCTUnwrap(group.files.first {
            $0.url.standardizedFileURL == selectedURL.standardizedFileURL
        })
        let expectedHash = SHA256.hash(data: imageBytes)
        let mover = CapturingSystemTrashMover()
        var trashedURL: URL?

        defer {
            let recoveryURL = trashedURL ?? mover.resultingURL
            if let recoveryURL, fileManager.fileExists(atPath: recoveryURL.path),
               !fileManager.fileExists(atPath: selectedURL.path) {
                do { try fileManager.moveItem(at: recoveryURL, to: selectedURL) }
                catch { XCTFail("Could not restore the synthetic image from Trash: \(error)") }
            }
            if fileManager.fileExists(atPath: selectedURL.path),
               fileManager.fileExists(atPath: retainedURL.path) {
                try? fileManager.removeItem(at: root)
            }
        }

        let result = try PhotoTidyCleanup.moveToTrash(
            selected,
            groupID: group.id,
            groupFiles: group.files,
            accessRoot: root,
            confirmed: true,
            mover: mover
        )
        trashedURL = try XCTUnwrap(mover.resultingURL)
        XCTAssertEqual(result?.fileName, selectedURL.lastPathComponent)
        XCTAssertFalse(fileManager.fileExists(atPath: selectedURL.path))
        XCTAssertTrue(fileManager.fileExists(atPath: retainedURL.path))
        XCTAssertEqual(SHA256.hash(data: try Data(contentsOf: retainedURL)), expectedHash)

        let movedURL = try XCTUnwrap(trashedURL)
        XCTAssertTrue(fileManager.fileExists(atPath: movedURL.path))
        XCTAssertEqual(try Data(contentsOf: movedURL), imageBytes)

        try fileManager.moveItem(at: movedURL, to: selectedURL)
        trashedURL = nil
        XCTAssertFalse(fileManager.fileExists(atPath: movedURL.path))
        XCTAssertTrue(fileManager.fileExists(atPath: selectedURL.path))
        XCTAssertEqual(SHA256.hash(data: try Data(contentsOf: selectedURL)), expectedHash)
        XCTAssertEqual(SHA256.hash(data: try Data(contentsOf: retainedURL)), expectedHash)
    }
#endif

    func testTrashMoverFailureLeavesSourceUntouched() throws {
        let fixture = try duplicateFixture()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let candidate = fixture.group.files[0]

        XCTAssertThrowsError(try PhotoTidyCleanup.moveToTrash(
            candidate,
            groupID: fixture.group.id,
            groupFiles: fixture.group.files,
            accessRoot: fixture.root,
            confirmed: true,
            coordinator: InlinePhotoTidyMoveCoordinator(),
            mover: FailingTrashMover()
        ))
        XCTAssertTrue(FileManager.default.fileExists(atPath: candidate.url.path))
        XCTAssertEqual(try Data(contentsOf: candidate.url), fixture.bytes)
    }

    func testLastMemberCannotBeMovedFromAnExactDuplicateGroup() throws {
        let fixture = try duplicateFixture()
        defer { try? FileManager.default.removeItem(at: fixture.root) }
        let candidate = fixture.group.files[0]
        let mover = RecordingTrashMover()

        XCTAssertThrowsError(try PhotoTidyCleanup.moveToTrash(
            candidate,
            groupID: fixture.group.id,
            groupFiles: [candidate],
            accessRoot: fixture.root,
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
            groupID: fixture.group.id,
            groupFiles: fixture.group.files,
            accessRoot: otherRoot,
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
        let bytes = try syntheticPNGData()
        try bytes.write(to: reviewedFolder.appendingPathComponent("a.png"))
        try bytes.write(to: reviewedFolder.appendingPathComponent("b.png"))
        let group = try XCTUnwrap(UtilityFiles.exactImageDuplicates(in: root).first)
        let candidate = try XCTUnwrap(group.files.first { $0.url.lastPathComponent == "a.png" })
        try bytes.write(to: outside.appendingPathComponent("a.png"))
        try bytes.write(to: outside.appendingPathComponent("b.png"))
        try FileManager.default.removeItem(at: reviewedFolder)
        try FileManager.default.createSymbolicLink(at: reviewedFolder, withDestinationURL: outside)
        let mover = RecordingTrashMover()

        XCTAssertThrowsError(try PhotoTidyCleanup.moveToTrash(
            candidate,
            groupID: group.id,
            groupFiles: group.files,
            accessRoot: root,
            confirmed: true,
            coordinator: InlinePhotoTidyMoveCoordinator(),
            mover: mover
        )) { error in
            XCTAssertEqual(error as? PhotoTidyCleanupError, PhotoTidyCleanupError.unsupportedFile)
        }
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertTrue(FileManager.default.fileExists(atPath: outside.appendingPathComponent("a.png").path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: outside.appendingPathComponent("b.png").path))
    }

    func testParentSymlinkSwapDuringCoordinationIsRejected() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("PhotoTidy-RaceRoot-\(UUID().uuidString)", isDirectory: true)
        let outside = FileManager.default.temporaryDirectory
            .appendingPathComponent("PhotoTidy-RaceTarget-\(UUID().uuidString)", isDirectory: true)
        defer {
            try? FileManager.default.removeItem(at: root)
            try? FileManager.default.removeItem(at: outside)
        }
        let reviewedFolder = root.appendingPathComponent("reviewed", isDirectory: true)
        try FileManager.default.createDirectory(at: reviewedFolder, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: outside, withIntermediateDirectories: false)
        let bytes = try syntheticPNGData()
        try bytes.write(to: reviewedFolder.appendingPathComponent("a.png"))
        try bytes.write(to: reviewedFolder.appendingPathComponent("b.png"))
        try bytes.write(to: outside.appendingPathComponent("a.png"))
        try bytes.write(to: outside.appendingPathComponent("b.png"))
        let group = try XCTUnwrap(UtilityFiles.exactImageDuplicates(in: root).first)
        let candidate = try XCTUnwrap(group.files.first { $0.url.lastPathComponent == "a.png" })
        let mover = RecordingTrashMover()

        XCTAssertThrowsError(try PhotoTidyCleanup.moveToTrash(
            candidate,
            groupID: group.id,
            groupFiles: group.files,
            accessRoot: root,
            confirmed: true,
            coordinator: SwappingDirectoryPhotoTidyMoveCoordinator(
                directoryToReplace: reviewedFolder,
                symlinkTarget: outside
            ),
            mover: mover
        )) { error in
            XCTAssertEqual(error as? PhotoTidyCleanupError, PhotoTidyCleanupError.unsupportedFile)
        }
        XCTAssertEqual(mover.movedURLs, [])
        XCTAssertTrue(FileManager.default.fileExists(atPath: outside.appendingPathComponent("a.png").path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: outside.appendingPathComponent("b.png").path))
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
            groupID: fixture.group.id,
            groupFiles: fixture.group.files,
            accessRoot: fixture.root,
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
        let bytes = try syntheticPNGData()
        try bytes.write(to: root.appendingPathComponent("a.png"))
        try bytes.write(to: root.appendingPathComponent("b.png"))
        let group = try XCTUnwrap(UtilityFiles.exactImageDuplicates(in: root).first)
        return (root, group, bytes)
    }

    private func syntheticPNGData() throws -> Data {
        guard let context = CGContext(data: nil, width: 8, height: 8, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
            throw FixtureError.cannotCreatePNG
        }
        context.setFillColor(red: 0.15, green: 0.42, blue: 0.68, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        guard let image = context.makeImage() else { throw FixtureError.cannotCreatePNG }
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil) else {
            throw FixtureError.cannotCreatePNG
        }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else { throw FixtureError.cannotCreatePNG }
        return data as Data
    }

    private enum FixtureError: Error { case cannotCreatePNG }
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

#if PHOTOTIDY_REAL_TRASH_TEST
private final class CapturingSystemTrashMover: PhotoTidyTrashMoving, @unchecked Sendable {
    private let lock = NSLock()
    private var trashedURL: NSURL?

    var resultingURL: URL? {
        lock.lock()
        defer { lock.unlock() }
        return trashedURL.map { $0 as URL }
    }

    func moveToTrash(_ url: URL) throws {
        var result: NSURL?
        do {
            try FileManager.default.trashItem(at: url, resultingItemURL: &result)
        } catch {
            lock.lock()
            trashedURL = result
            lock.unlock()
            throw error
        }
        lock.lock()
        trashedURL = result
        lock.unlock()
    }
}
#endif

private struct TestDirectoryTrashMover: PhotoTidyTrashMoving {
    let destinationDirectory: URL

    func moveToTrash(_ url: URL) throws {
        try FileManager.default.moveItem(
            at: url,
            to: destinationDirectory.appendingPathComponent(url.lastPathComponent)
        )
    }
}

private struct FailingTrashMover: PhotoTidyTrashMoving {
    func moveToTrash(_ url: URL) throws {
        throw TrashTestError.simulatedFailure
    }
}

private struct InlinePhotoTidyMoveCoordinator: PhotoTidyMoveCoordinating {
    func coordinateMove(
        at url: URL,
        keepingReadAccessTo siblingURL: URL,
        operation: (URL, URL) throws -> Void
    ) throws {
        try operation(url, siblingURL)
    }
}

private struct SwappingDirectoryPhotoTidyMoveCoordinator: PhotoTidyMoveCoordinating {
    let directoryToReplace: URL
    let symlinkTarget: URL

    func coordinateMove(
        at url: URL,
        keepingReadAccessTo siblingURL: URL,
        operation: (URL, URL) throws -> Void
    ) throws {
        try FileManager.default.removeItem(at: directoryToReplace)
        try FileManager.default.createSymbolicLink(at: directoryToReplace, withDestinationURL: symlinkTarget)
        try operation(url, siblingURL)
    }
}

private enum TrashTestError: Error {
    case simulatedFailure
}
