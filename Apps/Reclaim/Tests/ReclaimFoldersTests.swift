import Foundation
import XCTest
import FoundryCore
@testable import Reclaim

final class ReclaimFoldersTests: XCTestCase {
    private var scratch: URL?

    override func tearDownWithError() throws {
        if let scratch { try? FileManager.default.removeItem(at: scratch) }
        scratch = nil
        try super.tearDownWithError()
    }

    private func makeBase() throws -> URL {
        let base = FileManager.default.temporaryDirectory
            .appendingPathComponent("ReclaimFoldersTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        scratch = base
        return base
    }

    /// Writes synthetic files under `base`, then measures everything scanned below `base`.
    private func measured(_ base: URL, _ files: [(path: String, bytes: Int)]) throws -> [ReclaimFileMeasurement] {
        for file in files {
            let url = base.appendingPathComponent(file.path)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(repeating: 0x33, count: file.bytes).write(to: url)
        }
        return try UtilityFiles.scan(base).map {
            ReclaimFileMeasurement(scanned: $0, allocatedBytes: nil, mayShareFileContent: nil, isSparse: nil, modified: nil)
        }
    }

    private func row(_ files: [ReclaimFileMeasurement], _ name: String) throws -> ReclaimFileMeasurement {
        try XCTUnwrap(files.first { $0.url.lastPathComponent == name })
    }

    func testFilesDirectlyInTheRootUseTheTopLevelBucket() throws {
        let root = try makeBase()
        let files = try measured(root, [("top.bin", 10)])

        XCTAssertEqual(ReclaimFolders.key(for: try row(files, "top.bin"), root: root), "")
        XCTAssertEqual(ReclaimFolders.ranks(files, root: root), [
            ReclaimFolderShare(name: ReclaimFolders.displayName(for: ""), key: "", bytes: 10),
        ])
        XCTAssertEqual(ReclaimFolders.displayName(for: ""), String(localized: "Top level"))
    }

    func testNestedFilesUseTheFirstComponentBelowTheRootAndSumTheirBytes() throws {
        let base = try makeBase()
        let root = base.appendingPathComponent("Library", isDirectory: true)
        let files = try measured(root, [
            ("Photos/2026/a.jpg", 100), ("Photos/b.jpg", 50), ("Notes/c.txt", 5),
        ])

        XCTAssertEqual(ReclaimFolders.key(for: try row(files, "a.jpg"), root: root), "Photos")
        XCTAssertEqual(ReclaimFolders.key(for: try row(files, "c.txt"), root: root), "Notes")
        XCTAssertEqual(ReclaimFolders.ranks(files, root: root), [
            ReclaimFolderShare(name: "Photos", key: "Photos", bytes: 150),
            ReclaimFolderShare(name: "Notes", key: "Notes", bytes: 5),
        ])
    }

    func testPathPrefixSiblingIsNotTreatedAsInsideTheRoot() throws {
        let base = try makeBase()
        // /…/a/bc is a sibling of /…/a/b, not a child, even though the string starts with it.
        let files = try measured(base.appendingPathComponent("a", isDirectory: true), [
            ("b/inside.bin", 7), ("bc/outside.bin", 9),
        ])
        let root = base.appendingPathComponent("a/b", isDirectory: true)

        XCTAssertNil(ReclaimFolders.key(for: try row(files, "outside.bin"), root: root))
        XCTAssertEqual(ReclaimFolders.key(for: try row(files, "inside.bin"), root: root), "")
        XCTAssertEqual(ReclaimFolders.ranks(files, root: root).map(\.bytes), [7])
    }

    func testFilesOutsideTheRootAreExcludedFromRanksAndFolderFilters() throws {
        let base = try makeBase()
        let files = try measured(base, [("root/keep.bin", 3), ("other/x.bin", 20)])
        let root = base.appendingPathComponent("root", isDirectory: true)

        XCTAssertNil(ReclaimFolders.key(for: try row(files, "x.bin"), root: root))
        XCTAssertEqual(ReclaimFolders.ranks(files, root: root).map(\.key), [""])
        XCTAssertEqual(ReclaimMeasurement.filtered(files, folderKey: "", root: root).map(\.url.lastPathComponent), ["keep.bin"])
    }

    func testRanksOrderByBytesThenKeyForDeterministicTies() throws {
        let root = try makeBase()
        let files = try measured(root, [("beta/x.bin", 10), ("alpha/y.bin", 10), ("gamma/z.bin", 30)])

        XCTAssertEqual(ReclaimFolders.ranks(files, root: root).map(\.key), ["gamma", "alpha", "beta"])
    }

    func testRootWithATrailingSlashStillRanksItsChildren() throws {
        let base = try makeBase()
        let files = try measured(base, [("Photos/a.jpg", 4)])
        let rootWithSlash = URL(fileURLWithPath: base.path + "/", isDirectory: true)

        XCTAssertEqual(ReclaimFolders.ranks(files, root: rootWithSlash).map(\.key), ["Photos"])
    }

    func testFolderFilterComposesWithTheNameAndTypeFilters() throws {
        let root = try makeBase()
        let files = try measured(root, [
            ("Photos/final.mov", 300), ("Photos/notes.txt", 200), ("Docs/final.pdf", 100), ("final.mov", 50),
        ])

        XCTAssertEqual(
            ReclaimMeasurement.filtered(files, nameQuery: "final", folderKey: "Photos", root: root).map(\.url.lastPathComponent),
            ["final.mov"])
        XCTAssertEqual(
            ReclaimMeasurement.filtered(files, typeCategory: "mov", folderKey: "Photos", root: root)
                .map { $0.url.resolvingSymlinksInPath().path },
            [root.appendingPathComponent("Photos/final.mov").resolvingSymlinksInPath().path],
            "The scanner may report /private/var for a /var temporary root; compare resolved paths.")
        XCTAssertEqual(
            ReclaimMeasurement.filtered(files, folderKey: "", root: root).map(\.url.lastPathComponent),
            ["final.mov"],
            "The empty key selects only files directly in the root.")
        XCTAssertEqual(ReclaimMeasurement.filtered(files, folderKey: nil, root: root).count, files.count)
    }

    func testFolderFilterWithoutARootMatchesNothingInsteadOfGuessing() throws {
        let root = try makeBase()
        let files = try measured(root, [("Photos/a.jpg", 4)])

        XCTAssertTrue(ReclaimMeasurement.filtered(files, folderKey: "Photos").isEmpty)
    }

    func testBarFractionUsesTheLargestFolderAsFullWidth() {
        let ranks = [
            ReclaimFolderShare(name: "Photos", key: "Photos", bytes: 200),
            ReclaimFolderShare(name: "Docs", key: "Docs", bytes: 50),
        ]
        XCTAssertEqual(ReclaimFolders.barFraction(ranks[0], in: ranks), 1.0)
        XCTAssertEqual(ReclaimFolders.barFraction(ranks[1], in: ranks), 0.25, accuracy: 0.0001)
        XCTAssertEqual(ReclaimFolders.barFraction(ranks[1], in: []), 0.0)
    }
}
