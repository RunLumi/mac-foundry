@preconcurrency import AVFoundation
import Foundation
import FoundryUI
import Observation
import UniformTypeIdentifiers

/// One trim workspace: the source video, its range, the format, the preview and both jobs.
/// The window, the Trim menu and the drop target all act through this model.
@MainActor @Observable final class TrimSession {
    /// Step sizes for the Trim menu's nudge commands, in seconds.
    static let coarseNudge = 1.0
    static let fineNudge = 0.1

    private(set) var inspection = UtilityJob<MediaInfo>()
    private(set) var export = UtilityJob<TrimResult>()
    var source: URL?
    /// Nil until the source has been inspected.
    var range: TrimRange?
    var format = TrimFormat.mov
    var player: AVPlayer?
    var dropError: String?
    private var previewScope: URL?
    /// The boundary observer that stops range playback, with the player that registered it.
    @ObservationIgnored private var rangeStopObserver: (player: AVPlayer, token: Any)?

    var hasVideo: Bool { inspection.result != nil && source != nil }
    var busy: Bool { inspection.busy || export.busy }
    /// Playhead and range edits: a video is loaded and no export is running.
    var canEditRange: Bool { hasVideo && !export.busy }
    var canExportClip: Bool { canEditRange && (range?.canExport ?? false) }

    func chooseAndOpen() {
        guard !busy, let url = UtilityPicker.files([.movie]).first else { return }
        open(url)
    }

    func open(_ url: URL) {
        guard !busy else { return }
        closePreview()
        source = url
        range = nil
        dropError = nil
        export.reset()
        inspection.run(String(localized: "Reading video duration and tracks…")) { try await VideoTrim.inspect(url) }
    }

    func handleDrop(_ urls: [URL]) {
        guard !busy else {
            dropError = String(localized: "Wait for the current job to finish before opening another video.")
            return
        }
        switch VideoDrop.accept(urls) {
        case .success(let url): open(url)
        case .failure(let error): dropError = error.message
        }
    }

    /// Called once the inspection has a duration: the whole video becomes the range and the preview opens.
    func inspected(duration: Double) {
        range = .whole(duration: duration)
        if let source { openPreview(source) }
    }

    func markStartAtPlayhead() {
        guard canEditRange, let player, let current = range else { return }
        stopRangePlayback()
        range = current.marking(start: player.currentTime().seconds)
        resetExportIfIdle()
    }

    func markEndAtPlayhead() {
        guard canEditRange, let player, let current = range else { return }
        stopRangePlayback()
        range = current.marking(end: player.currentTime().seconds)
        resetExportIfIdle()
    }

    func goToStart() { seek(to: range?.start) }
    func goToEnd() { seek(to: range?.end) }

    func nudgeStart(by step: Double) {
        guard canEditRange, let current = range else { return }
        stopRangePlayback()
        range = current.nudging(start: step)
        resetExportIfIdle()
    }

    func nudgeEnd(by step: Double) {
        guard canEditRange, let current = range else { return }
        stopRangePlayback()
        range = current.nudging(end: step)
        resetExportIfIdle()
    }

    func resetRange() {
        guard canEditRange, let duration = range?.duration else { return }
        stopRangePlayback()
        range = .whole(duration: duration)
        resetExportIfIdle()
    }

    /// Raw typed or dragged values: no swap, so the user can type the end before the start.
    func setStart(_ value: Double) {
        guard let current = range, value.isFinite else { return }
        stopRangePlayback()
        range = TrimRange(start: min(max(value, 0), current.duration), end: current.end, duration: current.duration)
        resetExportIfIdle()
    }

    func setEnd(_ value: Double) {
        guard let current = range, value.isFinite else { return }
        stopRangePlayback()
        range = TrimRange(start: current.start, end: min(max(value, 0), current.duration), duration: current.duration)
        resetExportIfIdle()
    }

    /// Plays the selected range from its start and pauses at its end.
    func playRange() {
        guard canEditRange, let player, let window = range?.playbackWindow else { return }
        stopRangePlayback()
        let stopTime = CMTime(seconds: window.upperBound, preferredTimescale: 600)
        let token = player.addBoundaryTimeObserver(forTimes: [NSValue(time: stopTime)], queue: .main) { [weak self] in
            MainActor.assumeIsolated { self?.finishRangePlayback() }
        }
        rangeStopObserver = (player, token)
        player.seek(
            to: CMTime(seconds: window.lowerBound, preferredTimescale: 600),
            toleranceBefore: .zero,
            toleranceAfter: .zero
        )
        player.play()
    }

    func resetExportIfIdle() {
        if !export.busy { export.reset() }
    }

    func exportNewClip() {
        guard canExportClip, let source, let range else { return }
        let from = range.start, to = range.end, container = format
        let name = TrimNaming.suggestedName(source: source, start: from, end: to, format: container)
        guard let destination = UtilityPicker.destination(name, type: format.type) else { return }
        player?.pause()
        export.run(String(localized: "Exporting with passthrough…"), publishesExternalChanges: true) {
            try await VideoTrim.export(source, start: from, end: to, destination: destination, format: container)
        }
    }

    func teardown() {
        inspection.cancel()
        export.cancel()
        closePreview()
    }

    private func seek(to target: Double?) {
        guard let player, let target, target.isFinite, let duration = range?.duration else { return }
        player.seek(to: CMTime(seconds: min(max(target, 0), duration), preferredTimescale: 600))
    }

    /// Called when playback reaches the end of the range: pause and drop the boundary observer.
    private func finishRangePlayback() {
        rangeStopObserver?.player.pause()
        stopRangePlayback()
    }

    /// Removes the range-end observer from the player that registered it. Does not pause playback.
    private func stopRangePlayback() {
        guard let observer = rangeStopObserver else { return }
        observer.player.removeTimeObserver(observer.token)
        rangeStopObserver = nil
    }

    private func openPreview(_ url: URL) {
        closePreview()
        if url.startAccessingSecurityScopedResource() { previewScope = url }
        player = AVPlayer(url: url)
    }

    private func closePreview() {
        stopRangePlayback()
        player?.pause()
        player = nil
        previewScope?.stopAccessingSecurityScopedResource()
        previewScope = nil
    }
}
