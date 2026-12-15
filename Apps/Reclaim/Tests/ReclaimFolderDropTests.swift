import Foundation
import XCTest
@testable import Reclaim

final class ReclaimFolderDropTests: XCTestCase {
    private var scratch: URL?

    override func tearDownWithError() throws {
        if let scratch { try? FileManager.default.removeItem(at: scratch) }
        scratch = nil
        try super.tearDownWithError()
    }

    private func route(_ urls: [URL], directory: Bool = true, package: Bool = false) -> ReclaimFolderDrop.Outcome {
        ReclaimFolderDrop.route(urls, isDirectory: { _ in directory }, isPackage: { _ in package })
    }

    func testEmptyPayloadIsRefused() {
        XCTAssertEqual(route([]), .refused("Drop one folder to scan."))
    }

    func testMultipleFoldersAreRefused() {
        let a = URL(fileURLWithPath: "/tmp/a", isDirectory: true)
        let b = URL(fileURLWithPath: "/tmp/b", isDirectory: true)
        XCTAssertEqual(route([a, b]), .refused("Drop one folder at a time."))
    }

    func testNonFileURLIsRefused() {
        let web = URL(string: "https://example.com/storage")!
        XCTAssertEqual(route([web]), .refused("Reclaim scans folders. Drop the folder you want to inspect."))
    }

    func testFileIsRefused() {
        let file = URL(fileURLWithPath: "/tmp/report.pdf")
        XCTAssertEqual(
            route([file], directory: false),
            .refused("Reclaim scans folders. Drop the folder you want to inspect."))
    }

    func testPackageIsRefused() {
        let package = URL(fileURLWithPath: "/tmp/Archive.bundle", isDirectory: true)
        XCTAssertEqual(
            route([package], package: true),
            .refused("Reclaim does not look inside packages. Drop an ordinary folder."))
    }

    func testSingleFolderIsRouted() {
        let folder = URL(fileURLWithPath: "/tmp/Studio Projects", isDirectory: true)
        XCTAssertEqual(route([folder]), .folder(folder))
    }

    func testLiveRouteAcceptsRealDirectory() throws {
        let root = try makeScratchDirectory()
        let folder = root.appendingPathComponent("Studio", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        XCTAssertEqual(ReclaimFolderDrop.liveRoute([folder]), .folder(folder))
    }

    func testLiveRouteRefusesRealFileAndSymlink() throws {
        let root = try makeScratchDirectory()
        let file = root.appendingPathComponent("notes.txt")
        try Data("not a folder".utf8).write(to: file)
        XCTAssertEqual(
            ReclaimFolderDrop.liveRoute([file]),
            .refused("Reclaim scans folders. Drop the folder you want to inspect."))
        let link = root.appendingPathComponent("link")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: root)
        XCTAssertEqual(
            ReclaimFolderDrop.liveRoute([link]),
            .refused("Reclaim scans folders. Drop the folder you want to inspect."))
    }

    func testLiveRouteRefusesEmptyPayload() {
        XCTAssertEqual(ReclaimFolderDrop.liveRoute([]), .refused("Drop one folder to scan."))
    }

    private func makeScratchDirectory() throws -> URL {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("reclaim-folderdrop-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        scratch = root
        return root
    }
}
