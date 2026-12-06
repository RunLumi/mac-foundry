import SwiftUI
@preconcurrency import AVFoundation
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

private struct VideoBudgetResult: Sendable {
    let data: Data
    let originalBytes: Int
    let duration: Double
    let preset: String
}
private enum VideoBudget {
    static func compress(_ url: URL, limit: Int) async throws -> VideoBudgetResult {
        let granted = url.startAccessingSecurityScopedResource()
        defer { if granted { url.stopAccessingSecurityScopedResource() } }
        let info = try url.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey, .isSymbolicLinkKey])
        guard info.isRegularFile == true, info.isSymbolicLink != true, let bytes = info.fileSize, bytes <= 512 * 1024 * 1024 else {
            throw UtilityError.invalid("Select a regular video of at most 512 MiB.")
        }
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration).seconds
        guard duration.isFinite, duration > 0, duration <= 300,
              !(try await asset.loadTracks(withMediaType: .video)).isEmpty else {
            throw UtilityError.invalid("Choose a readable video of at most five minutes.")
        }
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("ShareReady-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }
        let presets = [(AVAssetExportPreset1280x720, "720p"), (AVAssetExportPreset960x540, "540p"),
                       (AVAssetExportPreset640x480, "480p"), (AVAssetExportPresetLowQuality, "Low quality")]
        for (index, preset) in presets.enumerated() {
            try Task.checkCancellation()
            guard let exporter = AVAssetExportSession(asset: asset, presetName: preset.0),
                exporter.supportedFileTypes.contains(.mp4) else { continue }
            let output = root.appendingPathComponent("attempt-\(index).mp4")
            exporter.fileLengthLimit = Int64(limit)
            do { try await exporter.export(to: output, as: .mp4) }
            catch {
                try? FileManager.default.removeItem(at: output)
                try Task.checkCancellation()
                continue
            }
            try Task.checkCancellation()
            defer { try? FileManager.default.removeItem(at: output) }
            let result = AVURLAsset(url: output)
            let actual = try await result.load(.duration).seconds
            let resultTracks = try await result.loadTracks(withMediaType: .video)
            guard actual.isFinite, abs(actual - duration) < max(0.15, duration * 0.005), !resultTracks.isEmpty,
                  let size = try output.resourceValues(forKeys: [.fileSizeKey]).fileSize, size <= limit else { continue }
            let data = try BatchFiles.readBounded(output, maximum: limit)
            return VideoBudgetResult(data: data, originalBytes: bytes, duration: actual, preset: preset.1)
        }
        throw UtilityError.invalid("Could not produce a complete MP4 under this limit. Choose a shorter source or larger budget.")
    }
}
struct VideoBudgetDesk: View {
    @State private var job = UtilityJob<VideoBudgetResult>()
    @State private var input: URL?
    @State private var budget = 10_000_000
    @State private var saved: URL?
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Fit a video attachment").font(.title2.weight(.semibold))
            ProductNotice("Lossy MP4 export; up to five minutes and 512 MiB input. Attempts supported presets and refuses outputs outside the byte budget or with materially shorter duration. Check picture and sound before sharing.")
            HStack {
                Button("Choose video", systemImage: "film") {
                    if let url = UtilityPicker.files([.movie]).first { input = url; job.reset(); saved = nil }
                }.disabled(job.busy)
                Text(input?.lastPathComponent ?? "No video selected").textSelection(.enabled)
                Spacer()
                Picker("Limit", selection: $budget) {
                    Text("5 MB").tag(5_000_000); Text("10 MB").tag(10_000_000)
                    Text("25 MB").tag(25_000_000); Text("50 MB").tag(50_000_000)
                }.fixedSize().disabled(job.busy).onChange(of: budget) { _, _ in job.reset(); saved = nil }
            }
            Button("Compress video") {
                guard let input else { return }
                let limit = budget; saved = nil
                job.run("Trying compatible export presets…") { try await VideoBudget.compress(input, limit: limit) }
            }.buttonStyle(.borderedProminent).disabled(input == nil || job.busy)
            if let result = job.result {
                GroupBox("Output readback") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(Int64(result.data.count), format: .byteCount(style: .file)).font(.largeTitle)
                        Text("\(result.duration, format: .number.precision(.fractionLength(2))) seconds · \(result.preset) preset")
                        Text("Original: \(result.originalBytes.formatted(.byteCount(style: .file)))")
                        Button("Save new MP4…") {
                            guard let destination = UtilityPicker.destination("ShareReady.mp4", type: .mpeg4Movie) else { return }
                            do { try LocalFiles.exportNew(result.data, to: destination); saved = destination }
                            catch { job.error = error.localizedDescription }
                        }
                        if let saved { Button("Reveal video for review") { UtilityPicker.reveal(saved) } }
                    }.padding(8).frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            Spacer()
            UtilityJobStatus(job)
        }.padding(20).onDisappear { job.cancel() }
    }
}
