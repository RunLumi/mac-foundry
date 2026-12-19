import Foundation

/// Logical bytes for one immediate subfolder of the scanned root, or for files directly in the root.
struct ReclaimFolderShare: Identifiable, Equatable, Sendable {
    /// Display name: the folder name, or the localized "Top level" bucket.
    let name: String
    /// First path component relative to the root; empty for files directly in the root.
    let key: String
    let bytes: Int64
    var id: String { key }
}

enum ReclaimFolders {
    /// Ranks immediate subfolders by summed logical bytes. Files outside `root` are excluded.
    /// Ties sort by key so the order is deterministic.
    static func ranks(_ files: [ReclaimFileMeasurement], root: URL) -> [ReclaimFolderShare] {
        var totals: [String: Int64] = [:]
        for file in files {
            guard let key = key(for: file, root: root) else { continue }
            totals[key, default: 0] += file.logicalBytes
        }
        return totals
            .map { key, bytes in ReclaimFolderShare(name: displayName(for: key), key: key, bytes: bytes) }
            .sorted { left, right in
                left.bytes == right.bytes ? left.key < right.key : left.bytes > right.bytes
            }
    }

    /// The first path component below `root`, `""` for files directly in `root`, or nil when the
    /// file is not inside `root`. Compares path components, so `/a/bc` is never inside `/a/b`.
    static func key(for file: ReclaimFileMeasurement, root: URL) -> String? {
        if let parts = relativeComponents(of: file.url, under: root) {
            return parts.count > 1 ? parts[0] : ""
        }
        // Symbolic-link aliases such as /var and /private/var compare equal once both sides are resolved.
        guard let parts = relativeComponents(
            of: file.url.resolvingSymlinksInPath(),
            under: root.resolvingSymlinksInPath()) else { return nil }
        return parts.count > 1 ? parts[0] : ""
    }

    /// Width of a folder's bar relative to the largest folder: 0...1, and 0 when there is nothing to compare.
    static func barFraction(_ share: ReclaimFolderShare, in ranks: [ReclaimFolderShare]) -> Double {
        guard let largest = ranks.first?.bytes, largest > 0 else { return 0 }
        return min(1, max(0, Double(share.bytes) / Double(largest)))
    }

    static func displayName(for key: String) -> String {
        key.isEmpty ? String(localized: "Top level") : key
    }

    private static func relativeComponents(of file: URL, under root: URL) -> [String]? {
        let rootParts = root.standardizedFileURL.pathComponents
        let fileParts = file.standardizedFileURL.pathComponents
        guard fileParts.count > rootParts.count, fileParts.starts(with: rootParts) else { return nil }
        return Array(fileParts.dropFirst(rootParts.count))
    }
}
