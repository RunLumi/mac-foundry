import CoreGraphics
import CryptoKit
import Foundation
import ImageIO
import UniformTypeIdentifiers
import XCTest
@testable import FoundryCore

final class PhotoSimilarityTests: XCTestCase {
    func testScanFindsSyntheticVariantsSkipsCorruptInputAndPreservesSources() throws {
        let folder = try temporaryFolder()
        defer { try? FileManager.default.removeItem(at: folder) }

        let base = stripeImage(width: 120, height: 80, vertical: true)
        let baseURL = folder.appendingPathComponent("base.png")
        try write(base, to: baseURL, type: UTType.png.identifier)
        try Data(contentsOf: baseURL).write(to: folder.appendingPathComponent("exact-copy.png"))

        let jpegURL = folder.appendingPathComponent("re-encoded.jpg")
        try write(base, to: jpegURL, type: UTType.jpeg.identifier, properties: [
            kCGImageDestinationLossyCompressionQuality: 0.72
        ])

        let resizedURL = folder.appendingPathComponent("resized.png")
        try write(resized(base, width: 60, height: 40), to: resizedURL, type: UTType.png.identifier)

        let rotated = rotateQuarterTurn(base)
        let rotatedURL = folder.appendingPathComponent("rotated.png")
        try write(rotated, to: rotatedURL, type: UTType.png.identifier)

        let orientationURL = folder.appendingPathComponent("orientation-restored.jpg")
        try write(rotated, to: orientationURL, type: UTType.jpeg.identifier, properties: [
            kCGImageDestinationLossyCompressionQuality: 0.9,
            kCGImagePropertyOrientation: 6
        ])

        let differentURL = folder.appendingPathComponent("horizontal-stripes.png")
        try write(stripeImage(width: 120, height: 80, vertical: false), to: differentURL, type: UTType.png.identifier)
        try Data("not an image".utf8).write(to: folder.appendingPathComponent("corrupt.png"))

        let before = try sourceHashes(in: folder)
        let scan = try PhotoSimilarity.scan(folder, threshold: 6)
        let broadScan = try PhotoSimilarity.scan(folder, threshold: 10)
        let after = try sourceHashes(in: folder)

        XCTAssertEqual(scan.examined, 7)
        XCTAssertEqual(scan.skipped, 1)
        XCTAssertFalse(scan.truncated)
        XCTAssertTrue(containsPair(scan, "base.png", "exact-copy.png"))
        XCTAssertTrue(containsPair(scan, "base.png", "re-encoded.jpg"))
        XCTAssertTrue(containsPair(scan, "base.png", "orientation-restored.jpg"))
        XCTAssertFalse(containsPair(scan, "base.png", "rotated.png"))
        XCTAssertFalse(containsPair(scan, "base.png", "horizontal-stripes.png"))
        XCTAssertFalse(containsPair(scan, "base.png", "resized.png"))
        XCTAssertTrue(containsPair(broadScan, "base.png", "resized.png"))
        XCTAssertFalse(containsPair(broadScan, "base.png", "rotated.png"))
        XCTAssertFalse(containsPair(broadScan, "base.png", "horizontal-stripes.png"))
        XCTAssertEqual(after, before, "Similarity scanning must not modify source images.")
    }

    func testScanCapsDisplayedPairsAndReportsTruncation() throws {
        let folder = try temporaryFolder()
        defer { try? FileManager.default.removeItem(at: folder) }

        let imageURL = folder.appendingPathComponent("seed.png")
        try write(stripeImage(width: 120, height: 80, vertical: true), to: imageURL, type: UTType.png.identifier)
        let seed = try Data(contentsOf: imageURL)
        for index in 0..<33 {
            try seed.write(to: folder.appendingPathComponent(String(format: "copy-%02d.png", index)))
        }
        try FileManager.default.removeItem(at: imageURL)

        let before = try sourceHashes(in: folder)
        let scan = try PhotoSimilarity.scan(folder, threshold: 0)
        let after = try sourceHashes(in: folder)

        XCTAssertEqual(scan.examined, 33)
        XCTAssertEqual(scan.skipped, 0)
        XCTAssertEqual(scan.pairs.count, 500)
        XCTAssertTrue(scan.truncated)
        XCTAssertTrue(scan.pairs.allSatisfy { $0.distance == 0 })
        XCTAssertEqual(Set(scan.pairs.map(\.id)).count, 500)
        XCTAssertEqual(after, before, "Scanning a dense match set must not modify source images.")
    }

    func testFingerprintDistance() {
        XCTAssertEqual(PhotoSimilarity.distance(0, 0), 0)
        XCTAssertEqual(PhotoSimilarity.distance(0, UInt64.max), 64)
        XCTAssertEqual(PhotoSimilarity.distance(0b1101, 0b0100), 2)
    }

    private func containsPair(_ scan: VisualScan, _ first: String, _ second: String) -> Bool {
        scan.pairs.contains { pair in
            let names: Set<String> = [pair.first.file.url.lastPathComponent, pair.second.file.url.lastPathComponent]
            return names == Set([first, second])
        }
    }

    private func temporaryFolder() throws -> URL {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("PhotoTidy-SimilarityTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
        return folder
    }

    private func sourceHashes(in folder: URL) throws -> [String: String] {
        let files = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
            .filter { !$0.hasDirectoryPath }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
        return try Dictionary(uniqueKeysWithValues: files.map { file in
            let digest = SHA256.hash(data: try Data(contentsOf: file))
            let hex = digest.map { String(format: "%02x", $0) }.joined()
            return (file.lastPathComponent, hex)
        })
    }

    private func stripeImage(width: Int, height: Int, vertical: Bool) -> CGImage {
        let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        )!
        context.setFillColor(gray: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: CGFloat(width), height: CGFloat(height)))
        context.setFillColor(gray: 0, alpha: 1)

        if vertical {
            for fraction in [0.23, 0.64] {
                context.fill(CGRect(x: CGFloat(width) * fraction, y: 0, width: CGFloat(width) * 0.14, height: CGFloat(height)))
            }
        } else {
            for fraction in [0.23, 0.64] {
                context.fill(CGRect(x: 0, y: CGFloat(height) * fraction, width: CGFloat(width), height: CGFloat(height) * 0.14))
            }
        }
        return context.makeImage()!
    }

    private func resized(_ image: CGImage, width: Int, height: Int) -> CGImage {
        let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        )!
        context.interpolationQuality = .high
        context.draw(image, in: CGRect(x: 0, y: 0, width: CGFloat(width), height: CGFloat(height)))
        return context.makeImage()!
    }

    private func rotateQuarterTurn(_ image: CGImage) -> CGImage {
        let context = CGContext(
            data: nil,
            width: image.height,
            height: image.width,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        )!
        context.translateBy(x: CGFloat(image.height), y: 0)
        context.rotate(by: .pi / 2)
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return context.makeImage()!
    }

    private func write(
        _ image: CGImage,
        to url: URL,
        type: String,
        properties: [CFString: Any] = [:]
    ) throws {
        guard let destination = CGImageDestinationCreateWithURL(url as CFURL, type as CFString, 1, nil) else {
            throw FixtureError.cannotCreateDestination
        }
        CGImageDestinationAddImage(destination, image, properties as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { throw FixtureError.cannotWriteImage }
    }

    private enum FixtureError: Error {
        case cannotCreateDestination
        case cannotWriteImage
    }
}
