import Foundation
import XCTest
@testable import PhotoTidy

final class FolderDropTests: XCTestCase {
    private var scratch: URL?

    override func tearDownWithError() throws {
        if let scratch { try? FileManager.default.removeItem(at: scratch) }
        scratch = nil
        try super.tearDownWithError()
    }

    private func route(_ urls: [URL], directory: Bool = true, package: Bool = false) -> FolderDrop.Outcome {
        FolderDrop.route(urls, isDirectory: { _ in directory }, isPackage: { _ in package })
    }

    func testZeroItemsAreRefused() {
        XCTAssertEqual(route([]), .refused("Drop one folder of images."))
    }

    func testTwoFoldersAreRefused() {
        let a = URL(fileURLWithPath: "/tmp/a", isDirectory: true)
        let b = URL(fileURLWithPath: "/tmp/b", isDirectory: true)
        XCTAssertEqual(route([a, b]), .refused("Drop one folder at a time."))
    }

    func testNonFileURLIsRefused() {
        let web = URL(string: "https://example.com/photos")!
        XCTAssertEqual(
            route([web]),
            .refused("PhotoTidy scans folders. Drop the folder that holds the images.")
        )
    }

    func testNonDirectoryIsRefused() {
        let file = URL(fileURLWithPath: "/tmp/photo.jpg")
        XCTAssertEqual(
            route([file], directory: false),
            .refused("PhotoTidy scans folders. Drop the folder that holds the images.")
        )
    }

    func testPackageIsRefused() {
        let library = URL(fileURLWithPath: "/tmp/Pictures.photoslibrary", isDirectory: true)
        XCTAssertEqual(
            route([library], package: true),
            .refused("PhotoTidy does not look inside packages or the Photos library. Drop an ordinary folder.")
        )
    }

    func testSingleFolderIsRouted() {
        let folder = URL(fileURLWithPath: "/tmp/Holiday", isDirectory: true)
        XCTAssertEqual(route([folder]), .folder(folder))
    }

    func testLiveRouteAcceptsRealDirectory() throws {
        let root = try makeScratchDirectory()
        let folder = root.appendingPathComponent("Holiday", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        XCTAssertEqual(FolderDrop.liveRoute([folder]), .folder(folder))
    }

    func testLiveRouteRefusesRealFile() throws {
        let root = try makeScratchDirectory()
        let file = root.appendingPathComponent("photo.txt")
        try Data("not a folder".utf8).write(to: file)

        XCTAssertEqual(
            FolderDrop.liveRoute([file]),
            .refused("PhotoTidy scans folders. Drop the folder that holds the images.")
        )
    }

    func testLiveRouteRefusesEmptyPayload() {
        XCTAssertEqual(FolderDrop.liveRoute([]), .refused("Drop one folder of images."))
    }

    private func makeScratchDirectory() throws -> URL {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("phototidy-folderdrop-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        scratch = root
        return root
    }
}
