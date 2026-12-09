import SwiftUI
import Observation
@preconcurrency import Speech
@preconcurrency import AVFoundation
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

@main struct VoiceLocalApp: App {
    var body: some Scene { WindowGroup { TranscriptDesk().frame(minWidth: 700, minHeight: 480).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "waveform", red: 0.359, green: 0.48, blue: 0.159)) }.defaultSize(width: 900, height: 620) }
}
struct TranscriptDesk: View {
    @State private var model = TranscriptSession()
    @State private var filename = ""
    @State private var clipboardMessage = ""
    var body: some View {
        @Bindable var session = model
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                WorkspaceTitle("Local transcript", subtitle: filename)
                Spacer()
                Button("Choose audio", systemImage: "waveform") {
                    guard let url = UtilityPicker.files([.audio]).first else { return }
                    filename = url.lastPathComponent; clipboardMessage = ""; model.start(url)
                }.keyboardShortcut("o", modifiers: .command).buttonStyle(.borderedProminent).disabled(!model.canPickAudio)
                Button("Clear") { model.clear(); filename = ""; clipboardMessage = "" }.disabled(!model.canClear)
            }
            ProductNotice("On-device recognition only; no cloud fallback. Files up to 512 MiB and two hours are prepared as temporary 55-second M4A segments. Pause or resume at segment boundaries while this window stays open; partial text is kept in memory only and is lost if the app closes. Segment boundaries and temporary M4A encoding may affect words. Review the transcript and SRT timings against the original audio.")
            HStack {
                Toggle("I have permission to process this recording.", isOn: $session.consent).disabled(!model.canEditConsent)
                    .onChange(of: model.consent) { _, allowed in
                        if model.consentChanged(to: allowed) { filename = ""; clipboardMessage = "" }
                    }
                Spacer()
                Picker("Language", selection: $session.language) {
                    ForEach(TranscriptLanguage.supported) { Text($0.name).tag($0.code) }
                }.frame(maxWidth: 240).disabled(!model.canChangeLanguage)
            }
            HStack {
                Text(filename.isEmpty ? "No audio selected" : filename).textSelection(.enabled)
                Spacer()
                if model.busy {
                    if model.totalSegmentCount > 0 {
                        ProgressView(value: model.progressFraction).frame(width: 140)
                        Text("\(model.completedSegmentCount) / \(model.totalSegmentCount) segments").font(.caption).monospacedDigit()
                        Button(model.pauseButtonTitle) { model.pauseAfterCurrentSegment() }
                            .disabled(!model.canRequestPause)
                    } else {
                        ProgressView().controlSize(.small)
                        Text("Preparing audio…").font(.caption)
                    }
                    Button("Cancel") { model.cancel() }
                } else if model.canResume {
                    Button("Resume") { Task { await model.resume() } }
                    Button("Discard partial") { model.clear(); filename = "" }
                    Button(model.playbackButtonTitle) { model.togglePlayback() }.disabled(!model.consent)
                } else if !filename.isEmpty {
                    Button(model.playbackButtonTitle) { model.togglePlayback() }.disabled(!model.consent)
                }
            }
            Text(model.status).font(.callout).foregroundStyle(.secondary)
            TextEditor(text: $session.transcript).font(.system(size: 16)).disabled(!model.isTranscriptEditable)
                .accessibilityLabel("Transcript editor").onChange(of: model.transcript) { _, _ in
                    model.transcriptEdited()
                    clipboardMessage = ""
                }
            Toggle("I reviewed the completed transcript against the audio.", isOn: $session.reviewed)
                .disabled(!model.canMarkReviewed)
            HStack {
                Button("Copy reviewed text") {
                    clipboardMessage = UtilityPicker.copy(model.transcript)
                        ? "Copied reviewed transcript."
                        : "Copy failed; the transcript remains available here."
                }
                Button("Save transcript…") {
                    guard let url = UtilityPicker.destination("VoiceLocal.txt", type: .plainText) else { return }
                    model.saveTranscript(to: url)
                }.buttonStyle(.borderedProminent)
                Button("Save timed SRT…") {
                    guard model.canSaveTimedSRT,
                          let url = UtilityPicker.destination("VoiceLocal.srt", type: UTType(filenameExtension: "srt") ?? .data) else { return }
                    model.saveSubtitle(to: url)
                }.disabled(!model.canSaveTimedSRT)
                Spacer()
            }.disabled(!model.exportControlsEnabled)
            if !clipboardMessage.isEmpty {
                Text(clipboardMessage).font(.caption).foregroundStyle(.secondary)
            }
            if model.showsEditedSRTNotice {
                Text("Timed SRT is unavailable after editing because recognized timestamps no longer align.").font(.caption).foregroundStyle(.secondary)
            }
            if let error = model.error { Label(error, systemImage: "exclamationmark.triangle").textSelection(.enabled) }
        }.foundryWorkspace().onDisappear { model.cancel(); model.clear() }
    }
}
