import Foundation
import CryptoKit
import ImageIO

public enum UtilityError: LocalizedError {
    case invalid(String)
    public var errorDescription: String? {
        switch self { case .invalid(let text): text }
    }
}

public struct ScannedFile: Sendable, Identifiable {
    public let url: URL
    public let bytes: Int64
    public var id: URL { url }
}
public struct DuplicateGroup: Sendable, Identifiable {
    public let id: String
    public let files: [ScannedFile]
    public var duplicateBytes: Int64 {
        guard let first = files.first else { return 0 }
        return first.bytes * Int64(max(0, files.count - 1))
    }
}

public enum UtilityFiles {
    /// Explicitly selected root only. Hidden items, symlinks and package interiors are excluded.
    /// Refuse incomplete scans instead of silently reporting a misleading total.
    public static func scan(_ root: URL, maximumEntries: Int = 20_000) throws -> [ScannedFile] {
        try LocalFiles.withAccess(to: root) { root in
            let keys: Set<URLResourceKey> = [.isDirectoryKey, .isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey]
            let values = try root.resourceValues(forKeys: keys)
            guard values.isDirectory == true, values.isSymbolicLink != true else {
                throw UtilityError.invalid("Choose a real folder, not a symbolic link.")
            }
            var failed = false
            guard let iterator = FileManager.default.enumerator(at: root, includingPropertiesForKeys: Array(keys),
                options: [.skipsHiddenFiles, .skipsPackageDescendants],
                errorHandler: { _, _ in failed = true; return false }) else {
                throw UtilityError.invalid("Cannot read this folder.")
            }
            var result: [ScannedFile] = []
            var visited = 0
            var logicalTotal: Int64 = 0
            for case let url as URL in iterator {
                try Task.checkCancellation()
                visited += 1
                guard visited <= maximumEntries else {
                    throw UtilityError.invalid("Scan exceeded \(maximumEntries) entries. Choose a smaller folder.")
                }
                let info = try url.resourceValues(forKeys: keys)
                if info.isSymbolicLink == true { iterator.skipDescendants(); continue }
                if info.isRegularFile == true, let size = info.fileSize {
                    guard size >= 0 else { throw UtilityError.invalid("A file reported an invalid logical size.") }
                    let (nextTotal, overflow) = logicalTotal.addingReportingOverflow(Int64(size))
                    guard !overflow else { throw UtilityError.invalid("Logical byte total exceeds the supported range. Choose a smaller folder.") }
                    logicalTotal = nextTotal
                    result.append(ScannedFile(url: url, bytes: Int64(size)))
                }
            }
            guard !failed else { throw UtilityError.invalid("Folder access was incomplete. Choose a readable folder.") }
            return result
        }
    }

    /// Stable category label shared by the Reclaim filters and its summary.
    public static func typeCategory(for file: ScannedFile) -> String {
        let ext = file.url.pathExtension.lowercased()
        return ext.isEmpty ? "(no extension)" : ext
    }

    /// Applies the visible Reclaim filters while preserving the scan's ranked order.
    public static func filtered(
        _ files: [ScannedFile],
        nameQuery: String = "",
        typeCategory: String? = nil,
        minimumLogicalBytes: Int64 = 0
    ) -> [ScannedFile] {
        let minimum = max(0, minimumLogicalBytes)
        let category = typeCategory?.lowercased()
        return files.filter { file in
            (nameQuery.isEmpty || file.url.lastPathComponent.localizedCaseInsensitiveContains(nameQuery))
                && (category == nil || Self.typeCategory(for: file) == category)
                && file.bytes >= minimum
        }
    }

    /// Sums logical file sizes, failing instead of wrapping on malformed or extreme inputs.
    public static func logicalByteTotal(_ files: [ScannedFile]) throws -> Int64 {
        var total: Int64 = 0
        for file in files {
            guard file.bytes >= 0 else { throw UtilityError.invalid("A file reported an invalid logical size.") }
            let (next, overflow) = total.addingReportingOverflow(file.bytes)
            guard !overflow else { throw UtilityError.invalid("Logical byte total exceeds the supported range.") }
            total = next
        }
        return total
    }

    /// RFC 4180 CSV with unchanged absolute POSIX paths. The leading slash remains present,
    /// so a formula-like basename is still a path value; no apostrophe is prepended to the path.
    public static func logicalSizeCSV(_ files: [ScannedFile]) throws -> Data {
        let rows = try files.map { file -> String in
            let path = file.url.path
            guard file.url.isFileURL, path.hasPrefix("/"), file.bytes >= 0 else {
                throw UtilityError.invalid("CSV export requires absolute file paths and valid logical sizes.")
            }
            return "\(csvField(path)),\(file.bytes)"
        }
        let content = ( ["path,logical_bytes"] + rows ).joined(separator: "\r\n") + "\r\n"
        return Data(content.utf8)
    }

    private static func csvField(_ value: String) -> String {
        "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    private static func isImageData(at url: URL) -> Bool {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, [kCGImageSourceShouldCache: false] as CFDictionary) else {
            return false
        }
        return CGImageSourceGetCount(source) > 0
    }

    public static func exactImageDuplicates(in root: URL, hashingBudget: Int64 = 4 * 1024 * 1024 * 1024) throws -> [DuplicateGroup] {
        try LocalFiles.withAccess(to: root) { root in
            let images = try scan(root).filter { isImageData(at: $0.url) }
            let buckets = Dictionary(grouping: images, by: \.bytes).values.filter { $0.count > 1 }
            var matches: [String: [ScannedFile]] = [:]
            var bytesRead: Int64 = 0
            for bucket in buckets {
                for file in bucket {
                    try Task.checkCancellation()
                    guard file.bytes <= 256 * 1024 * 1024 else {
                        throw UtilityError.invalid("A candidate image exceeds 256 MiB. Narrow the selected folder.")
                    }
                    bytesRead += file.bytes
                    guard bytesRead <= hashingBudget else {
                        throw UtilityError.invalid("Hashing budget exceeded 4 GiB. Choose a smaller folder.")
                    }
                    let handle = try FileHandle(forReadingFrom: file.url)
                    defer { try? handle.close() }
                    var hash = SHA256()
                    var measured: Int64 = 0
                    while let chunk = try handle.read(upToCount: 1024 * 1024), !chunk.isEmpty {
                        try Task.checkCancellation()
                        measured += Int64(chunk.count)
                        guard measured <= file.bytes else {
                            throw UtilityError.invalid("A file changed during scanning. Try again.")
                        }
                        hash.update(data: chunk)
                    }
                    guard measured == file.bytes else { throw UtilityError.invalid("A file changed during scanning. Try again.") }
                    let digest = hash.finalize().map { String(format: "%02x", $0) }.joined()
                    matches[digest, default: []].append(file)
                }
            }
            return matches.filter { $0.value.count > 1 }.map {
                DuplicateGroup(id: $0.key, files: $0.value.sorted { $0.url.path < $1.url.path })
            }.sorted { $0.duplicateBytes > $1.duplicateBytes }
        }
    }
}
