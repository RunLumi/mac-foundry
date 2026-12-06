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

final class AudioPlaybackDelegate: NSObject, AVAudioPlayerDelegate {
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
                }.keyboardShortcut("o", modifiers: .command).buttonStyle(.borderedProminent).disabled(!model.consent || !model.canChooseAudio)
                Button("Clear") { model.clear(); filename = "" }.disabled(!model.canClear)
            }
            ProductNotice("On-device recognition only; no cloud fallback. Files up to 512 MiB and two hours are prepared as temporary 55-second M4A segments. Pause or resume at segment boundaries while this window stays open; partial text is kept in memory only and is lost if the app closes. Segment boundaries and temporary M4A encoding may affect words. Review the transcript and SRT timings against the original audio.")
            HStack {
                Toggle("I have permission to process this recording.", isOn: $session.consent).disabled(!model.canClear)
                    .onChange(of: model.consent) { _, allowed in if !allowed { model.clear(); filename = "" } }
                Spacer()
                Picker("Language", selection: $session.language) {
                    Text("English (US)").tag("en-US"); Text("English (UK)").tag("en-GB"); Text("Vietnamese").tag("vi-VN")
                    Text("Japanese").tag("ja-JP"); Text("Mandarin").tag("zh-CN"); Text("Korean").tag("ko-KR")
                    Text("French").tag("fr-FR"); Text("German").tag("de-DE"); Text("Spanish").tag("es-ES")
                    Text("Italian").tag("it-IT"); Text("Portuguese (BR)").tag("pt-BR")
                }.frame(maxWidth: 240).disabled(model.busy || model.hasSession)
            }
            HStack {
                Text(filename.isEmpty ? "No audio selected" : filename).textSelection(.enabled)
                Spacer()
                if model.busy {
                    if model.totalSegmentCount > 0 {
                        ProgressView(value: model.progressFraction).frame(width: 140)
                        Text("\(model.completedSegmentCount) / \(model.totalSegmentCount) segments").font(.caption).monospacedDigit()
                        Button(model.pauseRequested ? "Pause queued" : "Pause after segment") { model.pauseAfterCurrentSegment() }
                            .disabled(!model.canRequestPause)
                    } else {
                        ProgressView().controlSize(.small)
                        Text("Preparing audio…").font(.caption)
                    }
                    Button("Cancel") { model.cancel() }
                } else if model.canResume {
                    Button("Resume") { model.resume() }
                    Button("Discard partial") { model.clear(); filename = "" }
                    Button(model.playing ? "Stop audio" : "Play source audio") {
                        if model.playing { model.stopPlayback() } else { model.playAudio() }
                    }.disabled(!model.consent)
                } else if !filename.isEmpty {
                    Button(model.playing ? "Stop audio" : "Play source audio") {
                        if model.playing { model.stopPlayback() } else { model.playAudio() }
                    }.disabled(!model.consent)
                }
            }
            Text(model.status).font(.callout).foregroundStyle(.secondary)
            TextEditor(text: $session.transcript).font(.system(size: 16)).disabled(model.busy || model.canResume)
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
