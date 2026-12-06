import Foundation
import XCTest
@testable import FoundryCore

final class UtilityFilesTests: XCTestCase {
    private func folder() throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        return root
    }
    func testDuplicateImagesAndSymlinkExclusion() throws {
        let root = try folder(); defer { try? FileManager.default.removeItem(at: root) }
        let a = root.appendingPathComponent("a.png"), b = root.appendingPathComponent("b.png")
        let c = root.appendingPathComponent("different.png")
        try Data([1, 2, 3]).write(to: a); try Data([1, 2, 3]).write(to: b); try Data([1, 2, 4]).write(to: c)
        try FileManager.default.createSymbolicLink(at: root.appendingPathComponent("link.png"), withDestinationURL: a)
        XCTAssertEqual(try UtilityFiles.scan(root).count, 3)
        let groups = try UtilityFiles.exactImageDuplicates(in: root)
        XCTAssertEqual(groups.count, 1); XCTAssertEqual(groups.first?.files.count, 2)
        XCTAssertEqual(groups.first?.duplicateBytes, 3)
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
