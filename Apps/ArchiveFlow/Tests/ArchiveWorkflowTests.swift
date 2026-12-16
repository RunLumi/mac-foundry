import FoundryCore
import XCTest
@testable import ArchiveFlow

final class ArchiveWorkflowTests: XCTestCase {
    private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("archiveflow-tests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }
    override func tearDownWithError() throws { try? FileManager.default.removeItem(at: directory) }

    @discardableResult
    private func write(_ name: String, _ text: String) throws -> URL {
        let url = directory.appendingPathComponent(name)
        try Data(text.utf8).write(to: url)
        return url
    }

    func testCreateListsEveryInputInManifestAndKeepsBytes() throws {
        let a = try write("a.txt", String(repeating: "alpha ", count: 200))
        let b = try write("b.txt", "beta")
        let result = try ArchiveWorkflow.create(from: [a, b])
        XCTAssertEqual(result.entries.map(\.name), ["a.txt", "b.txt"])
        XCTAssertEqual(result.entries.map { Int($0.uncompressedBytes) }, [1200, 4])
        XCTAssertLessThan(result.entries[0].compressedBytes, result.entries[0].uncompressedBytes, "repetitive text compresses")
        let data = try XCTUnwrap(result.data)
        XCTAssertEqual(data, result.inputArchive, "extraction uses the archive that was just built")
        XCTAssertEqual(data.prefix(4), Data([0x50, 0x4b, 0x03, 0x04]))
    }

    func testCreateRejectsEmptySelection() {
        XCTAssertThrowsError(try ArchiveWorkflow.create(from: []))
    }

    func testCreateRejectsMissingFile() {
        XCTAssertThrowsError(try ArchiveWorkflow.create(from: [directory.appendingPathComponent("nope.txt")]))
    }

    func testInspectReadsExistingZipWithoutProducingNewArchive() throws {
        let created = try ArchiveWorkflow.create(from: [try write("one.txt", "1"), try write("two.txt", "22")])
        let zip = directory.appendingPathComponent("existing.zip")
        try XCTUnwrap(created.data).write(to: zip)
        let inspected = try ArchiveWorkflow.inspect(zip)
        XCTAssertNil(inspected.data, "inspection must not offer to save a new ZIP")
        XCTAssertEqual(inspected.entries.map(\.name), ["one.txt", "two.txt"])
        XCTAssertEqual(inspected.inputArchive, created.data)
    }

    func testInspectRejectsNonZip() throws {
        let url = try write("fake.zip", String(repeating: "x", count: 64))
        XCTAssertThrowsError(try ArchiveWorkflow.inspect(url))
    }

    func testInspectRejectsMissingFile() {
        XCTAssertThrowsError(try ArchiveWorkflow.inspect(directory.appendingPathComponent("missing.zip")))
    }

    func testInspectionLimitAllowsDirectorySlackOverArchiveCap() {
        XCTAssertEqual(ArchiveWorkflow.inspectionLimit, StoredZIP.maximumBytes + 2 * 1024 * 1024)
    }

    func testInspectRejectsFileLargerThanLimit() throws {
        // Sparse file one byte over the bound: must be refused without reading it all.
        let url = directory.appendingPathComponent("huge.zip")
        FileManager.default.createFile(atPath: url.path, contents: nil)
        let handle = try FileHandle(forWritingTo: url)
        try handle.truncate(atOffset: UInt64(ArchiveWorkflow.inspectionLimit + 1))
        try handle.close()
        XCTAssertThrowsError(try ArchiveWorkflow.inspect(url))
    }

    func testExtractedRoundTripPreservesContentsInNewFolder() throws {
        let created = try ArchiveWorkflow.create(from: [try write("keep.txt", "hello"), try write("two.txt", "world")])
        let parent = directory.appendingPathComponent("out")
        try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: true)
        let folder = try StoredZIP.extractFlat(created.inputArchive, into: parent)
        XCTAssertEqual(folder.deletingLastPathComponent().standardizedFileURL, parent.standardizedFileURL)
        XCTAssertEqual(try String(contentsOf: folder.appendingPathComponent("keep.txt"), encoding: .utf8), "hello")
        XCTAssertEqual(try String(contentsOf: folder.appendingPathComponent("two.txt"), encoding: .utf8), "world")
    }

    func testReadBackReturnsEntryCountWhenBytesMatch() throws {
        let created = try ArchiveWorkflow.create(from: [try write("one.txt", "1"), try write("two.txt", "22")])
        let saved = directory.appendingPathComponent("Saved.zip")
        try XCTUnwrap(created.data).write(to: saved)
        XCTAssertEqual(try ArchiveWorkflow.readBack(saved, expected: try XCTUnwrap(created.data)), 2)
    }

    func testReadBackRefusesChangedFileAndLeavesItUntouched() throws {
        let created = try ArchiveWorkflow.create(from: [try write("keep.txt", "hello"), try write("two.txt", "world")])
        let original = try XCTUnwrap(created.data)
        let saved = directory.appendingPathComponent("Saved.zip")
        try original.write(to: saved)
        // Someone edits the file after the app wrote it: one payload byte changes.
        var changed = original
        changed[changed.startIndex + 38] ^= 0x01
        try changed.write(to: saved)

        XCTAssertThrowsError(try ArchiveWorkflow.readBack(saved, expected: original)) { error in
            XCTAssertEqual(error.localizedDescription, "The saved file doesn't match the archive that was built.")
        }
        XCTAssertEqual(try Data(contentsOf: saved), changed, "the app must not repair, replace or delete the file")
    }

    func testReadBackReportsCRCFailureWhenBytesAgreeButPayloadIsCorrupt() throws {
        let created = try ArchiveWorkflow.create(from: [try write("keep.txt", "hello"), try write("two.txt", "world")])
        var corrupt = try XCTUnwrap(created.data)
        corrupt[corrupt.startIndex + 38] ^= 0x01
        let saved = directory.appendingPathComponent("Saved.zip")
        try corrupt.write(to: saved)
        XCTAssertThrowsError(try ArchiveWorkflow.readBack(saved, expected: corrupt)) { error in
            XCTAssertTrue(error.localizedDescription.contains("CRC"), error.localizedDescription)
        }
    }

    func testReadBackThrowsForMissingFile() {
        XCTAssertThrowsError(try ArchiveWorkflow.readBack(directory.appendingPathComponent("gone.zip"), expected: Data()))
    }

    func testResultIsSendableValueAcrossJobBoundary() {
        let result = ArchiveResult(entries: [], data: nil, inputArchive: Data())
        let sendable: any Sendable = result
        XCTAssertNotNil(sendable)
    }
}
