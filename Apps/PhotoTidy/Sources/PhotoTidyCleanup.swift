import CryptoKit
import Foundation
import FoundryCore
import UniformTypeIdentifiers

enum PhotoTidyCleanupError: LocalizedError, Equatable {
    case notAnExactDuplicateGroup
    case unsupportedFile
    case changedSinceScan
    case couldNotVerify

    var errorDescription: String? {
        switch self {
        case .notAnExactDuplicateGroup:
            "Move to Trash is available only for a file in a group of exact matches."
        case .unsupportedFile:
            "The selected item is no longer a regular image file."
        case .changedSinceScan:
            "This image changed after the scan. Scan the folder again before moving it."
        case .couldNotVerify:
            "PhotoTidy could not verify this image before moving it."
        }
    }
}

protocol PhotoTidyTrashMoving: Sendable {
    func moveToTrash(_ url: URL) throws
}

protocol PhotoTidyMoveCoordinating: Sendable {
    func coordinateMove(at url: URL, operation: (URL) throws -> Void) throws
}

/// Production coordination remains mandatory for real Finder Trash moves.
struct SystemPhotoTidyMoveCoordinator: PhotoTidyMoveCoordinating {
    func coordinateMove(at url: URL, operation: (URL) throws -> Void) throws {
        let coordinator = NSFileCoordinator(filePresenter: nil)
        var coordinationError: NSError?
        var operationError: Error?
        coordinator.coordinate(writingItemAt: url, options: .forMoving, error: &coordinationError) { coordinatedURL in
            do { try operation(coordinatedURL) }
            catch { operationError = error }
        }
        if let coordinationError { throw coordinationError }
        if let operationError { throw operationError }
    }
}

struct SystemPhotoTidyTrashMover: PhotoTidyTrashMoving {
    func moveToTrash(_ url: URL) throws {
        var resultingURL: NSURL?
        try FileManager.default.trashItem(at: url, resultingItemURL: &resultingURL)
    }
}

struct PhotoTidyTrashResult: Sendable, Equatable {
    let fileName: String
}

struct PhotoTidyCleanupCandidate: Sendable {
    let file: ScannedFile
    let accessRoot: URL
    let expectedSHA256: String
    let duplicateGroupCount: Int
}

enum PhotoTidyCleanup {
    /// Moves one user-confirmed exact duplicate to Finder Trash only after its current bytes
    /// still match the scan. Cancellation and failed verification never invoke the trash mover.
    static func moveToTrash(
        _ file: ScannedFile,
        accessRoot: URL,
        expectedSHA256: String,
        duplicateGroupCount: Int,
        confirmed: Bool,
        coordinator: any PhotoTidyMoveCoordinating = SystemPhotoTidyMoveCoordinator(),
        mover: any PhotoTidyTrashMoving
    ) throws -> PhotoTidyTrashResult? {
        guard confirmed else { return nil }
        guard duplicateGroupCount > 1 else { throw PhotoTidyCleanupError.notAnExactDuplicateGroup }
        guard file.url.isFileURL,
              accessRoot.isFileURL,
              file.bytes >= 0,
              file.bytes <= 256 * 1024 * 1024,
              UTType(filenameExtension: file.url.pathExtension)?.conforms(to: .image) == true else {
            throw PhotoTidyCleanupError.unsupportedFile
        }
        guard expectedSHA256.count == 64 else { throw PhotoTidyCleanupError.couldNotVerify }

        let standardizedRoot = accessRoot.standardizedFileURL
        let standardizedFile = file.url.standardizedFileURL
        var operationError: Error?
        var moved = false
        // Keep the exact folder selected in the open panel scoped through verification and Trash move.
        try LocalFiles.withAccess(to: accessRoot) { scopedRoot in
            let rootURL = scopedRoot.standardizedFileURL
            let rootValues = try metadata(for: rootURL)
            guard rootValues.isDirectory == true, rootValues.isSymbolicLink != true else {
                throw PhotoTidyCleanupError.unsupportedFile
            }
            let canonicalRoot = rootURL.resolvingSymlinksInPath().standardizedFileURL
            let canonicalFile = standardizedFile.resolvingSymlinksInPath().standardizedFileURL
            let rootPath = canonicalRoot.path
            let rootPrefix = rootPath.hasSuffix("/") ? rootPath : rootPath + "/"
            guard canonicalFile.path.hasPrefix(rootPrefix) else {
                throw PhotoTidyCleanupError.unsupportedFile
            }
            // Reject a link before asking the coordinator to prepare a move for its target.
            let initial = try metadata(for: standardizedFile)
            guard initial.isRegularFile == true, initial.isSymbolicLink != true else {
                throw PhotoTidyCleanupError.unsupportedFile
            }
            guard let initialSize = initial.fileSize, Int64(initialSize) == file.bytes else {
                throw PhotoTidyCleanupError.changedSinceScan
            }
            try coordinator.coordinateMove(at: standardizedFile) { coordinatedURL in
                do {
                    try Task.checkCancellation()
                    let before = try metadata(for: coordinatedURL)
                    guard before.isRegularFile == true, before.isSymbolicLink != true else {
                        throw PhotoTidyCleanupError.unsupportedFile
                    }
                    guard let byteCount = before.fileSize, Int64(byteCount) == file.bytes else {
                        throw PhotoTidyCleanupError.changedSinceScan
                    }

                    let digest = try sha256(of: coordinatedURL, expectedBytes: file.bytes)
                    let after = try metadata(for: coordinatedURL)
                    guard after.isRegularFile == true,
                          after.isSymbolicLink != true,
                          after.fileSize == byteCount,
                          digest == expectedSHA256.lowercased() else {
                        throw PhotoTidyCleanupError.changedSinceScan
                    }
                    try Task.checkCancellation()
                    try mover.moveToTrash(coordinatedURL)
                    moved = true
                } catch {
                    operationError = error
                }
            }
        }
        if let operationError { throw operationError }
        guard moved else { throw PhotoTidyCleanupError.couldNotVerify }
        return PhotoTidyTrashResult(fileName: file.url.lastPathComponent)
    }

    private static func metadata(for url: URL) throws -> URLResourceValues {
        try url.resourceValues(forKeys: [.isDirectoryKey, .isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey])
    }

    private static func sha256(of url: URL, expectedBytes: Int64) throws -> String {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        var hasher = SHA256()
        var bytesRead: Int64 = 0
        while let chunk = try handle.read(upToCount: 1024 * 1024), !chunk.isEmpty {
            try Task.checkCancellation()
            let (next, overflow) = bytesRead.addingReportingOverflow(Int64(chunk.count))
            guard !overflow, next <= expectedBytes else { throw PhotoTidyCleanupError.changedSinceScan }
            bytesRead = next
            hasher.update(data: chunk)
        }
        guard bytesRead == expectedBytes else { throw PhotoTidyCleanupError.changedSinceScan }
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }
}
