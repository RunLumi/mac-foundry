import Foundation
import XCTest
import FoundryCore
@testable import Reclaim

final class ReclaimPresentationTests: XCTestCase {
    private var scratch: URL?

    override func tearDownWithError() throws {
        if let scratch { try? FileManager.default.removeItem(at: scratch) }
        scratch = nil
        try super.tearDownWithError()
    }

    private func makeRoot() throws -> URL {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("ReclaimPresentationTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        scratch = root
        return root
    }

    private func scan(_ root: URL, _ files: [(path: String, bytes: Int)]) throws -> [ScannedFile] {
        for file in files {
            let url = root.appendingPathComponent(file.path)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(repeating: 0x2A, count: file.bytes).write(to: url)
        }
        return try UtilityFiles.scan(root)
    }

    private func scanned(_ files: [ScannedFile], _ name: String) throws -> ScannedFile {
        try XCTUnwrap(files.first { $0.url.lastPathComponent == name })
    }

    func testTypeRanksGroupByExtensionAndSortByBytesThenName() throws {
        let root = try makeRoot()
        let scannedFiles = try scan(root, [
            ("a.mov", 100), ("b.txt", 80), ("c.mov", 50),
            ("README", 30), ("d.txt", 20), ("other.bin", 120),
        ])
        let files = scannedFiles.map {
            ReclaimFileMeasurement(scanned: $0, allocatedBytes: nil, mayShareFileContent: nil, isSparse: nil, modified: nil)
        }
        let ranks = ReclaimSummary.typeRanks(files)
        XCTAssertEqual(ranks, [
            ReclaimTypeShare(name: "mov", bytes: 150),
            ReclaimTypeShare(name: "bin", bytes: 120),
            ReclaimTypeShare(name: "txt", bytes: 100),
            ReclaimTypeShare(name: "(no extension)", bytes: 30),
        ])
        XCTAssertEqual(ranks.map(\.bytes), [150, 120, 100, 30])
        XCTAssertEqual(ReclaimSummary.logicalTotal(files), 400)
    }

    func testTypeRanksHaveDeterministicNameTieBreak() throws {
        let root = try makeRoot()
        let files = try scan(root, [("a.zz", 10), ("b.aa", 10)]).map {
            ReclaimFileMeasurement(scanned: $0, allocatedBytes: nil, mayShareFileContent: nil, isSparse: nil, modified: nil)
        }
        XCTAssertEqual(ReclaimSummary.typeRanks(files).map(\.name), ["aa", "zz"])
    }

    func testBarFractionUsesLargestRankAndHandlesZero() {
        let ranks = [
            ReclaimTypeShare(name: "mov", bytes: 200),
            ReclaimTypeShare(name: "txt", bytes: 50),
        ]
        XCTAssertEqual(ReclaimSummary.barFraction(ranks[0], in: ranks), 1.0)
        XCTAssertEqual(ReclaimSummary.barFraction(ranks[1], in: ranks), 0.25, accuracy: 0.0001)
        let zero = ReclaimTypeShare(name: "empty", bytes: 0)
        XCTAssertEqual(ReclaimSummary.barFraction(zero, in: [zero]), 0.0)
        XCTAssertEqual(ReclaimSummary.barFraction(zero, in: []), 0.0)
    }

    func testDisplayCategoryLocalizesOnlyTheNoExtensionSentinel() {
        XCTAssertEqual(ReclaimSummary.displayCategory("(no extension)"), "No extension")
        XCTAssertEqual(ReclaimSummary.displayCategory("mov"), "mov")
    }

    func testSummaryTextsUseCountsAndByteUnits() {
        XCTAssertEqual(ReclaimText.scopeSummary(fileCount: 3), "Logical bytes · 3 files in scan scope")
        XCTAssertEqual(ReclaimText.knownAllocation(known: 2, total: 3), "2 of 3 files report allocation")
        XCTAssertTrue(ReclaimText.matches(count: 2, logicalBytes: 3_250_000).hasPrefix("2 matches · "))
        XCTAssertTrue(ReclaimText.matches(count: 2, logicalBytes: 3_250_000).contains("MB"))
        XCTAssertTrue(ReclaimText.typeSummary(name: "mov", bytes: 2_000_000).hasPrefix("mov: "))
    }

    func testRowLabelIncludesLogicalAllocatedFlagsAndParent() throws {
        let root = try makeRoot()
        let listed = try XCTUnwrap(scan(root, [("Studio/Rehearsal Final.mov", 512)]).first)
        let file = ReclaimFileMeasurement(
            scanned: listed,
            allocatedBytes: 256,
            mayShareFileContent: true,
            isSparse: true,
            modified: Date(timeIntervalSince1970: 1_797_670_800))
        let label = ReclaimText.rowLabel(for: file)
        XCTAssertTrue(label.contains("Rehearsal Final.mov"))
        XCTAssertTrue(label.contains("logical"))
        XCTAssertTrue(label.contains("allocated"))
        XCTAssertTrue(label.contains("sparse file"))
        XCTAssertTrue(label.contains("may share blocks"))
        XCTAssertTrue(label.contains(root.appendingPathComponent("Studio").path))
        XCTAssertTrue(label.contains(String(format: String(localized: "modified %@"), ReclaimText.modifiedDate(file.modified))))
    }

    func testRowLabelSaysUnknownWhenAllocationIsMissing() throws {
        let root = try makeRoot()
        let listed = try XCTUnwrap(scan(root, [("file.bin", 3)]).first)
        let file = ReclaimFileMeasurement(
            scanned: listed,
            allocatedBytes: nil,
            mayShareFileContent: nil,
            isSparse: nil,
            modified: nil)
        let label = ReclaimText.rowLabel(for: file)
        XCTAssertTrue(label.contains("allocated unknown"))
        XCTAssertFalse(label.contains("sparse file"))
        XCTAssertFalse(label.contains("may share blocks"))
        XCTAssertFalse(label.contains("modified"), "An unknown modification date is not announced.")
    }

    func testModifiedDateShowsUnknownForNilAndACalendarDateOtherwise() {
        XCTAssertEqual(ReclaimText.modifiedDate(nil), String(localized: "Unknown"))
        let date = Date(timeIntervalSince1970: 1_797_670_800)
        XCTAssertEqual(ReclaimText.modifiedDate(date), date.formatted(.dateTime.year().month().day()))
        XCTAssertNotEqual(ReclaimText.modifiedDate(date), String(localized: "Unknown"))
    }
}

final class ReclaimTextAdditionsTests: XCTestCase {
    func testModifiedDateIsUnknownWithoutADate() {
        XCTAssertEqual(ReclaimText.modifiedDate(nil), String(localized: "Unknown"))
    }

    func testModifiedDateFormatsAKnownDate() {
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        XCTAssertEqual(ReclaimText.modifiedDate(date), date.formatted(.dateTime.year().month().day()))
    }

    func testFolderFilterTokensNameTheFolder() {
        XCTAssertTrue(ReclaimText.folderFilter("Photos").contains("Photos"))
        XCTAssertTrue(ReclaimText.removeFolderFilter("Photos").contains("Photos"))
        XCTAssertNotEqual(ReclaimText.folderFilter("Photos"), ReclaimText.removeFolderFilter("Photos"))
    }

    func testRowLabelMentionsTheModificationDateOnlyWhenKnown() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("ReclaimTextAdditions-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        try Data(repeating: 1, count: 8).write(to: root.appendingPathComponent("a.bin"))
        let scanned = try XCTUnwrap(UtilityFiles.scan(root).first)
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let dated = ReclaimFileMeasurement(scanned: scanned, allocatedBytes: 4096, mayShareFileContent: false, isSparse: false, modified: date)
        let undated = ReclaimFileMeasurement(scanned: scanned, allocatedBytes: 4096, mayShareFileContent: false, isSparse: false, modified: nil)
        XCTAssertTrue(ReclaimText.rowLabel(for: dated).contains(ReclaimText.modifiedDate(date)))
        XCTAssertFalse(ReclaimText.rowLabel(for: undated).contains(ReclaimText.modifiedDate(date)))
    }
}
