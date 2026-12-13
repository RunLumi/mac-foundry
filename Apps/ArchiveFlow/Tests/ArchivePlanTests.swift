import FoundryCore
import XCTest
@testable import ArchiveFlow

final class ArchivePlanTests: XCTestCase {
    private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("archiveplan-tests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }
    override func tearDownWithError() throws { try? FileManager.default.removeItem(at: directory) }

    /// Writes a file at a relative path, creating its folder first.
    @discardableResult
    private func write(_ path: String, _ text: String = "x") throws -> URL {
        let url = directory.appendingPathComponent(path)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(text.utf8).write(to: url)
        return url
    }

    private func folder(_ name: String) throws -> URL {
        let url = directory.appendingPathComponent(name, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    // MARK: DropRoute

    func testSingleZipInspects() throws {
        let zip = try write("archive.zip")
        XCTAssertEqual(DropRoute.route([zip]), .inspect(zip))
    }

    func testUppercaseZipInspects() throws {
        let zip = try write("ARCHIVE.ZIP")
        XCTAssertEqual(DropRoute.route([zip]), .inspect(zip))
    }

    func testZipWithOtherFilesIsAddedNotInspected() throws {
        let zip = try write("a.zip")
        let text = try write("b.txt")
        XCTAssertEqual(DropRoute.route([zip, text]), .add([zip, text], refused: []))
    }

    func testFolderIsRefusedByNameWhileFileIsAdded() throws {
        let file = try write("note.txt")
        let sub = try folder("Photos")
        XCTAssertEqual(DropRoute.route([sub, file]), .add([file], refused: ["Photos"]))
    }

    func testSymlinkToFileIsRefused() throws {
        let target = try write("target.txt")
        let link = directory.appendingPathComponent("link.txt")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: target)
        XCTAssertEqual(DropRoute.route([link]), .add([], refused: ["link.txt"]))
    }

    func testSymlinkToZipIsNotInspected() throws {
        let target = try write("real.zip")
        let link = directory.appendingPathComponent("alias.zip")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: target)
        XCTAssertEqual(DropRoute.route([link]), .add([], refused: ["alias.zip"]))
    }

    func testMissingPathIsRefused() {
        let missing = directory.appendingPathComponent("missing.txt")
        XCTAssertEqual(DropRoute.route([missing]), .add([], refused: ["missing.txt"]))
    }

    func testEmptyDropDoesNothing() {
        XCTAssertEqual(DropRoute.route([]), .nothing)
    }

    func testOnlyFolderIsRefusedWithoutAddingAnything() throws {
        let sub = try folder("Only")
        XCTAssertEqual(DropRoute.route([sub]), .add([], refused: ["Only"]))
    }

    // MARK: ArchivePlan

    func testOrdinaryListIsReadyWithSizes() throws {
        let a = try write("a.txt", "hello")
        let b = try write("b.txt", "abc")
        let plan = ArchivePlan(files: [a, b])
        XCTAssertTrue(plan.isReady)
        XCTAssertNil(plan.blockingReason)
        XCTAssertEqual(plan.rows.map(\.name), ["a.txt", "b.txt"])
        XCTAssertEqual(plan.rows.map(\.bytes), [5, 3])
        XCTAssertEqual(plan.rows.map(\.issue), [nil, nil])
        XCTAssertEqual(plan.totalBytes, 8)
    }

    func testHiddenNameIsUnsupported() throws {
        let env = try write(".env", "SECRET=1")
        let plan = ArchivePlan(files: [env])
        XCTAssertEqual(plan.rows.first?.issue, .unsupportedName)
        XCTAssertEqual(plan.blockingReason, "1 file can't go in a ZIP. Remove it to continue.")
    }

    func testColonInNameIsUnsupported() throws {
        let plan = ArchivePlan(files: [try write("a:b.txt")])
        XCTAssertEqual(plan.rows.first?.issue, .unsupportedName)
    }

    func testNFDNameMatchesNFCNameAsDuplicate() throws {
        let nfc = try write("one/\u{00C4}.txt")
        let nfd = try write("two/A\u{0308}.txt")
        let plan = ArchivePlan(files: [nfc, nfd])
        XCTAssertNil(plan.rows[0].issue)
        XCTAssertEqual(plan.rows[1].issue, .duplicateName)
        XCTAssertEqual(plan.blockingReason, "1 file can't go in a ZIP. Remove it to continue.")
    }

    func testCaseOnlyDifferenceIsDuplicate() throws {
        let upper = try write("one/Read.txt")
        let lower = try write("two/read.txt")
        let plan = ArchivePlan(files: [upper, lower])
        XCTAssertNil(plan.rows[0].issue)
        XCTAssertEqual(plan.rows[1].issue, .duplicateName)
    }

    func testFolderIsNotRegularFile() throws {
        let sub = try folder("Folder")
        let plan = ArchivePlan(files: [sub])
        XCTAssertEqual(plan.rows.first?.issue, .notRegularFile)
        XCTAssertNil(plan.rows.first?.bytes)
    }

    func testSymlinkIsNotRegularFile() throws {
        let target = try write("target.txt")
        let link = directory.appendingPathComponent("link.txt")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: target)
        let plan = ArchivePlan(files: [link])
        XCTAssertEqual(plan.rows.first?.issue, .notRegularFile)
    }

    func testMissingFileIsUnreadable() {
        let plan = ArchivePlan(files: [directory.appendingPathComponent("gone.txt")])
        XCTAssertEqual(plan.rows.first?.issue, .unreadable)
        XCTAssertFalse(plan.isReady)
    }

    func testEmptyPlanGivesReason() {
        let plan = ArchivePlan(files: [])
        XCTAssertEqual(plan.blockingReason, "Add files to create a ZIP.")
        XCTAssertFalse(plan.isReady)
    }

    func testMoreThanFiveHundredFilesIsBlocked() throws {
        let files = try (0...500).map { try write("f\(String(format: "%04d", $0)).txt") }
        XCTAssertEqual(files.count, 501)
        XCTAssertEqual(ArchivePlan(files: files).blockingReason, "Choose at most 500 files.")
    }

    func testOverLimitTotalIsBlocked() throws {
        // Sparse file one byte over the archive cap: sizes are read without loading the bytes.
        let url = directory.appendingPathComponent("huge.bin")
        FileManager.default.createFile(atPath: url.path, contents: nil)
        let handle = try FileHandle(forWritingTo: url)
        try handle.truncate(atOffset: UInt64(StoredZIP.maximumBytes + 1))
        try handle.close()
        let plan = ArchivePlan(files: [url])
        XCTAssertEqual(plan.totalBytes, StoredZIP.maximumBytes + 1)
        XCTAssertEqual(plan.blockingReason, "The files add up to more than 64 MB. Remove some to continue.")
    }

    func testPluralIssueMessage() throws {
        let plan = ArchivePlan(files: [try write(".a"), try write(".b")])
        XCTAssertEqual(plan.blockingReason, "2 files can't go in a ZIP. Remove them to continue.")
    }

    func testIssueDescriptionsAreExactPlainSentences() {
        XCTAssertEqual(ArchivePlan.describe(.unsupportedName),
                       "Name can't be used in a ZIP (hidden, or contains : / or control characters)")
        XCTAssertEqual(ArchivePlan.describe(.duplicateName), "Same name as another file in the list")
        XCTAssertEqual(ArchivePlan.describe(.notRegularFile), "Folders and links can't be added")
        XCTAssertEqual(ArchivePlan.describe(.unreadable), "Can't read this file")
    }

    // MARK: Parity with StoredZIP.make

    func testReadyPlanIsAcceptedByWriter() throws {
        let a = try write("a.txt", "hello")
        let b = try write("sub/b.txt", "abc")
        XCTAssertTrue(ArchivePlan(files: [a, b]).isReady)
        XCTAssertNoThrow(try StoredZIP.make(files: [a, b]))
    }

    func testEverySingleIssuePlanIsRejectedByWriter() throws {
        let ok = try write("ok.txt")
        let hidden = try write(".hidden")
        let dupA = try write("one/same.txt")
        let dupB = try write("two/SAME.txt")
        let sub = try folder("folder")
        let target = try write("target.txt")
        let link = directory.appendingPathComponent("link.txt")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: target)

        let cases: [[URL]] = [
            [ok, hidden],
            [dupA, dupB],
            [ok, sub],
            [ok, link],
        ]
        for files in cases {
            let plan = ArchivePlan(files: files)
            XCTAssertEqual(plan.rows.filter { $0.issue != nil }.count, 1, "exactly one issue per case")
            XCTAssertFalse(plan.isReady)
            XCTAssertThrowsError(try StoredZIP.make(files: files), "writer must refuse \(files.map(\.lastPathComponent))")
        }
    }
}
