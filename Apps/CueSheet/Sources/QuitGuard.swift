import AppKit

/// Whether quitting can go ahead at once or should first ask the user about unsaved changes.
enum QuitDecision: Equatable {
    case quitNow
    case askToSave
}

enum QuitPolicy {
    /// Asks only when there are unsaved changes that can be saved. An untouched or empty sheet quits immediately.
    static func decision(hasUnsavedChanges: Bool, canSave: Bool) -> QuitDecision {
        hasUnsavedChanges && canSave ? .askToSave : .quitNow
    }
}

/// How a save made before quitting ended.
enum QuitSaveOutcome: Equatable {
    case saved
    case needsLocation
    case failed
}

/// The user's answer to "Save changes before quitting?".
enum QuitChoice: Equatable {
    case save
    case dontSave
    case cancel
}

/// What the app does about quitting. The prompt and the location panel are passed in, so every branch runs in tests.
@MainActor
enum QuitFlow {
    /// - Parameters:
    ///   - ask: shows the save prompt and returns the answer. Called only when there are unsaved changes.
    ///   - chooseLocation: asks where to save a sheet that has never been saved. Nil means the user cancelled.
    static func reply(
        for store: SheetStore?,
        ask: (SheetStore) -> QuitChoice,
        chooseLocation: (SheetStore) -> URL?
    ) -> NSApplication.TerminateReply {
        guard let store else { return .terminateNow }
        guard QuitPolicy.decision(hasUnsavedChanges: store.hasUnsavedChanges, canSave: store.canSave) == .askToSave else {
            return .terminateNow
        }
        switch ask(store) {
        case .save: return save(store, chooseLocation: chooseLocation)
        case .dontSave: return .terminateNow
        case .cancel: return .terminateCancel
        }
    }

    /// Saves to the current file, or to a chosen one. Quitting continues only when the save succeeds.
    private static func save(_ store: SheetStore, chooseLocation: (SheetStore) -> URL?) -> NSApplication.TerminateReply {
        switch store.saveToExistingProject() {
        case .saved:
            return .terminateNow
        case .failed:
            return .terminateCancel
        case .needsLocation:
            guard let url = chooseLocation(store) else { return .terminateCancel }
            do {
                try SheetProjectWriter.write(try store.projectData(), to: url)
                store.markSaved(to: url)
                return .terminateNow
            } catch {
                store.reportSaveFailure()
                return .terminateCancel
            }
        }
    }
}

/// Stops the app from quitting over unsaved changes without asking. The store is weakly held because the app owns it.
@MainActor
final class CueSheetAppDelegate: NSObject, NSApplicationDelegate {
    weak var store: SheetStore?

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        QuitFlow.reply(for: store, ask: Self.askToSave, chooseLocation: Self.chooseLocation)
    }

    /// Save, Don't Save (⌘D) and Cancel (Esc), in the standard Mac order.
    private static func askToSave(_ store: SheetStore) -> QuitChoice {
        let alert = NSAlert()
        alert.messageText = String(localized: "Save changes to “\(store.documentTitle)” before quitting?")
        alert.informativeText = String(localized: "Your changes will be lost if you don’t save them.")
        alert.addButton(withTitle: store.projectURL == nil ? String(localized: "Save…") : String(localized: "Save"))
        alert.addButton(withTitle: String(localized: "Don’t Save"))
        alert.addButton(withTitle: String(localized: "Cancel"))
        alert.buttons[1].keyEquivalent = "d"
        alert.buttons[1].keyEquivalentModifierMask = .command
        alert.buttons[2].keyEquivalent = "\u{1b}"
        switch alert.runModal() {
        case .alertFirstButtonReturn: return .save
        case .alertSecondButtonReturn: return .dontSave
        default: return .cancel
        }
    }

    private static func chooseLocation(_ store: SheetStore) -> URL? {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.cueSheetProject]
        panel.nameFieldStringValue = store.suggestedName(ext: CueSheetProjectCoder.fileExtension)
        panel.canCreateDirectories = true
        return panel.runModal() == .OK ? panel.url : nil
    }
}
