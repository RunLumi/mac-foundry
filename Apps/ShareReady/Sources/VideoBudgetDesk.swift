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

    static func makeDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("ShareReady-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: false,
            attributes: [.posixPermissions: 0o700]
        )
        return directory
    }

    @discardableResult
    func remove() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard !removed else { return true }

        let fileManager = FileManager.default
        let temporaryDirectory = fileManager.temporaryDirectory.standardizedFileURL
        let standardizedDirectory = directory.standardizedFileURL
        let standardizedFile = fileURL.standardizedFileURL
        let prefix = "ShareReady-"
        guard standardizedDirectory.deletingLastPathComponent().path == temporaryDirectory.path,
              standardizedDirectory.lastPathComponent.hasPrefix(prefix),
              UUID(uuidString: String(standardizedDirectory.lastPathComponent.dropFirst(prefix.count))) != nil,
              standardizedFile.deletingLastPathComponent().path == standardizedDirectory.path,
              standardizedFile.lastPathComponent.hasPrefix("attempt-"),
              standardizedFile.pathExtension == "mp4" else { return false }

        if !fileManager.fileExists(atPath: standardizedDirectory.path) {
            removed = true
            return true
        }
        guard let directoryValues = try? standardizedDirectory.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey]),
              directoryValues.isDirectory == true,
              directoryValues.isSymbolicLink != true,
              let entries = try? fileManager.contentsOfDirectory(
                at: standardizedDirectory,
                includingPropertiesForKeys: [.isRegularFileKey, .isSymbolicLinkKey]
              ) else { return false }

        for entry in entries {
            guard entry.standardizedFileURL.path == standardizedFile.path,
                  let values = try? entry.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey]),
                  values.isRegularFile == true,
                  values.isSymbolicLink != true else { return false }
        }

        do {
            try fileManager.removeItem(at: standardizedDirectory)
            removed = true
            return true
        } catch {
            return false
        }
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
        defer { if !preserveRoot { try? FileManager.default.removeItem(at: root) } }
        let presets = [(AVAssetExportPreset1280x720, "720p"), (AVAssetExportPreset960x540, "540p"),
                       (AVAssetExportPreset640x480, "480p"), (AVAssetExportPresetLowQuality, "Low quality")]
        for (index, preset) in presets.enumerated() {
            try Task.checkCancellation()
            guard let exporter = AVAssetExportSession(asset: asset, presetName: preset.0),
                  exporter.supportedFileTypes.contains(.mp4) else { continue }
            let output = root.appendingPathComponent("attempt-\(index).mp4")
            exporter.fileLengthLimit = Int64(limit)
            do {
                try await exporter.export(to: output, as: .mp4)
            } catch {
                try? FileManager.default.removeItem(at: output)
                try Task.checkCancellation()
                continue
            }
            try Task.checkCancellation()
            let result = AVURLAsset(url: output)
            let actual = try await result.load(.duration).seconds
            let resultVideoTracks = try await result.loadTracks(withMediaType: .video)
            let resultAudioTracks = try await result.loadTracks(withMediaType: .audio)
            let audioRetained = sourceAudioTracks.isEmpty || !resultAudioTracks.isEmpty
            guard actual.isFinite, abs(actual - duration) < max(0.15, duration * 0.005),
                  !resultVideoTracks.isEmpty, audioRetained,
                  let size = try output.resourceValues(forKeys: [.fileSizeKey]).fileSize, size <= limit else {
                try? FileManager.default.removeItem(at: output)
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
            Text("Fit a video attachment").font(.title2.weight(.semibold))
            ProductNotice("Lossy MP4 export; up to five minutes and 512 MiB input. Attempts supported presets and refuses outputs outside the byte budget or with materially shorter duration. Readback checks the byte limit, duration, a video track and retention of any source audio track. Use playback controls to review picture and sound before saving; no automated check certifies fidelity.")
            HStack {
                Button("Choose video", systemImage: "film") {
                    if let url = UtilityPicker.files([.movie]).first {
                        resetOutput()
                        input = url
                    }
                }.disabled(job.busy)
                Text(input?.lastPathComponent ?? "No video selected").textSelection(.enabled)
                Spacer()
                Picker("Limit", selection: $budget) {
                    Text("5 MB").tag(5_000_000); Text("10 MB").tag(10_000_000)
                    Text("25 MB").tag(25_000_000); Text("50 MB").tag(50_000_000)
                }.fixedSize().disabled(job.busy).onChange(of: budget) { _, _ in resetOutput() }
            }
            Button("Compress video") {
                guard let input, resetOutput() else { return }
                let limit = budget
                job.run("Trying compatible export presets…") { try await VideoBudget.compress(input, limit: limit) }
            }.buttonStyle(.borderedProminent).disabled(input == nil || job.busy || previewCleanupBlocked)
            if let result = job.result {
                GroupBox("Output review") {
                    VStack(alignment: .leading, spacing: 8) {
                        if let previewPlayer {
                            VideoPlayer(player: previewPlayer)
                                .frame(minHeight: 180, idealHeight: 240, maxHeight: 300)
                                .accessibilityLabel("Compressed video preview")
                        }
                        Text(result.sourceHadAudio
                            ? "Play the preview to check picture and sound before sharing."
                            : "Play the preview to check the picture before sharing.")
                            .font(.callout).foregroundStyle(.secondary)
                        if result.sourceHadAudio { Text("Audio track retained · listen before sharing.").font(.callout).foregroundStyle(.secondary) }
                        if result.sourceHadAudio { Text("Source audio track retained · listen before sharing.").font(.callout).foregroundStyle(.secondary) }
                        Text(Int64(result.data.count), format: .byteCount(style: .file)).font(.largeTitle)
                        Text("\(result.duration, format: .number.precision(.fractionLength(2))) seconds · \(result.preset) preset")
                        Text("Original: \(result.originalBytes.formatted(.byteCount(style: .file)))")
                        Button("Save new MP4…") {
                            guard let destination = UtilityPicker.destination("ShareReady.mp4", type: .mpeg4Movie) else { return }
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
        .padding(20)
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
        job.error = removed ? nil : "ShareReady could not remove its temporary video preview. The next compression is paused until cleanup succeeds."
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
