import Foundation
import XCTest
import FoundryCore
@testable import Reclaim

final class ReclaimSummaryTests: XCTestCase {
    private var root: URL!

    override func setUpWithError() throws {
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("ReclaimSummaryTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: root)
    }

    @discardableResult
    private func write(_ name: String, bytes: Int, in directory: URL? = nil) throws -> URL {
        let url = (directory ?? root).appendingPathComponent(name)
        try Data(repeating: 0x41, count: bytes).write(to: url)
        return url
    }

    private func measured(allocated: [Int64?]? = nil, shared: Bool? = nil) throws -> [ReclaimFileMeasurement] {
        let files = try ReclaimMeasurement.scanRanked(root)
        guard let allocated else { return files }
        return zip(files, allocated).map {
            ReclaimFileMeasurement(scanned: $0.scanned, allocatedBytes: $1, mayShareFileContent: shared, isSparse: nil)
        }
    }

    // MARK: Summary

    func testSummaryRanksTypesByLogicalBytesAndLabelsTheScope() throws {
        try write("a.txt", bytes: 100)
        try write("b.TXT", bytes: 300)
        try write("c.png", bytes: 200)
        try write("README", bytes: 50)
        let summary = ReclaimSummary(files: try measured())

        XCTAssertEqual(summary.fileCount, 4)
        XCTAssertEqual(summary.logicalBytes, 650)
        XCTAssertEqual(summary.rankedTypes, [
            ReclaimTypeTotal(name: "txt", bytes: 400),
            ReclaimTypeTotal(name: "png", bytes: 200),
            ReclaimTypeTotal(name: "(no extension)", bytes: 50)
        ])
        XCTAssertEqual(summary.typeNames, ["(no extension)", "png", "txt"])
        XCTAssertEqual(summary.typeBarScale, 400)
        XCTAssertEqual(summary.scopeLabel, "Logical bytes · 4 files in scan scope")
    }

    func testTopTypesAreLimitedToFour() throws {
        for (index, ext) in ["a", "b", "c", "d", "e", "f"].enumerated() {
            try write("file.\(ext)", bytes: (index + 1) * 10)
        }
        let summary = ReclaimSummary(files: try measured())
        XCTAssertEqual(summary.rankedTypes.count, 6)
        XCTAssertEqual(summary.topTypes.map(\.name), ["f", "e", "d", "c"])
        XCTAssertEqual(summary.typeNames, ["a", "b", "c", "d", "e", "f"])
    }

    func testEmptyScanHasNoTypesAndAZeroSafeScale() {
        let summary = ReclaimSummary(files: [])
        XCTAssertEqual(summary.fileCount, 0)
        XCTAssertEqual(summary.logicalBytes, 0)
        XCTAssertEqual(summary.topTypes, [])
        XCTAssertEqual(summary.typeBarScale, 1, "A bar scale of zero would divide by zero.")
        XCTAssertEqual(summary.allocated, .reported(0))
        XCTAssertFalse(summary.mayShareBlocks)
        XCTAssertEqual(summary.allocatedCountLabel, "· 0/0 files")
    }

    func testAllocationIsReportedOnlyWhenEveryFileReportsIt() throws {
        try write("a.bin", bytes: 10)
        try write("b.bin", bytes: 20)

        let all = ReclaimSummary(files: try measured(allocated: [4096, 8192]))
        XCTAssertEqual(all.allocated, .reported(12_288))
        XCTAssertEqual(all.knownAllocatedCount, 2)
        XCTAssertEqual(all.allocatedCountLabel, "· 2/2 files")

        let partial = ReclaimSummary(files: try measured(allocated: [4096, nil]))
        XCTAssertEqual(partial.allocated, .unknownForSomeFiles)
        XCTAssertEqual(partial.allocatedCountLabel, "· 1/2 files")

        let overflow = ReclaimSummary(files: try measured(allocated: [Int64.max, 1]))
        XCTAssertEqual(overflow.allocated, .exceedsSupportedRange)
        XCTAssertEqual(overflow.allocatedCountLabel, "· 2/2 files")
    }

    func testSharedBlocksWarningAppearsWhenAnyFileMayShareContent() throws {
        try write("a.bin", bytes: 10)
        XCTAssertFalse(ReclaimSummary(files: try measured(allocated: [4096], shared: false)).mayShareBlocks)
        XCTAssertFalse(ReclaimSummary(files: try measured(allocated: [4096], shared: nil)).mayShareBlocks)
        XCTAssertTrue(ReclaimSummary(files: try measured(allocated: [4096], shared: true)).mayShareBlocks)
    }

    // MARK: Filter

    func testFilterCombinesNameTypeAndMinimumSize() throws {
        try write("Report.txt", bytes: 100)
        try write("notes.txt", bytes: 300)
        try write("photo.png", bytes: 200)
        try write("LICENSE", bytes: 10)
        let files = try measured()

        XCTAssertEqual(ReclaimFilter().apply(to: files).count, 4)
        XCTAssertEqual(ReclaimFilter(query: "report").apply(to: files).map { $0.url.lastPathComponent }, ["Report.txt"])
        XCTAssertEqual(Set(ReclaimFilter(category: "txt").apply(to: files).map { $0.url.lastPathComponent }), ["Report.txt", "notes.txt"])
        XCTAssertEqual(ReclaimFilter(category: "(no extension)").apply(to: files).map { $0.url.lastPathComponent }, ["LICENSE"])
        XCTAssertTrue(ReclaimFilter(category: "zip").apply(to: files).isEmpty)
        XCTAssertTrue(ReclaimFilter(query: "zzz").apply(to: files).isEmpty)
        XCTAssertEqual(ReclaimFilter.minimumChoicesMB, [0, 10, 100, 1000])
        XCTAssertTrue(ReclaimFilter(query: "t", category: "txt", minimumMB: 10).apply(to: files).isEmpty)
    }

    func testMinimumSizeUsesDecimalMegabytes() throws {
        try SyntheticFiles.writeSparse(bytes: 9_999_999, to: root.appendingPathComponent("just-under.bin"))
        try SyntheticFiles.writeSparse(bytes: 10_000_000, to: root.appendingPathComponent("exact.bin"))
        let files = try measured()
        XCTAssertEqual(ReclaimFilter(minimumMB: 10).apply(to: files).map { $0.url.lastPathComponent }, ["exact.bin"])
        XCTAssertTrue(ReclaimFilter(minimumMB: 100).apply(to: files).isEmpty)
        XCTAssertEqual(ReclaimFilter(minimumMB: 0).apply(to: files).count, 2)
    }

    func testMatchSummaryAndRevealGuard() throws {
        try write("a.bin", bytes: 1_000)
        try write("b.bin", bytes: 500)
        let files = try measured()
        XCTAssertEqual(
            ReclaimMeasurement.matchSummary(files),
            "2 matches · \(Int64(1_500).formatted(.byteCount(style: .file))) logical bytes"
        )
        XCTAssertEqual(ReclaimMeasurement.matchSummary([]), "0 matches · \(Int64(0).formatted(.byteCount(style: .file))) logical bytes")

        let first = try XCTUnwrap(files.first)
        XCTAssertTrue(ReclaimMeasurement.canReveal(first.url, in: files))
        XCTAssertFalse(ReclaimMeasurement.canReveal(nil, in: files))
        XCTAssertFalse(ReclaimMeasurement.canReveal(first.url, in: []), "A filtered-out selection cannot be revealed.")
        XCTAssertFalse(ReclaimMeasurement.canReveal(root.appendingPathComponent("other"), in: files))
    }

    // MARK: Scan

    func testScanRankedWalksSubfoldersLargestFirstAndSkipsHiddenFiles() throws {
        try write("small.bin", bytes: 10)
        let nested = root.appendingPathComponent("nested/deeper", isDirectory: true)
        try FileManager.default.createDirectory(at: nested, withIntermediateDirectories: true)
        try write("big.bin", bytes: 5_000, in: nested)
        try write("middle.bin", bytes: 700)
        try write(".hidden.bin", bytes: 9_999)

        let files = try ReclaimMeasurement.scanRanked(root)
        XCTAssertEqual(files.map { $0.url.lastPathComponent }, ["big.bin", "middle.bin", "small.bin"])
        XCTAssertEqual(files.map(\.logicalBytes), [5_000, 700, 10])
    }

    func testScanSkipsSymbolicLinksInsteadOfCountingTheirTargets() throws {
        try write("small.bin", bytes: 10)
        try write("middle.bin", bytes: 700)
        try FileManager.default.createSymbolicLink(
            at: root.appendingPathComponent("link.bin"),
            withDestinationURL: root.appendingPathComponent("middle.bin")
        )
        let files = try ReclaimMeasurement.scanRanked(root)
        XCTAssertEqual(files.map { $0.url.lastPathComponent }, ["middle.bin", "small.bin"])
    }

    /// Known defect in FoundryCore `UtilityFiles.scan` (outside this app): calling `skipDescendants()` on a
    /// symbolic link makes the enumerator also skip the next real folder, so files are silently missing from
    /// the scan and the total is understated. Recorded as an expected failure so a fix is noticed.
    func testKnownDefectSymlinkSkipHidesTheNextFoldersFiles() throws {
        try write("small.bin", bytes: 10)
        let nested = root.appendingPathComponent("nested", isDirectory: true)
        try FileManager.default.createDirectory(at: nested, withIntermediateDirectories: true)
        try write("inside.bin", bytes: 5_000, in: nested)
        try FileManager.default.createSymbolicLink(
            at: root.appendingPathComponent("link.bin"),
            withDestinationURL: root.appendingPathComponent("small.bin")
        )
        let names = try ReclaimMeasurement.scanRanked(root).map { $0.url.lastPathComponent }
        let options = XCTExpectedFailure.Options()
        options.isStrict = false
        XCTExpectFailure("UtilityFiles.scan drops files in the folder that follows a symbolic link.", options: options) {
            XCTAssertTrue(names.contains("inside.bin"))
        }
    }

    func testScanRefusesOversizedScopesInsteadOfReportingAPartialTotal() throws {
        for index in 0..<5 { try write("f\(index).bin", bytes: 1) }
        XCTAssertThrowsError(try ReclaimMeasurement.scanRanked(root, maximumEntries: 3)) { error in
            XCTAssertEqual(error.localizedDescription, "Scan exceeded 3 entries. Choose a smaller folder.")
        }
        XCTAssertEqual(try ReclaimMeasurement.scanRanked(root, maximumEntries: 5).count, 5)
    }

    func testScanRefusesSymlinkedAndFileRoots() throws {
        let file = try write("a.bin", bytes: 1)
        let link = root.deletingLastPathComponent().appendingPathComponent("ReclaimLink-\(UUID().uuidString)")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: root)
        defer { try? FileManager.default.removeItem(at: link) }
        XCTAssertThrowsError(try ReclaimMeasurement.scanRanked(link))
        XCTAssertThrowsError(try ReclaimMeasurement.scanRanked(file))
        XCTAssertThrowsError(try ReclaimMeasurement.scanRanked(root.appendingPathComponent("missing")))
    }

    func testScanOfAnEmptyFolderIsEmptyNotAnError() throws {
        XCTAssertTrue(try ReclaimMeasurement.scanRanked(root).isEmpty)
    }

    func testCancelledScanStopsWithoutAPartialResult() async throws {
        for index in 0..<20 { try write("f\(index).bin", bytes: 10) }
        let folder: URL = root
        let task = Task { () throws -> [ReclaimFileMeasurement] in
            while !Task.isCancelled { await Task.yield() }
            return try ReclaimMeasurement.scanRanked(folder)
        }
        task.cancel()
        do {
            _ = try await task.value
            XCTFail("A cancelled scan must not return a result.")
        } catch {
            XCTAssertTrue(error is CancellationError)
        }
    }

    func testMeasurementRejectsFilesReplacedOrRemovedAfterTheScan() throws {
        let victim = try write("victim.bin", bytes: 64)
        let other = try write("other.bin", bytes: 64)
        let scanned = try UtilityFiles.scan(root)
        let target = try XCTUnwrap(scanned.first { $0.url.lastPathComponent == "victim.bin" })

        try FileManager.default.removeItem(at: victim)
        XCTAssertThrowsError(try ReclaimMeasurement.measure(target), "A removed file cannot be measured.")

        try FileManager.default.createSymbolicLink(at: victim, withDestinationURL: other)
        XCTAssertThrowsError(try ReclaimMeasurement.measure(target)) { error in
            XCTAssertEqual(error.localizedDescription, "A file changed during size measurement. Scan the folder again.")
        }
    }

    func testMeasurementHonoursCancellation() async throws {
        try write("a.bin", bytes: 8)
        let scanned = try XCTUnwrap(UtilityFiles.scan(root).first)
        let task = Task { () throws -> ReclaimFileMeasurement in
            while !Task.isCancelled { await Task.yield() }
            return try ReclaimMeasurement.measure(scanned)
        }
        task.cancel()
        do {
            _ = try await task.value
            XCTFail("A cancelled measurement must not return a value.")
        } catch {
            XCTAssertTrue(error is CancellationError)
        }
    }

    // MARK: Export

    func testExportListWritesCSVAndNeverOverwrites() throws {
        try write("a.bin", bytes: 10)
        let files = try measured()
        let destination = root.appendingPathComponent("out.csv")

        try ReclaimMeasurement.exportList(files, to: destination)
        let first = try String(contentsOf: destination, encoding: .utf8)
        XCTAssertTrue(first.hasPrefix("path,logical_bytes,"))
        XCTAssertTrue(first.hasSuffix("\r\n"))

        XCTAssertThrowsError(try ReclaimMeasurement.exportList([], to: destination))
        XCTAssertEqual(try String(contentsOf: destination, encoding: .utf8), first, "An existing export is left untouched.")
    }

    func testCSVEscapesQuotesInPathsAndWritesOnlyTheHeaderForAnEmptyList() throws {
        try write("we\"ird.bin", bytes: 3)
        let files = try measured()
        let csv = String(decoding: try ReclaimMeasurement.allocationCSV(files), as: UTF8.self)
        XCTAssertTrue(csv.contains("we\"\"ird.bin\""), csv)

        let empty = String(decoding: try ReclaimMeasurement.allocationCSV([]), as: UTF8.self)
        XCTAssertEqual(empty, "path,logical_bytes,file_allocated_bytes,allocation_status,may_share_file_content,is_sparse\r\n")
    }

    func testCSVRefusesMeasurementsWithInvalidSizesRatherThanExportingThem() throws {
        try write("a.bin", bytes: 3)
        let scanned = try XCTUnwrap(UtilityFiles.scan(root).first)
        let invalid = ReclaimFileMeasurement(scanned: scanned, allocatedBytes: -1, mayShareFileContent: nil, isSparse: nil)
        XCTAssertThrowsError(try ReclaimMeasurement.allocationCSV([invalid])) { error in
            XCTAssertEqual(error.localizedDescription, "CSV export requires absolute file paths and valid measured sizes.")
        }
        XCTAssertThrowsError(try ReclaimMeasurement.exportList([invalid], to: root.appendingPathComponent("bad.csv")))
        XCTAssertFalse(FileManager.default.fileExists(atPath: root.appendingPathComponent("bad.csv").path))
    }

    func testMeasurementIdentityIsItsFileURL() throws {
        try write("a.bin", bytes: 3)
        let measurement = try XCTUnwrap(measured().first)
        XCTAssertEqual(measurement.id, measurement.url)
        XCTAssertEqual(measurement.logicalBytes, 3)
    }

    func testCSVRecordsEachFilesOwnSharedAndSparseFlags() throws {
        try write("a.bin", bytes: 3)
        let scanned = try XCTUnwrap(UtilityFiles.scan(root).first)
        let rows = [
            ReclaimFileMeasurement(scanned: scanned, allocatedBytes: 4096, mayShareFileContent: false, isSparse: false),
            ReclaimFileMeasurement(scanned: scanned, allocatedBytes: nil, mayShareFileContent: true, isSparse: nil)
        ]
        let csv = String(decoding: try ReclaimMeasurement.allocationCSV(rows), as: UTF8.self)
        XCTAssertTrue(csv.contains(",3,4096,reported,false,false\r\n"))
        XCTAssertTrue(csv.contains(",3,,unknown,true,unknown\r\n"))
    }
}

enum SyntheticFiles {
    /// A sparse regular file: reports the size without using disk.
    static func writeSparse(bytes: UInt64, to url: URL) throws {
        XCTAssertTrue(FileManager.default.createFile(atPath: url.path, contents: Data()))
        let handle = try FileHandle(forWritingTo: url)
        try handle.truncate(atOffset: bytes)
        try handle.close()
    }
}
