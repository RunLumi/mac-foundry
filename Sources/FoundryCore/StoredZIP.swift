import Foundation

public struct ZIPEntry: Sendable, Identifiable {
    public let id: Int
    public let name: String
    public let compressedBytes: UInt32
    public let uncompressedBytes: UInt32
    public let method: UInt16
}

/// Bounded ZIP32 preview and STORE writer. No decompression or extraction of untrusted paths.
public enum StoredZIP {
    public static let maximumBytes = 64 * 1024 * 1024
    public static func make(files: [URL]) throws -> Data {
        guard !files.isEmpty, files.count <= 500 else { throw UtilityError.invalid("Select 1–500 regular files.") }
        var zip = Data(), directory = Data()
        var names = Set<String>()
        var total = 0
        for file in files {
            try Task.checkCancellation()
            let name = file.lastPathComponent
            guard !name.isEmpty, name != ".", name != "..", !name.contains("/"), !name.contains("\\"),
                !name.contains("\0"), names.insert(name.lowercased()).inserted,
                let nameData = name.data(using: .utf8), nameData.count <= 1024 else {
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
            let size = UInt32(data.count), crc = try checksum(data), offset = UInt32(zip.count)
            let n = UInt16(nameData.count)
            zip.le32(0x04034b50); zip.le16(20); zip.le16(0x0800); zip.le16(0)
            zip.le16(0); zip.le16(0x0021); zip.le32(crc); zip.le32(size); zip.le32(size)
            zip.le16(n); zip.le16(0); zip.append(nameData); zip.append(data)
            directory.le32(0x02014b50); directory.le16(20); directory.le16(20); directory.le16(0x0800)
            directory.le16(0); directory.le16(0); directory.le16(0x0021); directory.le32(crc)
            directory.le32(size); directory.le32(size); directory.le16(n); directory.le16(0)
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
