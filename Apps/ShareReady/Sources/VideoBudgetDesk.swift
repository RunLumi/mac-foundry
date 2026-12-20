import SwiftUI
import AVKit
@preconcurrency import AVFoundation
import Foundation
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

struct VideoBudgetResult: Sendable {
    let data: Data
    let originalBytes: Int
    let duration: Double
    let preset: String
    let sourceHadAudio: Bool
    let preview: VideoPreviewLease
}

final class VideoPreviewLease: @unchecked Sendable {
    let directory: URL
    let fileURL: URL
    private let lock = NSLock()
    private var removed = false

    init(directory: URL, fileURL: URL) {
        self.directory = directory
        self.fileURL = fileURL
    }

    static func makeDirectory(
        in temporaryDirectory: URL = FileManager.default.temporaryDirectory,
        id: UUID = UUID(),
        processIdentifier: Int32 = Int32(ProcessInfo.processInfo.processIdentifier),
        createdAt: Date = Date()
    ) throws -> URL {
        try ShareReadyTempRecovery.makeJobDirectory(
            in: temporaryDirectory,
            id: id,
            processIdentifier: processIdentifier,
            createdAt: createdAt
        )
    }

    @discardableResult
    func remove() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard !removed else { return true }
        guard ShareReadyTempRecovery.removeLease(directory: directory, fileURL: fileURL) else { return false }
        removed = true
        return true
    }

    deinit { _ = remove() }
}

enum VideoBudget {
    static func compress(_ url: URL, limit: Int) async throws -> VideoBudgetResult {
        let granted = url.startAccessingSecurityScopedResource()
        defer { if granted { url.stopAccessingSecurityScopedResource() } }
        let info = try url.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey, .isSymbolicLinkKey])
        guard info.isRegularFile == true, info.isSymbolicLink != true, let bytes = info.fileSize, bytes <= 512 * 1024 * 1024 else {
            throw UtilityError.invalid("Select a regular video of at most 512 MiB.")
        }
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration).seconds
        let sourceVideoTracks = try await asset.loadTracks(withMediaType: .video)
        let sourceAudioTracks = try await asset.loadTracks(withMediaType: .audio)
        guard duration.isFinite, duration > 0, duration <= 300, !sourceVideoTracks.isEmpty else {
            throw UtilityError.invalid("Choose a readable video of at most five minutes.")
        }
        let root = try VideoPreviewLease.makeDirectory()
        var preserveRoot = false
        defer { if !preserveRoot { _ = ShareReadyTempRecovery.removeActiveJob(directory: root) } }
        let presets = [(AVAssetExportPreset1280x720, "720p"), (AVAssetExportPreset960x540, "540p"),
                       (AVAssetExportPreset640x480, "480p"), (AVAssetExportPresetLowQuality, "Low quality")]
        for (index, preset) in presets.enumerated() {
            try Task.checkCancellation()
            guard let exporter = AVAssetExportSession(asset: asset, presetName: preset.0),
                  exporter.supportedFileTypes.contains(.mp4) else { continue }
            let output = root.appendingPathComponent("attempt-\(index).mp4")
            guard ShareReadyTempRecovery.validateActiveJobDirectory(root) else {
                throw UtilityError.invalid("The private preview folder changed; compression stopped.")
            }
            exporter.fileLengthLimit = Int64(limit)
            do {
                try await exporter.export(to: output, as: .mp4)
            } catch {
                guard ShareReadyTempRecovery.removeAttempt(directory: root, fileURL: output) else {
                    throw UtilityError.invalid("ShareReady could not safely remove a failed preview attempt; compression stopped.")
                }
                try Task.checkCancellation()
                continue
            }
            try Task.checkCancellation()
            guard ShareReadyTempRecovery.validateActiveJobDirectory(root) else {
                throw UtilityError.invalid("The private preview folder changed during export; output was rejected.")
            }
            let result = AVURLAsset(url: output)
            let actual = try await result.load(.duration).seconds
            let resultVideoTracks = try await result.loadTracks(withMediaType: .video)
            let resultAudioTracks = try await result.loadTracks(withMediaType: .audio)
            let audioRetained = sourceAudioTracks.isEmpty || !resultAudioTracks.isEmpty
            guard actual.isFinite, abs(actual - duration) < max(0.15, duration * 0.005),
                  !resultVideoTracks.isEmpty, audioRetained,
                  let size = try output.resourceValues(forKeys: [.fileSizeKey]).fileSize, size <= limit else {
                guard ShareReadyTempRecovery.removeAttempt(directory: root, fileURL: output) else {
                    throw UtilityError.invalid("ShareReady could not safely remove an invalid preview attempt; compression stopped.")
                }
                continue
            }
            let data = try BatchFiles.readBounded(output, maximum: limit)
            try Task.checkCancellation()
            let preview = VideoPreviewLease(directory: root, fileURL: output)
            preserveRoot = true
            return VideoBudgetResult(data: data, originalBytes: bytes, duration: actual, preset: preset.1, sourceHadAudio: !sourceAudioTracks.isEmpty, preview: preview)
        }
        throw UtilityError.invalid("Could not produce a complete MP4 under this limit. Choose a shorter source or larger budget.")
    }
}

struct VideoBudgetDesk: View {
    @State private var job = UtilityJob<VideoBudgetResult>()
    @State private var input: URL?
    @State private var budget = 10_000_000
    @State private var saved: URL?
    @State private var previewLease: VideoPreviewLease?
    @State private var previewPlayer: AVPlayer?
    @State private var previewCleanupBlocked = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            WorkspaceTitle(String(localized: "Fit a video attachment"))
            ProductNotice(String(localized: "Lossy MP4 export; up to five minutes and 512 MiB input. Attempts supported presets and refuses outputs outside the byte budget or with materially shorter duration. Readback checks the byte limit, duration, a video track and retention of any source audio track. Use playback controls to review picture and sound before saving; no automated check certifies fidelity."))
            HStack {
                Button("Choose video", systemImage: "film") {
                    if let url = UtilityPicker.files([.movie]).first {
                        resetOutput()
                        input = url
                    }
                }.disabled(job.busy)
                Text(input?.lastPathComponent ?? String(localized: "No video selected")).textSelection(.enabled)
                Spacer()
                Picker("Limit", selection: $budget) {
                    Text("5 MB").tag(5_000_000); Text("10 MB").tag(10_000_000)
                    Text("25 MB").tag(25_000_000); Text("50 MB").tag(50_000_000)
                }.fixedSize().disabled(job.busy).onChange(of: budget) { _, _ in resetOutput() }
            }
            Button("Compress video") {
                guard let input, resetOutput() else { return }
                let limit = budget
                job.run(String(localized: "Trying compatible export presets…")) { try await VideoBudget.compress(input, limit: limit) }
            }.buttonStyle(.borderedProminent).disabled(input == nil || job.busy || previewCleanupBlocked)
            if let result = job.result {
                GroupBox(String(localized: "Output review")) {
                    VStack(alignment: .leading, spacing: 8) {
                        if let previewPlayer {
                            VideoPlayer(player: previewPlayer)
                                .frame(minHeight: 180, idealHeight: 240, maxHeight: 300)
                                .accessibilityLabel(String(localized: "Compressed video preview"))
                        }
                        Text(result.sourceHadAudio
                            ? String(localized: "Play the preview to check picture and sound before sharing.")
                            : String(localized: "Play the preview to check the picture before sharing."))
                            .font(.callout).foregroundStyle(.foundrySecondary)
                        if result.sourceHadAudio { Text(String(localized: "Source audio track retained · listen before sharing.")).font(.callout).foregroundStyle(.foundrySecondary) }
                        Text(Int64(result.data.count), format: .byteCount(style: .file)).font(.largeTitle)
                        Text(ShareReadyText.videoReadback(duration: result.duration, preset: result.preset))
                        Text(ShareReadyText.videoOriginal(bytes: result.originalBytes))
                        Button("Save new MP4…") {
                            guard let destination = UtilityPicker.destination(ShareReadyNaming.outputName(for: input, ext: "mp4"), type: .mpeg4Movie) else { return }
                            do { try LocalFiles.exportNew(result.data, to: destination); saved = destination }
                            catch { job.error = error.localizedDescription }
                        }.disabled(previewPlayer == nil || previewCleanupBlocked)
                        if let saved { Button("Reveal saved video") { UtilityPicker.reveal(saved) } }
                    }.padding(8).frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            Spacer()
            UtilityJobStatus(job)
        }
        .foundryWorkspace()
        .onChange(of: job.result?.preview.fileURL) { _, url in
            guard let url, let preview = job.result?.preview else { return }
            previewLease = preview
            previewPlayer = AVPlayer(url: url)
        }
        .onDisappear {
            job.cancel()
            _ = releasePreview()
            job.reset()
        }
    }

    @discardableResult
    private func resetOutput() -> Bool {
        let removed = releasePreview()
        job.reset()
        saved = nil
        previewCleanupBlocked = !removed
        job.error = removed ? nil : String(localized: "ShareReady could not remove its temporary video preview. The next compression is paused until cleanup succeeds.")
        return removed
    }

    private func releasePreview() -> Bool {
        previewPlayer?.pause()
        previewPlayer?.replaceCurrentItem(with: nil)
        previewPlayer = nil
        guard let previewLease else { return true }
        guard previewLease.remove() else { return false }
        self.previewLease = nil
        return true
    }
}
