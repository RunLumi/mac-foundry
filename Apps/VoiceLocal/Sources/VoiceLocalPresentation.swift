import SwiftUI

/// One enablement state shared by the window buttons and the Transcription menu.
struct TranscriptCommandState: Equatable, Sendable {
    let canChooseAudio: Bool
    let canClear: Bool
    let canCopy: Bool
    let canSaveText: Bool
    let canSaveSRT: Bool

    static func make(
        consent: Bool,
        ready: Bool,
        busy: Bool,
        canChooseAudio: Bool,
        canClear: Bool,
        final: Bool,
        reviewed: Bool,
        hasTranscript: Bool,
        subtitleAvailable: Bool
    ) -> TranscriptCommandState {
        let exportable = consent && final && reviewed && !busy && hasTranscript
        return TranscriptCommandState(
            canChooseAudio: consent && canChooseAudio && !busy && ready,
            canClear: canClear,
            canCopy: exportable,
            canSaveText: exportable,
            canSaveSRT: exportable && subtitleAvailable)
    }
}

struct TranscriptActions {
    let state: TranscriptCommandState
    let chooseAudio: () -> Void
    let clear: () -> Void
    let copy: () -> Void
    let saveText: () -> Void
    let saveSRT: () -> Void
}

struct TranscriptActionsKey: FocusedValueKey { typealias Value = TranscriptActions }

extension FocusedValues {
    var transcriptActions: TranscriptActions? {
        get { self[TranscriptActionsKey.self] }
        set { self[TranscriptActionsKey.self] = newValue }
    }
}

/// Transcription menu items following the focused window's state.
struct VoiceLocalCommands: Commands {
    @FocusedValue(\.transcriptActions) private var actions: TranscriptActions?

    var body: some Commands {
        CommandMenu("Transcription") {
            Button("Choose audio") { actions?.chooseAudio() }
                .keyboardShortcut("o", modifiers: .command)
                .disabled(actions?.state.canChooseAudio != true)
            Button("Copy reviewed text") { actions?.copy() }
                .keyboardShortcut("c", modifiers: [.command, .shift])
                .disabled(actions?.state.canCopy != true)
            Button("Save transcript…") { actions?.saveText() }
                .keyboardShortcut("s", modifiers: .command)
                .disabled(actions?.state.canSaveText != true)
            Button("Save timed SRT…") { actions?.saveSRT() }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(actions?.state.canSaveSRT != true)
            Divider()
            Button("Clear") { actions?.clear() }
                .keyboardShortcut(.delete, modifiers: [.command, .shift])
                .disabled(actions?.state.canClear != true)
        }
    }
}

enum VoiceLocalText {
    static func segments(completed: Int, total: Int) -> String {
        String(format: String(localized: "%lld / %lld segments"), Int64(completed), Int64(total))
    }

    static func statusMessage(_ status: String) -> String {
        String(format: String(localized: "Status message: %@"), status)
    }

    static func modelButton(_ label: String) -> String {
        String(format: String(localized: "Model: %@"), label)
    }
}
