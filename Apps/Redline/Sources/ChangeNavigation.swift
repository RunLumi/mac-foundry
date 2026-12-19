import AppKit
import FoundryCompare

/// Position and spoken wording for stepping through changes, shared by the status line and galley.
enum ChangeNavigation {
    /// "Change 3 of 12" for the selected change, or nil when nothing is selected or found.
    static func position(selected: Int?, in result: CompareResult?) -> String? {
        guard let selected, let changes = result?.changes, !changes.isEmpty,
              let index = changes.firstIndex(where: { $0.id == selected }) else { return nil }
        return String(localized: "Change \(index + 1) of \(changes.count)")
    }

    /// Position under a filter: "Change 7 · 2 of 5 shown", where 7 is the change number. Unfiltered, same as above.
    static func position(selected: Int?, in result: CompareResult?, filter: ChangeFilter) -> String? {
        position(selected: selected, in: result, filter: filter, query: "")
    }

    /// Position under a filter and a search query, counted over the changes both keep. A blank query is no search.
    static func position(selected: Int?, in result: CompareResult?, filter: ChangeFilter, query: String) -> String? {
        let searching = !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        guard filter != .all || searching else { return position(selected: selected, in: result) }
        guard let selected, let changes = result?.changes else { return nil }
        let visible = filter.apply(to: changes, query: query)
        guard let index = visible.firstIndex(where: { $0.id == selected }) else { return nil }
        return String(localized: "Change \(selected) · \(index + 1) of \(visible.count) shown")
    }

    /// The sentence VoiceOver speaks when a change is selected.
    static func announcement(for id: Int, in result: CompareResult) -> String? {
        guard let change = result.changes.first(where: { $0.id == id }) else { return nil }
        let count = result.changes.count
        let kind = RedlineText.kind(change.kind)
        let location = RedlineText.location(change)
        guard !location.isEmpty else {
            return String(localized: "Change \(id) of \(count), \(kind)")
        }
        return String(localized: "Change \(id) of \(count), \(kind), \(location)")
    }

    /// The sentence spoken when a comparison finishes.
    static func finished(_ result: CompareResult) -> String {
        result.isIdentical
            ? String(localized: "Comparison finished. No differences were found in the compared text.")
            : String(localized: "Comparison finished. \(RedlineText.counts(result.summary))")
    }

    /// Posts a medium-priority VoiceOver announcement; does nothing without a main window.
    @MainActor
    static func announce(_ text: String) {
        guard let window = NSApp?.mainWindow else { return }
        NSAccessibility.post(
            element: window,
            notification: .announcementRequested,
            userInfo: [
                .announcement: text,
                .priority: NSAccessibilityPriorityLevel.medium.rawValue,
            ]
        )
    }
}
