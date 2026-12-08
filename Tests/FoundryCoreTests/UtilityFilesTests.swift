import Foundation
import XCTest
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
@testable import FoundryCore

final class UtilityFilesTests: XCTestCase {
    private func folder() throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        return root
    }
    private func png(_ pixel: [UInt8]) throws -> Data {
        let pixelData = Data(pixel)
        let provider = try XCTUnwrap(CGDataProvider(data: pixelData as CFData))
        let image = try XCTUnwrap(CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32,
            bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
            provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent))
        let output = NSMutableData()
        let destination = try XCTUnwrap(CGImageDestinationCreateWithData(output, UTType.png.identifier as CFString, 1, nil))
        CGImageDestinationAddImage(destination, image, nil)
        XCTAssertTrue(CGImageDestinationFinalize(destination))
        return output as Data
    }
    func testDuplicateImagesAndSymlinkExclusion() throws {
        let root = try folder(); defer { try? FileManager.default.removeItem(at: root) }
        let a = root.appendingPathComponent("a.png"), b = root.appendingPathComponent("b.png")
        let c = root.appendingPathComponent("different.png")
        let corrupt = root.appendingPathComponent("corrupt.png")
        let duplicate = try png([255, 0, 0, 255])
        try duplicate.write(to: a); try duplicate.write(to: b)
        try png([0, 0, 255, 255]).write(to: c)
        try Data([1, 2, 3]).write(to: corrupt)
        try FileManager.default.createSymbolicLink(at: root.appendingPathComponent("link.png"), withDestinationURL: a)
        XCTAssertEqual(try UtilityFiles.scan(root).count, 4)
        let groups = try UtilityFiles.exactImageDuplicates(in: root)
        XCTAssertEqual(groups.count, 1); XCTAssertEqual(groups.first?.files.count, 2)
        XCTAssertEqual(groups.first?.duplicateBytes, Int64(duplicate.count))
        XCTAssertThrowsError(try UtilityFiles.scan(root, maximumEntries: 1))
    }
    func testZIPRoundTripAndMalformedDirectory() throws {
        let root = try folder(); defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appendingPathComponent("sample.txt")
        try Data("123456789".utf8).write(to: file)
        let zip = try StoredZIP.make(files: [file])
        let entries = try StoredZIP.entries(in: zip)
        XCTAssertEqual(entries.count, 1); XCTAssertEqual(entries.first?.name, "sample.txt")
        XCTAssertEqual(entries.first?.uncompressedBytes, 9)
        // Known CRC32 of ASCII 123456789 is cbf43926; check local header bytes independently.
        XCTAssertEqual(Array(zip[14..<18]), [0x26, 0x39, 0xf4, 0xcb])
        XCTAssertThrowsError(try StoredZIP.entries(in: Data(zip.dropLast())))
        XCTAssertThrowsError(try StoredZIP.make(files: [file, file]))
    }
}
