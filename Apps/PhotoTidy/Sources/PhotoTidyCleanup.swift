import CryptoKit
import Foundation
import FoundryCore
import ImageIO

enum PhotoTidyCleanupError: LocalizedError, Equatable {
    case notAnExactDuplicateGroup
    case unsupportedFile
    case changedSinceScan
    case couldNotVerify

    var errorDescription: String? {
        switch self {
        case .notAnExactDuplicateGroup:
            String(localized: "Move to Trash is available only for a file in a group of exact matches.")
        case .unsupportedFile:
            String(localized: "The selected item is no longer a regular image inside the scanned folder.")
        case .changedSinceScan:
            String(localized: "A file in this exact-duplicate group changed after the scan. Scan the folder again before moving it.")
        case .couldNotVerify:
            String(localized: "PhotoTidy could not verify this image before moving it.")
        }
    }
}

protocol PhotoTidyTrashMoving: Sendable {
    func moveToTrash(_ url: URL) throws
}

protocol PhotoTidyMoveCoordinating: Sendable {
    /// Holds a read coordination for the surviving copy while coordinating the selected file's move.
    func coordinateMove(
        at url: URL,
        keepingReadAccessTo siblingURL: URL,
        operation: (URL, URL) throws -> Void
    ) throws
}

/// Production coordination remains mandatory for real Finder Trash moves.
struct SystemPhotoTidyMoveCoordinator: PhotoTidyMoveCoordinating {
    func coordinateMove(
        at url: URL,
        keepingReadAccessTo siblingURL: URL,
        operation: (URL, URL) throws -> Void
    ) throws {
        let coordinator = NSFileCoordinator(filePresenter: nil)
        var coordinationError: NSError?
        var operationError: Error?
        coordinator.coordinate(
            readingItemAt: siblingURL,
            options: [],
            writingItemAt: url,
            options: .forMoving,
            error: &coordinationError
        ) { coordinatedSiblingURL, coordinatedMoveURL in
            do { try operation(coordinatedMoveURL, coordinatedSiblingURL) }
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
    let url: URL
}

struct PhotoTidyCleanupCandidate: Sendable {
    let file: ScannedFile
    let groupID: String
    let groupFiles: [ScannedFile]
    let accessRoot: URL
}

enum PhotoTidyCleanup {
    /// Moves one user-confirmed exact duplicate to Finder Trash only while another unchanged
    /// copy in that scan group remains read-coordinated. Failed verification never calls the mover.
    static func moveToTrash(
        _ file: ScannedFile,
        groupID: String,
        groupFiles: [ScannedFile],
        accessRoot: URL,
        confirmed: Bool,
        coordinator: any PhotoTidyMoveCoordinating = SystemPhotoTidyMoveCoordinator(),
        mover: any PhotoTidyTrashMoving
    ) throws -> PhotoTidyTrashResult? {
        guard confirmed else { return nil }
        guard groupFiles.count > 1,
              groupID.utf8.count == 64,
              isSHA256(groupID),
              groupFiles.contains(where: {
                  $0.bytes == file.bytes && $0.url.standardizedFileURL == file.url.standardizedFileURL
              }) else {
            throw PhotoTidyCleanupError.notAnExactDuplicateGroup
        }
        guard file.url.isFileURL,
              accessRoot.isFileURL,
              file.bytes >= 0,
              file.bytes <= 256 * 1024 * 1024 else {
            throw PhotoTidyCleanupError.unsupportedFile
        }
        guard let sibling = groupFiles.first(where: {
            $0.url.standardizedFileURL != file.url.standardizedFileURL
        }), sibling.bytes == file.bytes, isImage(sibling.url) else {
            throw PhotoTidyCleanupError.changedSinceScan
        }

        let selectedURL = file.url.standardizedFileURL
        let siblingURL = sibling.url.standardizedFileURL
        let expectedSHA256 = groupID.lowercased()
        var operationError: Error?
        var moved = false

        // Keep the selected folder's security scope open through both coordinated checks and the move.
        try LocalFiles.withAccess(to: accessRoot) { scopedRoot in
            try requireContained(selectedURL, in: scopedRoot)
            try requireContained(siblingURL, in: scopedRoot)
            try coordinator.coordinateMove(at: selectedURL, keepingReadAccessTo: siblingURL) {
                coordinatedURL, coordinatedSiblingURL in
                do {
                    try Task.checkCancellation()
                    // File providers can return a different URL, and a parent symlink may have changed.
                    try requireContained(coordinatedURL, in: scopedRoot)
                    try requireContained(coordinatedSiblingURL, in: scopedRoot)

                    let siblingDigest = try verifyCurrent(
                        sibling,
                        at: coordinatedSiblingURL,
                        expectedSHA256: expectedSHA256
                    )
                    guard siblingDigest == expectedSHA256 else {
                        throw PhotoTidyCleanupError.changedSinceScan
                    }
                    let selectedDigest = try verifyCurrent(
                        file,
                        at: coordinatedURL,
                        expectedSHA256: expectedSHA256
                    )
                    guard selectedDigest == expectedSHA256 else {
                        throw PhotoTidyCleanupError.changedSinceScan
                    }

                    // Recheck path containment immediately before the irreversible handoff to the mover.
                    try requireContained(coordinatedURL, in: scopedRoot)
                    try requireContained(coordinatedSiblingURL, in: scopedRoot)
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
        return PhotoTidyTrashResult(fileName: file.url.lastPathComponent, url: file.url)
    }

    private static func verifyCurrent(
        _ scanned: ScannedFile,
        at url: URL,
        expectedSHA256: String
    ) throws -> String {
        let before = try metadata(for: url)
        guard before.isRegularFile == true,
              before.isSymbolicLink != true else {
            throw PhotoTidyCleanupError.unsupportedFile
        }
        guard let byteCount = before.fileSize, Int64(byteCount) == scanned.bytes else {
            throw PhotoTidyCleanupError.changedSinceScan
        }

        let digest = try sha256(of: url, expectedBytes: scanned.bytes)
        guard digest == expectedSHA256 else { throw PhotoTidyCleanupError.changedSinceScan }
        guard isImage(url) else { throw PhotoTidyCleanupError.unsupportedFile }
        let after = try metadata(for: url)
        guard after.isRegularFile == true,
              after.isSymbolicLink != true,
              after.fileSize == byteCount else {
            throw PhotoTidyCleanupError.changedSinceScan
        }
        return digest
    }

    private static func requireContained(_ fileURL: URL, in rootURL: URL) throws {
        let rootValues = try metadata(for: rootURL)
        guard rootValues.isDirectory == true, rootValues.isSymbolicLink != true else {
            throw PhotoTidyCleanupError.unsupportedFile
        }
        let canonicalRoot = rootURL.standardizedFileURL.resolvingSymlinksInPath().standardizedFileURL
        let canonicalFile = fileURL.standardizedFileURL.resolvingSymlinksInPath().standardizedFileURL
        let rootPath = canonicalRoot.path
        let rootPrefix = rootPath.hasSuffix("/") ? rootPath : rootPath + "/"
        guard canonicalFile.path.hasPrefix(rootPrefix) else {
            throw PhotoTidyCleanupError.unsupportedFile
        }
    }

    private static func isImage(_ url: URL) -> Bool {
        guard let source = CGImageSourceCreateWithURL(
            url as CFURL,
            [kCGImageSourceShouldCache: false] as CFDictionary
        ) else { return false }
        return CGImageSourceGetCount(source) > 0
    }

    private static func isSHA256(_ value: String) -> Bool {
        value.utf8.allSatisfy { (48...57).contains($0) || (97...102).contains($0) || (65...70).contains($0) }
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
