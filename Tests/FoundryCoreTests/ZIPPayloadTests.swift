import Foundation
import XCTest
@testable import FoundryCore

final class ZIPPayloadTests: XCTestCase {
    private struct FixtureEntry {
        var name: String
        var data: Data
        var localName: String?
        var declaredCRC: UInt32?
        var externalAttributes: UInt32 = 0
        var compressedSize: UInt32?
        var uncompressedSize: UInt32?
        var centralLocalOffset: UInt32?
        var method: UInt16 = 0

        init(
            name: String,
            data: Data,
            localName: String? = nil,
            declaredCRC: UInt32? = nil,
            externalAttributes: UInt32 = 0,
            compressedSize: UInt32? = nil,
            uncompressedSize: UInt32? = nil,
            centralLocalOffset: UInt32? = nil,
            method: UInt16 = 0
        ) {
            self.method = method
            self.name = name
            self.data = data
            self.localName = localName
            self.declaredCRC = declaredCRC
            self.externalAttributes = externalAttributes
            self.compressedSize = compressedSize
            self.uncompressedSize = uncompressedSize
            self.centralLocalOffset = centralLocalOffset
        }
    }

    func testDeflateWriterInteroperatesWithUnzip() throws {
        let root = try temporaryFolder()
        defer { try? FileManager.default.removeItem(at: root) }

        let file = root.appendingPathComponent("sample.txt")
        let original = Data(repeating: 65, count: 32_768)
        try original.write(to: file)

        let archive = try StoredZIP.make(files: [file])
        let entries = try StoredZIP.entries(in: archive)
        XCTAssertEqual(entries.first?.method, 8)
        XCTAssertLessThan(archive.count, original.count)
        XCTAssertEqual(try StoredZIP.flatPayloads(in: archive).first?.data, original)

        let archiveURL = root.appendingPathComponent("writer-output.zip")
        try archive.write(to: archiveURL)
        let unzip = Process()
        unzip.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
        unzip.arguments = ["-t", archiveURL.path]
        unzip.standardOutput = FileHandle.nullDevice
        unzip.standardError = FileHandle.nullDevice
        try unzip.run()
        unzip.waitUntilExit()
        XCTAssertEqual(unzip.terminationStatus, 0)

        let extracted = try StoredZIP.extractFlat(archive, into: root)
        XCTAssertEqual(try Data(contentsOf: extracted.appendingPathComponent("sample.txt")), original)
        XCTAssertEqual(try Data(contentsOf: file), original)
    }

    func testExtractsDeflatedArchiveFromSystemZip() throws {
        let zipPath = "/usr/bin/zip"
        guard FileManager.default.isExecutableFile(atPath: zipPath) else {
            throw XCTSkip("The macOS zip utility is unavailable.")
        }

        let root = try temporaryFolder()
        defer { try? FileManager.default.removeItem(at: root) }

        let file = root.appendingPathComponent("external.txt")
        let original = Data(repeating: 0x5A, count: 32_768)
        try original.write(to: file)

        let archiveURL = root.appendingPathComponent("external.zip")
        let zip = Process()
        zip.executableURL = URL(fileURLWithPath: zipPath)
        zip.arguments = ["-q", "-X", "-9", archiveURL.lastPathComponent, file.lastPathComponent]
        zip.currentDirectoryURL = root
        try zip.run()
        zip.waitUntilExit()
        XCTAssertEqual(zip.terminationStatus, 0)

        let archive = try Data(contentsOf: archiveURL)
        XCTAssertEqual(try StoredZIP.entries(in: archive).first?.method, 8)
        XCTAssertEqual(try StoredZIP.flatPayloads(in: archive).first?.data, original)

        let destination = root.appendingPathComponent("external-output", isDirectory: true)
        try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: false)
        let output = try StoredZIP.extractFlat(archive, into: destination)
        XCTAssertEqual(try Data(contentsOf: output.appendingPathComponent("external.txt")), original)
        XCTAssertEqual(try Data(contentsOf: file), original)
    }

    func testRejectsPayloadWithMismatchedCRCWithoutWritingOutput() throws {
        let payload = Data("archive payload".utf8)
        let archive = makeArchive([
            FixtureEntry(name: "item.txt", data: payload, declaredCRC: crc32(payload) ^ 1)
        ])

        try assertRejectedExtraction(archive)
    }

    func testRejectsSymlinkAndSpecialFileMetadataWithoutWritingOutput() throws {
        for mode: UInt16 in [0o120777, 0o010644] {
            let archive = makeArchive([
                FixtureEntry(name: "item", data: Data([1]), externalAttributes: UInt32(mode) << 16)
            ])
            try assertRejectedExtraction(archive)
        }
    }

    func testWriterRejectsNamesItsExtractorWouldReject() throws {
        let root = try temporaryFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let hidden = root.appendingPathComponent(".hidden.txt")
        try Data([1]).write(to: hidden)

        XCTAssertThrowsError(try StoredZIP.make(files: [hidden]))
    }

    func testWriterAndExtractorShareFilenameLimitsAndCollisionKeys() throws {
        XCTAssertNil(StoredZIP.canonicalFilenameKey(for: ".hidden.txt"))
        XCTAssertNil(StoredZIP.canonicalFilenameKey(for: "drive:name.txt"))
        XCTAssertNil(StoredZIP.canonicalFilenameKey(for: "line\nbreak.txt"))
        XCTAssertNil(StoredZIP.canonicalFilenameKey(for: "nested/name.txt"))
        XCTAssertNil(StoredZIP.canonicalFilenameKey(for: "nested\\name.txt"))
        XCTAssertNil(StoredZIP.canonicalFilenameKey(for: String(repeating: "a", count: 256)))
        XCTAssertEqual(
            StoredZIP.canonicalFilenameKey(for: "é.txt"),
            StoredZIP.canonicalFilenameKey(for: "e\u{301}.txt")
        )

        let root = try temporaryFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let name = String(repeating: "a", count: 251) + ".txt"
        let file = root.appendingPathComponent(name)
        let content = Data("round trip".utf8)
        try content.write(to: file)

        let archive = try StoredZIP.make(files: [file])
        let payload = try XCTUnwrap(StoredZIP.flatPayloads(in: archive).first)
        XCTAssertEqual(payload.name, name)
        XCTAssertEqual(payload.data, content)
    }

    func testRejectsLineSeparatorsAndControlOrBidiCharacters() throws {
        for bad in ["", ".", "..", "csi\u{009B}x.txt", "alm\u{061C}x.txt", "lrm\u{200E}x.txt",
                    "rlm\u{200F}x.txt", "ls\u{2028}x.txt", "ps\u{2029}x.txt", "lre\u{202A}x.txt",
                    "invoice\u{202E}fdp.sh", "lri\u{2066}x.txt", "pdi\u{2069}x.txt"] {
            XCTAssertNil(StoredZIP.filenameKey(for: bad), String(reflecting: bad))
        }
        for badEntry in ["a\u{2028}b.txt", "a\u{2029}b.txt", "invoice\u{202E}fdp.sh", "a\u{2066}b.txt", "a\u{061C}b.txt"] {
            let archive = makeArchive([FixtureEntry(name: badEntry, data: Data("x".utf8))])
            try assertRejectedExtraction(archive)
        }

        let root = try temporaryFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        for name in ["line\u{2028}sep.txt", "invoice\u{202E}fdp.sh"] {
            let file = root.appendingPathComponent(name)
            try Data("echo hi".utf8).write(to: file)
            XCTAssertThrowsError(try StoredZIP.make(files: [file]), String(reflecting: name))
        }

        let vietName = "hướng-dẫn.pdf"
        XCTAssertNotNil(StoredZIP.filenameKey(for: vietName))
        let okArchive = makeArchive([FixtureEntry(name: vietName, data: Data("3".utf8))])
        XCTAssertEqual(try StoredZIP.flatPayloads(in: okArchive).map(\.name), [vietName])
    }

    func testExtractFlatRejectsSymlinkAndFileDestinations() throws {
        let root = try temporaryFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let archive = makeArchive([FixtureEntry(name: "ok.txt", data: Data("hello".utf8))])

        let realDir = root.appendingPathComponent("real", isDirectory: true)
        try FileManager.default.createDirectory(at: realDir, withIntermediateDirectories: false)
        let linkDir = root.appendingPathComponent("link")
        try FileManager.default.createSymbolicLink(at: linkDir, withDestinationURL: realDir)
        XCTAssertThrowsError(try StoredZIP.extractFlat(archive, into: linkDir))
        XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: realDir.path).isEmpty)

        let regularFile = root.appendingPathComponent("not-a-folder.txt")
        try Data([1]).write(to: regularFile)
        XCTAssertThrowsError(try StoredZIP.extractFlat(archive, into: regularFile))
    }

    func testRejectsNamesThatCollideAfterCaseOrUnicodeNormalization() throws {
        let caseCollision = makeArchive([
            FixtureEntry(name: "A.txt", data: Data([1])),
            FixtureEntry(name: "a.txt", data: Data([2]))
        ])
        try assertRejectedExtraction(caseCollision)

        let unicodeCollision = makeArchive([
            FixtureEntry(name: "é.txt", data: Data([1])),
            FixtureEntry(name: "e\u{301}.txt", data: Data([2]))
        ])
        try assertRejectedExtraction(unicodeCollision)
    }

    func testRejectsLocalAndCentralFilenameMismatchWithoutWritingOutput() throws {
        let archive = makeArchive([
            FixtureEntry(name: "safe.txt", data: Data([1, 2]), localName: "evil.txt")
        ])

        try assertRejectedExtraction(archive)
    }

    func testRejectsOutOfRangeLocalOffsetWithoutWritingOutput() throws {
        let archive = makeArchive([
            FixtureEntry(name: "item.txt", data: Data([1]), centralLocalOffset: UInt32.max)
        ])

        try assertRejectedExtraction(archive)
    }

    func testRejectsOverlappingLocalRecordsWithoutWritingOutput() throws {
        let innerRecord = makeLocalRecord(name: "inner", data: Data())
        let firstPayload = innerRecord + Data([0])
        let firstLocalRecordLength = 30 + Data("a".utf8).count
        let archive = makeArchive([
            FixtureEntry(name: "a", data: firstPayload),
            FixtureEntry(name: "inner", data: Data(), centralLocalOffset: UInt32(firstLocalRecordLength))
        ])

        try assertRejectedExtraction(archive)
    }

    func testRejectsDeclaredExpandedSizeOverLimitBeforeWritingOutput() throws {
        let archive = makeArchive([
            FixtureEntry(
                name: "oversized.bin",
                data: Data([0]),
                compressedSize: 1,
                uncompressedSize: UInt32(StoredZIP.maximumBytes + 1)
            )
        ])

        XCTAssertThrowsError(try StoredZIP.flatPayloads(in: archive)) { error in
            guard case UtilityError.invalid(let message) = error else {
                return XCTFail("Unexpected error: \(error)")
            }
            XCTAssertTrue(message.contains("expanded size exceeds 64 MiB"), message)
        }
        try assertRejectedExtraction(archive)
    }

    // MARK: Malformed archives (coverage of every rejection path)

    private func eocdOffset(_ archive: Data) -> Int { archive.count - 22 }
    private func directoryStart(_ archive: Data) -> Int {
        let e = eocdOffset(archive)
        return Int(archive[e + 16]) | Int(archive[e + 17]) << 8 | Int(archive[e + 18]) << 16 | Int(archive[e + 19]) << 24
    }
    private func patched(_ archive: Data, at offset: Int, _ bytes: [UInt8]) -> Data {
        var copy = archive
        for (i, b) in bytes.enumerated() { copy[offset + i] = b }
        return copy
    }
    private func message(_ error: Error) -> String { (error as? UtilityError)?.errorDescription ?? "\(error)" }

    func testEntriesRejectStructurallyBrokenDirectories() throws {
        let good = makeArchive([FixtureEntry(name: "a.txt", data: Data([1, 2, 3]))])
        XCTAssertEqual(try StoredZIP.entries(in: good).map(\.name), ["a.txt"])
        let start = directoryStart(good)
        let broken: [(String, Data)] = [
            ("too short", Data(count: 10)),
            ("no end record", Data(count: 100)),
            ("directory size lies", patched(good, at: eocdOffset(good) + 12, [UInt8(good.count - start - 22 + 1), 0, 0, 0])),
            ("entry signature wrong", patched(good, at: start, [0, 0, 0, 0])),
            ("empty filename", patched(good, at: start + 28, [0, 0])),
            ("ZIP64 compressed size", patched(good, at: start + 20, [0xFF, 0xFF, 0xFF, 0xFF])),
            ("ZIP64 plain size", patched(good, at: start + 24, [0xFF, 0xFF, 0xFF, 0xFF])),
            ("disk number set", patched(good, at: eocdOffset(good) + 4, [1, 0])),
            ("entry counts disagree", patched(good, at: eocdOffset(good) + 8, [2, 0]))
        ]
        for (label, archive) in broken {
            XCTAssertThrowsError(try StoredZIP.entries(in: archive), label) {
                XCTAssertEqual(self.message($0), "Unsupported or malformed ZIP32 central directory.", label)
            }
        }
    }

    func testEntriesRejectTrailingBytesInsideTheDirectory() throws {
        let good = makeArchive([FixtureEntry(name: "a.txt", data: Data([1]))])
        let end = eocdOffset(good)
        var archive = good.prefix(end) + Data([9, 9, 9, 9]) + good.suffix(22)
        let sizeOffset = archive.count - 22 + 12
        let size = Int(archive[sizeOffset]) + 4
        archive[sizeOffset] = UInt8(size)
        XCTAssertThrowsError(try StoredZIP.entries(in: Data(archive)))
    }

    func testEntriesRejectOversizedInputWithoutScanningIt() {
        XCTAssertThrowsError(try StoredZIP.entries(in: Data(count: StoredZIP.maximumBytes + 2 * 1024 * 1024 + 1)))
    }

    func testEntriesReportNonUTF8NamesAndExtractionRejectsThem() throws {
        var archive = makeArchive([FixtureEntry(name: "ab.txt", data: Data([1]))])
        archive = patched(archive, at: directoryStart(archive) + 46, [0xFF, 0xFE])
        XCTAssertEqual(try StoredZIP.entries(in: archive).first?.name, "[non-UTF-8 filename]")
        XCTAssertThrowsError(try StoredZIP.flatPayloads(in: archive)) {
            XCTAssertTrue(self.message($0).contains("unsafe, nested, or duplicate filename"))
        }
    }

    func testExtractionRejectsEmptyAndOversizedEntryLists() {
        let empty = makeArchive([])
        XCTAssertEqual(try StoredZIP.entries(in: empty).count, 0)
        XCTAssertThrowsError(try StoredZIP.flatPayloads(in: empty)) {
            XCTAssertTrue(self.message($0).contains("1–500 flat files"))
        }
        let many = makeArchive((0..<501).map { FixtureEntry(name: "f\($0).txt", data: Data([1])) })
        XCTAssertThrowsError(try StoredZIP.flatPayloads(in: many)) {
            XCTAssertTrue(self.message($0).contains("1–500 flat files"))
        }
    }

    func testExtractionRejectsLocalMetadataThatDiffersFromTheDirectory() throws {
        let good = makeArchive([FixtureEntry(name: "a.txt", data: Data([1, 2, 3]))])
        for (label, offset) in [("crc", 14), ("compressed size", 18), ("plain size", 22)] {
            let archive = patched(good, at: offset, [0x7F])
            XCTAssertThrowsError(try StoredZIP.flatPayloads(in: archive), label) {
                XCTAssertTrue(self.message($0).contains("local metadata differs"), "\(label): \(self.message($0))")
            }
        }
    }

    func testExtractionRejectsStoredEntriesWhoseSizesDisagree() throws {
        let archive = makeArchive([FixtureEntry(name: "a.txt", data: Data([1, 2]), uncompressedSize: 1)])
        XCTAssertThrowsError(try StoredZIP.flatPayloads(in: archive)) {
            XCTAssertTrue(self.message($0).contains("invalid stored size"), self.message($0))
        }
    }

    func testExtractionRejectsEmptyAndLyingCompressedStreams() throws {
        let empty = makeArchive([FixtureEntry(name: "a.txt", data: Data(), method: 8)])
        XCTAssertThrowsError(try StoredZIP.flatPayloads(in: empty)) {
            XCTAssertTrue(self.message($0).contains("empty compressed stream"), self.message($0))
        }
        let garbage = makeArchive([FixtureEntry(name: "a.txt", data: Data([1, 2, 3, 4]), uncompressedSize: 5, method: 8)])
        XCTAssertThrowsError(try StoredZIP.flatPayloads(in: garbage)) {
            XCTAssertTrue(self.message($0).contains("expanded size differs"), self.message($0))
        }
    }

    func testExtractionRejectsDeflatedEntryWhoseDeclaredSizeIsTooSmall() throws {
        let root = try temporaryFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appendingPathComponent("rep.txt")
        try Data(repeating: 0x41, count: 4096).write(to: file)
        let archive = try StoredZIP.make(files: [file])
        let entry = try XCTUnwrap(StoredZIP.entries(in: archive).first)
        XCTAssertEqual(entry.method, 8, "repetitive data deflates")
        let start = directoryStart(archive)
        var lie = patched(archive, at: start + 24, [0x10, 0, 0, 0])      // central: plain size 16
        lie = patched(lie, at: 22, [0x10, 0, 0, 0])                      // local: plain size 16
        XCTAssertThrowsError(try StoredZIP.flatPayloads(in: lie)) {
            XCTAssertTrue(self.message($0).contains("expanded size differs"), self.message($0))
        }
    }

    func testWriterStoresIncompressibleDataAndLimitsFileCount() throws {
        let root = try temporaryFolder()
        defer { try? FileManager.default.removeItem(at: root) }
        var state: UInt64 = 0x9E3779B97F4A7C15
        let noise = Data((0..<256).map { _ -> UInt8 in
            state = state &* 6364136223846793005 &+ 1442695040888963407
            return UInt8(truncatingIfNeeded: state >> 33)
        })
        let file = root.appendingPathComponent("noise.bin")
        try noise.write(to: file)
        let archive = try StoredZIP.make(files: [file])
        XCTAssertEqual(try StoredZIP.entries(in: archive).first?.method, 0, "incompressible data is stored, not deflated")
        XCTAssertEqual(try StoredZIP.flatPayloads(in: archive).first?.data, noise)

        XCTAssertThrowsError(try StoredZIP.make(files: []))
        let many = (0..<501).map { root.appendingPathComponent("missing-\($0).txt") }
        XCTAssertThrowsError(try StoredZIP.make(files: many)) {
            XCTAssertEqual(self.message($0), "Select 1–500 regular files.")
        }
    }

    private func assertRejectedExtraction(
        _ archive: Data,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        let original = archive
        let root = try temporaryFolder()
        defer { try? FileManager.default.removeItem(at: root) }

        let destination = root.appendingPathComponent("destination", isDirectory: true)
        try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: false)

        XCTAssertThrowsError(try StoredZIP.flatPayloads(in: archive), file: file, line: line)
        XCTAssertThrowsError(try StoredZIP.extractFlat(archive, into: destination), file: file, line: line)
        XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: destination.path).isEmpty)
        XCTAssertEqual(archive, original)
    }

    private func temporaryFolder() throws -> URL {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("ArchiveFlow-ZIPPayloadTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        return root
    }

    private func makeArchive(_ entries: [FixtureEntry]) -> Data {
        var localRecords = Data()
        var centralDirectory = Data()

        for entry in entries {
            let name = Data(entry.name.utf8)
            let localName = Data((entry.localName ?? entry.name).utf8)
            let localOffset = UInt32(localRecords.count)
            let checksum = entry.declaredCRC ?? crc32(entry.data)
            let packedSize = entry.compressedSize ?? UInt32(entry.data.count)
            let plainSize = entry.uncompressedSize ?? UInt32(entry.data.count)

            localRecords.appendLE32(0x04034b50)
            localRecords.appendLE16(20)
            localRecords.appendLE16(0x0800)
            localRecords.appendLE16(entry.method)
            localRecords.appendLE16(0)
            localRecords.appendLE16(0)
            localRecords.appendLE32(checksum)
            localRecords.appendLE32(packedSize)
            localRecords.appendLE32(plainSize)
            localRecords.appendLE16(UInt16(localName.count))
            localRecords.appendLE16(0)
            localRecords.append(localName)
            localRecords.append(entry.data)

            centralDirectory.appendLE32(0x02014b50)
            centralDirectory.appendLE16(0x0314)
            centralDirectory.appendLE16(20)
            centralDirectory.appendLE16(0x0800)
            centralDirectory.appendLE16(entry.method)
            centralDirectory.appendLE16(0)
            centralDirectory.appendLE16(0)
            centralDirectory.appendLE32(checksum)
            centralDirectory.appendLE32(packedSize)
            centralDirectory.appendLE32(plainSize)
            centralDirectory.appendLE16(UInt16(name.count))
            centralDirectory.appendLE16(0)
            centralDirectory.appendLE16(0)
            centralDirectory.appendLE16(0)
            centralDirectory.appendLE16(0)
            centralDirectory.appendLE32(entry.externalAttributes)
            centralDirectory.appendLE32(entry.centralLocalOffset ?? localOffset)
            centralDirectory.append(name)
        }

        let directoryOffset = UInt32(localRecords.count)
        let directorySize = UInt32(centralDirectory.count)
        localRecords.append(centralDirectory)
        localRecords.appendLE32(0x06054b50)
        localRecords.appendLE16(0)
        localRecords.appendLE16(0)
        localRecords.appendLE16(UInt16(entries.count))
        localRecords.appendLE16(UInt16(entries.count))
        localRecords.appendLE32(directorySize)
        localRecords.appendLE32(directoryOffset)
        localRecords.appendLE16(0)
        return localRecords
    }

    private func makeLocalRecord(name: String, data: Data) -> Data {
        let nameData = Data(name.utf8)
        let checksum = crc32(data)
        var record = Data()
        record.appendLE32(0x04034b50)
        record.appendLE16(20)
        record.appendLE16(0x0800)
        record.appendLE16(0)
        record.appendLE16(0)
        record.appendLE16(0)
        record.appendLE32(checksum)
        record.appendLE32(UInt32(data.count))
        record.appendLE32(UInt32(data.count))
        record.appendLE16(UInt16(nameData.count))
        record.appendLE16(0)
        record.append(nameData)
        record.append(data)
        return record
    }

    private func crc32(_ data: Data) -> UInt32 {
        var checksum = UInt32.max
        for byte in data {
            checksum = (checksum >> 8) ^ Self.crcTable[Int((checksum ^ UInt32(byte)) & 0xff)]
        }
        return checksum ^ UInt32.max
    }

    private static let crcTable: [UInt32] = (0..<256).map { value in
        var item = UInt32(value)
        for _ in 0..<8 {
            item = item & 1 == 1 ? (item >> 1) ^ 0xedb88320 : item >> 1
        }
        return item
    }
}

private extension Data {
    mutating func appendLE16(_ value: UInt16) {
        append(contentsOf: [UInt8(truncatingIfNeeded: value), UInt8(truncatingIfNeeded: value >> 8)])
    }

    mutating func appendLE32(_ value: UInt32) {
        appendLE16(UInt16(truncatingIfNeeded: value))
        appendLE16(UInt16(truncatingIfNeeded: value >> 16))
    }
}
