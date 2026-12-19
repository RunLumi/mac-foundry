import Foundation
import XCTest
import FoundryCore
@testable import Reclaim

final class ReclaimSortTests: XCTestCase {
    private var scratch: URL?

    override func tearDownWithError() throws {
        if let scratch { try? FileManager.default.removeItem(at: scratch) }
        scratch = nil
        try super.tearDownWithError()
    }

    private struct Spec {
        let path: String
        let bytes: Int
        var allocated: Int64? = nil
        var modified: Date? = nil
    }

    /// Creates the synthetic files and pairs each scanned file with the allocation and date from its spec.
    private func measured(_ specs: [Spec]) throws -> [ReclaimFileMeasurement] {
        let base = FileManager.default.temporaryDirectory
            .appendingPathComponent("ReclaimSortTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        scratch = base
        for spec in specs {
            let url = base.appendingPathComponent(spec.path)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(repeating: 0x44, count: spec.bytes).write(to: url)
        }
        let scanned = try UtilityFiles.scan(base)
        return try specs.map { spec in
            let target = base.appendingPathComponent(spec.path).standardizedFileURL.path
            let file = try XCTUnwrap(scanned.first { $0.url.standardizedFileURL.path == target })
            return ReclaimFileMeasurement(
                scanned: file, allocatedBytes: spec.allocated, mayShareFileContent: nil, isSparse: nil, modified: spec.modified)
        }
    }

    private func names(_ files: [ReclaimFileMeasurement]) -> [String] {
        files.map { $0.url.lastPathComponent }
    }

    func testLogicalSizeSortsInBothDirections() throws {
        let files = try measured([
            Spec(path: "a.bin", bytes: 30), Spec(path: "b.bin", bytes: 10), Spec(path: "c.bin", bytes: 20),
        ])
        XCTAssertEqual(names(ReclaimSort.sorted(files, by: .logical, ascending: false)), ["a.bin", "c.bin", "b.bin"])
        XCTAssertEqual(names(ReclaimSort.sorted(files, by: .logical, ascending: true)), ["b.bin", "c.bin", "a.bin"])
    }

    func testNameUsesLocalizedStandardOrderSoNumbersCountAsNumbers() throws {
        let files = try measured([
            Spec(path: "file10.bin", bytes: 1), Spec(path: "file2.bin", bytes: 1), Spec(path: "File1.bin", bytes: 1),
        ])
        XCTAssertEqual(names(ReclaimSort.sorted(files, by: .name, ascending: true)), ["File1.bin", "file2.bin", "file10.bin"])
        XCTAssertEqual(names(ReclaimSort.sorted(files, by: .name, ascending: false)), ["file10.bin", "file2.bin", "File1.bin"])
    }

    func testUnknownAllocationSortsLastInBothDirections() throws {
        let files = try measured([
            Spec(path: "a.bin", bytes: 1, allocated: 100),
            Spec(path: "b.bin", bytes: 1, allocated: nil),
            Spec(path: "c.bin", bytes: 1, allocated: 5),
        ])
        XCTAssertEqual(names(ReclaimSort.sorted(files, by: .allocated, ascending: true)), ["c.bin", "a.bin", "b.bin"])
        XCTAssertEqual(names(ReclaimSort.sorted(files, by: .allocated, ascending: false)), ["a.bin", "c.bin", "b.bin"])
    }

    func testUnknownModificationDateSortsLastInBothDirections() throws {
        let files = try measured([
            Spec(path: "old.bin", bytes: 1, modified: Date(timeIntervalSince1970: 1_000)),
            Spec(path: "none.bin", bytes: 1, modified: nil),
            Spec(path: "new.bin", bytes: 1, modified: Date(timeIntervalSince1970: 2_000)),
        ])
        XCTAssertEqual(names(ReclaimSort.sorted(files, by: .modified, ascending: true)), ["old.bin", "new.bin", "none.bin"])
        XCTAssertEqual(names(ReclaimSort.sorted(files, by: .modified, ascending: false)), ["new.bin", "old.bin", "none.bin"])
    }

    func testLocationSortsByParentFolderAndKeepsPathOrderInsideAFolder() throws {
        let files = try measured([
            Spec(path: "Zeta/a.bin", bytes: 1), Spec(path: "Alpha/c.bin", bytes: 1), Spec(path: "Alpha/b.bin", bytes: 1),
        ])
        XCTAssertEqual(names(ReclaimSort.sorted(files, by: .location, ascending: true)), ["b.bin", "c.bin", "a.bin"])
        XCTAssertEqual(names(ReclaimSort.sorted(files, by: .location, ascending: false)), ["a.bin", "b.bin", "c.bin"])
    }

    func testEqualValuesBreakTiesByFullPathAscendingInEveryDirection() throws {
        let files = try measured([
            Spec(path: "b/x.bin", bytes: 10), Spec(path: "a/x.bin", bytes: 10),
        ])
        for key in [ReclaimSortKey.logical, .name] {
            for ascending in [true, false] {
                let ordered = ReclaimSort.sorted(files, by: key, ascending: ascending)
                XCTAssertEqual(ordered.map { $0.url.deletingLastPathComponent().lastPathComponent }, ["a", "b"],
                               "\(key) ascending=\(ascending)")
            }
        }
    }

    func testOrderDoesNotDependOnTheInputOrder() throws {
        let files = try measured([
            Spec(path: "a.bin", bytes: 10, allocated: nil, modified: nil),
            Spec(path: "b.bin", bytes: 10, allocated: 4, modified: Date(timeIntervalSince1970: 5)),
            Spec(path: "c.bin", bytes: 20, allocated: 4, modified: nil),
            Spec(path: "d/e.bin", bytes: 20, allocated: 9, modified: Date(timeIntervalSince1970: 5)),
        ])
        for key in ReclaimSortKey.allCases {
            for ascending in [true, false] {
                let forward = ReclaimSort.sorted(files, by: key, ascending: ascending)
                let backward = ReclaimSort.sorted(Array(files.reversed()), by: key, ascending: ascending)
                XCTAssertEqual(forward.map(\.url), backward.map(\.url), "\(key) ascending=\(ascending)")
            }
        }
    }

    func testSortPreservesEveryRow() throws {
        let files = try measured([Spec(path: "a.bin", bytes: 3), Spec(path: "b.bin", bytes: 1)])
        XCTAssertEqual(Set(ReclaimSort.sorted(files, by: .name, ascending: true).map(\.url)), Set(files.map(\.url)))
    }

    func testTableComparatorAgreesWithTheSortedOrder() throws {
        let files = try measured([
            Spec(path: "small.bin", bytes: 5), Spec(path: "large.bin", bytes: 50),
        ])
        let descending = ReclaimSortComparator(key: .logical, order: .reverse)
        XCTAssertEqual(descending.compare(files[1], files[0]), .orderedAscending, "The larger file comes first when descending.")
        XCTAssertEqual(
            names(files.sorted { descending.compare($0, $1) == .orderedAscending }),
            names(ReclaimSort.sorted(files, by: .logical, ascending: false)))

        let ascending = ReclaimSortComparator(key: .logical, order: .forward)
        XCTAssertEqual(ascending.compare(files[0], files[1]), .orderedAscending)
    }
}
