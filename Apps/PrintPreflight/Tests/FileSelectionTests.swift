import XCTest
@testable import PrintPreflight

final class FileSelectionTests: XCTestCase {
    private func file(_ path: String) -> URL { URL(fileURLWithPath: path) }

    private func add(_ incoming: [URL], to existing: [URL] = [], packages: Set<String> = [], directories: Set<String> = []) -> FileSelection.Result {
        FileSelection.adding(incoming, to: existing,
                             isDirectory: { directories.contains($0.path) },
                             isPackage: { packages.contains($0.path) })
    }

    func testAcceptsPDFsCaseInsensitively() {
        let result = add([file("/tmp/job/a.pdf"), file("/tmp/job/B.PDF")])
        XCTAssertEqual(result.files, [file("/tmp/job/a.pdf"), file("/tmp/job/B.PDF")])
        XCTAssertEqual(result.refusedNames, [])
    }

    func testAcceptsFolderButRefusesPackage() {
        let result = add([file("/tmp/job/Folder"), file("/tmp/job/Pack.key")],
                         packages: ["/tmp/job/Pack.key"],
                         directories: ["/tmp/job/Folder", "/tmp/job/Pack.key"])
        XCTAssertEqual(result.files, [file("/tmp/job/Folder")])
        XCTAssertEqual(result.refusedNames, ["Pack.key"])
    }

    func testRefusesNonPDFByName() {
        let result = add([file("/tmp/job/logo.png")])
        XCTAssertEqual(result.files, [])
        XCTAssertEqual(result.refusedNames, ["logo.png"])
    }

    func testRefusesNonFileURL() {
        let result = add([URL(string: "https://example.com/x.pdf")!])
        XCTAssertEqual(result.files, [])
        XCTAssertEqual(result.refusedNames, ["https://example.com/x.pdf"])
    }

    func testIgnoresDuplicatesAgainstExistingAndEarlierIncoming() {
        let result = add([file("/tmp/job/a.pdf"), file("/tmp/job/./a.pdf"), file("/tmp/job/b.pdf")],
                         to: [file("/tmp/job/b.pdf")])
        XCTAssertEqual(result.files, [file("/tmp/job/b.pdf"), file("/tmp/job/a.pdf")])
        XCTAssertEqual(result.refusedNames, [])
    }

    func testKeepsExistingOrder() {
        let result = add([file("/tmp/job/a.pdf")], to: [file("/tmp/job/z.pdf"), file("/tmp/job/m.pdf")])
        XCTAssertEqual(result.files.map(\.lastPathComponent), ["z.pdf", "m.pdf", "a.pdf"])
    }

    func testCapsAtMaximumAndRefusesExtraByName() {
        let existing = (0..<999).map { file("/tmp/job/f\($0).pdf") }
        let incoming = ["n1.pdf", "n2.pdf", "n3.pdf"].map { file("/tmp/job/\($0)") }
        let result = add(incoming, to: existing)
        XCTAssertEqual(result.files.count, FileSelection.maximum)
        XCTAssertEqual(result.files.count, 1000)
        XCTAssertEqual(result.refusedNames, ["n2.pdf", "n3.pdf"])
    }

    func testRefusalMessage() {
        XCTAssertNil(FileSelection.refusalMessage([]))
        XCTAssertTrue(FileSelection.refusalMessage(["logo.png"])?.contains("logo.png") == true)
        let many = FileSelection.refusalMessage(["a.png", "b.png", "c.png", "d.png", "e.png"])
        XCTAssertTrue(many?.contains("+2 more") == true)
        XCTAssertFalse(many?.contains("e.png") == true)
    }

    func testLiveAddingWithRealFolderAndFiles() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("PreflightSelection-\(UUID().uuidString)", isDirectory: true)
        let folder = root.appendingPathComponent("Folder", isDirectory: true)
        let pdf = root.appendingPathComponent("a.pdf")
        let text = root.appendingPathComponent("b.txt")
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("synthetic".utf8).write(to: pdf)
        try Data("synthetic".utf8).write(to: text)

        let result = FileSelection.liveAdding([folder, pdf, text], to: [])
        XCTAssertEqual(result.files.map(\.lastPathComponent), ["Folder", "a.pdf"])
        XCTAssertEqual(result.refusedNames, ["b.txt"])
    }
}
