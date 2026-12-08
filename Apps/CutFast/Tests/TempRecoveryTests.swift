import XCTest
@testable import CutFast

final class TempRecoveryTests: XCTestCase {
    func testRemovesOnlyOldOwnedJobAndLeavesSourceClipUntouched() throws {
        let parent = try makeRoot()
        defer { try? FileManager.default.removeItem(at: parent) }

        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old = now.addingTimeInterval(-CutFastTempRecovery.retention - 60)
        let jobID = UUID()
        let job = try CutFastTempRecovery.makeJobDirectory(
            in: parent, id: jobID, processIdentifier: 42_424, createdAt: old
        )
        try Data("partial synthetic video".utf8).write(to: job.appendingPathComponent("trim-\(jobID.uuidString).mov"))
        let source = parent.appendingPathComponent("source.mov")
        try Data("untouched source".utf8).write(to: source)
        try setModificationDate(old, at: job)

        let removed = CutFastTempRecovery.removeStale(in: parent, now: now, isProcessActive: { _ in false })

        XCTAssertEqual(removed, 1)
        XCTAssertFalse(FileManager.default.fileExists(atPath: job.path))
        XCTAssertEqual(try Data(contentsOf: source), Data("untouched source".utf8))
    }

    func testPreservesFreshJob() throws {
        let parent = try makeRoot()
        defer { try? FileManager.default.removeItem(at: parent) }

        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let recent = now.addingTimeInterval(-CutFastTempRecovery.retention + 60)
        let job = try CutFastTempRecovery.makeJobDirectory(
            in: parent, processIdentifier: 42_425, createdAt: recent
        )
        try setModificationDate(recent, at: job)

        XCTAssertEqual(CutFastTempRecovery.removeStale(in: parent, now: now, isProcessActive: { _ in false }), 0)
        XCTAssertTrue(FileManager.default.fileExists(atPath: job.appendingPathComponent(CutFastTempRecovery.markerName).path))
    }

    func testPreservesOldJobWhoseProcessIsStillActive() throws {
        let parent = try makeRoot()
        defer { try? FileManager.default.removeItem(at: parent) }

        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old = now.addingTimeInterval(-CutFastTempRecovery.retention - 60)
        let processID: Int32 = 42_426
        let job = try CutFastTempRecovery.makeJobDirectory(in: parent, processIdentifier: processID, createdAt: old)
        try setModificationDate(old, at: job)

        XCTAssertEqual(CutFastTempRecovery.removeStale(in: parent, now: now, isProcessActive: { $0 == processID }), 0)
        XCTAssertTrue(FileManager.default.fileExists(atPath: job.path))
    }

    func testPreservesUnrelatedAndMalformedNames() throws {
        let parent = try makeRoot()
        defer { try? FileManager.default.removeItem(at: parent) }

        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old = now.addingTimeInterval(-CutFastTempRecovery.retention - 60)
        let names = ["Other-\(UUID().uuidString)", "CutFast-not-a-uuid", "CutFast-\(UUID().uuidString)-extra", "CutFast-\(UUID().uuidString)"]
        for name in names {
            let directory = parent.appendingPathComponent(name, isDirectory: true)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
            try setModificationDate(old, at: directory)
        }

        XCTAssertEqual(CutFastTempRecovery.removeStale(in: parent, now: now, isProcessActive: { _ in false }), 0)
        for name in names { XCTAssertTrue(FileManager.default.fileExists(atPath: parent.appendingPathComponent(name).path)) }
    }

    func testPreservesStaleJobWithUnknownFiles() throws {
        let parent = try makeRoot()
        defer { try? FileManager.default.removeItem(at: parent) }

        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old = now.addingTimeInterval(-CutFastTempRecovery.retention - 60)
        let job = try CutFastTempRecovery.makeJobDirectory(in: parent, processIdentifier: 42_429, createdAt: old)
        let unknown = job.appendingPathComponent("keep.txt")
        try Data("unrecognized content".utf8).write(to: unknown)
        try setModificationDate(old, at: job)

        XCTAssertEqual(CutFastTempRecovery.removeStale(in: parent, now: now, isProcessActive: { _ in false }), 0)
        XCTAssertEqual(try Data(contentsOf: unknown), Data("unrecognized content".utf8))
    }

    func testDoesNotFollowOrRemoveSymlinkedJobDirectory() throws {
        let fixture = try makeRoot()
        defer { try? FileManager.default.removeItem(at: fixture) }
        let parent = fixture.appendingPathComponent("scan", isDirectory: true)
        let outside = fixture.appendingPathComponent("outside", isDirectory: true)
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: false)
        try FileManager.default.createDirectory(at: outside, withIntermediateDirectories: false)

        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old = now.addingTimeInterval(-CutFastTempRecovery.retention - 60)
        let id = UUID()
        let target = try CutFastTempRecovery.makeJobDirectory(in: outside, id: id, processIdentifier: 42_427, createdAt: old)
        try setModificationDate(old, at: target)
        let link = parent.appendingPathComponent("CutFast-\(id.uuidString)", isDirectory: true)
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: target)

        XCTAssertEqual(CutFastTempRecovery.removeStale(in: parent, now: now, isProcessActive: { _ in false }), 0)
        XCTAssertTrue(FileManager.default.fileExists(atPath: link.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: target.appendingPathComponent(CutFastTempRecovery.markerName).path))
    }

    func testPreservesJobWithSymlinkedOutputAndLeavesTargetUntouched() throws {
        let fixture = try makeRoot()
        defer { try? FileManager.default.removeItem(at: fixture) }
        let parent = fixture.appendingPathComponent("scan", isDirectory: true)
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: false)

        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old = now.addingTimeInterval(-CutFastTempRecovery.retention - 60)
        let jobID = UUID()
        let job = try CutFastTempRecovery.makeJobDirectory(in: parent, id: jobID, processIdentifier: 42_428, createdAt: old)
        let target = fixture.appendingPathComponent("source.mov")
        try Data("source bytes".utf8).write(to: target)
        try FileManager.default.createSymbolicLink(
            at: job.appendingPathComponent("trim-\(jobID.uuidString).mov"), withDestinationURL: target
        )
        try setModificationDate(old, at: job)

        XCTAssertEqual(CutFastTempRecovery.removeStale(in: parent, now: now, isProcessActive: { _ in false }), 0)
        XCTAssertTrue(FileManager.default.fileExists(atPath: job.path))
        XCTAssertEqual(try Data(contentsOf: target), Data("source bytes".utf8))
    }

    func testDirectorySwapToSymlinkCannotDeleteTargetContents() throws {
        let fixture = try makeRoot()
        defer { try? FileManager.default.removeItem(at: fixture) }
        let parent = fixture.appendingPathComponent("scan", isDirectory: true)
        let outside = fixture.appendingPathComponent("outside", isDirectory: true)
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: false)
        try FileManager.default.createDirectory(at: outside, withIntermediateDirectories: false)

        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old = now.addingTimeInterval(-CutFastTempRecovery.retention - 60)
        let id = UUID()
        let candidate = try CutFastTempRecovery.makeJobDirectory(
            in: parent, id: id, processIdentifier: 42_430, createdAt: old
        )
        let candidateOutput = candidate.appendingPathComponent("trim-\(id.uuidString).mov")
        try Data("stale output".utf8).write(to: candidateOutput)
        try setModificationDate(old, at: candidate)

        let target = try CutFastTempRecovery.makeJobDirectory(
            in: outside, id: id, processIdentifier: 42_431, createdAt: old
        )
        let targetOutput = target.appendingPathComponent("trim-\(id.uuidString).mov")
        try Data("unrelated target data".utf8).write(to: targetOutput)
        try setModificationDate(old, at: target)

        let displaced = fixture.appendingPathComponent("displaced-job", isDirectory: true)
        let candidatePath = parent.appendingPathComponent("CutFast-\(id.uuidString)", isDirectory: true)
        let removed = CutFastTempRecovery.removeStale(
            in: parent,
            now: now,
            isProcessActive: { _ in false },
            beforeDelete: { name in
                XCTAssertEqual(name, candidatePath.lastPathComponent)
                do {
                    try FileManager.default.moveItem(at: candidate, to: displaced)
                    try FileManager.default.createSymbolicLink(at: candidatePath, withDestinationURL: target)
                } catch {
                    XCTFail("Could not create deterministic directory swap: \(error)")
                }
            }
        )

        XCTAssertEqual(removed, 0)
        XCTAssertTrue(FileManager.default.fileExists(atPath: candidatePath.path))
        XCTAssertEqual(try Data(contentsOf: targetOutput), Data("unrelated target data".utf8))
        XCTAssertEqual(try Data(contentsOf: displaced.appendingPathComponent("trim-\(id.uuidString).mov")), Data("stale output".utf8))
    }

    private func makeRoot() throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(
            "CutFastRecoveryFixture-\(UUID().uuidString)", isDirectory: true
        )
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        return root
    }

    private func setModificationDate(_ date: Date, at url: URL) throws {
        try FileManager.default.setAttributes([.modificationDate: date], ofItemAtPath: url.path)
    }
}
