import Foundation
import XCTest
@testable import ShareReady

final class VideoPreviewLifecycleTests: XCTestCase {
    func testLeaseCreatesPrivateDirectoryAndRemovesItsPreview() throws {
        let directory = try VideoPreviewLease.makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let output = directory.appendingPathComponent("attempt-0.mp4")
        try Data([0, 1, 2, 3]).write(to: output)

        let attributes = try FileManager.default.attributesOfItem(atPath: directory.path)
        let permissions = try XCTUnwrap((attributes[.posixPermissions] as? NSNumber)?.intValue)
        XCTAssertEqual(permissions & 0o777, 0o700)

        let lease = VideoPreviewLease(directory: directory, fileURL: output)
        XCTAssertTrue(lease.remove())
        XCTAssertFalse(FileManager.default.fileExists(atPath: directory.path))
    }

    func testLeaseDeinitializationRemovesItsPreview() throws {
        let directory = try VideoPreviewLease.makeDirectory()
        let output = directory.appendingPathComponent("attempt-0.mp4")
        try Data([4, 3, 2, 1]).write(to: output)

        weak var reference: VideoPreviewLease?
        var lease: VideoPreviewLease? = VideoPreviewLease(directory: directory, fileURL: output)
        reference = lease
        lease = nil

        XCTAssertNil(reference)
        XCTAssertFalse(FileManager.default.fileExists(atPath: directory.path))
    }

    func testLeaseRefusesSymlinkPreviewContent() throws {
        let directory = try VideoPreviewLease.makeDirectory()
        let target = FileManager.default.temporaryDirectory
            .appendingPathComponent("ShareReady-outside-\(UUID().uuidString).txt")
        let output = directory.appendingPathComponent("attempt-0.mp4")
        defer {
            try? FileManager.default.removeItem(at: directory)
            try? FileManager.default.removeItem(at: target)
        }
        try Data("keep this file".utf8).write(to: target)
        try FileManager.default.createSymbolicLink(at: output, withDestinationURL: target)

        let lease = VideoPreviewLease(directory: directory, fileURL: output)
        XCTAssertFalse(lease.remove())
        XCTAssertTrue(FileManager.default.fileExists(atPath: target.path))
        XCTAssertEqual(try FileManager.default.destinationOfSymbolicLink(atPath: output.path), target.path)
    }

    func testLeaseRejectsDirectoryOutsideItsUUIDOwnedNamespace() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("ShareReady-owned-by-someone-else", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        let output = directory.appendingPathComponent("attempt-0.mp4")
        try Data([9]).write(to: output)
        defer { try? FileManager.default.removeItem(at: directory) }

        let lease = VideoPreviewLease(directory: directory, fileURL: output)
        XCTAssertFalse(lease.remove())
        XCTAssertTrue(FileManager.default.fileExists(atPath: output.path))
    }
}
