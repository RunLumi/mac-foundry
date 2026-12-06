import Foundation

public enum LocalFiles {
    /// Scope lasts for the synchronous operation only; never return a lazy reader.
    public static func withAccess<T>(to url: URL, _ operation: (URL) throws -> T) rethrows -> T {
        let granted = url.startAccessingSecurityScopedResource()
        defer { if granted { url.stopAccessingSecurityScopedResource() } }
        return try operation(url)
    }

    /// Publish a new file without replacing an existing destination.
    public static func exportNew(_ data: Data, to destination: URL) throws {
        try withAccess(to: destination) { url in
            let stage = url.deletingLastPathComponent().appendingPathComponent(".foundry-" + UUID().uuidString)
            defer { try? FileManager.default.removeItem(at: stage) }
            try data.write(to: stage, options: [.withoutOverwriting])
            try FileManager.default.moveItem(at: stage, to: url)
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
