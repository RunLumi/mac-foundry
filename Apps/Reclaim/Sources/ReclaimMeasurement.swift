import Foundation
import FoundryCore

struct ReclaimFileMeasurement: Sendable, Identifiable {
    let scanned: ScannedFile
    let allocatedBytes: Int64?
    let mayShareFileContent: Bool?
    let isSparse: Bool?
    /// Content modification date, or nil when the file system does not report one.
    let modified: Date?

    var id: URL { scanned.url }
    var url: URL { scanned.url }
    var logicalBytes: Int64 { scanned.bytes }
}

enum ReclaimMeasurement {
    private static let resourceKeys: Set<URLResourceKey> = [
        .fileSizeKey,
        .fileAllocatedSizeKey,
        .isRegularFileKey,
        .isSymbolicLinkKey,
        .mayShareFileContentKey,
        .isSparseKey,
        .contentModificationDateKey
    ]

    /// Measures file-system allocation while the selected folder's security scope is open.
    /// Allocation metadata can be unavailable and is never treated as recoverable space.
    static func scan(_ root: URL, maximumEntries: Int = 20_000) throws -> [ReclaimFileMeasurement] {
        try LocalFiles.withAccess(to: root) { scopedRoot in
            let scanned = try UtilityFiles.scan(scopedRoot, maximumEntries: maximumEntries)
            var result: [ReclaimFileMeasurement] = []
            result.reserveCapacity(scanned.count)
            for file in scanned {
                try Task.checkCancellation()
                result.append(try measure(file))
            }
            return result
        }
    }

    static func measure(_ file: ScannedFile) throws -> ReclaimFileMeasurement {
        try Task.checkCancellation()
        var url = file.url
        for key in resourceKeys { url.removeCachedResourceValue(forKey: key) }
        let values = try url.resourceValues(forKeys: resourceKeys)
        guard values.isRegularFile == true,
              values.isSymbolicLink != true,
              let currentLogicalSize = values.fileSize,
              currentLogicalSize >= 0,
              Int64(currentLogicalSize) == file.bytes else {
            throw UtilityError.invalid("A file changed during size measurement. Scan the folder again.")
        }

        let allocatedBytes = values.fileAllocatedSize.map(Int64.init)
        guard allocatedBytes.map({ $0 >= 0 }) ?? true else {
            throw UtilityError.invalid("A file reported an invalid allocated size. Scan the folder again.")
        }

        return ReclaimFileMeasurement(
            scanned: file,
            allocatedBytes: allocatedBytes,
            mayShareFileContent: values.mayShareFileContent,
            isSparse: values.isSparse,
            modified: values.contentModificationDate
        )
    }

    /// Applies every visible filter. `folderKey` needs `root` to name the folder of each file; without
    /// a root it matches nothing. A non-nil `untouchedSince` keeps files modified at or before that date
    /// and hides files with no modification date.
    static func filtered(
        _ files: [ReclaimFileMeasurement],
        nameQuery: String = "",
        typeCategory: String? = nil,
        minimumLogicalBytes: Int64 = 0,
        folderKey: String? = nil,
        root: URL? = nil,
        untouchedSince: Date? = nil
    ) -> [ReclaimFileMeasurement] {
        let minimum = max(0, minimumLogicalBytes)
        let category = typeCategory?.lowercased()
        return files.filter { file in
            (nameQuery.isEmpty || file.url.lastPathComponent.localizedCaseInsensitiveContains(nameQuery))
                && (category == nil || UtilityFiles.typeCategory(for: file.scanned) == category)
                && file.logicalBytes >= minimum
                && isInFolder(file, folderKey: folderKey, root: root)
                && isUntouched(file, since: untouchedSince)
        }
    }

    private static func isInFolder(_ file: ReclaimFileMeasurement, folderKey: String?, root: URL?) -> Bool {
        guard let folderKey else { return true }
        guard let root else { return false }
        return ReclaimFolders.key(for: file, root: root) == folderKey
    }

    private static func isUntouched(_ file: ReclaimFileMeasurement, since cutoff: Date?) -> Bool {
        guard let cutoff else { return true }
        guard let modified = file.modified else { return false }
        return modified <= cutoff
    }

    /// Cutoff for "untouched for N months". Zero or negative means no filter.
    static func cutoff(monthsAgo: Int, now: Date, calendar: Calendar) -> Date? {
        guard monthsAgo > 0 else { return nil }
        return calendar.date(byAdding: .month, value: -monthsAgo, to: now)
    }

    /// Returns a complete sum of per-file reported allocation, or nil if any value is unavailable
    /// or the sum overflows. This sum can count APFS-cloned blocks more than once.
    static func reportedAllocatedTotal(_ files: [ReclaimFileMeasurement]) -> Int64? {
        var total: Int64 = 0
        for file in files {
            guard let allocated = file.allocatedBytes, allocated >= 0 else { return nil }
            let (next, overflow) = total.addingReportingOverflow(allocated)
            guard !overflow else { return nil }
            total = next
        }
        return total
    }

    /// Export measured values without converting them into a reclaimable-space estimate.
    static func allocationCSV(_ files: [ReclaimFileMeasurement]) throws -> Data {
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withInternetDateTime]
        let rows = try files.map { file -> String in
            let path = file.url.path
            guard file.url.isFileURL, path.hasPrefix("/"), file.logicalBytes >= 0,
                  file.allocatedBytes.map({ $0 >= 0 }) ?? true else {
                throw UtilityError.invalid("CSV export requires absolute file paths and valid measured sizes.")
            }
            let allocated = file.allocatedBytes.map(String.init) ?? ""
            let allocationStatus = file.allocatedBytes == nil ? "unknown" : "reported"
            let shared = file.mayShareFileContent.map { $0 ? "true" : "false" } ?? "unknown"
            let sparse = file.isSparse.map { $0 ? "true" : "false" } ?? "unknown"
            let modified = file.modified.map { dateFormatter.string(from: $0) } ?? ""
            return "\(csvField(path)),\(file.logicalBytes),\(allocated),\(allocationStatus),\(shared),\(sparse),\(modified)"
        }
        let header = "path,logical_bytes,file_allocated_bytes,allocation_status,may_share_file_content,is_sparse,last_modified"
        return Data(([header] + rows).joined(separator: "\r\n").appending("\r\n").utf8)
    }

    private static func csvField(_ value: String) -> String {
        "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}
