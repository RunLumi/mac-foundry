import Foundation

enum FindingLocator {
    /// Maps a finding's file label back to a file URL within the current selection, or nil.
    /// Pure: never touches the file system.
    static func url(for label: String, in selection: [URL]) -> URL? {
        for root in selection {
            let name = root.lastPathComponent
            if label == name {
                if root.pathExtension.lowercased() == "pdf" { return root }
                continue
            }
            let prefix = name + "/"
            guard label.hasPrefix(prefix) else { continue }
            let remainder = String(label.dropFirst(prefix.count))
            guard let relative = safeRelativePath(remainder) else { continue }
            return root.appendingPathComponent(relative)
        }
        return nil
    }

    /// Rejects empty, absolute, trailing-slash, or traversal components.
    private static func safeRelativePath(_ path: String) -> String? {
        guard !path.isEmpty, !path.hasPrefix("/") else { return nil }
        let components = path.split(separator: "/", omittingEmptySubsequences: false)
        guard !components.contains(where: { $0.isEmpty || $0 == "." || $0 == ".." }) else { return nil }
        return path
    }
}
