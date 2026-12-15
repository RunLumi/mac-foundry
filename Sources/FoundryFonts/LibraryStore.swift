import Foundation

/// A folder or file the user added. The bookmark keeps sandbox access across launches.
public struct LibrarySource: Codable, Sendable, Hashable, Identifiable {
    public let id: UUID
    public var path: String
    public var bookmark: Data

    public init(id: UUID = UUID(), path: String, bookmark: Data) {
        self.id = id
        self.path = path
        self.bookmark = bookmark
    }
}

/// Everything Typecase persists. Font files and licence documents are referenced, never copied.
public struct FontLibrary: Codable, Sendable, Equatable {
    public static let currentSchema = 1
    public var schemaVersion: Int
    public var sources: [LibrarySource]
    public var faces: [FontFace]
    public var issues: [ScanIssue]
    public var projects: [FontProject]
    public var licences: [LicenceRecord]

    public init(sources: [LibrarySource] = [], faces: [FontFace] = [], issues: [ScanIssue] = [],
                projects: [FontProject] = [], licences: [LicenceRecord] = []) {
        self.schemaVersion = Self.currentSchema
        self.sources = sources
        self.faces = faces
        self.issues = issues
        self.projects = projects
        self.licences = licences
    }

    /// Replaces everything previously found under `roots` with a fresh scan's results. When the scan
    /// was cancelled, faces from files it did not reach are kept rather than silently dropped.
    public func merging(_ report: ScanReport, roots: [URL]) -> FontLibrary {
        let prefixes = roots.map { FilePaths.canonical($0) }
        func under(_ path: String) -> Bool {
            prefixes.contains { path == $0 || path.hasPrefix($0.hasSuffix("/") ? $0 : $0 + "/") }
        }
        let rescanned = Set(report.faces.map(\.filePath)).union(report.issues.map(\.filePath))
        var copy = self
        let keep: (String) -> Bool = { path in
            !under(path) || (report.cancelled && !rescanned.contains(path))
        }
        copy.faces = faces.filter { keep($0.filePath) } + report.faces
        copy.faces.sort(by: FontOrdering.libraryOrder)
        copy.issues = issues.filter { keep($0.filePath) } + report.issues
        return copy
    }
}

public enum LibraryStoreError: Error, LocalizedError, Equatable {
    case newerSchema(Int)
    public var errorDescription: String? {
        switch self {
        case .newerSchema(let version):
            "This library was saved by a newer version of Typecase (format \(version)). It was not changed."
        }
    }
}

public enum LibraryStore {
    /// Loads the library, or an empty one when no file exists yet.
    public static func load(from url: URL) throws -> FontLibrary {
        guard FileManager.default.fileExists(atPath: url.path) else { return FontLibrary() }
        let data = try Data(contentsOf: url)
        let library = try decoder.decode(FontLibrary.self, from: data)
        guard library.schemaVersion <= FontLibrary.currentSchema else { throw LibraryStoreError.newerSchema(library.schemaVersion) }
        return library
    }

    /// Writes atomically: a crash mid-save leaves the previous file intact.
    public static func save(_ library: FontLibrary, to url: URL) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try encoder.encode(library).write(to: url, options: [.atomic])
    }

    static var encoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    static var decoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}

// MARK: - Bookmarks

public struct ResolvedBookmark: Sendable, Equatable {
    public let url: URL
    public let isStale: Bool
}

/// Isolates bookmark creation so tests can use plain bookmarks while the sandboxed app uses
/// security-scoped ones.
public protocol BookmarkCoding: Sendable {
    func makeBookmark(for url: URL) throws -> Data
    func resolve(_ data: Data) throws -> ResolvedBookmark
}

public struct SecurityScopedBookmarks: BookmarkCoding {
    public init() {}
    public func makeBookmark(for url: URL) throws -> Data {
        try url.bookmarkData(options: [.withSecurityScope], includingResourceValuesForKeys: nil, relativeTo: nil)
    }
    public func resolve(_ data: Data) throws -> ResolvedBookmark {
        var stale = false
        let url = try URL(resolvingBookmarkData: data, options: [.withSecurityScope], relativeTo: nil, bookmarkDataIsStale: &stale)
        return ResolvedBookmark(url: url, isStale: stale)
    }
}

public struct PlainBookmarks: BookmarkCoding {
    public init() {}
    public func makeBookmark(for url: URL) throws -> Data {
        try url.bookmarkData(options: [], includingResourceValuesForKeys: nil, relativeTo: nil)
    }
    public func resolve(_ data: Data) throws -> ResolvedBookmark {
        var stale = false
        let url = try URL(resolvingBookmarkData: data, options: [], relativeTo: nil, bookmarkDataIsStale: &stale)
        return ResolvedBookmark(url: url, isStale: stale)
    }
}

public struct SourceResolution: Sendable, Equatable {
    public enum State: Sendable, Equatable {
        case available
        /// The bookmark was stale and has been re-created; save the updated source.
        case refreshed
        case unavailable(String)
    }
    public let source: LibrarySource
    public let url: URL?
    public let state: State
}

public enum SourceAccess {
    /// Resolves each saved source. Stale bookmarks are re-created (inside a security scope when
    /// one is granted); failures are reported per source, never thrown for the whole library.
    public static func resolve(_ sources: [LibrarySource], using coder: any BookmarkCoding) -> [SourceResolution] {
        sources.map { source in
            do {
                let resolved = try coder.resolve(source.bookmark)
                guard resolved.isStale else {
                    return SourceResolution(source: source, url: resolved.url, state: .available)
                }
                let granted = resolved.url.startAccessingSecurityScopedResource()
                defer { if granted { resolved.url.stopAccessingSecurityScopedResource() } }
                let fresh = try coder.makeBookmark(for: resolved.url)
                let updated = LibrarySource(id: source.id, path: resolved.url.path, bookmark: fresh)
                return SourceResolution(source: updated, url: resolved.url, state: .refreshed)
            } catch {
                return SourceResolution(source: source, url: nil,
                                        state: .unavailable("Cannot reach \(source.path). Add it again. (\(error.localizedDescription))"))
            }
        }
    }
}
