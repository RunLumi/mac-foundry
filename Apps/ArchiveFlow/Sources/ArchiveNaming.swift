import Foundation

/// Proposes a name for the Save panel, the way Finder's Compress does: one file keeps its own name,
/// files from one folder take that folder's name, and anything else is "Archive.zip".
enum ArchiveNaming {
    static let fallback = "Archive.zip"

    /// The suggested ZIP file name for a list of files. Pure: it reads only the URLs' paths.
    static func suggestedName(for files: [URL]) -> String {
        guard let first = files.first else { return fallback }
        if files.count == 1 {
            return zipName(stem: first.deletingPathExtension().lastPathComponent)
        }
        let folders = Set(files.map { $0.standardizedFileURL.deletingLastPathComponent() })
        guard folders.count == 1, let folder = folders.first else { return fallback }
        return zipName(stem: folder.lastPathComponent)
    }

    /// Trims the stem and falls back whenever it cannot be a safe, readable file name. A root folder
    /// ("/") has a path component that contains a slash, so it is refused by the same check.
    private static func zipName(stem raw: String) -> String {
        let stem = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !stem.isEmpty, !stem.hasPrefix("."), !stem.contains("/"), !stem.contains(":") else {
            return fallback
        }
        return stem + ".zip"
    }
}
