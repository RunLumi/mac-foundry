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

        init(
            name: String,
            data: Data,
            localName: String? = nil,
            declaredCRC: UInt32? = nil,
            externalAttributes: UInt32 = 0,
            compressedSize: UInt32? = nil,
            uncompressedSize: UInt32? = nil,
            centralLocalOffset: UInt32? = nil
        ) {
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
            localRecords.appendLE16(0)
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
            centralDirectory.appendLE16(0)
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
