import SwiftUI

/// The Session menu actions. Each maps to one review or recording gate, so a menu item can never
/// enable an action the workspace would refuse.
enum ScribeCommand: CaseIterable, Sendable {
    case recordOrStop, importAudio, transcribe, cancelTranscription, draft, export, deleteRecording, clearSession

    /// Menu order; a divider separates the groups.
    static let menuGroups: [[ScribeCommand]] = [
        [.recordOrStop, .importAudio, .transcribe, .cancelTranscription],
        [.draft, .export],
        [.deleteRecording, .clearSession],
    ]

    func menuTitle(recording: Bool) -> String {
        switch self {
        case .recordOrStop: recording ? String(localized: "Stop Recording") : String(localized: "Start Recording")
        case .importAudio: String(localized: "Import Audio…")
        case .transcribe: String(localized: "Transcribe Recording")
        case .cancelTranscription: String(localized: "Cancel Transcription")
        case .draft: String(localized: "Draft Locally")
        case .export: String(localized: "Export Reviewed Note…")
        case .deleteRecording: String(localized: "Delete Local Recording")
        case .clearSession: String(localized: "Clear Session…")
        }
    }

    /// Deleting the recording has no shortcut on purpose: it is destructive and has no confirmation.
    var shortcut: KeyboardShortcut? {
        switch self {
        case .recordOrStop: KeyboardShortcut("r", modifiers: [.command, .shift])
        case .importAudio: KeyboardShortcut("o", modifiers: .command)
        case .transcribe: KeyboardShortcut("t", modifiers: .command)
        case .cancelTranscription: KeyboardShortcut(".", modifiers: .command)
        case .draft: KeyboardShortcut("d", modifiers: [.command, .shift])
        case .export: KeyboardShortcut("e", modifiers: .command)
        case .deleteRecording: nil
        case .clearSession: KeyboardShortcut(.delete, modifiers: [.command, .shift])
        }
    }
}

extension ScribeSession {
    func isEnabled(_ command: ScribeCommand) -> Bool {
        switch command {
        case .recordOrStop: recording || canStartRecording
        case .importAudio: canImportAudio
        case .transcribe: canTranscribeRecording
        case .cancelTranscription: transcribing
        case .draft: canDraft
        case .export: canExport
        case .deleteRecording: canDeleteRecording
        case .clearSession: !busy
        }
    }

    /// Runs a menu command through the same gate the menu shows; a disabled command does nothing.
    func perform(_ command: ScribeCommand, router: ScribeCommandRouter) async {
        guard isEnabled(command) else { return }
        switch command {
        case .recordOrStop: if recording { stopRecording() } else { await beginRecording() }
        case .importAudio: router.requestImport()
        case .transcribe: transcribeRecording()
        case .cancelTranscription: cancelTranscription()
        case .draft: await draft()
        case .export: router.requestExport()
        case .deleteRecording: removeRecording()
        case .clearSession: router.requestClear()
        }
    }
}

/// Lets the Session menu drive controls that live in the workspace view (file pickers, export, confirmation).
@MainActor final class ScribeCommandRouter {
    var requestImport: () -> Void = {}
    var requestExport: () -> Void = {}
    var requestClear: () -> Void = {}
}
