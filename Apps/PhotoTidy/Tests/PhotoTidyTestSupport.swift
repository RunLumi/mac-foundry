import CoreGraphics
import CryptoKit
import Foundation
import ImageIO
import UniformTypeIdentifiers
import XCTest
@testable import FoundryCore
@testable import PhotoTidy

enum PhotoTidyFixtureError: Error { case cannotCreatePNG }

/// Synthetic image bytes: a horizontal ramp from `left` to `right` gray, so fingerprints are predictable.
func fixturePNG(left: CGFloat = 0.2, right: CGFloat = 0.2, size: Int = 16) throws -> Data {
    guard let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
        throw PhotoTidyFixtureError.cannotCreatePNG
    }
    if left == right {
        context.setFillColor(gray: left, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: size, height: size))
    } else {
        let gradient = try XCTUnwrap(CGGradient(colorsSpace: CGColorSpaceCreateDeviceGray(),
            colors: [CGColor(gray: left, alpha: 1), CGColor(gray: right, alpha: 1)] as CFArray, locations: nil))
        context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size, y: 0), options: [])
    }
    guard let image = context.makeImage() else { throw PhotoTidyFixtureError.cannotCreatePNG }
    let data = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil) else {
        throw PhotoTidyFixtureError.cannotCreatePNG
    }
    CGImageDestinationAddImage(destination, image, nil)
    guard CGImageDestinationFinalize(destination) else { throw PhotoTidyFixtureError.cannotCreatePNG }
    return data as Data
}

func makeFixtureFolder(_ label: String = "PhotoTidy-Edge") throws -> URL {
    let root = FileManager.default.temporaryDirectory
        .appendingPathComponent("\(label)-\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
    return root
}

func sha256Hex(_ data: Data) -> String {
    SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
}

final class FxTrashMover: PhotoTidyTrashMoving, @unchecked Sendable {
    private let lock = NSLock()
    private var urls: [URL] = []
    var failure: Error?
    var movedURLs: [URL] { lock.lock(); defer { lock.unlock() }; return urls }
    func moveToTrash(_ url: URL) throws {
        lock.lock(); defer { lock.unlock() }
        if let failure { throw failure }
        urls.append(url)
    }
}

struct FxInlineCoordinator: PhotoTidyMoveCoordinating {
    func coordinateMove(at url: URL, keepingReadAccessTo siblingURL: URL, operation: (URL, URL) throws -> Void) throws {
        try operation(url, siblingURL)
    }
}

/// Hands different URLs to the operation, as a file provider might.
struct FxRedirectingCoordinator: PhotoTidyMoveCoordinating {
    let selected: URL
    let sibling: URL
    func coordinateMove(at url: URL, keepingReadAccessTo siblingURL: URL, operation: (URL, URL) throws -> Void) throws {
        try operation(selected, sibling)
    }
}

struct FxSilentCoordinator: PhotoTidyMoveCoordinating {
    func coordinateMove(at url: URL, keepingReadAccessTo siblingURL: URL, operation: (URL, URL) throws -> Void) throws {}
}

struct FxFailure: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

/// Two identical synthetic PNGs `a.png` and `b.png` in a fresh temp folder, already scanned into one group.
struct FxDuplicateFixture {
    let root: URL
    let bytes: Data
    let group: DuplicateGroup
    var first: ScannedFile { group.files[0] }
    var second: ScannedFile { group.files[1] }

    static func make() throws -> FxDuplicateFixture {
        let root = try makeFixtureFolder()
        let bytes = try fixturePNG()
        try bytes.write(to: root.appendingPathComponent("a.png"))
        try bytes.write(to: root.appendingPathComponent("b.png"))
        let group = try XCTUnwrap(UtilityFiles.exactImageDuplicates(in: root).first)
        return FxDuplicateFixture(root: root, bytes: bytes, group: group)
    }

    func trash(
        _ file: ScannedFile? = nil, groupID: String? = nil, files: [ScannedFile]? = nil, root accessRoot: URL? = nil,
        confirmed: Bool = true, coordinator: any PhotoTidyMoveCoordinating = FxInlineCoordinator(),
        mover: any PhotoTidyTrashMoving
    ) throws -> PhotoTidyTrashResult? {
        try PhotoTidyCleanup.moveToTrash(
            file ?? first, groupID: groupID ?? group.id, groupFiles: files ?? group.files,
            accessRoot: accessRoot ?? root, confirmed: confirmed, coordinator: coordinator, mover: mover)
    }
}

func assertCleanupError(
    _ expected: PhotoTidyCleanupError, file: StaticString = #filePath, line: UInt = #line,
    _ body: () throws -> PhotoTidyTrashResult?
) {
    XCTAssertThrowsError(try body(), file: file, line: line) { error in
        XCTAssertEqual(error as? PhotoTidyCleanupError, expected, file: file, line: line)
    }
}
