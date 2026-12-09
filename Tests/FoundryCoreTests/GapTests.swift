import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers
import XCTest
@testable import FoundryCore

/// Error messages, file-level entry points and limits that the format-level tests do not reach.
final class CoreGapTests: XCTestCase {
    private func folder() throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        addTeardownBlock { try? FileManager.default.removeItem(at: root) }
        return root
    }

    private func pngData(red: CGFloat = 0.2) throws -> Data {
        let context = try XCTUnwrap(CGContext(data: nil, width: 4, height: 4, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
        context.setFillColor(red: red, green: 0.4, blue: 0.6, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
        let image = try XCTUnwrap(context.makeImage())
        let data = NSMutableData()
        let destination = try XCTUnwrap(CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil))
        CGImageDestinationAddImage(destination, image, nil)
        XCTAssertTrue(CGImageDestinationFinalize(destination))
        return data as Data
    }

    /// A valid PNG padded with sparse zeros up to `size` bytes (cheap on disk, passes the image sniff).
    private func sparseImage(at url: URL, size: UInt64) throws {
        try pngData().write(to: url)
        let handle = try FileHandle(forWritingTo: url)
        try handle.truncate(atOffset: size)
        try handle.close()
    }

    // MARK: Error messages

    func testErrorMessagesAreUserFacing() {
        XCTAssertEqual(BatchFileError.tooMany.errorDescription, "Select a smaller batch (maximum 1,000 PDFs).")
        XCTAssertEqual(BatchFileError.unreadableFolder.errorDescription, "Could not fully enumerate the selected folder.")
        XCTAssertEqual(BatchFileError.oversized.errorDescription, "The selected file exceeds the allowed size.")
        XCTAssertEqual(UtilityError.invalid("Nope").errorDescription, "Nope")
        XCTAssertEqual(ShowCSVError.invalidRow(3).errorDescription,
                       "Invalid cue on CSV row 3. Use title,speaker,seconds (1–86400).")
        XCTAssertEqual(ShowCSVError.invalidHeader.errorDescription, "CSV must start with title,speaker,seconds.")
        XCTAssertEqual(ShowCSVError.unterminatedQuote.errorDescription, "Malformed CSV quoted field.")
        XCTAssertEqual(CSVError.empty.errorDescription, "The CSV has no header row.")
        XCTAssertEqual(CSVError.tooLarge.errorDescription, "The CSV is larger than 20 MB.")
        XCTAssertEqual(CSVError.tooManyRows.errorDescription, "The CSV has more than 100,000 rows.")
        XCTAssertEqual(CSVError.tooManyColumns.errorDescription, "The CSV has more than 500 columns.")
        XCTAssertEqual(CSVError.unreadableEncoding.errorDescription, "The CSV is not UTF-8 or Windows Latin-1 text.")
        XCTAssertEqual(CSVError.malformedQuote(line: 4).errorDescription, "Malformed quoted field near line 4.")
        XCTAssertEqual(CSVError.extraFields(row: 7).errorDescription, "Row 7 has more fields than the header.")
    }

    // MARK: CSVTable.read

    func testReadParsesUTF8WithBOM() throws {
        let url = try folder().appendingPathComponent("a.csv")
        try Data("\u{FEFF}name,city\nAda,London\n".utf8).write(to: url)
        let table = try CSVTable.read(url)
        XCTAssertEqual(table.headers, ["name", "city"])
        XCTAssertEqual(table.rows, [["Ada", "London"]])
    }

    func testReadFallsBackToWindowsLatin1() throws {
        let url = try folder().appendingPathComponent("a.csv")
        try Data([0x6E, 0x0A, 0x63, 0x61, 0x66, 0xE9, 0x0A]).write(to: url)   // "n\ncafé\n" in cp1252
        let table = try CSVTable.read(url)
        XCTAssertEqual(table.rows, [["café"]])
    }

    func testReadRejectsUndecodableBytes() throws {
        let url = try folder().appendingPathComponent("a.csv")
        try Data([0x61, 0x0A, 0x81, 0x8D, 0x8F, 0x90, 0x9D]).write(to: url)   // invalid UTF-8, undefined in cp1252
        XCTAssertThrowsError(try CSVTable.read(url)) { XCTAssertEqual($0 as? CSVError, .unreadableEncoding) }
    }

    func testReadRejectsFileOverTheByteLimitBeforeParsing() throws {
        let url = try folder().appendingPathComponent("big.csv")
        FileManager.default.createFile(atPath: url.path, contents: nil)
        let handle = try FileHandle(forWritingTo: url)
        try handle.truncate(atOffset: UInt64(CSVTable.maxBytes + 1))
        try handle.close()
        XCTAssertThrowsError(try CSVTable.read(url)) { XCTAssertEqual($0 as? CSVError, .tooLarge) }
    }

    func testReadOfMissingFileThrows() throws {
        let url = try folder().appendingPathComponent("missing.csv")
        XCTAssertThrowsError(try CSVTable.read(url))
    }

    // MARK: Scanning

    func testScanRefusesASymbolicLinkRoot() throws {
        let root = try folder()
        let real = root.appendingPathComponent("real", isDirectory: true)
        try FileManager.default.createDirectory(at: real, withIntermediateDirectories: false)
        let link = root.appendingPathComponent("link")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: real)
        XCTAssertThrowsError(try UtilityFiles.scan(link)) {
            XCTAssertEqual(($0 as? UtilityError)?.errorDescription, "Choose a real folder, not a symbolic link.")
        }
    }

    func testScanRefusesAPlainFileRoot() throws {
        let file = try folder().appendingPathComponent("f.txt")
        try Data([1]).write(to: file)
        XCTAssertThrowsError(try UtilityFiles.scan(file))
    }

    func testScannedFileIdentityIsItsURL() {
        let url = URL(fileURLWithPath: "/tmp/x.bin")
        XCTAssertEqual(ScannedFile(url: url, bytes: 1).id, url)
    }

    func testLogicalSizeCSVRejectsRelativePathsAndNegativeSizes() {
        XCTAssertThrowsError(try UtilityFiles.logicalSizeCSV([ScannedFile(url: URL(string: "https://example.com/a")!, bytes: 1)]))
        XCTAssertThrowsError(try UtilityFiles.logicalSizeCSV([ScannedFile(url: URL(fileURLWithPath: "/tmp/a"), bytes: -1)])) {
            XCTAssertEqual(($0 as? UtilityError)?.errorDescription,
                           "CSV export requires absolute file paths and valid logical sizes.")
        }
    }

    func testUnreadableFileIsNotCountedAsAnImageDuplicate() throws {
        let root = try folder()
        let png = try pngData()
        let a = root.appendingPathComponent("a.png"), b = root.appendingPathComponent("b.png")
        try png.write(to: a); try png.write(to: b)
        try FileManager.default.setAttributes([.posixPermissions: 0], ofItemAtPath: b.path)
        defer { try? FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: b.path) }
        guard (try? Data(contentsOf: b)) == nil else { throw XCTSkip("running with permissions that ignore file modes") }
        XCTAssertTrue(try UtilityFiles.exactImageDuplicates(in: root).isEmpty,
                      "an image that cannot be opened is not a hashing candidate")
    }

    func testDuplicateHashingRefusesAnImageOverTheSizeCap() throws {
        let root = try folder()
        let size = UInt64(256 * 1024 * 1024 + 1)
        try sparseImage(at: root.appendingPathComponent("a.png"), size: size)
        try sparseImage(at: root.appendingPathComponent("b.png"), size: size)
        XCTAssertThrowsError(try UtilityFiles.exactImageDuplicates(in: root)) {
            XCTAssertEqual(($0 as? UtilityError)?.errorDescription, "A candidate image exceeds 256 MiB. Narrow the selected folder.")
        }
    }

    func testDuplicateHashingStopsWhenTheByteBudgetIsExceeded() throws {
        let root = try folder()
        let png = try pngData()
        for name in ["a.png", "b.png", "c.png"] { try png.write(to: root.appendingPathComponent(name)) }
        let budget = Int64(png.count * 2)
        XCTAssertThrowsError(try UtilityFiles.exactImageDuplicates(in: root, hashingBudget: budget)) {
            XCTAssertEqual(($0 as? UtilityError)?.errorDescription, "Hashing budget exceeded 4 GiB. Choose a smaller folder.")
        }
        XCTAssertEqual(try UtilityFiles.exactImageDuplicates(in: root, hashingBudget: budget + Int64(png.count)).first?.files.count, 3,
                       "a budget that exactly covers the candidates is accepted")
    }

    func testDuplicateGroupsAreOrderedByWastedBytes() throws {
        let root = try folder()
        let red = try pngData(red: 0.9), blue = try pngData(red: 0.1)
        XCTAssertNotEqual(red, blue)
        for name in ["r1.png", "r2.png"] { try red.write(to: root.appendingPathComponent(name)) }
        for name in ["b1.png", "b2.png", "b3.png"] { try blue.write(to: root.appendingPathComponent(name)) }
        let groups = try UtilityFiles.exactImageDuplicates(in: root)
        XCTAssertEqual(groups.map(\.files.count), [3, 2], "three copies waste more than two")
        XCTAssertGreaterThan(groups[0].duplicateBytes, groups[1].duplicateBytes)
    }

    // MARK: ZIP

    func testZIPWriterRefusesFoldersAndLinks() throws {
        let root = try folder()
        let dir = root.appendingPathComponent("sub", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: false)
        XCTAssertThrowsError(try StoredZIP.make(files: [dir])) {
            XCTAssertEqual(($0 as? UtilityError)?.errorDescription, "Select regular files, not folders or links.")
        }
    }

    func testExtractRefusesANonFolderDestination() throws {
        let root = try folder()
        let source = root.appendingPathComponent("a.txt")
        try Data("hello world".utf8).write(to: source)
        let zip = try StoredZIP.make(files: [source])
        XCTAssertThrowsError(try StoredZIP.extractFlat(zip, into: source)) {
            XCTAssertEqual(($0 as? UtilityError)?.errorDescription, "Select a real destination folder.")
        }
        let entries = try FileManager.default.contentsOfDirectory(atPath: root.path)
        XCTAssertEqual(entries, ["a.txt"], "nothing is written next to a refused destination")
    }

    // MARK: Batch files

    func testBatchPDFsHandlesSingleFileRootsAndSymlinks() throws {
        let root = try folder()
        let pdf = root.appendingPathComponent("one.PDF"), txt = root.appendingPathComponent("one.txt")
        try Data([1]).write(to: pdf); try Data([1]).write(to: txt)
        XCTAssertEqual(try BatchFiles.pdfs(in: pdf), [pdf])
        XCTAssertEqual(try BatchFiles.pdfs(in: txt), [])
        let link = root.appendingPathComponent("link.pdf")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: pdf)
        XCTAssertEqual(try BatchFiles.pdfs(in: link), [])
    }

    func testBatchReadBoundedAcceptsExactLimitAndRejectsOneOver() throws {
        let url = try folder().appendingPathComponent("d.bin")
        try Data(repeating: 7, count: 10).write(to: url)
        XCTAssertEqual(try BatchFiles.readBounded(url, maximum: 10).count, 10)
        XCTAssertThrowsError(try BatchFiles.readBounded(url, maximum: 9)) {
            XCTAssertEqual(($0 as? BatchFileError)?.errorDescription, BatchFileError.oversized.errorDescription)
        }
    }
}
