import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers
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
        let hidden = root.appendingPathComponent(".hidden.txt")
        let duplicatePNG = try pngData(red: 0.1, green: 0.3, blue: 0.7)
        try duplicatePNG.write(to: a); try duplicatePNG.write(to: b)
        try pngData(red: 0.8, green: 0.2, blue: 0.1).write(to: c)
        try Data("not a PNG".utf8).write(to: root.appendingPathComponent("corrupt.png"))
        try Data("not a PNG".utf8).write(to: root.appendingPathComponent("corrupt-copy.png"))
        try Data([5]).write(to: hidden)
        try FileManager.default.createSymbolicLink(at: root.appendingPathComponent("link.png"), withDestinationURL: a)
        let package = root.appendingPathComponent("Example.app", isDirectory: true)
        try FileManager.default.createDirectory(at: package, withIntermediateDirectories: false)
        try Data([9]).write(to: package.appendingPathComponent("inside.txt"))
        XCTAssertEqual(try UtilityFiles.scan(root).count, 5)
        XCTAssertFalse(try UtilityFiles.scan(root).contains { $0.url.lastPathComponent == hidden.lastPathComponent })
        XCTAssertFalse(try UtilityFiles.scan(root).contains { $0.url.path.contains("Example.app") })
        let groups = try UtilityFiles.exactImageDuplicates(in: root)
        XCTAssertEqual(groups.count, 1); XCTAssertEqual(groups.first?.files.count, 2)
        XCTAssertEqual(groups.first?.duplicateBytes, Int64(duplicatePNG.count))
        XCTAssertThrowsError(try UtilityFiles.scan(root, maximumEntries: 1))
    }

    private func pngData(red: CGFloat, green: CGFloat, blue: CGFloat) throws -> Data {
        guard let context = CGContext(data: nil, width: 4, height: 4, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
            throw FixtureError.cannotCreateImage
        }
        context.setFillColor(red: red, green: green, blue: blue, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
        guard let image = context.makeImage() else { throw FixtureError.cannotCreateImage }
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil) else {
            throw FixtureError.cannotCreateImage
        }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else { throw FixtureError.cannotCreateImage }
        return data as Data
    }

    private enum FixtureError: Error { case cannotCreateImage }

    func testReclaimFiltersAndLogicalByteTotals() throws {
        let root = try folder(); defer { try? FileManager.default.removeItem(at: root) }
        let files = [
            ScannedFile(url: root.appendingPathComponent("Report-final.PDF"), bytes: 5_000_000),
            ScannedFile(url: root.appendingPathComponent("REPORT-old.pdf"), bytes: 1_500_000),
            ScannedFile(url: root.appendingPathComponent("report-small.pdf"), bytes: 999_999),
            ScannedFile(url: root.appendingPathComponent("report.jpg"), bytes: 3_000_000),
            ScannedFile(url: root.appendingPathComponent("notes"), bytes: 2_000_000)
        ]

        let filtered = UtilityFiles.filtered(files, nameQuery: "report", typeCategory: "PDF", minimumLogicalBytes: 1_000_000)
        XCTAssertEqual(filtered.map(\.url.lastPathComponent), ["Report-final.PDF", "REPORT-old.pdf"])
        XCTAssertEqual(try UtilityFiles.logicalByteTotal(filtered), 6_500_000)

        let extensionless = UtilityFiles.filtered(files, typeCategory: "(no extension)")
        XCTAssertEqual(extensionless.map(\.url.lastPathComponent), ["notes"])
        XCTAssertEqual(try UtilityFiles.logicalByteTotal(extensionless), 2_000_000)

        XCTAssertThrowsError(try UtilityFiles.logicalByteTotal([
            ScannedFile(url: root.appendingPathComponent("large"), bytes: Int64.max),
            ScannedFile(url: root.appendingPathComponent("one-more"), bytes: 1)
        ]))
    }

    func testReclaimCSVQuotesPathsWithoutChangingFormulaLikeNames() throws {
        let root = try folder(); defer { try? FileManager.default.removeItem(at: root) }
        let filename = "=HYPERLINK(\"x\",\"y\"),part\nsecond-line.csv"
        let file = root.appendingPathComponent(filename)
        let scanned = ScannedFile(url: file, bytes: 42)
        let csv = try UtilityFiles.logicalSizeCSV([scanned])
        let rows = try parseCSV(csv)

        XCTAssertEqual(rows, [["path", "logical_bytes"], [file.path, "42"]])
        XCTAssertTrue(rows[1][0].hasPrefix("/"))
        XCTAssertTrue(rows[1][0].hasSuffix(filename))
        XCTAssertFalse(rows[1][0].hasPrefix("'"))
    }

    private func parseCSV(_ data: Data) throws -> [[String]] {
        let bytes = Array(data)
        var records: [[String]] = []
        var row: [String] = []
        var field: [UInt8] = []
        var quoted = false
        var index = 0

        while index < bytes.count {
            let byte = bytes[index]
            if quoted {
                if byte == 0x22 {
                    if index + 1 < bytes.count, bytes[index + 1] == 0x22 {
                        field.append(0x22)
                        index += 2
                    } else {
                        quoted = false
                        index += 1
                    }
                    continue
                }
                field.append(byte)
                index += 1
                continue
            }

            switch byte {
            case 0x22:
                guard field.isEmpty else { throw CSVTestError.invalidQuote }
                quoted = true
            case 0x2C:
                row.append(String(decoding: field, as: UTF8.self))
                field = []
            case 0x0D:
                guard index + 1 < bytes.count, bytes[index + 1] == 0x0A else { throw CSVTestError.invalidLineEnding }
                row.append(String(decoding: field, as: UTF8.self))
                records.append(row)
                row = []
                field = []
                index += 2
                continue
            case 0x0A:
                throw CSVTestError.invalidLineEnding
            default:
                field.append(byte)
            }
            index += 1
        }
        guard !quoted else { throw CSVTestError.unclosedQuote }
        if !field.isEmpty || !row.isEmpty {
            row.append(String(decoding: field, as: UTF8.self))
            records.append(row)
        }
        return records
    }

    private enum CSVTestError: Error {
        case invalidQuote, invalidLineEnding, unclosedQuote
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
