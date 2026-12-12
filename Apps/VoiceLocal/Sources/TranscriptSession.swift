import AVFoundation
import AppKit
import Foundation
import Observation
@preconcurrency import Speech
import FoundryCore

@MainActor @Observable final class TranscriptSession {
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
    private var playbackSleepObserver: NSObjectProtocol?
    private var player: AVAudioPlayer?
    private var playbackDelegate: AudioPlaybackDelegate?
    private var recognition: SFSpeechRecognitionTask?
    private var recognizer: SFSpeechRecognizer?
    private var sourceScope: URL?
    private var sourceFingerprint: AudioSourceFingerprint?
    private var progress: RecognitionProgress?
    private var workspace: VoiceLocalChunkWorkspace?
    private var exporter: AVAssetExportSession?
    private var fingerprintTask: Task<AudioSourceFingerprint, Error>?
    private var processingTask: Task<Void, Never>?
    private var chunkTimeout: Task<Void, Never>?
    private var generation = UUID()
    private var currentChunk: AudioRecognitionChunk?
    private var currentChunkURL: URL?
    private var currentPartial = ""
    private var sessionLanguage = ""
    private(set) var pauseRequested = false
    private var resumeAllowed = true
    private var cleanupAfterExport = false
    private var cleanupFailure = false

    var canChooseAudio: Bool { !busy && !cleanupAfterExport && !cleanupFailure }
    var canClear: Bool { !busy && !cleanupAfterExport }
    var hasSession: Bool { progress != nil && !final }
    var canResume: Bool {
        hasSession && !busy && !cleanupAfterExport && resumeAllowed && progress?.nextChunk != nil
    }
    var canRequestPause: Bool { busy && progress?.nextChunk != nil && !pauseRequested }
    var progressFraction: Double { progress?.fractionCompleted ?? 0 }
    var completedSegmentCount: Int { progress?.completed.count ?? 0 }
    var totalSegmentCount: Int { progress?.chunks.count ?? 0 }
    var nextSegmentNumber: Int { (progress?.nextChunk?.index ?? 0) + 1 }

    func start(_ url: URL) {
        guard consent, canChooseAudio else { return }
        guard resetSessionState() else { return }
        audioURL = url
        transcript = ""
        rawTranscript = ""
        subtitle = nil
        error = nil
        reviewed = false
        final = false
        let token = UUID()
        generation = token
        busy = true
        status = "Checking speech permission…"
        // Speech answers on a background queue: @Sendable keeps this closure off the main actor so Swift 6 does
        // not trap on the isolation check; the Task below hops back to the main actor.
        SFSpeechRecognizer.requestAuthorization { @Sendable [weak self] authorization in
            Task { @MainActor in
                guard let self, self.isCurrent(token), self.busy else { return }
                guard authorization == .authorized, self.consent else {
                    self.failBeforePlan(token: token, message: "Speech permission denied or consent withdrawn.")
                    return
                }
                await self.prepare(url, token: token)
            }
        }
    }

    private func prepare(_ url: URL, token: UUID) async {
        guard isCurrent(token), busy else { return }
        do {
            if url.startAccessingSecurityScopedResource() { sourceScope = url }
            status = "Verifying the selected audio file on this Mac…"
            let signature = try await fingerprintSource(url, token: token)
            guard isCurrent(token), busy else { return }
            let asset = AVURLAsset(url: url)
            let duration = try await asset.load(.duration).seconds
            guard try await AudioTrackInspector.containsAudioTrack(in: asset) else {
                throw UtilityError.invalid("The selected file has no readable audio track.")
            }
            let chunks = try AudioRecognitionPlan.make(duration: duration)
            guard let engine = SFSpeechRecognizer(locale: Locale(identifier: language)),
                  engine.isAvailable, engine.supportsOnDeviceRecognition else {
                throw UtilityError.invalid("On-device recognition for the selected language is unavailable. No cloud fallback.")
            }
            guard isCurrent(token), busy else { return }
            sourceFingerprint = signature
            progress = try RecognitionProgress(chunks: chunks)
            sessionLanguage = language
            recognizer = engine
            status = "Preparing \(chunks.count) local audio segments."
            beginNextChunk(token: token)
        } catch {
            failBeforePlan(token: token, message: error.localizedDescription)
        }
    }

    private func fingerprintSource(_ url: URL, token: UUID) async throws -> AudioSourceFingerprint {
        let task = Task.detached(priority: .utility) {
            try AudioSourceFingerprint.read(url)
        }
        fingerprintTask = task
        do {
            let result = try await task.value
            if isCurrent(token) { fingerprintTask = nil }
            return result
        } catch {
            if isCurrent(token) { fingerprintTask = nil }
            throw error
        }
    }

    func pauseAfterCurrentSegment() {
        guard busy, !pauseRequested, progress?.nextChunk != nil else { return }
        pauseRequested = true
        status = "Pause requested. Finishing the current segment first."
    }

    func resume() async {
        guard canResume, let url = audioURL, let expected = sourceFingerprint else { return }
        if url.startAccessingSecurityScopedResource() { sourceScope = url }
        let token = UUID()
        generation = token
        busy = true
        pauseRequested = false
        error = nil
        status = "Verifying source audio before resuming…"
        do {
            let current = try await fingerprintSource(url, token: token)
            guard isCurrent(token), busy else { return }
            guard current == expected else {
                resumeAllowed = false
                error = "The source audio changed. Choose it again to start a new transcription."
                status = "The source changed; the saved partial transcript cannot be resumed."
                busy = false
                releaseSourceScope()
                return
            }
            guard SFSpeechRecognizer.authorizationStatus() == .authorized,
                  let engine = SFSpeechRecognizer(locale: Locale(identifier: sessionLanguage)),
                  engine.isAvailable, engine.supportsOnDeviceRecognition else {
                throw UtilityError.invalid("On-device recognition for this language is unavailable. No cloud fallback.")
            }
            recognizer = engine
            status = "Resuming at segment \(nextSegmentNumber) of \(totalSegmentCount)."
            beginNextChunk(token: token)
        } catch {
            guard isCurrent(token) else { return }
            busy = false
            self.error = error.localizedDescription
            status = "Paused. Fix the file or recognition availability, then try Resume."
            releaseSourceScope()
        }
    }

    private func beginNextChunk(token: UUID) {
        guard isCurrent(token), busy, let progress else { return }
        guard let chunk = progress.nextChunk else {
            finishRecognition()
            return
        }
        currentChunk = chunk
        currentPartial = ""
        status = "Preparing segment \(chunk.index + 1) of \(progress.chunks.count) on this Mac."
        processingTask = Task { @MainActor [weak self] in
            await self?.exportAndRecognize(chunk, token: token)
        }
    }

    private func exportAndRecognize(_ chunk: AudioRecognitionChunk, token: UUID) async {
        guard let source = audioURL, let expected = sourceFingerprint, isCurrent(token), busy else { return }
        var outputURL: URL?
        do {
            let activeWorkspace: VoiceLocalChunkWorkspace
            if let workspace {
                activeWorkspace = workspace
            } else {
                let created = try VoiceLocalChunkWorkspace.create()
                workspace = created
                activeWorkspace = created
            }
            let export = try AudioChunkExporter.makeSession(
                source: source,
                chunk: chunk,
                expectedSource: expected,
                workspace: activeWorkspace
            )
            exporter = export.session
            outputURL = export.outputURL
            currentChunkURL = export.outputURL
            status = "Exporting local segment \(chunk.index + 1) of \(progress?.chunks.count ?? 0)…"
            setChunkTimeout(seconds: 600, token: token, chunk: chunk, message: "Audio segment export timed out.")
            let rendered = try await AudioChunkExporter.finish(
                session: export.session,
                source: source,
                chunk: chunk,
                expectedSource: expected,
                workspace: activeWorkspace,
                outputURL: export.outputURL
            )
            chunkTimeout?.cancel()
            chunkTimeout = nil
            guard isCurrent(token), busy else {
                _ = activeWorkspace.removeChunk(rendered)
                settleCancelledExportIfNeeded()
                return
            }
            exporter = nil
            processingTask = nil
            currentChunkURL = rendered
            recognize(rendered, chunk: chunk, token: token)
        } catch {
            chunkTimeout?.cancel()
            chunkTimeout = nil
            if let outputURL, let workspace { _ = workspace.removeChunk(outputURL) }
            exporter = nil
            processingTask = nil
            if cleanupAfterExport {
                settleCancelledExportIfNeeded()
                return
            }
            guard isCurrent(token), busy else { return }
            failCurrentChunk(token: token, message: error.localizedDescription)
        }
    }

    private func recognize(_ url: URL, chunk: AudioRecognitionChunk, token: UUID) {
        guard isCurrent(token), busy, let engine = recognizer else { return }
        let request = SFSpeechURLRecognitionRequest(url: url)
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = true
        status = "Recognizing segment \(chunk.index + 1) of \(totalSegmentCount) locally."
        setChunkTimeout(seconds: 180, token: token, chunk: chunk, message: "This audio segment timed out; completed segments are kept in this window.")
        recognition = engine.recognitionTask(with: request) { [weak self] result, failure in
            let text = result?.bestTranscription.formattedString
            let isFinal = result?.isFinal ?? false
            let words: [TimedWord] = result?.bestTranscription.segments.map {
                TimedWord(text: $0.substring, start: $0.timestamp, duration: $0.duration)
            } ?? []
            let message = failure?.localizedDescription
            Task { @MainActor in
                guard let self, self.isCurrent(token), self.busy,
                      self.currentChunk?.index == chunk.index else { return }
                if let message {
                    self.failCurrentChunk(token: token, message: message)
                    return
                }
                if let text {
                    self.currentPartial = text
                    self.refreshTranscript()
                }
                if isFinal {
                    self.finishChunk(chunk, text: text ?? "", words: words, token: token)
                }
            }
        }
    }

    private func finishChunk(_ chunk: AudioRecognitionChunk, text: String, words: [TimedWord], token: UUID) {
        guard isCurrent(token), busy, var progress else { return }
        chunkTimeout?.cancel()
        chunkTimeout = nil
        recognition = nil
        do {
            let absoluteWords = try AudioRecognitionPlan.offset(words, by: chunk.start)
            try progress.append(ChunkTranscription(index: chunk.index, text: text, words: absoluteWords))
            self.progress = progress
            transcript = progress.transcript
            rawTranscript = progress.transcript
            currentPartial = ""
            reviewed = false
            if let currentChunkURL, let workspace { _ = workspace.removeChunk(currentChunkURL) }
            currentChunkURL = nil
            currentChunk = nil
            exporter = nil
            processingTask = nil

            if progress.isComplete {
                finishRecognition()
            } else if pauseRequested {
                pauseRequested = false
                busy = false
                releaseSourceScope()
                if cleanupWorkspace() {
                    status = "Paused after segment \(progress.completed.count) of \(progress.chunks.count). Resume continues with the next segment."
                } else {
                    resumeAllowed = false
                    error = "VoiceLocal could not confirm temporary audio cleanup. Clear the session before starting another file."
                    status = "Paused, but temporary audio cleanup needs attention."
                }
            } else {
                beginNextChunk(token: token)
            }
        } catch {
            failCurrentChunk(token: token, message: error.localizedDescription)
        }
    }

    private func finishRecognition() {
        guard let progress else { return }
        chunkTimeout?.cancel()
        chunkTimeout = nil
        recognition = nil
        exporter = nil
        processingTask = nil
        currentChunk = nil
        currentChunkURL = nil
        currentPartial = ""
        transcript = progress.transcript
        rawTranscript = progress.transcript
        subtitle = try? TranscriptTiming.srt(progress.timedWords)
        busy = false
        pauseRequested = false
        final = true
        reviewed = false
        error = nil
        releaseSourceScope()
        if cleanupWorkspace() {
            status = "Recognition completed in \(progress.chunks.count) local segments. Review against the source audio before export."
        } else {
            error = "VoiceLocal could not confirm temporary audio cleanup. Clear the session before starting another file."
            status = "Recognition completed, but temporary audio cleanup needs attention."
        }
    }

    private func failBeforePlan(token: UUID, message: String) {
        guard isCurrent(token) else { return }
        generation = UUID()
        chunkTimeout?.cancel()
        chunkTimeout = nil
        busy = false
        final = false
        error = message
        status = "Recognition did not start. No cloud fallback was used."
        releaseSourceScope()
        if !cleanupWorkspace() {
            error = "\(message) VoiceLocal could not confirm temporary audio cleanup."
            status = "Recognition stopped; temporary audio cleanup needs attention."
        }
    }

    private func failCurrentChunk(token: UUID, message: String) {
        guard isCurrent(token) else { return }
        generation = UUID()
        chunkTimeout?.cancel()
        chunkTimeout = nil
        recognition?.cancel()
        recognition = nil
        processingTask?.cancel()
        processingTask = nil
        let exportWasActive = exporter != nil
        exporter?.cancelExport()
        if exportWasActive { cleanupAfterExport = true }
        exporter = nil
        busy = false
        pauseRequested = false
        currentPartial = ""
        reviewed = false
        error = message
        if !cleanupAfterExport { releaseSourceScope() }
        if !cleanupAfterExport {
            if let currentChunkURL, let workspace { _ = workspace.removeChunk(currentChunkURL) }
            currentChunkURL = nil
            currentChunk = nil
            if !cleanupWorkspace() {
                resumeAllowed = false
                error = "\(message) VoiceLocal could not confirm temporary audio cleanup."
            }
        }
        status = cleanupFailure
            ? "Incomplete transcript. Temporary audio cleanup needs attention; Resume is disabled."
            : "Incomplete transcript at segment \(progress?.nextChunk.map { $0.index + 1 } ?? 1) of \(totalSegmentCount). Completed segments remain in this window; Resume retries the unfinished segment."
    }

    private func setChunkTimeout(seconds: Int64, token: UUID, chunk: AudioRecognitionChunk, message: String) {
        chunkTimeout?.cancel()
        chunkTimeout = Task { @MainActor [weak self] in
            do { try await Task.sleep(for: .seconds(seconds)) }
            catch { return }
            guard let self, self.isCurrent(token), self.busy,
                  self.currentChunk?.index == chunk.index else { return }
            self.failCurrentChunk(token: token, message: message)
        }
    }

    private func refreshTranscript() {
        guard let progress else { return }
        let pieces = [progress.transcript, currentPartial].filter { !$0.isEmpty }
        transcript = pieces.joined(separator: " ")
        reviewed = false
    }

    private func settleCancelledExportIfNeeded() {
        guard cleanupAfterExport else { return }
        cleanupAfterExport = false
        currentChunkURL = nil
        currentChunk = nil
        exporter = nil
        processingTask = nil
        let cleaned = cleanupWorkspace()
        releaseSourceScope()
        if cleaned {
            status = "Paused. Completed segments remain in this window; Resume retries the unfinished segment."
        } else {
            resumeAllowed = false
            error = "VoiceLocal could not confirm temporary audio cleanup. Clear the session before starting another file."
            status = "Paused, but temporary audio cleanup needs attention."
        }
    }

    @discardableResult
    private func cleanupWorkspace() -> Bool {
        guard !cleanupAfterExport else { return false }
        guard let workspace else { cleanupFailure = false; return true }
        guard workspace.remove() else { cleanupFailure = true; return false }
        self.workspace = nil
        cleanupFailure = false
        return true
    }

    private func releaseSourceScope() {
        sourceScope?.stopAccessingSecurityScopedResource()
        sourceScope = nil
    }

    private func releasePlaybackScope() {
        playbackScope?.stopAccessingSecurityScopedResource()
        playbackScope = nil
    }

    private func isCurrent(_ token: UUID) -> Bool { generation == token }

    func cancel() {
        guard busy else { return }
        generation = UUID()
        fingerprintTask?.cancel()
        fingerprintTask = nil
        chunkTimeout?.cancel()
        chunkTimeout = nil
        recognition?.cancel()
        recognition = nil
        processingTask?.cancel()
        processingTask = nil
        let exportWasActive = exporter != nil
        exporter?.cancelExport()
        if exportWasActive { cleanupAfterExport = true }
        else {
            if let currentChunkURL, let workspace { _ = workspace.removeChunk(currentChunkURL) }
            currentChunkURL = nil
            currentChunk = nil
        }
        exporter = exportWasActive ? exporter : nil
        busy = false
        pauseRequested = false
        currentPartial = ""
        reviewed = false
        if !cleanupAfterExport { releaseSourceScope() }
        if !cleanupAfterExport, !cleanupWorkspace() {
            resumeAllowed = false
            error = "VoiceLocal could not confirm temporary audio cleanup. Clear the session before starting another file."
        }
        status = cleanupAfterExport
            ? "Stopping the current segment. Completed segments will be kept in this window."
            : cleanupFailure
                ? "Paused, but temporary audio cleanup needs attention; Resume is disabled."
                : progress == nil
                    ? "Cancelled before any segments were prepared. Choose audio to try again."
                    : "Paused at segment \(progress?.nextChunk.map { $0.index + 1 } ?? 1) of \(totalSegmentCount). Resume restarts the unfinished segment."
    }

    func playAudio() {
        guard !busy, consent, let audioURL else { return }
        stopPlayback()
        if audioURL.startAccessingSecurityScopedResource() { playbackScope = audioURL }
        do {
            let info = try audioURL.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey, .isSymbolicLinkKey])
            guard info.isRegularFile == true, info.isSymbolicLink != true,
                  let size = info.fileSize, Int64(size) <= AudioRecognitionPlan.maximumPlaybackBytes else {
                throw UtilityError.invalid("Source playback is limited to 64 MiB; transcription accepts files up to 512 MiB.")
            }
            let device = try AVAudioPlayer(contentsOf: audioURL)
            guard device.prepareToPlay() else { throw UtilityError.invalid("Could not prepare this audio for playback.") }
            let token = playbackLifecycle.start()
            let delegate = AudioPlaybackDelegate(
                token: token,
                onFinish: { [weak self] token, successfully in
                    self?.playbackDidFinish(token: token, successfully: successfully)
                },
                onDecodeError: { [weak self] token, message in
                    self?.playbackDidFail(token: token, message: message)
                }
            )
            device.delegate = delegate
            player = device
            playbackDelegate = delegate
            guard device.play() else {
                stopPlayback()
                throw UtilityError.invalid("Could not play this audio.")
            }
            observeSleepDuringPlayback(token: token)
            status = "Playing source audio. Press Stop when finished."
        } catch { stopPlayback(); self.error = error.localizedDescription }
    }

    func stopPlayback() {
        removePlaybackSleepObserver()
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
        removePlaybackSleepObserver()
        player?.delegate = nil
        player = nil
        playbackDelegate = nil
        releasePlaybackScope()
        status = successfully ? "Source audio playback finished." : "Source audio playback did not finish."
    }

    private func playbackDidFail(token: UUID, message: String) {
        guard playbackLifecycle.finish(token: token) else { return }
        removePlaybackSleepObserver()
        let activePlayer = player
        player = nil
        playbackDelegate = nil
        activePlayer?.delegate = nil
        activePlayer?.stop()
        releasePlaybackScope()
        error = message
        status = "Playback stopped. The source audio remains unchanged."
    }

    private func observeSleepDuringPlayback(token: UUID) {
        removePlaybackSleepObserver()
        playbackSleepObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.willSleepNotification,
            object: NSWorkspace.shared,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.playbackLifecycle.matches(token: token) else { return }
                self.stopPlayback()
                self.status = "Playback stopped before this Mac goes to sleep."
            }
        }
    }

    private func removePlaybackSleepObserver() {
        guard let playbackSleepObserver else { return }
        NSWorkspace.shared.notificationCenter.removeObserver(playbackSleepObserver)
        self.playbackSleepObserver = nil
    }

    func clear() {
        guard canClear, resetSessionState() else { return }
        audioURL = nil
        transcript = ""
        rawTranscript = ""
        subtitle = nil
        final = false
        reviewed = false
        error = nil
        status = "Session cleared."
    }

    @discardableResult
    private func resetSessionState() -> Bool {
        guard canClear else { return false }
        stopPlayback()
        guard cleanupWorkspace() else {
            error = "VoiceLocal could not confirm temporary audio cleanup. The session was kept so it can be retried."
            status = "Temporary audio cleanup needs attention."
            return false
        }
        generation = UUID()
        fingerprintTask?.cancel()
        fingerprintTask = nil
        chunkTimeout?.cancel()
        chunkTimeout = nil
        recognition?.cancel()
        recognition = nil
        processingTask?.cancel()
        processingTask = nil
        exporter?.cancelExport()
        exporter = nil
        cleanupAfterExport = false
        cleanupFailure = false
        releaseSourceScope()
        sourceFingerprint = nil
        progress = nil
        currentChunk = nil
        currentChunkURL = nil
        currentPartial = ""
        sessionLanguage = ""
        pauseRequested = false
        resumeAllowed = true
        busy = false
        final = false
        reviewed = false
        error = nil
        return true
    }
}
