import Foundation

/// A duplicate group after some files were removed from it.
struct PrunedGroup<File: Sendable>: Identifiable, Sendable {
    let id: String
    let files: [File]
}

/// Keeps duplicate groups consistent after files are removed from disk.
enum GroupPruning {
    /// Removes files whose URL is in `removed`; drops groups left with fewer than two files; preserves group and
    /// file order. A group that lost no files is returned unchanged, even if it already had fewer than two.
    static func remaining<File: Sendable>(
        _ groups: [(id: String, files: [File])],
        url: (File) -> URL,
        removing removed: Set<URL>
    ) -> [PrunedGroup<File>] {
        groups.compactMap { group in
            let kept = group.files.filter { !removed.contains(url($0)) }
            if kept.count == group.files.count {
                return PrunedGroup(id: group.id, files: group.files)
            }
            guard kept.count >= 2 else { return nil }
            return PrunedGroup(id: group.id, files: kept)
        }
    }
}
