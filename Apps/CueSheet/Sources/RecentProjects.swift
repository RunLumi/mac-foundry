import Foundation
import Observation

/// The most recently used project files, newest first. A pure value: every change returns a new value.
/// Entries are keyed by standardized file path, so one file is listed once however it was reached.
struct RecentProjects: Equatable, Sendable {
    static let limit = 10

    /// Newest first. Never holds two entries for the same file, and never more than `limit`.
    let urls: [URL]

    init(urls: [URL] = []) {
        var seen = Set<String>()
        var kept: [URL] = []
        for url in urls {
            guard seen.insert(Self.key(for: url)).inserted else { continue }
            kept.append(url)
            if kept.count == Self.limit { break }
        }
        self.urls = kept
    }

    /// The identity of a project file in this list.
    static func key(for url: URL) -> String {
        url.standardizedFileURL.path
    }

    /// Returns a list with `url` first. An earlier entry for the same file is replaced, not repeated.
    func noting(_ url: URL) -> RecentProjects {
        RecentProjects(urls: [url] + urls)
    }

    /// Returns a list without `url`. Does nothing when the file is not listed.
    func removing(_ url: URL) -> RecentProjects {
        let key = Self.key(for: url)
        return RecentProjects(urls: urls.filter { Self.key(for: $0) != key })
    }

    /// Returns an empty list.
    func clearing() -> RecentProjects {
        RecentProjects()
    }
}

/// Keeps the recent-projects list across launches. UserDefaults holds only security-scoped bookmark data
/// for each project file, never file contents. Entries whose bookmark no longer resolves, or whose file is gone, are skipped.
@MainActor
@Observable
final class RecentProjectsStore {
    static let defaultsKey = "recentProjectBookmarks"

    private(set) var projects: RecentProjects
    /// Bookmark data keyed by `RecentProjects.key(for:)`. Holds exactly one entry per listed project.
    private var bookmarks: [String: Data]
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let stored = defaults.array(forKey: Self.defaultsKey)?.compactMap { $0 as? Data } ?? []
        let restored = Self.restore(stored)
        projects = restored.projects
        bookmarks = restored.bookmarks
    }

    /// Records a project file that was just opened or saved. A file that cannot be bookmarked is not recorded.
    func note(_ url: URL) {
        let scoped = url.startAccessingSecurityScopedResource()
        defer {
            if scoped { url.stopAccessingSecurityScopedResource() }
        }
        guard let data = Self.bookmarkData(for: url) else { return }
        bookmarks[RecentProjects.key(for: url)] = data
        projects = projects.noting(url)
        prune()
        persist()
    }

    /// Drops one file from the list, for example after it failed to open because it is gone.
    func remove(_ url: URL) {
        projects = projects.removing(url)
        bookmarks[RecentProjects.key(for: url)] = nil
        persist()
    }

    /// Empties the list and forgets every bookmark.
    func clear() {
        projects = projects.clearing()
        bookmarks = [:]
        persist()
    }

    // MARK: - Private

    private struct Restored {
        let projects: RecentProjects
        let bookmarks: [String: Data]
    }

    private func prune() {
        let listed = Set(projects.urls.map(RecentProjects.key(for:)))
        bookmarks = bookmarks.filter { listed.contains($0.key) }
    }

    private func persist() {
        let data = projects.urls.compactMap { bookmarks[RecentProjects.key(for: $0)] }
        defaults.set(data, forKey: Self.defaultsKey)
    }

    /// Resolves stored bookmarks in their saved order. Unreadable or missing entries are skipped.
    private static func restore(_ stored: [Data]) -> Restored {
        var urls: [URL] = []
        var bookmarks: [String: Data] = [:]
        for data in stored {
            guard let entry = resolve(data) else { continue }
            let key = RecentProjects.key(for: entry.url)
            guard bookmarks[key] == nil else { continue }
            urls.append(entry.url)
            bookmarks[key] = entry.bookmark
        }
        let projects = RecentProjects(urls: urls)
        let listed = Set(projects.urls.map(RecentProjects.key(for:)))
        return Restored(projects: projects, bookmarks: bookmarks.filter { listed.contains($0.key) })
    }

    /// Resolves one bookmark to a file that still exists. A stale bookmark that still resolves is replaced with a fresh one.
    private static func resolve(_ data: Data) -> (url: URL, bookmark: Data)? {
        var stale = false
        guard let url = try? URL(
            resolvingBookmarkData: data,
            options: .withSecurityScope,
            relativeTo: nil,
            bookmarkDataIsStale: &stale
        ) else { return nil }
        let scoped = url.startAccessingSecurityScopedResource()
        defer {
            if scoped { url.stopAccessingSecurityScopedResource() }
        }
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        guard stale else { return (url, data) }
        return (url, bookmarkData(for: url) ?? data)
    }

    private static func bookmarkData(for url: URL) -> Data? {
        try? url.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
    }
}
