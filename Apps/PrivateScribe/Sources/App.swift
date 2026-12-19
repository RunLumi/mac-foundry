import SwiftUI
import UniformTypeIdentifiers
import FoundryUI

@main struct PrivateScribeApp: App {
    @State private var session = ScribeSession()
    @State private var router = ScribeCommandRouter()
    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        WindowGroup {
            ScribeWorkspace(model: session, router: router).frame(minWidth: 850, minHeight: 540).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "note.text", red: 0.243, green: 0.49, blue: 0.408))
        }
        .commands {
            CommandMenu("Session") {
                ForEach(Array(ScribeCommand.menuGroups.enumerated()), id: \.offset) { index, group in
                    if index > 0 { Divider() }
                    ForEach(group, id: \.self) { command in
                        Button(command.menuTitle(recording: session.recording)) { Task { await session.perform(command, router: router) } }
                            .keyboardShortcut(command.shortcut)
                            .disabled(!session.isEnabled(command))
                    }
                }
            }
        }
        Settings {
            TelemetrySettingsPane()
        }
    }
}

@MainActor @Observable final class ScribeSession {
    var consent = false
    var transcript = ""
    var note = ""
    var error: String?
    var recording = false
    private(set) var recordingStartedAt: Date?
    var transcribing = false
    var drafting = false
    var format = "SOAP"
    var reviewed = false
    var transcriptChecked = false
    var status = "Ready — audio and notes stay on this Mac."
    var deleteAfterExport = false
    private let recordingsDirectory: URL?
    private let dependencies: ScribeDependencies
    private var timeoutTask: Task<Void, Never>?
    private var recorder: (any ScribeAudioRecording)?
    private var recordingURL: URL?
    private var recognition: (any ScribeRecognitionTask)?
    private var speechEngine: (any ScribeSpeechEngine)?
    private var scopedURL: URL?
    private var generation = UUID()
    var hasRecording: Bool { recordingURL != nil }
    var canRecord: Bool {
        guard let recordingsDirectory else { return false }
        return !FileManager.default.fileExists(atPath: Self.pendingRecordingURL(in: recordingsDirectory).path)
    }
    var busy: Bool { recording || transcribing || drafting }

    init(recordingsDirectory injectedDirectory: URL? = nil, dependencies: ScribeDependencies = .system) {
        self.dependencies = dependencies
        var directory: URL?
        var recoveredRecording: URL?
        var startupStatus: String?
        var startupError: String?
        do {
            let selectedDirectory: URL
            if let injectedDirectory {
                selectedDirectory = injectedDirectory
            } else {
                let support = try dependencies.supportDirectory()
                selectedDirectory = support
                    .appendingPathComponent("PrivateScribe", isDirectory: true)
                    .appendingPathComponent("Recordings", isDirectory: true)
            }
            try FileManager.default.createDirectory(
                at: selectedDirectory,
                withIntermediateDirectories: true,
                attributes: [.posixPermissions: 0o700]
            )
            directory = selectedDirectory
            let pending = Self.pendingRecordingURL(in: selectedDirectory)
            if FileManager.default.fileExists(atPath: pending.path) {
                if Self.isRegularFile(pending) {
                    recoveredRecording = pending
                    startupStatus = "Recovered app-created audio. Re-consent before transcription; the recording may be incomplete. Notes and transcript were not saved."
                } else {
                    startupError = "A pending recording file could not be verified. It was not opened or replaced."
                    startupStatus = "Local recording storage needs attention."
                }
            }
        } catch {
            startupError = "Private Scribe could not prepare local recording storage: \(error.localizedDescription)"
            startupStatus = "Recording is unavailable because local storage could not be prepared."
        }
        recordingsDirectory = directory
        recordingURL = recoveredRecording
        if let startupStatus { status = startupStatus }
        if let startupError { error = startupError }
    }

    private static func pendingRecordingURL(in directory: URL) -> URL {
        directory.appendingPathComponent("pending.m4a", isDirectory: false)
    }

    private static func isRegularFile(_ url: URL) -> Bool {
        guard let values = try? url.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey]) else { return false }
        return values.isRegularFile == true && values.isSymbolicLink != true
    }

    func beginRecording() async {
        guard consent, !busy, recordingURL == nil else { return }
        guard let recordingsDirectory else {
            error = "Private Scribe local recording storage is unavailable."
            return
        }
        let file = Self.pendingRecordingURL(in: recordingsDirectory)
        guard !FileManager.default.fileExists(atPath: file.path) else {
            error = "A pending recording file already exists; it was not replaced."
            status = "Review or delete the existing local recording before starting another."
            return
        }
        guard await dependencies.microphoneAccess() else { error = "Microphone permission denied."; return }
        guard consent, !busy, recordingURL == nil else { return }
        guard !FileManager.default.fileExists(atPath: file.path) else {
            error = "A pending recording file appeared before recording could begin; it was not replaced."
            status = "Review or delete the existing local recording before starting another."
            return
        }
        transcript = ""; note = ""; reviewed = false; transcriptChecked = false
        do {
            let device = try dependencies.makeRecorder(file)
            guard device.record() else { throw CocoaError(.fileWriteUnknown) }
            recorder = device; recordingURL = file; recording = true
            recordingStartedAt = dependencies.now()
            status = "Recording microphone locally."
        } catch { try? FileManager.default.removeItem(at: file); self.error = error.localizedDescription }
    }
    func stopRecording() {
        guard recording else { return }
        recorder?.stop(); recorder = nil; recording = false; recordingStartedAt = nil
        status = "Recording stopped. Transcribe or delete the local audio."
    }
    func transcribeRecording() {
        guard let url = recordingURL, !recording else { return }
        transcribe(url)
    }
    func transcribe(_ url: URL) {
        guard consent, !busy else { return }
        transcribing = true
        transcript = ""; note = ""; reviewed = false; transcriptChecked = false
        status = "Checking local recognition availability."
        let token = UUID(); generation = token
        let timeout = dependencies.transcriptionTimeout
        timeoutTask = Task { [weak self] in
            do { try await Task.sleep(for: timeout) } catch { return }
            guard let self, self.generation == token, self.transcribing else { return }
            self.recognition?.cancel()
            self.finish("Recognition timed out. Any transcript is incomplete; verify it against the recording before use.")
        }
        dependencies.speechAuthorization { [weak self] allowed in
            Task { @MainActor in
                guard let self, self.generation == token, self.transcribing else { return }
                guard allowed, self.consent else { self.finish("Speech recognition permission denied or consent withdrawn."); return }
                self.startLocalRecognition(url, token: token)
            }
        }
    }
    private func startLocalRecognition(_ url: URL, token: UUID) {
        let engine = dependencies.makeSpeechEngine()
        guard engine.isAvailableOnDevice() else {
            finish("English on-device speech recognition is unavailable. No cloud fallback."); return
        }
        if url.startAccessingSecurityScopedResource() { scopedURL = url }
        speechEngine = engine
        transcript = ""; note = ""; reviewed = false; transcriptChecked = false
        status = "Transcribing on this Mac…"
        guard let task = engine.start(url, handler: { [weak self] update in
            Task { @MainActor in
                guard let self, self.generation == token, self.transcribing else { return }
                if let text = update.text { self.transcript = text }
                if let message = update.failure { self.finish(message) }
                else if update.isFinal { self.finish(nil) }
            }
        }) else {
            finish("English on-device speech recognition is unavailable. No cloud fallback."); return
        }
        recognition = task
    }
    private func finish(_ message: String?) {
        timeoutTask?.cancel(); timeoutTask = nil
        generation = UUID()
        transcribing = false; recognition = nil; speechEngine = nil
        scopedURL?.stopAccessingSecurityScopedResource(); scopedURL = nil
        transcriptChecked = false
        if let message {
            error = message; status = "Recognition failed or incomplete. Verify every word before drafting."
        } else {
            status = "Review the transcript against the recording before drafting."
        }
    }
    func cancelTranscription() {
        guard transcribing else { return }
        generation = UUID(); recognition?.cancel(); finish(nil)
        status = "Cancelled — partial transcript may remain."
    }
    func windowDidDisappear() {
        stopRecording()
        cancelTranscription()
    }
    func removeRecording() {
        guard !recording, !transcribing, let file = recordingURL else { return }
        do { try FileManager.default.removeItem(at: file); recordingURL = nil; status = "App-created recording deleted." }
        catch { self.error = error.localizedDescription }
    }
    func reset() {
        guard !busy else { return }
        removeRecording()
        transcript = ""; note = ""; reviewed = false; transcriptChecked = false; consent = false
        status = "Session cleared."
    }
    func draft() async {
        guard consent, transcriptChecked, !busy, !transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        drafting = true; reviewed = false; note = ""
        status = "Drafting on this Mac…"
        defer { drafting = false }
        let sections = ScribeDrafting.sections(for: format)
        if transcript.utf8.count <= ScribeDrafting.transcriptByteLimit {
            do {
                let request = ScribeDraftRequest(format: format, sections: sections, transcript: transcript)
                if let content = try await dependencies.localDraft(request) {
                    note = content
                    status = "Local AI draft — review and correct before export."
                    return
                }
            } catch { self.error = "On-device drafting unavailable: \(error.localizedDescription). Manual template provided." }
        }
        status = "Manual template — local AI unavailable or transcript exceeds preview limit."
        note = ScribeDrafting.manualTemplate(sections: sections)
    }
}

/// The review gates the workspace enforces. Every control that moves a note toward export is derived
/// from these, so the consent, transcript-check and review requirements are unit tested, not only drawn.
extension ScribeSession {
    var canStartRecording: Bool { consent && !busy && !hasRecording && canRecord }
    var canImportAudio: Bool { consent && !busy }
    var canTranscribeRecording: Bool { consent && hasRecording && !busy }
    var canDeleteRecording: Bool { !busy && hasRecording }
    var canConfirmTranscript: Bool { !busy && !transcript.isEmpty }
    var canDraft: Bool { consent && transcriptChecked && !busy && !transcript.isEmpty }
    var unfilledPlaceholders: Int { ScribeDrafting.unfilledPlaceholderCount(in: note) }
    var canConfirmReview: Bool { !busy && !note.isEmpty && unfilledPlaceholders == 0 }
    var canChooseDeleteAfterExport: Bool { hasRecording && !busy }
    var canExport: Bool { !busy && consent && transcriptChecked && reviewed && !note.isEmpty && unfilledPlaceholders == 0 }
    var reviewProgress: ScribeReviewProgress {
        .make(consent: consent, hasTranscript: !transcript.isEmpty, transcriptChecked: transcriptChecked,
              hasNote: !note.isEmpty, unfilledPlaceholders: unfilledPlaceholders, reviewed: reviewed, busy: busy)
    }

    /// Editing the transcript invalidates the accuracy check, the review and the draft built from it.
    func transcriptDidChange() { transcriptChecked = false; reviewed = false; note = "" }
    func formatDidChange() { note = ""; reviewed = false }
    func noteDidChange() { reviewed = false }

    /// The reviewed note and whether the app recording is deleted once the export succeeds.
    /// Returns nil unless every gate is satisfied, so an unreviewed note can never be exported.
    func prepareExport() -> (data: Data, deleteRecordingAfterExport: Bool)? {
        guard canExport else { return nil }
        return (Data(note.utf8), deleteAfterExport)
    }

    func exportFinished(_ result: Result<URL, Error>, deleteRecordingAfterExport: Bool) {
        switch result {
        case .success:
            if deleteRecordingAfterExport { removeRecording() }
        case .failure(let failure): error = failure.localizedDescription
        }
    }

    func importFinished(_ result: Result<URL, Error>) {
        do { transcribe(try result.get()) } catch { self.error = error.localizedDescription }
    }
}

struct ScribeWorkspace: View {
    @Bindable var model: ScribeSession
    let router: ScribeCommandRouter
    @State private var importing = false
    @State private var exporting = false
    @State private var document: ExportDocument?
    @State private var clearConfirmation = false
    @State private var shouldDeleteRecording = false
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            WorkspaceTitle(String(localized: "Private Scribe"), subtitle: String(localized: "Listening desk · local recognition"))
            ProductNotice(String(localized: "English local recognition only. Obtain informed consent. Drafts are not medical advice or final records."))
            Toggle("I have permission from all participants to record or process this audio.", isOn: $model.consent)
                .disabled(model.busy)
            Text("App-created audio stays in local app storage until deleted. Closing the window keeps this session. After quitting, a pending recording can be recovered; transcript and draft text are not saved. Imported audio is never deleted.")
                .font(.callout).foregroundStyle(.foundrySecondary)
            HStack {
                if model.recording { Button("Stop recording", systemImage: "stop.circle.fill") { model.stopRecording() } }
                else { Button("Record microphone", systemImage: "mic") { Task { await model.beginRecording() } }.disabled(!model.canStartRecording) }
                if model.recording, let start = model.recordingStartedAt {
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        let elapsed = ScribeElapsed.label(context.date.timeIntervalSince(start))
                        HStack {
                            Image(systemName: "record.circle").foregroundStyle(.red)
                            Text("Recording \(elapsed)").monospacedDigit()
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityAddTraits(.isStaticText)
                        .accessibilityLabel("Recording, elapsed \(elapsed)")
                    }
                }
                Button("Import audio", systemImage: "folder") { importing = true }.disabled(!model.canImportAudio)
                Button("Transcribe recording") { model.transcribeRecording() }.disabled(!model.canTranscribeRecording)
                if model.transcribing { Button("Cancel") { model.cancelTranscription() } }
                Spacer()
                if model.busy { ProgressView().controlSize(.small) }
                Button("Delete local recording") { model.removeRecording() }.disabled(!model.canDeleteRecording)
            }
            Text(model.status).font(.callout).foregroundStyle(.foundrySecondary)
            ScribeReviewStrip(progress: model.reviewProgress)
            HSplitView {
                VStack(alignment: .leading) {
                    Text("Transcript").font(.headline)
                    TextEditor(text: $model.transcript).font(.body).disabled(model.busy)
                        .onChange(of: model.transcript) { _, _ in model.transcriptDidChange() }
                    Toggle("I checked this transcript for completeness and accuracy.", isOn: $model.transcriptChecked)
                        .disabled(!model.canConfirmTranscript)
                }.frame(minWidth: 280)
                VStack(alignment: .leading) {
                    HStack {
                        Text("Draft notes").font(.headline)
                        Spacer()
                        Picker("Format", selection: $model.format) { Text("SOAP").tag("SOAP"); Text("DAP").tag("DAP") }.frame(width: 145).disabled(model.busy)
                            .onChange(of: model.format) { _, _ in model.formatDidChange() }
                        Button("Draft locally") { Task { await model.draft() } }.disabled(!model.canDraft)
                    }
                    TextEditor(text: $model.note).font(.body).disabled(model.busy)
                        .onChange(of: model.note) { _, _ in model.noteDidChange() }
                }.frame(minWidth: 300)
            }
            Toggle("I have reviewed and corrected the draft.", isOn: $model.reviewed).disabled(!model.canConfirmReview)
            HStack {
                Button("Clear session") { clearConfirmation = true }.disabled(model.busy)
                Spacer()
                Toggle("Delete app recording after export", isOn: $model.deleteAfterExport)
                    .disabled(!model.canChooseDeleteAfterExport || exporting)
                Button("Export reviewed note", systemImage: "square.and.arrow.up") { startExport() }
                    .buttonStyle(.borderedProminent).disabled(!model.canExport)
            }
        }.foundryWorkspace()
        .onAppear {
            router.requestImport = { importing = true }
            router.requestExport = { startExport() }
            router.requestClear = { clearConfirmation = true }
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.audio]) { result in
            model.importFinished(result)
        }
        .fileExporter(isPresented: $exporting, document: document, contentType: .plainText, defaultFilename: "Reviewed-Note") { result in
            model.exportFinished(result, deleteRecordingAfterExport: shouldDeleteRecording)
            shouldDeleteRecording = false; document = nil
        }
        .alert("Private Scribe", isPresented: Binding(get: { model.error != nil }, set: { if !$0 { model.error = nil } })) {
            Button("OK") { model.error = nil }
        } message: { Text(model.error ?? "") }
        .confirmationDialog("Clear transcript, notes and app-created recording?", isPresented: $clearConfirmation) {
            Button("Clear session", role: .destructive) { model.reset() }
            Button("Cancel", role: .cancel) {}
        } message: { Text("This cannot be undone. Imported source audio is never deleted.") }
        .onDisappear { model.windowDidDisappear() }
    }

    private func startExport() {
        guard let export = model.prepareExport() else { return }
        shouldDeleteRecording = export.deleteRecordingAfterExport
        document = ExportDocument(data: export.data); exporting = true
    }
}

/// The review path as a strip of steps plus the single next action. One accessibility element.
private struct ScribeReviewStrip: View {
    let progress: ScribeReviewProgress
    var body: some View {
        HStack(spacing: 8) {
            ForEach(Array(progress.steps.enumerated()), id: \.offset) { index, step in
                if index > 0 {
                    Image(systemName: "chevron.right").font(.caption2).foregroundStyle(.tertiary).accessibilityHidden(true)
                }
                Label {
                    Text(step.title)
                } icon: {
                    Image(systemName: step.done ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(step.done ? Color.accentColor : Color.secondary)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer()
            Text(progress.nextStep).font(.caption).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isStaticText)
        .accessibilityLabel(progress.accessibilitySummary)
    }
}
