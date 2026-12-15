import CoreGraphics
import Foundation
import ImageIO
import XCTest
@testable import PhotoTidy

final class PairFactsTests: XCTestCase {
    private var scratch: URL?

    override func setUpWithError() throws {
        try super.setUpWithError()
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("PairFactsTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        scratch = dir
    }

    override func tearDownWithError() throws {
        if let scratch { try? FileManager.default.removeItem(at: scratch) }
        scratch = nil
        try super.tearDownWithError()
    }

    private func writePNG(width: Int, height: Int, to url: URL) throws {
        let space = CGColorSpaceCreateDeviceRGB()
        let context = try XCTUnwrap(CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.setFillColor(red: 0.2, green: 0.5, blue: 0.8, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        let image = try XCTUnwrap(context.makeImage())
        let destination = try XCTUnwrap(CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil))
        CGImageDestinationAddImage(destination, image, nil)
        XCTAssertTrue(CGImageDestinationFinalize(destination))
    }

    func testBandBoundaries() {
        XCTAssertEqual(Closeness.band(forDistance: -1), .loose)
        XCTAssertEqual(Closeness.band(forDistance: 0), .veryClose)
        XCTAssertEqual(Closeness.band(forDistance: 2), .veryClose)
        XCTAssertEqual(Closeness.band(forDistance: 3), .close)
        XCTAssertEqual(Closeness.band(forDistance: 6), .close)
        XCTAssertEqual(Closeness.band(forDistance: 7), .loose)
        XCTAssertEqual(Closeness.band(forDistance: 12), .loose)
        XCTAssertEqual(Closeness.band(forDistance: 64), .loose)
    }

    func testBandLabels() {
        XCTAssertEqual(Closeness.veryClose.label, "Very close")
        XCTAssertEqual(Closeness.close.label, "Close")
        XCTAssertEqual(Closeness.loose.label, "Loose")
    }

    func testSizeComparison() {
        let wide = PixelSize(width: 30, height: 20)
        XCTAssertEqual(PairFacts.compare(wide, PixelSize(width: 30, height: 20)), .same)
        XCTAssertEqual(PairFacts.compare(wide, PixelSize(width: 20, height: 30)), .different)
        XCTAssertEqual(PairFacts.compare(wide, nil), .unknown)
        XCTAssertEqual(PairFacts.compare(nil, wide), .unknown)
        XCTAssertEqual(PairFacts.compare(nil, nil), .unknown)
    }

    func testPixelSizeReadsPNGDimensions() throws {
        let dir = try XCTUnwrap(scratch)
        let url = dir.appendingPathComponent("wide.png")
        try writePNG(width: 30, height: 20, to: url)
        XCTAssertEqual(PairFacts.pixelSize(of: url), PixelSize(width: 30, height: 20))
    }

    func testPixelSizeIsNilForNonImageText() throws {
        let dir = try XCTUnwrap(scratch)
        let url = dir.appendingPathComponent("notes.txt")
        try Data("not an image".utf8).write(to: url)
        XCTAssertNil(PairFacts.pixelSize(of: url))
    }

    func testPixelSizeIsNilForMissingFile() throws {
        let dir = try XCTUnwrap(scratch)
        XCTAssertNil(PairFacts.pixelSize(of: dir.appendingPathComponent("missing.png")))
    }
}
