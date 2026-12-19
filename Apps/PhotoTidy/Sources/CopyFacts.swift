import Foundation
import FoundryCore

/// Creation and modification dates for one copy of a file. Either may be missing.
struct CopyDates: Equatable, Sendable {
    let created: Date?
    let modified: Date?

    /// created, else modified
    var effective: Date? { created ?? modified }
}

/// Copy facts from file metadata only. Never reads file contents.
enum CopyFacts {
    /// URL of the copy with the earliest effective date. Nil when fewer than two URLs have an effective date,
    /// or when the earliest date is shared by more than one URL (a tie).
    static func oldest(_ dates: [URL: CopyDates]) -> URL? {
        let dated: [(url: URL, date: Date)] = dates.compactMap { entry in
            entry.value.effective.map { (url: entry.key, date: $0) }
        }
        guard dated.count >= 2, let earliest = dated.map(\.date).min() else { return nil }
        let matches = dated.filter { $0.date == earliest }
        guard matches.count == 1 else { return nil }
        return matches[0].url
    }

    /// Reads creationDate and contentModificationDate via URL.resourceValues. Missing values become nil; never throws.
    static func dates(of url: URL) -> CopyDates {
        let values = try? url.resourceValues(forKeys: [.creationDateKey, .contentModificationDateKey])
        return CopyDates(created: values?.creationDate, modified: values?.contentModificationDate)
    }

    /// Dates for every URL, keyed by URL. When `accessRoot` is set, each read runs inside a security-scoped
    /// grant to that folder so sandboxed reads of files inside it succeed.
    static func dates(of urls: [URL], accessRoot: URL?) -> [URL: CopyDates] {
        var result: [URL: CopyDates] = [:]
        for url in urls {
            if let accessRoot {
                result[url] = LocalFiles.withAccess(to: accessRoot) { _ in dates(of: url) }
            } else {
                result[url] = dates(of: url)
            }
        }
        return result
    }

    /// "Created 12 Mar 2024" or "Modified 12 Mar 2024" (Date.formatted(date: .abbreviated, time: .omitted)); nil when neither date exists.
    static func caption(_ dates: CopyDates) -> String? {
        if let created = dates.created {
            let text = created.formatted(date: .abbreviated, time: .omitted)
            return String(localized: "Created \(text)")
        }
        if let modified = dates.modified {
            let text = modified.formatted(date: .abbreviated, time: .omitted)
            return String(localized: "Modified \(text)")
        }
        return nil
    }
}
