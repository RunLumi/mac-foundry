import SwiftUI

/// Clear menu shared by the main window and the menu-bar index.
/// "Clear All" asks for confirmation only when pinned items would be lost.
struct ClipClearMenu: View {
    @ObservedObject var history: ClipHistory
    @State private var confirmClearAll = false

    var body: some View {
        Menu("Clear") {
            Button("Clear Unpinned") { history.clearUnpinned() }
                .disabled(history.unpinnedCount == 0)
            Button("Clear All…", role: .destructive) {
                if history.pinnedCount > 0 {
                    confirmClearAll = true
                } else {
                    history.clearHistory()
                }
            }
            .disabled(history.clips.isEmpty)
        }
        .fixedSize()
        // The audit found the pop-up button without a description; name it explicitly.
        .accessibilityLabel("Clear history")
        .help("Clear unpinned items or all items")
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
