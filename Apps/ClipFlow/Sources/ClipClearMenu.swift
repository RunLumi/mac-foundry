import SwiftUI

/// Clear controls shared by the main window and the menu-bar index.
/// Two plain buttons rather than a pop-up menu, so each action is reachable
/// and described for VoiceOver without opening a menu first.
/// "Clear All" asks for confirmation only when pinned items would be lost.
struct ClipClearMenu: View {
    @ObservedObject var history: ClipHistory
    @State private var confirmClearAll = false

    var body: some View {
        HStack(spacing: 6) {
            Button("Clear Unpinned") { history.clearUnpinned() }
                .disabled(history.unpinnedCount == 0)
                .help("Clear unpinned items or all items")
                .accessibilityIdentifier("clip.clearUnpinned")
            Button("Clear All…", role: .destructive) {
                if history.pinnedCount > 0 {
                    confirmClearAll = true
                } else {
                    history.clearHistory()
                }
            }
            .disabled(history.clips.isEmpty)
            .help("Clear history")
            .accessibilityIdentifier("clip.clearAll")
        }
        .fixedSize()
        .confirmationDialog(
            ClipCount.clearAllConfirmation(pinned: history.pinnedCount),
            isPresented: $confirmClearAll,
            titleVisibility: .visible
        ) {
            Button("Clear All", role: .destructive) { history.clearHistory() }
            Button("Cancel", role: .cancel) {}
        }
    }
}
