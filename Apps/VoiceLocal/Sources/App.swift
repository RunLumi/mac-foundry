import SwiftUI
import Observation
@preconcurrency import Speech
@preconcurrency import AVFoundation
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

struct PlaybackLifecycle: Equatable {
    private(set) var token: UUID?

    var isPlaying: Bool { token != nil }

    mutating func start() -> UUID {
        let token = UUID()
        self.token = token
        return token
    }

    @discardableResult
    mutating func finish(token: UUID) -> Bool {
        guard self.token == token else { return false }
        self.token = nil
        return true
    }

    mutating func stop() {
        token = nil
    }
}

private final class AudioPlaybackDelegate: NSObject, AVAudioPlayerDelegate {
    private let token: UUID
    private let onFinish: @MainActor @Sendable (UUID, Bool) -> Void

    init(token: UUID, onFinish: @escaping @MainActor @Sendable (UUID, Bool) -> Void) {
        self.token = token
        self.onFinish = onFinish
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        let token = token
        let onFinish = onFinish
        Task { @MainActor in onFinish(token, flag) }
    }
}

@MainActor @Observable private final class TranscriptSession {
    var consent = false
    var transcript = ""
    var status = "Choose audio you have permission to process."
    var error: String?
    var busy = false
    var final = false
    var reviewed = false
    var language = "en-US"
    var rawTranscript = ""
    var subtitle: String?
    private var playbackLifecycle = PlaybackLifecycle()
    var playing: Bool { playbackLifecycle.isPlaying }
    private var audioURL: URL?
    private var playbackScope: URL?
    private var player: AVAudioPlayer?
    private var playbackDelegate: AudioPlaybackDelegate?
    private var recognition: SFSpeechRecognitionTask?
    private var recognizer: SFSpeechRecognizer?
    private var scope: URL?
    private var timeout: Task<Void, Never>?
    private var generation = UUID()
    func start(_ url: URL) {
        guard consent, !busy else { return }
        stopPlayback(); audioURL = url; transcript = ""; rawTranscript = ""; subtitle = nil; error = nil; reviewed = false; final = false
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
        guard let engine = SFSpeechRecognizer(locale: Locale(identifier: language)),
              engine.isAvailable, engine.supportsOnDeviceRecognition else {
            finish(final: false, message: "On-device recognition for the selected language is unavailable. No cloud fallback."); return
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
            let words: [TimedWord] = completed ? (result?.bestTranscription.segments.map {
                TimedWord(text: $0.substring, start: $0.timestamp, duration: $0.duration)
            } ?? []) : []
            let message = failure?.localizedDescription
            Task { @MainActor in
                guard let self, self.generation == token, self.busy else { return }
                if let text { self.transcript = text }
                if let message { self.finish(final: false, message: message) }
                else if completed {
                    self.rawTranscript = text ?? ""
                    self.subtitle = try? TranscriptTiming.srt(words)
                    self.finish(final: true, message: nil)
                }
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
    func playAudio() {
        guard !busy, consent, let audioURL else { return }
        stopPlayback()
        if audioURL.startAccessingSecurityScopedResource() { playbackScope = audioURL }
        do {
            let info = try audioURL.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey, .isSymbolicLinkKey])
            guard info.isRegularFile == true, info.isSymbolicLink != true, let size = info.fileSize, size <= 64 * 1024 * 1024 else {
                throw UtilityError.invalid("Audio exceeds the supported size or file type.")
            }
            let device = try AVAudioPlayer(contentsOf: audioURL)
            guard device.prepareToPlay() else { throw UtilityError.invalid("Could not prepare this audio for playback.") }
            let token = playbackLifecycle.start()
            let delegate = AudioPlaybackDelegate(token: token) { [weak self] token, successfully in
                self?.playbackDidFinish(token: token, successfully: successfully)
            }
            device.delegate = delegate
            player = device
            playbackDelegate = delegate
            guard device.play() else {
                stopPlayback()
                throw UtilityError.invalid("Could not play this audio.")
            }
            status = "Playing source audio. Press Stop when finished."
        } catch { stopPlayback(); self.error = error.localizedDescription }
    }
    func stopPlayback() {
        let activePlayer = player
        player = nil
        playbackDelegate = nil
        playbackLifecycle.stop()
        activePlayer?.delegate = nil
        activePlayer?.stop()
        releasePlaybackScope()
    }
    private func playbackDidFinish(token: UUID, successfully: Bool) {
        guard playbackLifecycle.finish(token: token) else { return }
        player?.delegate = nil
        player = nil
        playbackDelegate = nil
        releasePlaybackScope()
        status = successfully ? "Source audio playback finished." : "Source audio playback did not finish."
    }
    private func releasePlaybackScope() {
        playbackScope?.stopAccessingSecurityScopedResource()
        playbackScope = nil
    }
    func clear() {
        guard !busy else { return }
        stopPlayback(); audioURL = nil; transcript = ""; rawTranscript = ""; subtitle = nil
        final = false; reviewed = false; error = nil; status = "Session cleared."
    }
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
            ProductNotice("Selected language must support on-device recognition. Short files work best; no cloud fallback. Audio is not uploaded. Recognizer timestamps are estimates.")
            HStack {
                Toggle("I have permission to process this recording.", isOn: $session.consent).disabled(model.busy)
                    .onChange(of: model.consent) { _, allowed in if !allowed { model.clear(); filename = "" } }
                Spacer()
                Picker("Language", selection: $session.language) {
                    Text("English (US)").tag("en-US"); Text("English (UK)").tag("en-GB"); Text("Vietnamese").tag("vi-VN")
                    Text("Japanese").tag("ja-JP"); Text("Mandarin").tag("zh-CN"); Text("Korean").tag("ko-KR")
                    Text("French").tag("fr-FR"); Text("German").tag("de-DE"); Text("Spanish").tag("es-ES")
                    Text("Italian").tag("it-IT"); Text("Portuguese (BR)").tag("pt-BR")
                }.frame(maxWidth: 240).disabled(model.busy)
            }
            HStack {
                Text(filename.isEmpty ? "No audio selected" : filename).textSelection(.enabled)
                Spacer()
                if model.busy { ProgressView().controlSize(.small); Button("Cancel") { model.cancel() } }
                else if !filename.isEmpty {
                    Button(model.playing ? "Stop audio" : "Play source audio") {
                        if model.playing { model.stopPlayback() } else { model.playAudio() }
                    }.disabled(!model.consent)
                }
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
                Button("Save timed SRT…") {
                    guard let subtitle = model.subtitle, model.transcript == model.rawTranscript,
                          let url = UtilityPicker.destination("VoiceLocal.srt", type: UTType(filenameExtension: "srt") ?? .data) else { return }
                    do { try LocalFiles.exportNew(Data(subtitle.utf8), to: url) }
                    catch { model.error = error.localizedDescription }
                }.disabled(model.subtitle == nil || model.transcript != model.rawTranscript)
                Spacer()
            }.disabled(!model.reviewed || !model.final || model.busy || !model.consent || model.transcript.isEmpty)
            if model.final && model.transcript != model.rawTranscript {
                Text("Timed SRT is unavailable after editing because recognized timestamps no longer align.").font(.caption).foregroundStyle(.secondary)
            }
            if let error = model.error { Label(error, systemImage: "exclamationmark.triangle").textSelection(.enabled) }
        }.padding(20).onDisappear { model.cancel(); model.clear() }
    }
}
