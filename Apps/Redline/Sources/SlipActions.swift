import AppKit
import Foundation
import FoundryCore

/// What a slip's shortcut menu offers. Nothing here changes the file.
enum SlipAction: CaseIterable, Sendable {
    case showInFinder, open, remove

    /// Menu and VoiceOver title for the action.
    var title: String {
        switch self {
        case .showInFinder: String(localized: "Show in Finder")
        case .open: String(localized: "Open in Default App")
        case .remove: String(localized: "Remove File")
        }
    }

    /// SF Symbol shown beside the title in the menu.
    var systemImage: String {
        switch self {
        case .showInFinder: "folder"
        case .open: "arrow.up.forward.app"
        case .remove: "xmark.circle"
        }
    }
}

/// Decides which slip actions are offered and enabled, and performs the ones that only touch the file's location or opening.
enum SlipActions {
    /// Actions offered for a slip: none when empty; all three when filled. `enabled` is false while busy.
    static func available(hasFile: Bool) -> [SlipAction] {
        hasFile ? SlipAction.allCases : []
    }

    /// Whether an action can run now. Removing is blocked only while a job is running; revealing or opening
    /// also needs the file to exist on disk.
    static func isEnabled(_ action: SlipAction, busy: Bool, fileExists: Bool) -> Bool {
        switch action {
        case .remove: !busy
        case .showInFinder, .open: !busy && fileExists
        }
    }

    /// Runs Show in Finder or Open in Default App. `remove` belongs to the caller, so it does nothing here.
    @MainActor
    static func perform(_ action: SlipAction, url: URL, workspace: NSWorkspace = .shared) {
        // Holds the sandbox access a picked file carries while handing it to Finder or Launch Services.
        LocalFiles.withAccess(to: url) { file in
            switch action {
            case .showInFinder: workspace.activateFileViewerSelecting([file])
            case .open: workspace.open(file)
            case .remove: break
            }
        }
    }
}
