import SwiftUI
import Observation
@preconcurrency import AVFoundation
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

@main struct VoiceLocalApp: App {
    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        WindowGroup("Offline Voice Transcriber") {
            TranscriptDesk()
                .frame(minWidth: 700, minHeight: 480)
                .foundryDebugHooks()
                .foundryIdentity(FoundryIdentity(symbol: "waveform", red: 0.359, green: 0.48, blue: 0.159))
        }
        .defaultSize(width: 900, height: 620)
        .commands { VoiceLocalCommands() }
        Settings {
            TelemetrySettingsPane()
        }
    }
}
struct TranscriptDesk: View {
    @State private var model = TranscriptSession()
    @State private var models = SpeechModelManager()
    @State private var showModels = false
    @State private var confirmModel: LocalSpeechModel?
    @State private var filename = ""
    @State private var clipboardMessage = ""

    private var commandState: TranscriptCommandState {
        TranscriptCommandState.make(
            consent: model.consent,
            ready: models.current != nil && !models.downloading,
            busy: model.busy,
            canChooseAudio: model.canChooseAudio,
            canClear: model.canClear,
            final: model.final,
            reviewed: model.reviewed,
            hasTranscript: !model.transcript.isEmpty,
            subtitleAvailable: model.subtitle != nil && model.transcript == model.rawTranscript)
    }

    private var actions: TranscriptActions {
        TranscriptActions(
            state: commandState,
            chooseAudio: { chooseAudio() },
            clear: { clearSession() },
            copy: { copyReviewedText() },
            saveText: { saveTranscript() },
            saveSRT: { saveTimedSRT() })
    }

    var body: some View {
        @Bindable var session = model
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                WorkspaceTitle(String(localized: "Local transcript"), subtitle: filename.isEmpty ? String(localized: "No audio selected") : filename)
                Spacer()
                Button("Choose audio", systemImage: "waveform") { chooseAudio() }
                    .buttonStyle(.borderedProminent).disabled(!commandState.canChooseAudio)
                Button("Clear") { clearSession() }.disabled(!commandState.canClear)
            }
            ProductNotice("Whisper runs entirely on this Mac. Optional model downloads contain weights only; no cloud inference. Files up to 512 MiB and two hours. Pause/resume within this window. Export to retain your text; review recognition against the source.")
            HStack {
                Button(VoiceLocalText.modelButton(models.current?.label ?? String(localized: "Unavailable")), systemImage: "cpu") { showModels = true }
                    .disabled(model.busy || model.hasSession)
                    .popover(isPresented: $showModels, arrowEdge: .bottom) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Local speech models").font(.headline)
                            Text("Automatic selects a conservative tier for this Mac. Larger models may improve recognition.").font(.caption)
                            Button("Automatic") { models.select("auto") }.disabled(models.downloading)
                            ForEach(models.models) { item in
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(item.label + (models.current?.id == item.id ? " ✓" : ""))
                                        Text("\(item.mb) MB · " + (item.bundled ? "Built in" : SpeechModelFiles.available(item) ? "Installed" : "Download"))
                                            .font(.caption).foregroundStyle(.foundrySecondary)
                                    }
                                    Spacer()
                                    if SpeechModelFiles.available(item) {
                                        Button("Use") { models.select(item.id) }.disabled(models.downloading || !item.compatible(memory: models.memory))
                                        if !item.bundled {
                                            Button("Remove", role: .destructive) { models.remove(item) }.disabled(models.downloading)
                                        }
                                    } else {
                                        Button("Download") { confirmModel = item }.disabled(models.downloading || !item.compatible(memory: models.memory))
                                    }
                                }
                            }
                            if models.downloading { HStack { ProgressView().controlSize(.small); Button("Cancel download") { models.cancel() } } }
                            Text(models.message).font(.caption).textSelection(.enabled)
                        }.padding(20).frame(width: 420)
                        .confirmationDialog("Download model weights?", isPresented: Binding(get: { confirmModel != nil }, set: { if !$0 { confirmModel = nil } }), titleVisibility: .visible) {
                            if let item = confirmModel { Button("Download \(item.mb) MB") { models.install(item); confirmModel = nil } }
                            Button("Cancel", role: .cancel) { confirmModel = nil }
                        } message: { Text("Audio is never uploaded. You can remove downloaded models later.") }
                    }
                Text(models.downloading ? "Downloading…" : "No cloud inference").foregroundStyle(.foundrySecondary).font(.caption)
            }
            HStack {
                Toggle("I have permission to process this recording.", isOn: $session.consent).disabled(!model.canClear)
                    .onChange(of: model.consent) { _, allowed in
                        if !allowed { model.clear(); filename = ""; clipboardMessage = "" }
                    }
                Spacer()
                Picker("Language", selection: $session.language) {
                    Text("Automatic").tag("auto"); Text("English (US)").tag("en-US"); Text("English (UK)").tag("en-GB"); Text("Vietnamese").tag("vi-VN")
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
                        Text(VoiceLocalText.segments(completed: model.completedSegmentCount, total: model.totalSegmentCount)).font(.caption).monospacedDigit()
                        Button(model.pauseRequested ? "Pause queued" : "Pause after segment") { model.pauseAfterCurrentSegment() }
                            .disabled(!model.canRequestPause)
                    } else {
                        ProgressView().controlSize(.small)
                        Text("Preparing audio…").font(.caption)
                    }
                    Button("Cancel") { model.cancel() }
                } else if model.canResume {
                    Button("Resume") { Task { await model.resume() } }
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
            Text(verbatim: model.status).font(.callout).foregroundStyle(.foundrySecondary)
                .accessibilityLabel(VoiceLocalText.statusMessage(model.status))
            TextEditor(text: $session.transcript).font(.system(size: 16)).disabled(model.busy || model.canResume)
                .accessibilityLabel("Transcript editor").onChange(of: model.transcript) { _, _ in
                    model.reviewed = false
                    clipboardMessage = ""
                }
            Toggle("I reviewed the completed transcript against the audio.", isOn: $session.reviewed)
                .disabled(!model.final || model.busy || model.transcript.isEmpty)
            HStack {
                Button("Copy reviewed text") { copyReviewedText() }
                    .disabled(!commandState.canCopy)
                Button("Save transcript…") { saveTranscript() }
                    .buttonStyle(.borderedProminent).disabled(!commandState.canSaveText)
                Button("Save timed SRT…") { saveTimedSRT() }
                    .disabled(!commandState.canSaveSRT)
                Spacer()
            }
            if !clipboardMessage.isEmpty {
                Text(clipboardMessage).font(.caption).foregroundStyle(.foundrySecondary)
            }
            if model.final && model.transcript != model.rawTranscript {
                Text("Timed SRT is unavailable after editing because recognized timestamps no longer align.").font(.caption).foregroundStyle(.foundrySecondary)
            }
            if let error = model.error { Label(error, systemImage: "exclamationmark.triangle").textSelection(.enabled) }
        }
        .foundryWorkspace()
        .focusedSceneValue(\.transcriptActions, actions)
        .onDisappear { model.cancel(); model.clear(); models.cancel() }
    }

    private func chooseAudio() {
        guard commandState.canChooseAudio, let url = UtilityPicker.files([.audio]).first else { return }
        filename = url.lastPathComponent
        clipboardMessage = ""
        model.selectedModel = models.current
        model.start(url)
    }

    private func clearSession() {
        guard commandState.canClear else { return }
        model.clear()
        filename = ""
        clipboardMessage = ""
    }

    private func copyReviewedText() {
        guard commandState.canCopy else { return }
        clipboardMessage = UtilityPicker.copy(model.transcript)
            ? String(localized: "Copied reviewed transcript.")
            : String(localized: "Copy failed; the transcript remains available here.")
    }

    private func saveTranscript() {
        guard commandState.canSaveText,
              let url = UtilityPicker.destination("VoiceLocal.txt", type: .plainText) else { return }
        do { try LocalFiles.exportNew(Data(model.transcript.utf8), to: url) }
        catch { model.error = error.localizedDescription }
    }

    private func saveTimedSRT() {
        guard commandState.canSaveSRT, let subtitle = model.subtitle,
              let url = UtilityPicker.destination("VoiceLocal.srt", type: UTType(filenameExtension: "srt") ?? .data) else { return }
        do { try LocalFiles.exportNew(Data(subtitle.utf8), to: url) }
        catch { model.error = error.localizedDescription }
    }
}
