import SwiftUI
import FoundryUI

/// Chooses the one empty-state message that matches what the user can do next. Pure: no UI state is read here.
enum ClipEmptyState: Equatable {
    /// No clips at all, and capture is off.
    case captureOff
    /// No clips at all, and capture is on.
    case waitingForCopies
    /// Clips exist, but the search text or Pinned only filter hides every one.
    case noMatches
    /// Visible clips exist and none is selected (main window only).
    case nothingSelected

    enum Action: Equatable {
        case startCapture
        case clearFilters
    }

    /// The state for these inputs, or nil when a clip is selected and there is nothing to explain.
    static func resolve(clipCount: Int, visibleCount: Int, isCapturing: Bool, hasSelection: Bool) -> ClipEmptyState? {
        if clipCount == 0 {
            return isCapturing ? .waitingForCopies : .captureOff
        }
        if visibleCount == 0 {
            return .noMatches
        }
        return hasSelection ? nil : .nothingSelected
    }

    var title: String {
        switch self {
        case .captureOff:
            return String(localized: "Capture is off")
        case .waitingForCopies:
            return String(localized: "Waiting for copies")
        case .noMatches:
            return String(localized: "No matching copies")
        case .nothingSelected:
            return String(localized: "Select a recent copy")
        }
    }

    var systemImage: String {
        switch self {
        case .captureOff, .nothingSelected:
            return "clipboard"
        case .waitingForCopies:
            return "record.circle"
        case .noMatches:
            return "magnifyingglass"
        }
    }

    var detail: String {
        switch self {
        case .captureOff:
            return String(localized: "Turn capture on, then copy text in any app. ClipFlow keeps new copies for 15 minutes.")
        case .waitingForCopies:
            return String(localized: "Copy plain text in any app to add it here.")
        case .noMatches:
            return String(localized: "No item matches the search or the Pinned only filter.")
        case .nothingSelected:
            return String(localized: "Press Return to copy the selected item back, or ⌘1 to ⌘9 for the first nine.")
        }
    }

    var action: Action? {
        switch self {
        case .captureOff:
            return .startCapture
        case .noMatches:
            return .clearFilters
        case .waitingForCopies, .nothingSelected:
            return nil
        }
    }

    var actionTitle: String? {
        switch self {
        case .captureOff:
            return String(localized: "Start Capture")
        case .noMatches:
            return String(localized: "Clear Search and Filter")
        case .waitingForCopies, .nothingSelected:
            return nil
        }
    }
}

/// The empty state with its single next action, shared by the main window and the menu-bar index.
struct ClipEmptyStateView: View {
    let state: ClipEmptyState
    let history: ClipHistory

    var body: some View {
        VStack(spacing: 12) {
            WorkspaceEmptyState(state.title, systemImage: state.systemImage, detail: state.detail)
            if let action = state.action, let actionTitle = state.actionTitle {
                Button(actionTitle) { perform(action) }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("clip.emptyAction")
            }
        }
    }

    private func perform(_ action: ClipEmptyState.Action) {
        switch action {
        case .startCapture:
            history.startCapture()
        case .clearFilters:
            history.clearFilters()
        }
    }
}
