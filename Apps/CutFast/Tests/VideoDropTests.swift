import XCTest
@testable import CutFast

final class VideoDropTests: XCTestCase {
    func testNoFilesIsRefused() {
        XCTAssertEqual(VideoDrop.accept([]), .failure(.none))
    }

    func testTwoFilesAreRefused() {
        let urls = [URL(fileURLWithPath: "/tmp/a.mov"), URL(fileURLWithPath: "/tmp/b.mov")]
        XCTAssertEqual(VideoDrop.accept(urls), .failure(.multiple))
    }

    func testFolderIsRefused() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("CutFast-VideoDropTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }

        XCTAssertEqual(VideoDrop.accept([root]), .failure(.folder), "a folder URL with a trailing slash")
        XCTAssertEqual(
            VideoDrop.accept([URL(fileURLWithPath: root.path, isDirectory: false)]),
            .failure(.folder),
            "an existing folder named without a trailing slash"
        )
    }

    func testMovieExtensionsAreAccepted() {
        for name in ["clip.mov", "clip.MP4", "clip.m4v"] {
            let url = URL(fileURLWithPath: "/nonexistent/\(name)")
            XCTAssertEqual(VideoDrop.accept([url]), .success(url), "\(name) should be accepted")
        }
    }

    func testNonMovieIsRefused() {
        XCTAssertEqual(VideoDrop.accept([URL(fileURLWithPath: "/nonexistent/notes.txt")]), .failure(.notMovie))
    }

    func testEveryRefusalHasAMessage() {
        let errors: [VideoDropError] = [.none, .multiple, .folder, .notMovie]
        for error in errors {
            XCTAssertFalse(error.message.isEmpty)
        }
    }
}
