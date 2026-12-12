import Foundation

public enum LocalFiles {
    /// Scope lasts for the synchronous operation only; never return a lazy reader.
    public static func withAccess<T>(to url: URL, _ operation: (URL) throws -> T) rethrows -> T {
        let granted = url.startAccessingSecurityScopedResource()
        defer { if granted { url.stopAccessingSecurityScopedResource() } }
        return try operation(url)
    }

    /// Publish a new file without replacing an existing destination.
    ///
    /// The data is staged, then moved into place, so a reader never sees a half-written file and an
    /// existing file is never replaced (`moveItem` refuses an existing destination).
    ///
    /// A sandboxed app's Save panel grants access to the chosen file only, not to its folder, so the
    /// stage goes in the system's item-replacement directory for that volume. Only when the system has
    /// none (some external or network volumes) does it fall back to a hidden sibling, which works where
    /// the whole folder was granted (a chosen output folder).
    public static func exportNew(_ data: Data, to destination: URL) throws {
        try publishNew(at: destination) { stage in try data.write(to: stage, options: [.withoutOverwriting]) }
    }

    /// Publish a copy of a finished file (a video export, say) the same way as `exportNew`.
    public static func exportNew(copying source: URL, to destination: URL) throws {
        try publishNew(at: destination) { stage in try FileManager.default.copyItem(at: source, to: stage) }
    }

    private static func publishNew(at destination: URL, write: (URL) throws -> Void) throws {
        try withAccess(to: destination) { url in
            let fileManager = FileManager.default
            let name = ".foundry-" + UUID().uuidString + (url.pathExtension.isEmpty ? "" : "." + url.pathExtension)
            let replacementFolder = try? fileManager.url(for: .itemReplacementDirectory, in: .userDomainMask,
                                                         appropriateFor: url, create: true)
            let stage = (replacementFolder ?? url.deletingLastPathComponent()).appendingPathComponent(name)
            defer {
                try? fileManager.removeItem(at: stage)
                if let replacementFolder { try? fileManager.removeItem(at: replacementFolder) }
            }
            try write(stage)
            try fileManager.moveItem(at: stage, to: url)
        }
    }
}

public struct JobProgress: Sendable, Equatable {
    public let completed: Int
    public let total: Int
    public init(completed: Int, total: Int) {
        self.total = max(0, total)
        self.completed = min(max(0, completed), self.total)
    }
    public var fraction: Double { total == 0 ? 0 : Double(completed) / Double(total) }
}
