import SwiftUI
import Observation
@preconcurrency import Speech
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

@MainActor @Observable private final class TranscriptSession {
    var consent = false
    var transcript = ""
    var status = "Choose audio you have permission to process."
    var error: String?
    var busy = false
    var final = false
    var reviewed = false
    private var recognition: SFSpeechRecognitionTask?
    private var recognizer: SFSpeechRecognizer?
    private var scope: URL?
    private var timeout: Task<Void, Never>?
    private var generation = UUID()
    func start(_ url: URL) {
        guard consent, !busy else { return }
        transcript = ""; error = nil; reviewed = false; final = false
        let token = UUID(); generation = token; busy = true
        status = "Checking recognition permission…"
        timeout = Task { [weak self] in
            do { try await Task.sleep(for: .seconds(180)) } catch { return }
            guard let self, self.generation == token else { return }
            self.finish(final: false, message: "Recognition timed out; output is incomplete.")
        }
        SFSpeechRecognizer.requestAuthorization { [weak self] authorization in
            let allowed = authorization == .authorized
            Task { @MainActor in
                guard let self, self.generation == token, self.busy else { return }
                guard allowed, self.consent else { self.finish(final: false, message: "Speech permission denied or consent withdrawn."); return }
                self.recognize(url, token: token)
            }
        }
    }
    private func recognize(_ url: URL, token: UUID) {
        guard let engine = SFSpeechRecognizer(locale: Locale(identifier: "en-US")),
              engine.isAvailable, engine.supportsOnDeviceRecognition else {
            finish(final: false, message: "English on-device recognition is unavailable. No cloud fallback."); return
        }
        if url.startAccessingSecurityScopedResource() { scope = url }
        do {
            let info = try url.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey, .isSymbolicLinkKey])
            guard info.isRegularFile == true, info.isSymbolicLink != true, let size = info.fileSize, size <= 64 * 1024 * 1024 else {
                throw UtilityError.invalid("Select a regular audio file of at most 64 MiB.")
            }
        } catch { finish(final: false, message: error.localizedDescription); return }
        recognizer = engine
        let request = SFSpeechURLRecognitionRequest(url: url)
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = true
        status = "Recognizing on this Mac · text is provisional."
        recognition = engine.recognitionTask(with: request) { [weak self] result, failure in
            let text = result?.bestTranscription.formattedString
            let completed = result?.isFinal ?? false
            let message = failure?.localizedDescription
            Task { @MainActor in
                guard let self, self.generation == token, self.busy else { return }
                if let text { self.transcript = text }
                if let message { self.finish(final: false, message: message) }
                else if completed { self.finish(final: true, message: nil) }
            }
        }
    }
    private func finish(final completed: Bool, message: String?) {
        generation = UUID(); timeout?.cancel(); timeout = nil
        recognition?.cancel(); recognition = nil; recognizer = nil
        scope?.stopAccessingSecurityScopedResource(); scope = nil
        busy = false; final = completed; reviewed = false; error = message
        status = completed ? "Recognition completed. Review against the audio before export." : "Incomplete transcript. No final export available."
    }
    func cancel() { if busy { finish(final: false, message: nil) } }
    func clear() { guard !busy else { return }; transcript = ""; final = false; reviewed = false; error = nil; status = "Session cleared." }
}
@main struct VoiceLocalApp: App {
    var body: some Scene { WindowGroup { TranscriptDesk().frame(minWidth: 700, minHeight: 480) }.defaultSize(width: 900, height: 620) }
}
struct TranscriptDesk: View {
    @State private var model = TranscriptSession()
    @State private var filename = ""
    var body: some View {
        @Bindable var session = model
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Local transcript").font(.title2.weight(.semibold))
                Spacer()
                Button("Choose audio", systemImage: "waveform") {
                    guard let url = UtilityPicker.files([.audio]).first else { return }
                    filename = url.lastPathComponent; model.start(url)
                }.keyboardShortcut("o", modifiers: .command).buttonStyle(.borderedProminent).disabled(!model.consent || model.busy)
                Button("Clear") { model.clear(); filename = "" }.disabled(model.busy)
            }
            ProductNotice("English on-device recognition only. Short files work best; no cloud fallback. Audio and transcript are not uploaded by this app.")
            Toggle("I have permission to process this recording.", isOn: $session.consent).disabled(model.busy)
            HStack {
                Text(filename.isEmpty ? "No audio selected" : filename).textSelection(.enabled)
                Spacer()
                if model.busy { ProgressView().controlSize(.small); Button("Cancel") { model.cancel() } }
            }
            Text(model.status).font(.callout).foregroundStyle(.secondary)
            TextEditor(text: $session.transcript).font(.system(size: 16)).disabled(model.busy)
                .accessibilityLabel("Transcript editor").onChange(of: model.transcript) { _, _ in model.reviewed = false }
            Toggle("I reviewed the completed transcript against the audio.", isOn: $session.reviewed)
                .disabled(!model.final || model.busy || model.transcript.isEmpty)
            HStack {
                Button("Copy reviewed text") { UtilityPicker.copy(model.transcript) }
                Button("Save transcript…") {
                    guard let url = UtilityPicker.destination("VoiceLocal.txt", type: .plainText) else { return }
                    do { try LocalFiles.exportNew(Data(model.transcript.utf8), to: url) }
                    catch { model.error = error.localizedDescription }
                }.buttonStyle(.borderedProminent)
                Spacer()
            }.disabled(!model.reviewed || !model.final || model.busy || !model.consent || model.transcript.isEmpty)
            if let error = model.error { Label(error, systemImage: "exclamationmark.triangle").textSelection(.enabled) }
        }.padding(20).onDisappear { model.cancel(); model.clear() }
    }
}
