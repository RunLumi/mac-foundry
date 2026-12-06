import Foundation
import XCTest
@testable import FoundryCore

final class ZIPPayloadTests: XCTestCase {
    func testDeflateInteroperabilityAndFlatExtraction() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appendingPathComponent("sample.txt")
        let original = Data(repeating: 65, count: 32_768)
        try original.write(to: file)
        let zip = try StoredZIP.make(files: [file])
        let entries = try StoredZIP.entries(in: zip)
        XCTAssertEqual(entries.first?.method, 8)
        XCTAssertLessThan(zip.count, original.count)
        XCTAssertEqual(try StoredZIP.flatPayloads(in: zip).first?.data, original)
        let archive = root.appendingPathComponent("external-check.zip")
        try zip.write(to: archive)
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
        p.arguments = ["-t", archive.path]
        p.standardOutput = FileHandle.nullDevice
        p.standardError = FileHandle.nullDevice
        try p.run(); p.waitUntilExit()
        XCTAssertEqual(p.terminationStatus, 0)
        let extracted = try StoredZIP.extractFlat(zip, into: root)
        XCTAssertEqual(try Data(contentsOf: extracted.appendingPathComponent("sample.txt")), original)
        XCTAssertEqual(try Data(contentsOf: file), original)
        // A malicious central name must not become a filesystem path.
        var hostile = zip
        if let range = hostile.range(of: Data("sample.txt".utf8), options: .backwards) {
            hostile.replaceSubrange(range, with: Data("../bad.txt".utf8))
            XCTAssertThrowsError(try StoredZIP.flatPayloads(in: hostile))
        } else { XCTFail("Missing central filename") }
    }
}
