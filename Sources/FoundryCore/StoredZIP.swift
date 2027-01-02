import Foundation
import Compression

public struct ZIPEntry: Sendable, Identifiable {
    public let id: Int
    public let name: String
    public let compressedBytes: UInt32
    public let uncompressedBytes: UInt32
    public let method: UInt16
}

/// Bounded ZIP32 preview, STORE/DEFLATE writer, and deliberately flat extraction.
public enum StoredZIP {
    public static let maximumBytes = 64 * 1024 * 1024

    /// Rejects control/format characters (Foundation's `controlCharacters` covers Cc and Cf,
    /// including C0/DEL/C1 and bidi overrides) plus Unicode line/paragraph separators (U+2028, U+2029).
    private static func isUnsafeFilenameScalar(_ scalar: Unicode.Scalar) -> Bool {
        CharacterSet.controlCharacters.contains(scalar) || scalar.value == 0x2028 || scalar.value == 0x2029
    }

    /// Returns a collision key for the exact filename rules shared by writing and extraction.
    static func canonicalFilenameKey(for name: String) -> String? {
        guard !name.isEmpty, name != ".", name != "..", !name.hasPrefix("."),
              !name.contains("/"), !name.contains("\\"), !name.contains(":"),
              !name.unicodeScalars.contains(where: isUnsafeFilenameScalar),
              let nameData = name.data(using: .utf8), nameData.count <= 255 else { return nil }
        return name.precomposedStringWithCanonicalMapping.lowercased()
    }
    /// The collision key ZIP creation and extraction use for a filename, or nil when the name is refused.
    /// Public so apps can check a list before writing; the rules are exactly `make(files:)`'s.
    public static func filenameKey(for name: String) -> String? { canonicalFilenameKey(for: name) }
    /// Most files `make(files:)` accepts in one archive.
    public static let maximumFileCount = 500
    public static func make(files: [URL]) throws -> Data {
        guard !files.isEmpty, files.count <= maximumFileCount else { throw UtilityError.invalid("Select 1–500 regular files.") }
        var zip = Data(), directory = Data()
        var names = Set<String>()
        var total = 0
        for file in files {
            try Task.checkCancellation()
            let name = file.lastPathComponent
            guard let nameKey = canonicalFilenameKey(for: name),
                  names.insert(nameKey).inserted,
                  let nameData = name.data(using: .utf8) else {
                throw UtilityError.invalid("Duplicate or unsupported filename: \(name)")
            }
            let data = try LocalFiles.withAccess(to: file) { url in
                let info = try url.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
                guard info.isRegularFile == true, info.isSymbolicLink != true else {
                    throw UtilityError.invalid("Select regular files, not folders or links.")
                }
                return try BatchFiles.readBounded(url, maximum: maximumBytes - total)
            }
            total += data.count
            guard total <= maximumBytes else { throw UtilityError.invalid("ZIP input exceeds 64 MiB.") }
            let compressed = deflate(data)
            let payload = compressed ?? data
            let method: UInt16 = compressed == nil ? 0 : 8
            let packed = UInt32(payload.count)
            let size = UInt32(data.count), crc = try checksum(data), offset = UInt32(zip.count)
            let n = UInt16(nameData.count)
            zip.le32(0x04034b50); zip.le16(20); zip.le16(0x0800); zip.le16(method)
            zip.le16(0); zip.le16(0x0021); zip.le32(crc); zip.le32(packed); zip.le32(size)
            zip.le16(n); zip.le16(0); zip.append(nameData); zip.append(payload)
            directory.le32(0x02014b50); directory.le16(20); directory.le16(20); directory.le16(0x0800)
            directory.le16(method); directory.le16(0); directory.le16(0x0021); directory.le32(crc)
            directory.le32(packed); directory.le32(size); directory.le16(n); directory.le16(0)
            directory.le16(0); directory.le16(0); directory.le16(0); directory.le32(0)
            directory.le32(offset); directory.append(nameData)
        }
        let start = UInt32(zip.count)
        zip.append(directory)
        let count = UInt16(files.count)
        zip.le32(0x06054b50); zip.le16(0); zip.le16(0); zip.le16(count); zip.le16(count)
        zip.le32(UInt32(directory.count)); zip.le32(start); zip.le16(0)
        _ = try entries(in: zip)
        return zip
    }
    public static func entries(in bytes: Data) throws -> [ZIPEntry] {
        func bad() -> UtilityError { .invalid("Unsupported or malformed ZIP32 central directory.") }
        guard bytes.count >= 22, bytes.count <= maximumBytes + 2 * 1024 * 1024 else { throw bad() }
        var end: Int?
        for p in stride(from: bytes.count - 22, through: max(0, bytes.count - 65557), by: -1) {
            if bytes.u32(p) == 0x06054b50, p + 22 + Int(bytes.u16(p + 20)) == bytes.count { end = p; break }
        }
        guard let end, bytes.u16(end + 4) == 0, bytes.u16(end + 6) == 0,
            bytes.u16(end + 8) == bytes.u16(end + 10) else { throw bad() }
        let count = Int(bytes.u16(end + 10)), size = Int(bytes.u32(end + 12))
        var cursor = Int(bytes.u32(end + 16))
        guard count <= 20_000, cursor <= end, size == end - cursor else { throw bad() }
        var entries: [ZIPEntry] = []
        for i in 0..<count {
            try Task.checkCancellation()
            guard cursor + 46 <= end, bytes.u32(cursor) == 0x02014b50 else { throw bad() }
            let nameLength = Int(bytes.u16(cursor + 28)), extra = Int(bytes.u16(cursor + 30))
            let comment = Int(bytes.u16(cursor + 32)), next = cursor + 46 + nameLength + extra + comment
            let packed = bytes.u32(cursor + 20), plain = bytes.u32(cursor + 24)
            guard nameLength > 0, next <= end, packed != UInt32.max, plain != UInt32.max else { throw bad() }
            let name = String(data: bytes.subdata(in: (cursor + 46)..<(cursor + 46 + nameLength)), encoding: .utf8)
                ?? "[non-UTF-8 filename]"
            entries.append(ZIPEntry(id: i, name: name, compressedBytes: packed, uncompressedBytes: plain, method: bytes.u16(cursor + 10)))
            cursor = next
        }
        guard cursor == end else { throw bad() }
        return entries
    }
    private static func deflate(_ data: Data) -> Data? {
        guard data.count > 32 else { return nil }
        var output = Data(count: data.count)
        let capacity = output.count
        let count = output.withUnsafeMutableBytes { target in
            data.withUnsafeBytes { source in
                compression_encode_buffer(target.bindMemory(to: UInt8.self).baseAddress!, capacity,
                    source.bindMemory(to: UInt8.self).baseAddress!, data.count, nil, COMPRESSION_ZLIB)
            }
        }
        guard count > 0, count < data.count else { return nil }
        return Data(output.prefix(count))
    }

    public struct ExtractedFile: Sendable {
        public let name: String
        public let data: Data
    }

    /// Fail closed for directories, non-UTF8 filenames, special files, encryption, ZIP64,
    /// ambiguous names, unsafe paths and unsupported methods. Never interpret an archive path.
    public static func flatPayloads(in input: Data) throws -> [ExtractedFile] {
        let bytes = Data(input)
        let items = try entries(in: bytes)
        func bad(_ reason: String) -> UtilityError { .invalid("Cannot extract ZIP: " + reason) }
        guard !items.isEmpty, items.count <= 500 else { throw bad("choose an archive with 1–500 flat files.") }
        var eocd: Int?
        for p in stride(from: bytes.count - 22, through: max(0, bytes.count - 65557), by: -1) {
            if bytes.u32(p) == 0x06054b50, p + 22 + Int(bytes.u16(p + 20)) == bytes.count { eocd = p; break }
        }
        guard let end = eocd else { throw bad("directory not found.") }
        let directoryStart = Int(bytes.u32(end + 16))
        var cursor = directoryStart
        var total = 0
        var names = Set<String>()
        var ranges: [Range<Int>] = []
        var extracted: [ExtractedFile] = []
        for entry in items {
            try Task.checkCancellation()
            let nameLength = Int(bytes.u16(cursor + 28))
            let nameBytes = bytes.subdata(in: (cursor + 46)..<(cursor + 46 + nameLength))
            guard let name = String(data: nameBytes, encoding: .utf8),
                  let nameKey = canonicalFilenameKey(for: name),
                  names.insert(nameKey).inserted else {
                throw bad("unsafe, nested, or duplicate filename.")
            }
            let flags = bytes.u16(cursor + 8)
            let unixMode = bytes.u32(cursor + 38) >> 16
            let kind = unixMode & 0xf000
            guard (kind == 0 || kind == 0x8000), bytes.u32(cursor + 38) & 0x10 == 0,
                  flags & ~UInt16(0x080e) == 0,
                  entry.method == 0 || entry.method == 8 else { throw bad("special, encrypted, or unsupported entry.") }
            let offset = Int(bytes.u32(cursor + 42))
            let crc = bytes.u32(cursor + 16)
            let packed = Int(entry.compressedBytes), plain = Int(entry.uncompressedBytes)
            guard plain <= maximumBytes - total, offset <= directoryStart - 30,
                  bytes.u32(offset) == 0x04034b50,
                  bytes.u16(offset + 6) == flags, bytes.u16(offset + 8) == entry.method else {
                throw bad("invalid local header or expanded size exceeds 64 MiB.")
            }
            let localName = Int(bytes.u16(offset + 26)), localExtra = Int(bytes.u16(offset + 28))
            let start = offset + 30 + localName + localExtra
            guard start <= directoryStart, packed <= directoryStart - start,
                  localName == nameLength,
                  bytes.subdata(in: (offset + 30)..<(offset + 30 + localName)) == nameBytes else {
                throw bad("local and central filenames or sizes disagree.")
            }
            if flags & 8 == 0 {
                guard bytes.u32(offset + 14) == crc,
                      bytes.u32(offset + 18) == entry.compressedBytes,
                      bytes.u32(offset + 22) == entry.uncompressedBytes else { throw bad("local metadata differs.") }
            }
            let region = offset..<(start + packed)
            guard !ranges.contains(where: { $0.overlaps(region) }) else { throw bad("overlapping local entries.") }
            ranges.append(region)
            let payload = bytes.subdata(in: start..<(start + packed))
            let data: Data
            if entry.method == 0 {
                guard packed == plain else { throw bad("invalid stored size.") }
                data = payload
            } else {
                guard plain > 0, packed > 0 else { throw bad("empty compressed stream is unsupported.") }
                // One extra byte detects output that exceeds the declared size.
                var decoded = Data(count: plain + 1)
                let capacity = decoded.count
                let n = decoded.withUnsafeMutableBytes { target in
                    payload.withUnsafeBytes { source in
                        compression_decode_buffer(target.bindMemory(to: UInt8.self).baseAddress!, capacity,
                            source.bindMemory(to: UInt8.self).baseAddress!, packed, nil, COMPRESSION_ZLIB)
                    }
                }
                guard n == plain else { throw bad("expanded size differs.") }
                data = Data(decoded.prefix(n))
            }
            guard try checksum(data) == crc else { throw bad("CRC check failed.") }
            total += data.count
            extracted.append(ExtractedFile(name: name, data: data))
            cursor += 46 + nameLength + Int(bytes.u16(cursor + 30)) + Int(bytes.u16(cursor + 32))
        }
        return extracted
    }

    /// Writes only verified flat payloads, into a new private subdirectory of a user-selected folder.
    /// No executable permissions, archive metadata, symlinks, or existing files are restored.
    public static func extractFlat(_ bytes: Data, into parent: URL) throws -> URL {
        let files = try flatPayloads(in: bytes)
        return try LocalFiles.withAccess(to: parent) { parent in
            let info = try parent.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey])
            guard info.isDirectory == true, info.isSymbolicLink != true else {
                throw UtilityError.invalid("Select a real destination folder.")
            }
            let token = UUID().uuidString
            let stage = parent.appendingPathComponent(".archiveflow-" + token, isDirectory: true)
            let final = parent.appendingPathComponent("ArchiveFlow-" + token, isDirectory: true)
            try FileManager.default.createDirectory(at: stage, withIntermediateDirectories: false,
                attributes: [.posixPermissions: 0o700])
            defer { try? FileManager.default.removeItem(at: stage) }
            for file in files {
                try Task.checkCancellation()
                let target = stage.appendingPathComponent(file.name, isDirectory: false)
                try file.data.write(to: target, options: .withoutOverwriting)
                try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: target.path)
            }
            try Task.checkCancellation()
            try FileManager.default.moveItem(at: stage, to: final)
            return final
        }
    }

    private static let crcTable: [UInt32] = (0..<256).map { i in
        var c = UInt32(i)
        for _ in 0..<8 { c = c & 1 == 1 ? (c >> 1) ^ 0xedb88320 : c >> 1 }
        return c
    }
    private static func checksum(_ data: Data) throws -> UInt32 {
        var crc = UInt32.max
        for (i, byte) in data.enumerated() {
            if i.isMultiple(of: 1_048_576) { try Task.checkCancellation() }
            crc = (crc >> 8) ^ crcTable[Int((crc ^ UInt32(byte)) & 0xff)]
        }
        return crc ^ UInt32.max
    }
}
private extension Data {
    mutating func le16(_ n: UInt16) { append(contentsOf: [UInt8(truncatingIfNeeded: n), UInt8(truncatingIfNeeded: n >> 8)]) }
    mutating func le32(_ n: UInt32) { le16(UInt16(truncatingIfNeeded: n)); le16(UInt16(truncatingIfNeeded: n >> 16)) }
    func u16(_ p: Int) -> UInt16 { UInt16(self[p]) | (UInt16(self[p + 1]) << 8) }
    func u32(_ p: Int) -> UInt32 { UInt32(u16(p)) | (UInt32(u16(p + 2)) << 16) }
}
