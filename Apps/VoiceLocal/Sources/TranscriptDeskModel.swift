import Foundation
import FoundryCore

/// A recognition language the desk offers.
struct TranscriptLanguage: Equatable, Identifiable {
    let code: String
    let name: String
    var id: String { code }

    static let supported: [TranscriptLanguage] = [
        TranscriptLanguage(code: "en-US", name: "English (US)"),
        TranscriptLanguage(code: "en-GB", name: "English (UK)"),
        TranscriptLanguage(code: "vi-VN", name: "Vietnamese"),
        TranscriptLanguage(code: "ja-JP", name: "Japanese"),
        TranscriptLanguage(code: "zh-CN", name: "Mandarin"),
        TranscriptLanguage(code: "ko-KR", name: "Korean"),
        TranscriptLanguage(code: "fr-FR", name: "French"),
        TranscriptLanguage(code: "de-DE", name: "German"),
        TranscriptLanguage(code: "es-ES", name: "Spanish"),
        TranscriptLanguage(code: "it-IT", name: "Italian"),
        TranscriptLanguage(code: "pt-BR", name: "Portuguese (BR)")
    ]
}

/// Control state and actions behind the transcript desk, kept out of the SwiftUI view body.
extension TranscriptSession {
    var canPickAudio: Bool { consent && canChooseAudio }
    var canEditConsent: Bool { canClear }
    var canChangeLanguage: Bool { !(busy || hasSession) }
    var isTranscriptEditable: Bool { !(busy || canResume) }
    var canMarkReviewed: Bool { final && !busy && !transcript.isEmpty }
    var exportControlsEnabled: Bool { reviewed && final && !busy && consent && !transcript.isEmpty }
    var transcriptMatchesRecognition: Bool { transcript == rawTranscript }
    var canSaveTimedSRT: Bool { subtitle != nil && transcriptMatchesRecognition }
    var showsEditedSRTNotice: Bool { final && !transcriptMatchesRecognition }
    var pauseButtonTitle: String { pauseRequested ? "Pause queued" : "Pause after segment" }
    var playbackButtonTitle: String { playing ? "Stop audio" : "Play source audio" }

    func togglePlayback() {
        if playing { stopPlayback() } else { playAudio() }
    }

    /// Consent withdrawal discards the session. Returns true when the desk should reset its own state.
    func consentChanged(to allowed: Bool) -> Bool {
        guard !allowed else { return false }
        clear()
        return true
    }

    /// Edits invalidate the reviewed flag.
    func transcriptEdited() { reviewed = false }

    func saveTranscript(to url: URL) {
        do { try LocalFiles.exportNew(Data(transcript.utf8), to: url) }
        catch { self.error = error.localizedDescription }
    }

    func saveSubtitle(to url: URL) {
        guard let subtitle, canSaveTimedSRT else { return }
        do { try LocalFiles.exportNew(Data(subtitle.utf8), to: url) }
        catch { self.error = error.localizedDescription }
    }
}
