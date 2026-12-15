import Foundation
import XCTest
@testable import ScreenText

final class ImageDropTests: XCTestCase {
    private var scratch: URL?

    override func tearDownWithError() throws {
        if let scratch { try? FileManager.default.removeItem(at: scratch) }
        scratch = nil
        try super.tearDownWithError()
    }

    private func route(_ urls: [URL], image: Bool = true) -> ImageDrop.Outcome {
        ImageDrop.route(urls, isImage: { _ in image })
    }

    func testEmptyPayloadIsRefused() {
        XCTAssertEqual(route([]), .refused("Drop one image to recognize."))
    }

    func testMultipleImagesAreRefused() {
        let a = URL(fileURLWithPath: "/tmp/a.png")
        let b = URL(fileURLWithPath: "/tmp/b.png")
        XCTAssertEqual(route([a, b]), .refused("Drop one image at a time."))
    }

    func testNonFileURLIsRefused() {
        let web = URL(string: "https://example.com/image.png")!
        XCTAssertEqual(route([web]), .refused("ScreenText reads still images. Drop a PNG, JPEG, TIFF, or other supported image."))
    }

    func testNonImageIsRefused() {
        let text = URL(fileURLWithPath: "/tmp/notes.txt")
        XCTAssertEqual(
            route([text], image: false),
            .refused("ScreenText reads still images. Drop a PNG, JPEG, TIFF, or other supported image."))
    }

    func testSingleImageIsRouted() {
        let image = URL(fileURLWithPath: "/tmp/invoice.png")
        XCTAssertEqual(route([image]), .image(image))
    }

    func testLiveRouteAcceptsRealPNGAndRefusesTextOrSymlink() throws {
        let root = try makeScratchDirectory()
        let image = root.appendingPathComponent("invoice.png")
        let png = try XCTUnwrap(Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII="))
        try png.write(to: image)
        XCTAssertEqual(ImageDrop.liveRoute([image]), .image(image))

        let text = root.appendingPathComponent("notes.txt")
        try Data("not an image".utf8).write(to: text)
        XCTAssertEqual(
            ImageDrop.liveRoute([text]),
            .refused("ScreenText reads still images. Drop a PNG, JPEG, TIFF, or other supported image."))

        let link = root.appendingPathComponent("linked.png")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: image)
        XCTAssertEqual(
            ImageDrop.liveRoute([link]),
            .refused("ScreenText reads still images. Drop a PNG, JPEG, TIFF, or other supported image."))
    }

    private func makeScratchDirectory() throws -> URL {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("screentext-imagedrop-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        scratch = root
        return root
    }
}
