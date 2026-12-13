import FoundryCore
import XCTest
@testable import ArchiveFlow

final class ManifestSummaryTests: XCTestCase {
    private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("manifest-tests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }
    override func tearDownWithError() throws { try? FileManager.default.removeItem(at: directory) }

    /// Builds a real archive with the shared writer and reads its entries back.
    private func entries(_ files: [(name: String, text: String)]) throws -> (zip: Data, entries: [ZIPEntry]) {
        let urls = try files.map { file -> URL in
            let url = directory.appendingPathComponent(file.name)
            try Data(file.text.utf8).write(to: url)
            return url
        }
        let zip = try StoredZIP.make(files: urls)
        return (zip, try StoredZIP.entries(in: zip))
    }

    private var repetitive: String { String(repeating: "alpha ", count: 200) }

    // MARK: Method names

    func testMethodNames() {
        XCTAssertEqual(ManifestSummary.methodName(0), "Stored")
        XCTAssertEqual(ManifestSummary.methodName(8), "Deflated")
        XCTAssertEqual(ManifestSummary.methodName(12), "Method 12")
    }

    // MARK: Saving percent

    func testStoredEntryReportsZeroSaving() throws {
        let stored = try entries([("hi.txt", "hi")]).entries[0]
        XCTAssertEqual(stored.method, 0)
        XCTAssertEqual(ManifestSummary.savingPercent(stored), 0)
    }

    func testDeflatedEntryReportsPositiveSaving() throws {
        let packed = try entries([("text.txt", repetitive)]).entries[0]
        XCTAssertEqual(packed.method, 8)
        let percent = try XCTUnwrap(ManifestSummary.savingPercent(packed))
        XCTAssertGreaterThan(percent, 50, "repetitive text compresses well")
        XCTAssertLessThanOrEqual(percent, 100)
    }

    func testZeroLengthEntryHasNoSavingPercent() throws {
        let empty = try entries([("empty.txt", "")]).entries[0]
        XCTAssertEqual(empty.uncompressedBytes, 0)
        XCTAssertNil(ManifestSummary.savingPercent(empty))
    }

    func testExpandedEntryReportsZeroSaving() throws {
        // The writer never stores an expanded entry, so patch the central directory of a stored
        // archive: compressed 20 bytes, original 10 bytes.
        var zip = try entries([("grow.txt", "0123456789")]).zip
        let end = zip.count - 22
        let directoryStart = Int(zip[end + 16]) | Int(zip[end + 17]) << 8 | Int(zip[end + 18]) << 16 | Int(zip[end + 19]) << 24
        zip[directoryStart + 20] = 20; zip[directoryStart + 21] = 0; zip[directoryStart + 22] = 0; zip[directoryStart + 23] = 0
        zip[directoryStart + 24] = 10; zip[directoryStart + 25] = 0; zip[directoryStart + 26] = 0; zip[directoryStart + 27] = 0
        let expanded = try StoredZIP.entries(in: zip)[0]
        XCTAssertEqual(expanded.compressedBytes, 20)
        XCTAssertEqual(expanded.uncompressedBytes, 10)
        XCTAssertEqual(ManifestSummary.savingPercent(expanded), 0)
    }

    // MARK: Summary line

    func testSummarySingular() throws {
        let one = try entries([("a.txt", repetitive)]).entries
        let expected = "1 entry · \(ManifestSummary.bytes(Int64(one[0].uncompressedBytes))) original · "
            + "\(ManifestSummary.bytes(Int64(one[0].compressedBytes))) in archive"
        XCTAssertEqual(ManifestSummary.summary(one), expected)
    }

    func testSummaryPluralTotalsAreSums() throws {
        let many = try entries([("a.txt", repetitive), ("b.txt", "beta beta")]).entries
        let original = Int64(many.reduce(0) { $0 + Int($1.uncompressedBytes) })
        let stored = Int64(many.reduce(0) { $0 + Int($1.compressedBytes) })
        let expected = "2 entries · \(ManifestSummary.bytes(original)) original · \(ManifestSummary.bytes(stored)) in archive"
        XCTAssertEqual(ManifestSummary.summary(many), expected)
    }

    func testSummaryEmpty() {
        XCTAssertEqual(ManifestSummary.summary([]),
                       "0 entries · \(ManifestSummary.bytes(0)) original · \(ManifestSummary.bytes(0)) in archive")
    }

    // MARK: Accessibility label

    func testLabelForDeflatedEntryIncludesPercentClause() throws {
        let packed = try entries([("text.txt", repetitive)]).entries[0]
        let percent = try XCTUnwrap(ManifestSummary.savingPercent(packed))
        let expected = "text.txt, deflated, \(ManifestSummary.bytes(Int64(packed.compressedBytes))) in archive, "
            + "\(ManifestSummary.bytes(Int64(packed.uncompressedBytes))) original, \(percent) percent smaller"
        XCTAssertEqual(ManifestSummary.accessibilityLabel(packed), expected)
    }

    func testLabelForStoredEntryOmitsPercentClause() throws {
        let stored = try entries([("hi.txt", "hi")]).entries[0]
        let expected = "hi.txt, stored, \(ManifestSummary.bytes(Int64(stored.compressedBytes))) in archive, "
            + "\(ManifestSummary.bytes(Int64(stored.uncompressedBytes))) original"
        XCTAssertEqual(ManifestSummary.accessibilityLabel(stored), expected)
        XCTAssertFalse(ManifestSummary.accessibilityLabel(stored).contains("percent"))
    }
}
