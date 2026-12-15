import AppKit
import FoundryCompare

/// Position and spoken wording for stepping through changes, shared by the status line and galley.
enum ChangeNavigation {
    /// "Change 3 of 12" for the selected change, or nil when nothing is selected or found.
    static func position(selected: Int?, in result: CompareResult?) -> String? {
        guard let selected, let changes = result?.changes, !changes.isEmpty,
              let index = changes.firstIndex(where: { $0.id == selected }) else { return nil }
        return "Change \(index + 1) of \(changes.count)"
    }

    /// The sentence VoiceOver speaks when a change is selected.
    static func announcement(for id: Int, in result: CompareResult) -> String? {
        guard let change = result.changes.first(where: { $0.id == id }) else { return nil }
        let location = change.locationLabel.isEmpty ? "" : ", \(change.locationLabel)"
        return "Change \(id) of \(result.changes.count), \(change.kind.label)\(location)"
    }

    /// The sentence spoken when a comparison finishes.
    static func finished(_ result: CompareResult) -> String {
        result.isIdentical
            ? "Comparison finished. No differences were found in the compared text."
            : "Comparison finished. \(result.summary.countsLabel)"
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
