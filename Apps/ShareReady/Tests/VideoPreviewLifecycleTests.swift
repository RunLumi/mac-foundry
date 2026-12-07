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
    func testLaunchRecoveryRemovesOnlyOldInactiveMarkedPreviewAndKeepsSource() throws {
        let fixture = try makeRoot()
        defer { try? FileManager.default.removeItem(at: fixture) }
        let parent = fixture.appendingPathComponent("preview-root", isDirectory: true)
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: false)

        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old = now.addingTimeInterval(-ShareReadyTempRecovery.retention - 60)
        let id = UUID()
        let directory = try VideoPreviewLease.makeDirectory(
            in: parent, id: id, processIdentifier: 45_001, createdAt: old
        )
        let preview = directory.appendingPathComponent("attempt-0.mp4")
        try Data("stale synthetic preview".utf8).write(to: preview)
        try setModificationDate(old, at: directory)
        let source = fixture.appendingPathComponent("source.mov")
        let sourceBytes = Data("untouched source".utf8)
        try sourceBytes.write(to: source)

        let removed = ShareReadyTempRecovery.removeStale(
            in: parent,
            now: now,
            isProcessActive: { _ in false }
        )

        XCTAssertEqual(removed, 1)
        XCTAssertFalse(FileManager.default.fileExists(atPath: directory.path))
        XCTAssertEqual(try Data(contentsOf: source), sourceBytes)
    }

    func testLaunchRecoveryPreservesFreshAndActivePreviews() throws {
        let parent = try makeRoot()
        defer { try? FileManager.default.removeItem(at: parent) }

        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let activeID = UUID()
        let activePID: Int32 = 45_002
        let activeDate = now.addingTimeInterval(-ShareReadyTempRecovery.retention - 60)
        let active = try VideoPreviewLease.makeDirectory(
            in: parent, id: activeID, processIdentifier: activePID, createdAt: activeDate
        )
        try Data([1]).write(to: active.appendingPathComponent("attempt-0.mp4"))
        try setModificationDate(activeDate, at: active)

        let fresh = try VideoPreviewLease.makeDirectory(
            in: parent, processIdentifier: 45_003, createdAt: now.addingTimeInterval(-60)
        )
        try Data([2]).write(to: fresh.appendingPathComponent("attempt-0.mp4"))

        XCTAssertEqual(
            ShareReadyTempRecovery.removeStale(in: parent, now: now, isProcessActive: { $0 == activePID }),
            0
        )
        XCTAssertTrue(FileManager.default.fileExists(atPath: active.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: fresh.path))
    }


    func testLaunchRecoveryChecksRealProcessLiveness() throws {
        let parent = try makeRoot()
        defer { try? FileManager.default.removeItem(at: parent) }

        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old = now.addingTimeInterval(-ShareReadyTempRecovery.retention - 60)
        let activePID = Int32(ProcessInfo.processInfo.processIdentifier)
        let active = try VideoPreviewLease.makeDirectory(in: parent, processIdentifier: activePID, createdAt: old)
        try Data("active preview".utf8).write(to: active.appendingPathComponent("attempt-0.mp4"))
        try setModificationDate(old, at: active)

        let inactive = try VideoPreviewLease.makeDirectory(in: parent, processIdentifier: Int32.max, createdAt: old)
        try Data("orphaned preview".utf8).write(to: inactive.appendingPathComponent("attempt-0.mp4"))
        try setModificationDate(old, at: inactive)

        XCTAssertEqual(ShareReadyTempRecovery.removeStale(in: parent, now: now), 1)
        XCTAssertTrue(FileManager.default.fileExists(atPath: active.path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: inactive.path))
    }

    func testLaunchRecoveryPreservesUnknownFilesAndSymlinkOutputs() throws {
        let fixture = try makeRoot()
        defer { try? FileManager.default.removeItem(at: fixture) }
        let parent = fixture.appendingPathComponent("preview-root", isDirectory: true)
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: false)
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old = now.addingTimeInterval(-ShareReadyTempRecovery.retention - 60)

        let unknown = try VideoPreviewLease.makeDirectory(in: parent, createdAt: old)
        let unexpected = unknown.appendingPathComponent("keep.txt")
        try Data("keep".utf8).write(to: unexpected)
        try setModificationDate(old, at: unknown)

        let symlinkJob = try VideoPreviewLease.makeDirectory(in: parent, createdAt: old)
        let target = fixture.appendingPathComponent("source.mov")
        let sourceBytes = Data("source bytes".utf8)
        try sourceBytes.write(to: target)
        let output = symlinkJob.appendingPathComponent("attempt-0.mp4")
        try FileManager.default.createSymbolicLink(at: output, withDestinationURL: target)
        try setModificationDate(old, at: symlinkJob)

        XCTAssertEqual(ShareReadyTempRecovery.removeStale(in: parent, now: now, isProcessActive: { _ in false }), 0)
        XCTAssertEqual(try Data(contentsOf: unexpected), Data("keep".utf8))
        XCTAssertEqual(try Data(contentsOf: target), sourceBytes)
        XCTAssertTrue(FileManager.default.fileExists(atPath: symlinkJob.path))
    }

    func testLaunchRecoveryResistsDirectorySwapToSymlink() throws {
        let fixture = try makeRoot()
        defer { try? FileManager.default.removeItem(at: fixture) }
        let parent = fixture.appendingPathComponent("preview-root", isDirectory: true)
        let outside = fixture.appendingPathComponent("outside", isDirectory: true)
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: false)
        try FileManager.default.createDirectory(at: outside, withIntermediateDirectories: false)

        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old = now.addingTimeInterval(-ShareReadyTempRecovery.retention - 60)
        let id = UUID()
        let candidate = try VideoPreviewLease.makeDirectory(in: parent, id: id, processIdentifier: 45_004, createdAt: old)
        let candidateOutput = candidate.appendingPathComponent("attempt-0.mp4")
        try Data("stale preview".utf8).write(to: candidateOutput)
        try setModificationDate(old, at: candidate)

        let target = try VideoPreviewLease.makeDirectory(in: outside, id: id, processIdentifier: 45_005, createdAt: old)
        let targetOutput = target.appendingPathComponent("attempt-0.mp4")
        let targetBytes = Data("unrelated target".utf8)
        try targetBytes.write(to: targetOutput)
        try setModificationDate(old, at: target)

        let displaced = fixture.appendingPathComponent("displaced-preview", isDirectory: true)
        let candidatePath = parent.appendingPathComponent("ShareReady-\(id.uuidString)", isDirectory: true)
        let removed = ShareReadyTempRecovery.removeStale(
            in: parent,
            now: now,
            isProcessActive: { _ in false },
            beforeDelete: { name in
                XCTAssertEqual(name, candidatePath.lastPathComponent)
                do {
                    try FileManager.default.moveItem(at: candidate, to: displaced)
                    try FileManager.default.createSymbolicLink(at: candidatePath, withDestinationURL: target)
                } catch {
                    XCTFail("Could not create deterministic preview-directory swap: \(error)")
                }
            }
        )

        XCTAssertEqual(removed, 0)
        XCTAssertEqual(try Data(contentsOf: targetOutput), targetBytes)
        XCTAssertEqual(try Data(contentsOf: displaced.appendingPathComponent("attempt-0.mp4")), Data("stale preview".utf8))
    }


    func testActiveJobCleanupRemovesOnlyKnownRegularAttempts() throws {
        let parent = try makeRoot()
        defer { try? FileManager.default.removeItem(at: parent) }
        let directory = try VideoPreviewLease.makeDirectory(in: parent)
        try Data("attempt zero".utf8).write(to: directory.appendingPathComponent("attempt-0.mp4"))
        try Data("attempt one".utf8).write(to: directory.appendingPathComponent("attempt-1.mp4"))

        XCTAssertTrue(ShareReadyTempRecovery.removeActiveJob(directory: directory, in: parent))
        XCTAssertFalse(FileManager.default.fileExists(atPath: directory.path))
    }

    func testFailedAttemptCleanupResistsDirectorySwap() throws {
        let fixture = try makeRoot()
        defer { try? FileManager.default.removeItem(at: fixture) }
        let parent = fixture.appendingPathComponent("scan", isDirectory: true)
        let replacementParent = fixture.appendingPathComponent("replacement-source", isDirectory: true)
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: false)
        try FileManager.default.createDirectory(at: replacementParent, withIntermediateDirectories: false)

        let id = UUID()
        let processID = Int32(ProcessInfo.processInfo.processIdentifier)
        let candidate = try VideoPreviewLease.makeDirectory(in: parent, id: id, processIdentifier: processID)
        let candidateOutput = candidate.appendingPathComponent("attempt-0.mp4")
        let candidateBytes = Data("original partial".utf8)
        try candidateBytes.write(to: candidateOutput)

        let replacement = try VideoPreviewLease.makeDirectory(in: replacementParent, id: id, processIdentifier: processID)
        let replacementOutput = replacement.appendingPathComponent("attempt-0.mp4")
        let replacementBytes = Data("replacement output".utf8)
        try replacementBytes.write(to: replacementOutput)

        let candidatePath = parent.appendingPathComponent("ShareReady-\(id.uuidString)", isDirectory: true)
        let displaced = fixture.appendingPathComponent("displaced-attempt", isDirectory: true)
        let removed = ShareReadyTempRecovery.removeAttempt(
            directory: candidate,
            fileURL: candidateOutput,
            in: parent,
            beforeDelete: { name in
                XCTAssertEqual(name, candidatePath.lastPathComponent)
                do {
                    try FileManager.default.moveItem(at: candidate, to: displaced)
                    try FileManager.default.moveItem(at: replacement, to: candidatePath)
                } catch {
                    XCTFail("Could not create deterministic attempt-directory swap: \(error)")
                }
            }
        )

        XCTAssertFalse(removed)
        XCTAssertEqual(try Data(contentsOf: candidatePath.appendingPathComponent("attempt-0.mp4")), replacementBytes)
        XCTAssertEqual(try Data(contentsOf: displaced.appendingPathComponent("attempt-0.mp4")), candidateBytes)
    }

    func testActiveJobCleanupResistsDirectorySwap() throws {
        let fixture = try makeRoot()
        defer { try? FileManager.default.removeItem(at: fixture) }
        let parent = fixture.appendingPathComponent("scan", isDirectory: true)
        let replacementParent = fixture.appendingPathComponent("replacement-source", isDirectory: true)
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: false)
        try FileManager.default.createDirectory(at: replacementParent, withIntermediateDirectories: false)

        let id = UUID()
        let processID = Int32(ProcessInfo.processInfo.processIdentifier)
        let candidate = try VideoPreviewLease.makeDirectory(in: parent, id: id, processIdentifier: processID)
        let candidateOutput = candidate.appendingPathComponent("attempt-0.mp4")
        try Data("original preview".utf8).write(to: candidateOutput)

        let replacement = try VideoPreviewLease.makeDirectory(in: replacementParent, id: id, processIdentifier: processID)
        let replacementOutput = replacement.appendingPathComponent("attempt-0.mp4")
        let replacementBytes = Data("replacement preview".utf8)
        try replacementBytes.write(to: replacementOutput)

        let candidatePath = parent.appendingPathComponent("ShareReady-\(id.uuidString)", isDirectory: true)
        let displaced = fixture.appendingPathComponent("displaced-preview", isDirectory: true)
        let removed = ShareReadyTempRecovery.removeActiveJob(
            directory: candidate,
            in: parent,
            beforeDelete: { name in
                XCTAssertEqual(name, candidatePath.lastPathComponent)
                do {
                    try FileManager.default.moveItem(at: candidate, to: displaced)
                    try FileManager.default.moveItem(at: replacement, to: candidatePath)
                } catch {
                    XCTFail("Could not create deterministic preview-directory swap: \(error)")
                }
            }
        )

        XCTAssertFalse(removed)
        XCTAssertEqual(try Data(contentsOf: candidatePath.appendingPathComponent("attempt-0.mp4")), replacementBytes)
        XCTAssertEqual(try Data(contentsOf: displaced.appendingPathComponent("attempt-0.mp4")), Data("original preview".utf8))
    }



    func testAttemptCleanupRevalidatesDirectoryWhenOutputIsMissing() throws {
        let fixture = try makeRoot()
        defer { try? FileManager.default.removeItem(at: fixture) }
        let parent = fixture.appendingPathComponent("scan", isDirectory: true)
        let replacementParent = fixture.appendingPathComponent("replacement-source", isDirectory: true)
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: false)
        try FileManager.default.createDirectory(at: replacementParent, withIntermediateDirectories: false)

        let id = UUID()
        let processID = Int32(ProcessInfo.processInfo.processIdentifier)
        let candidate = try VideoPreviewLease.makeDirectory(in: parent, id: id, processIdentifier: processID)
        let missingOutput = candidate.appendingPathComponent("attempt-0.mp4")
        let replacement = try VideoPreviewLease.makeDirectory(in: replacementParent, id: id, processIdentifier: processID)
        let replacementOutput = replacement.appendingPathComponent("attempt-0.mp4")
        let replacementBytes = Data("replacement output".utf8)
        try replacementBytes.write(to: replacementOutput)

        let candidatePath = parent.appendingPathComponent("ShareReady-\(id.uuidString)", isDirectory: true)
        let displaced = fixture.appendingPathComponent("displaced-empty-job", isDirectory: true)
        let removed = ShareReadyTempRecovery.removeAttempt(
            directory: candidate,
            fileURL: missingOutput,
            in: parent,
            beforeDelete: { name in
                XCTAssertEqual(name, candidatePath.lastPathComponent)
                do {
                    try FileManager.default.moveItem(at: candidate, to: displaced)
                    try FileManager.default.moveItem(at: replacement, to: candidatePath)
                } catch {
                    XCTFail("Could not create deterministic empty-job directory swap: \(error)")
                }
            }
        )

        XCTAssertFalse(removed)
        XCTAssertEqual(try Data(contentsOf: candidatePath.appendingPathComponent("attempt-0.mp4")), replacementBytes)
        XCTAssertTrue(FileManager.default.fileExists(atPath: displaced.appendingPathComponent(ShareReadyTempRecovery.markerName).path))
    }

    func testActiveCleanupRejectsCopiedMarkerForReplacementDirectory() throws {
        let parent = try makeRoot()
        defer { try? FileManager.default.removeItem(at: parent) }

        let id = UUID()
        let original = try VideoPreviewLease.makeDirectory(in: parent, id: id)
        let originalMarker = original.appendingPathComponent(ShareReadyTempRecovery.markerName)
        try Data("original output".utf8).write(to: original.appendingPathComponent("attempt-0.mp4"))
        let markerData = try Data(contentsOf: originalMarker)
        let displaced = parent.appendingPathComponent("displaced-preview", isDirectory: true)
        try FileManager.default.moveItem(at: original, to: displaced)

        let replacement = parent.appendingPathComponent("ShareReady-\(id.uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(
            at: replacement,
            withIntermediateDirectories: false,
            attributes: [.posixPermissions: 0o700]
        )
        let replacementMarker = replacement.appendingPathComponent(ShareReadyTempRecovery.markerName)
        try markerData.write(to: replacementMarker)
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: replacementMarker.path)
        let replacementOutput = replacement.appendingPathComponent("attempt-0.mp4")
        let replacementBytes = Data("replacement output".utf8)
        try replacementBytes.write(to: replacementOutput)

        XCTAssertFalse(ShareReadyTempRecovery.validateActiveJobDirectory(replacement, in: parent))
        XCTAssertFalse(ShareReadyTempRecovery.removeActiveJob(directory: replacement, in: parent))
        XCTAssertEqual(try Data(contentsOf: replacementOutput), replacementBytes)
        XCTAssertEqual(
            try Data(contentsOf: displaced.appendingPathComponent("attempt-0.mp4")),
            Data("original output".utf8)
        )
    }

    private func makeRoot() throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(
            "ShareReadyRecoveryTests-\(UUID().uuidString)", isDirectory: true
        )
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        return root
    }

    private func setModificationDate(_ date: Date, at url: URL) throws {
        try FileManager.default.setAttributes([.modificationDate: date], ofItemAtPath: url.path)
    }

}
