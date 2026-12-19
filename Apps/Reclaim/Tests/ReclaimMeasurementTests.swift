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
            ReclaimFileMeasurement(scanned: file, allocatedBytes: Int64((index + 1) * 10), mayShareFileContent: false, isSparse: false, modified: nil)
        }
        let unknown = ReclaimFileMeasurement(
            scanned: scanned[0],
            allocatedBytes: nil,
            mayShareFileContent: nil,
            isSparse: nil,
            modified: nil
        )

        XCTAssertEqual(ReclaimMeasurement.reportedAllocatedTotal(known), 30)
        XCTAssertNil(ReclaimMeasurement.reportedAllocatedTotal([unknown, known[1]]))
    }

    func testReportedAllocationTotalRejectsNegativeMetadata() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        try Data([1]).write(to: root.appendingPathComponent("file.bin"))
        let scanned = try XCTUnwrap(UtilityFiles.scan(root).first)
        let invalid = ReclaimFileMeasurement(scanned: scanned, allocatedBytes: -1, mayShareFileContent: nil, isSparse: nil, modified: nil)

        XCTAssertNil(ReclaimMeasurement.reportedAllocatedTotal([invalid]))
    }

    func testReportedAllocationTotalFailsClosedOnOverflow() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        try Data([1]).write(to: root.appendingPathComponent("file.bin"))
        let scanned = try XCTUnwrap(UtilityFiles.scan(root).first)
        let large = ReclaimFileMeasurement(scanned: scanned, allocatedBytes: Int64.max, mayShareFileContent: nil, isSparse: nil, modified: nil)
        let additional = ReclaimFileMeasurement(scanned: scanned, allocatedBytes: 1, mayShareFileContent: nil, isSparse: nil, modified: nil)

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
            isSparse: true,
            modified: nil
        )
        let unknown = ReclaimFileMeasurement(
            scanned: measured,
            allocatedBytes: nil,
            mayShareFileContent: nil,
            isSparse: nil,
            modified: nil
        )

        let csv = String(decoding: try ReclaimMeasurement.allocationCSV([reported, unknown]), as: UTF8.self)
        XCTAssertTrue(csv.hasPrefix("path,logical_bytes,file_allocated_bytes,allocation_status,may_share_file_content,is_sparse,last_modified\r\n"))
        XCTAssertTrue(csv.contains("\"\(measured.url.path)\""))
        XCTAssertTrue(csv.contains(",7,32,reported,true,true,\r\n"))
        XCTAssertTrue(csv.contains(",7,,unknown,unknown,unknown,\r\n"))
        XCTAssertFalse(csv.localizedCaseInsensitiveContains("reclaimable_bytes"))
    }

    func testCSVWritesLastModifiedAsUTCISO8601AndLeavesUnknownEmpty() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        try Data("dated".utf8).write(to: root.appendingPathComponent("dated.txt"))
        let scanned = try XCTUnwrap(UtilityFiles.scan(root).first)
        // 2026-12-19T09:00:00Z
        let dated = ReclaimFileMeasurement(
            scanned: scanned, allocatedBytes: nil, mayShareFileContent: nil, isSparse: nil,
            modified: Date(timeIntervalSince1970: 1_797_670_800))
        let undated = ReclaimFileMeasurement(
            scanned: scanned, allocatedBytes: nil, mayShareFileContent: nil, isSparse: nil, modified: nil)

        let csv = String(decoding: try ReclaimMeasurement.allocationCSV([dated, undated]), as: UTF8.self)
        let rows = csv.components(separatedBy: "\r\n")
        XCTAssertTrue(rows[0].hasSuffix(",is_sparse,last_modified"))
        XCTAssertTrue(rows[1].hasSuffix(",unknown,unknown,unknown,2026-12-19T09:00:00Z"), rows[1])
        XCTAssertTrue(rows[2].hasSuffix(",unknown,unknown,unknown,"), rows[2])
    }

    func testMeasurementReadsTheContentModificationDate() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        let fileURL = root.appendingPathComponent("aged.txt")
        try Data([1, 2]).write(to: fileURL)
        let stamp = Date(timeIntervalSince1970: 1_700_000_000)
        try FileManager.default.setAttributes([.modificationDate: stamp], ofItemAtPath: fileURL.path)

        let measured = try ReclaimMeasurement.measure(XCTUnwrap(UtilityFiles.scan(root).first))
        let modified = try XCTUnwrap(measured.modified)
        XCTAssertEqual(modified.timeIntervalSince1970, stamp.timeIntervalSince1970, accuracy: 1)
    }

    // MARK: - Untouched-for filter

    private var utc: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    private func utcDate(_ year: Int, _ month: Int, _ day: Int) throws -> Date {
        try XCTUnwrap(utc.date(from: DateComponents(year: year, month: month, day: day, hour: 9)))
    }

    func testCutoffIsNilForZeroAndSubtractsWholeMonths() throws {
        let now = try utcDate(2026, 12, 19)
        XCTAssertNil(ReclaimMeasurement.cutoff(monthsAgo: 0, now: now, calendar: utc))
        XCTAssertNil(ReclaimMeasurement.cutoff(monthsAgo: -3, now: now, calendar: utc))
        XCTAssertEqual(ReclaimMeasurement.cutoff(monthsAgo: 6, now: now, calendar: utc), try utcDate(2026, 6, 19))
        XCTAssertEqual(ReclaimMeasurement.cutoff(monthsAgo: 12, now: now, calendar: utc), try utcDate(2025, 12, 19))
        XCTAssertEqual(ReclaimMeasurement.cutoff(monthsAgo: 24, now: now, calendar: utc), try utcDate(2024, 12, 19))
    }

    func testUntouchedFilterKeepsOnlyFilesModifiedAtOrBeforeTheCutoffAndHidesUnknownDates() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        let sizes: [(String, Int)] = [("old.txt", 10), ("recent.txt", 20), ("unknown.txt", 30), ("edge.txt", 40)]
        for (name, bytes) in sizes {
            try Data(repeating: 1, count: bytes).write(to: root.appendingPathComponent(name))
        }
        let scanned = try UtilityFiles.scan(root)
        let cutoff = try utcDate(2026, 6, 19)
        let dates: [String: Date?] = [
            "old.txt": try utcDate(2025, 1, 1),
            "recent.txt": try utcDate(2026, 12, 1),
            "unknown.txt": nil,
            "edge.txt": cutoff,
        ]
        let files = try sizes.map { name, _ in
            let file = try XCTUnwrap(scanned.first { $0.url.lastPathComponent == name })
            return ReclaimFileMeasurement(
                scanned: file, allocatedBytes: nil, mayShareFileContent: nil, isSparse: nil,
                modified: try XCTUnwrap(dates[name]))
        }

        let untouched = ReclaimMeasurement.filtered(files, untouchedSince: cutoff)
        XCTAssertEqual(Set(untouched.map(\.url.lastPathComponent)), ["old.txt", "edge.txt"])
        XCTAssertEqual(ReclaimMeasurement.filtered(files).count, files.count, "No cutoff keeps unknown dates visible.")
    }

    func testUntouchedFilterComposesWithTheNameFilter() throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        try Data([1]).write(to: root.appendingPathComponent("draft.txt"))
        try Data([2]).write(to: root.appendingPathComponent("final.txt"))
        let scanned = try UtilityFiles.scan(root)
        let files = try scanned.map { file in
            ReclaimFileMeasurement(
                scanned: file, allocatedBytes: nil, mayShareFileContent: nil, isSparse: nil,
                modified: try utcDate(2024, 1, 1))
        }
        let cutoff = try utcDate(2025, 1, 1)
        XCTAssertEqual(
            ReclaimMeasurement.filtered(files, nameQuery: "draft", untouchedSince: cutoff).map(\.url.lastPathComponent),
            ["draft.txt"])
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
            return ReclaimFileMeasurement(scanned: file, allocatedBytes: nil, mayShareFileContent: nil, isSparse: nil, modified: nil)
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
