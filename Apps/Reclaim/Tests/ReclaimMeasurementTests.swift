import Foundation
import XCTest
import FoundryCore
@testable import Reclaim

final class ReclaimMeasurementTests: XCTestCase {
    func testRegularFileKeepsLogicalAndAllocatedValuesSeparate() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        let fileURL = root.appendingPathComponent("regular.bin")
        try Data(repeating: 0x5A, count: 8_192).write(to: fileURL)

        let scanned = try UtilityFiles.scan(root)
        let measured = try ReclaimMeasurement.measure(XCTUnwrap(scanned.first))

        XCTAssertEqual(measured.logicalBytes, 8_192)
        if let allocated = measured.allocatedBytes {
            XCTAssertGreaterThanOrEqual(allocated, 0)
        }
    }

    func testSparseFileReportsLogicalSizeAndSparseAllocationSeparately() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        let fileURL = root.appendingPathComponent("sparse.bin")
        guard FileManager.default.createFile(atPath: fileURL.path, contents: Data()) else {
            throw UtilityError.invalid("Could not create the synthetic sparse-file fixture.")
        }
        let logicalSize: Int64 = 16 * 1024 * 1024
        let handle = try FileHandle(forWritingTo: fileURL)
        try handle.truncate(atOffset: UInt64(logicalSize))
        try handle.close()

        let scanned = try UtilityFiles.scan(root)
        let measured = try ReclaimMeasurement.measure(XCTUnwrap(scanned.first))
        XCTAssertEqual(measured.logicalBytes, logicalSize)
        guard measured.isSparse == true, let allocated = measured.allocatedBytes else {
            throw XCTSkip("The current file system did not report sparse/allocation metadata.")
        }
        XCTAssertLessThan(allocated, measured.logicalBytes)
    }

    func testReportedAllocationTotalIsUnknownWhenAnyFileIsUnknown() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        try Data([1, 2, 3]).write(to: root.appendingPathComponent("one.bin"))
        try Data([4, 5, 6]).write(to: root.appendingPathComponent("two.bin"))

        let scanned = try UtilityFiles.scan(root)
        XCTAssertEqual(scanned.count, 2)
        let known = scanned.enumerated().map { index, file in
            ReclaimFileMeasurement(scanned: file, allocatedBytes: Int64((index + 1) * 10), mayShareFileContent: false, isSparse: false)
        }
        let unknown = ReclaimFileMeasurement(
            scanned: scanned[0],
            allocatedBytes: nil,
            mayShareFileContent: nil,
            isSparse: nil
        )

        XCTAssertEqual(ReclaimMeasurement.reportedAllocatedTotal(known), 30)
        XCTAssertNil(ReclaimMeasurement.reportedAllocatedTotal([unknown, known[1]]))
    }

    func testReportedAllocationTotalRejectsNegativeMetadata() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        try Data([1]).write(to: root.appendingPathComponent("file.bin"))
        let scanned = try XCTUnwrap(UtilityFiles.scan(root).first)
        let invalid = ReclaimFileMeasurement(scanned: scanned, allocatedBytes: -1, mayShareFileContent: nil, isSparse: nil)

        XCTAssertNil(ReclaimMeasurement.reportedAllocatedTotal([invalid]))
    }

    func testReportedAllocationTotalFailsClosedOnOverflow() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        try Data([1]).write(to: root.appendingPathComponent("file.bin"))
        let scanned = try XCTUnwrap(UtilityFiles.scan(root).first)
        let large = ReclaimFileMeasurement(scanned: scanned, allocatedBytes: Int64.max, mayShareFileContent: nil, isSparse: nil)
        let additional = ReclaimFileMeasurement(scanned: scanned, allocatedBytes: 1, mayShareFileContent: nil, isSparse: nil)

        XCTAssertNil(ReclaimMeasurement.reportedAllocatedTotal([large, additional]))
    }

    func testCSVExportsLogicalAndReportedAllocationWithoutRecoverableClaim() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        let fileURL = root.appendingPathComponent("=SUM(1,2).txt")
        try Data("fixture".utf8).write(to: fileURL)
        let scanned = try UtilityFiles.scan(root)
        let measured = try XCTUnwrap(scanned.first)
        let reported = ReclaimFileMeasurement(
            scanned: measured,
            allocatedBytes: 32,
            mayShareFileContent: true,
            isSparse: true
        )
        let unknown = ReclaimFileMeasurement(
            scanned: measured,
            allocatedBytes: nil,
            mayShareFileContent: nil,
            isSparse: nil
        )

        let csv = String(decoding: try ReclaimMeasurement.allocationCSV([reported, unknown]), as: UTF8.self)
        XCTAssertTrue(csv.hasPrefix("path,logical_bytes,file_allocated_bytes,allocation_status,may_share_file_content,is_sparse\r\n"))
        XCTAssertTrue(csv.contains("\"\(measured.url.path)\""))
        XCTAssertTrue(csv.contains(",7,32,reported,true,true"))
        XCTAssertTrue(csv.contains(",7,,unknown,unknown,unknown"))
        XCTAssertFalse(csv.localizedCaseInsensitiveContains("reclaimable_bytes"))
    }

    func testMeasurementRejectsAFileThatChangedAfterTheLogicalScan() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        let fileURL = root.appendingPathComponent("changing.bin")
        try Data([1, 2, 3]).write(to: fileURL)
        let scanned = try XCTUnwrap(UtilityFiles.scan(root).first)
        try Data(repeating: 9, count: 128).write(to: fileURL)

        XCTAssertThrowsError(try ReclaimMeasurement.measure(scanned))
    }

    func testFilteredPreservesRankedOrderAndAppliesNameTypeAndMinimumTogether() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        let sizes: [(String, Int)] = [
            ("Rehearsal Final.MOV", 3_000), ("notes.txt", 200), ("final-title.txt", 2_000),
            ("README", 5_000), ("final.mov", 500),
        ]
        for (name, bytes) in sizes {
            try Data(repeating: 0x19, count: bytes).write(to: root.appendingPathComponent(name))
        }
        let scanned = try UtilityFiles.scan(root)
        let files = sizes.map { name, _ in
            let file = scanned.first { $0.url.lastPathComponent == name }!
            return ReclaimFileMeasurement(scanned: file, allocatedBytes: nil, mayShareFileContent: nil, isSparse: nil)
        }
        XCTAssertEqual(
            ReclaimMeasurement.filtered(files, nameQuery: "FINAL", typeCategory: "mov").map(\.url.lastPathComponent),
            ["Rehearsal Final.MOV", "final.mov"])
        XCTAssertEqual(
            ReclaimMeasurement.filtered(files, typeCategory: "(no extension)").map(\.url.lastPathComponent),
            ["README"])
        XCTAssertEqual(
            ReclaimMeasurement.filtered(files, nameQuery: "final", minimumLogicalBytes: 1_000).map(\.url.lastPathComponent),
            ["Rehearsal Final.MOV", "final-title.txt"])
        XCTAssertEqual(
            ReclaimMeasurement.filtered(files, minimumLogicalBytes: -500).count,
            files.count,
            "A negative minimum behaves like no minimum.")
        XCTAssertTrue(ReclaimMeasurement.filtered(files, nameQuery: "missing").isEmpty)
    }

    private func makeRoot() throws -> URL {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("ReclaimMeasurementTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        return root
    }
}
