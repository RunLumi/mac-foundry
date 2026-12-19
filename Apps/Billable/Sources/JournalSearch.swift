import Foundation
import FoundryInvoice

/// Find-in-journal matching. Pure, so the rules can be tested without a view.
enum JournalSearch {
    /// True when every whitespace-separated term of `query` is found, ignoring case and diacritics,
    /// in at least one of the entry's description, project, day text or ISO date.
    /// An empty or whitespace-only query matches every entry.
    static func matches(_ entry: TimeEntry, query: String) -> Bool {
        let terms = query.split(whereSeparator: \.isWhitespace)
        guard !terms.isEmpty else { return true }
        let fields = [entry.description, entry.project, Ledger.day(entry.date), entry.date.iso]
        return terms.allSatisfy { term in
            fields.contains { field in
                field.range(of: term, options: [.caseInsensitive, .diacriticInsensitive]) != nil
            }
        }
    }
}
