import SwiftUI

/// History menu. Every item acts on the selected clip through the model; items are disabled, not hidden, when they do not apply.
struct ClipCommands: Commands {
    @ObservedObject var history: ClipHistory

    private var pinTitle: String {
        history.selectedClip?.pinned == true ? String(localized: "Unpin") : String(localized: "Pin")
    }

    private var captureTitle: String {
        history.isCapturing ? String(localized: "Pause Capture") : String(localized: "Start Capture")
    }

    var body: some Commands {
        CommandMenu("History") {
            Group {
                Button("Copy Again") { history.copySelection() }
                    .keyboardShortcut("c", modifiers: [.command, .shift])
                    .disabled(!history.hasSelection)
                Button("Copy Trimmed") { history.copyTrimmedSelection() }
                    .keyboardShortcut("c", modifiers: [.command, .option, .shift])
                    .disabled(!history.canCopyTrimmedSelection)
                Button(pinTitle) { history.togglePinSelection() }
                    .keyboardShortcut("d", modifiers: .command)
                    .disabled(!history.hasSelection)
                // No ⌘⌫ shortcut: it would steal "delete to line start" from the search field.
                // The list handles the Delete key through onDeleteCommand instead.
                Button("Remove from History") { history.removeSelection() }
                    .disabled(!history.hasSelection)
                Button("Restore Removed Item") { history.undoRemove() }
                    .keyboardShortcut("z", modifiers: [.command, .option])
                    .disabled(!history.canUndoRemove)
            }
            Divider()
            Group {
                Button("Find") { history.requestSearchFocus() }
                    .keyboardShortcut("f", modifiers: .command)
                Button("Next Item") { history.selectNext() }
                    .keyboardShortcut(.downArrow, modifiers: .command)
                Button("Previous Item") { history.selectPrevious() }
                    .keyboardShortcut(.upArrow, modifiers: .command)
            }
            Divider()
            Group {
                Button(captureTitle) {
                    if history.isCapturing {
                        history.pauseCapture()
                    } else {
                        history.startCapture()
                    }
                }
                .keyboardShortcut("r", modifiers: [.command, .shift])
                Button("Clear Unpinned") { history.clearUnpinned() }
                    .disabled(history.unpinnedCount == 0)
            }
        }
    }
}
