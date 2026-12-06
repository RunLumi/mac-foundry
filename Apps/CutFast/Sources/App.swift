import SwiftUI
@preconcurrency import AVFoundation
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

private struct MediaInfo: Sendable {
    let duration: Double
    let bytes: Int
}
private struct TrimResult: Sendable {
    let destination: URL
    let duration: Double
    let requested: Double
}
private enum VideoTrim {
    static func inspect(_ url: URL) async throws -> MediaInfo {
        let granted = url.startAccessingSecurityScopedResource()
        defer { if granted { url.stopAccessingSecurityScopedResource() } }
        let info = try url.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey, .isSymbolicLinkKey])
        guard info.isRegularFile == true, info.isSymbolicLink != true,
              let bytes = info.fileSize, bytes <= 2 * 1024 * 1024 * 1024 else {
            throw UtilityError.invalid("Select a regular video file of at most 2 GiB.")
        }
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration).seconds
        let video = try await asset.loadTracks(withMediaType: .video)
        guard duration.isFinite, duration > 0, duration <= 14_400, !video.isEmpty else {
            throw UtilityError.invalid("Select a readable video up to four hours long.")
        }
        return MediaInfo(duration: duration, bytes: bytes)
    }
    static func export(_ url: URL, start: Double, end: Double, destination: URL) async throws -> TrimResult {
        let granted = url.startAccessingSecurityScopedResource()
        defer { if granted { url.stopAccessingSecurityScopedResource() } }
        let outGranted = destination.startAccessingSecurityScopedResource()
        defer { if outGranted { destination.stopAccessingSecurityScopedResource() } }
        guard url.standardizedFileURL != destination.standardizedFileURL,
              !FileManager.default.fileExists(atPath: destination.path) else {
            throw UtilityError.invalid("Choose a new destination. Existing files are never replaced.")
        }
        let info = try await inspect(url)
        guard start.isFinite, end.isFinite, start >= 0, end > start, end <= info.duration,
              end - start >= 0.1 else { throw UtilityError.invalid("Choose an interval of at least 0.1 seconds within the video.") }
        let asset = AVURLAsset(url: url)
        guard let exporter = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetPassthrough),
              exporter.supportedFileTypes.contains(.mov) else {
            throw UtilityError.invalid("This video cannot be exported as MOV using passthrough. No re-encoding fallback.")
        }
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("CutFast-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }
        let temp = root.appendingPathComponent("trim.mov")
        exporter.timeRange = CMTimeRange(start: CMTime(seconds: start, preferredTimescale: 60000),
                                          end: CMTime(seconds: end, preferredTimescale: 60000))
        try Task.checkCancellation()
        try await exporter.export(to: temp, as: .mov)
        try Task.checkCancellation()
        let outputAsset = AVURLAsset(url: temp)
        let actual = try await outputAsset.load(.duration).seconds
        let tracks = try await outputAsset.loadTracks(withMediaType: .video)
        guard actual.isFinite, actual > 0, !tracks.isEmpty else {
            throw UtilityError.invalid("Export did not pass basic video readback. No destination published.")
        }
        // Stage in the chosen destination directory, then publish without replacing another file.
        // Signed sandbox access to the staging location must be verified before release.
        let stage = destination.deletingLastPathComponent().appendingPathComponent(".cutfast-\(UUID().uuidString).mov")
        defer { try? FileManager.default.removeItem(at: stage) }
        try FileManager.default.copyItem(at: temp, to: stage)
        try Task.checkCancellation()
        try FileManager.default.moveItem(at: stage, to: destination)
        return TrimResult(destination: destination, duration: actual, requested: end - start)
    }
}
@main struct CutFastApp: App {
    var body: some Scene { WindowGroup { TrimDesk().frame(minWidth: 680, minHeight: 460) }.defaultSize(width: 850, height: 540) }
}
struct TrimDesk: View {
    @State private var inspection = UtilityJob<MediaInfo>()
    @State private var export = UtilityJob<TrimResult>()
    @State private var source: URL?
    @State private var start = 0.0
    @State private var end = 0.0
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Trim a video").font(.title2.weight(.semibold))
                Spacer()
                Button("Open video", systemImage: "film") {
                    guard let url = UtilityPicker.files([.movie]).first else { return }
                    source = url; start = 0; end = 0; export.reset()
                    inspection.run("Reading video duration and tracks…") { try await VideoTrim.inspect(url) }
                }.keyboardShortcut("o", modifiers: .command).disabled(inspection.busy || export.busy)
            }
            ProductNotice("Passthrough MOV only. No re-encoding fallback. Keyframes and container behavior may change the exact interval; check the exported clip before relying on it.")
            if let info = inspection.result, let source {
                Text(source.lastPathComponent).font(.headline).textSelection(.enabled)
                Text("\(info.duration, format: .number.precision(.fractionLength(2))) seconds").foregroundStyle(.secondary)
                GroupBox("Trim range in seconds") {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Start")
                            Slider(value: $start, in: 0...info.duration).accessibilityLabel("Start time")
                            TextField("Start seconds", value: $start, format: .number).frame(width: 100)
                        }
                        HStack {
                            Text("End")
                            Slider(value: $end, in: 0...info.duration).accessibilityLabel("End time")
                            TextField("End seconds", value: $end, format: .number).frame(width: 100)
                        }
                        Text("Requested length: \(max(0, end - start), format: .number.precision(.fractionLength(2))) s").monospacedDigit()
                    }.padding(8).disabled(export.busy)
                }
                Button("Export new MOV…") {
                    guard let destination = UtilityPicker.destination("Trimmed.mov", type: .quickTimeMovie) else { return }
                    let from = start, to = end
                    export.run("Exporting with passthrough…") { try await VideoTrim.export(source, start: from, end: to, destination: destination) }
                }.buttonStyle(.borderedProminent).disabled(export.busy || start < 0 || end > info.duration || end - start < 0.1 || !start.isFinite || !end.isFinite)
                if let result = export.result {
                    Text("Saved \(result.destination.lastPathComponent). Readback duration: \(result.duration, format: .number.precision(.fractionLength(2))) s; requested: \(result.requested, format: .number.precision(.fractionLength(2))) s.")
                        .textSelection(.enabled)
                    Button("Reveal exported video") { UtilityPicker.reveal(result.destination) }
                }
                Spacer()
            } else { ContentUnavailableView("Choose a local video", systemImage: "film", description: Text("Set start and end times; save a separate clip.")) }
            UtilityJobStatus(inspection)
            UtilityJobStatus(export)
        }.padding(20).onChange(of: inspection.result?.duration) { _, duration in if let duration { start = 0; end = duration } }
            .onChange(of: start) { _, _ in if !export.busy { export.reset() } }
            .onChange(of: end) { _, _ in if !export.busy { export.reset() } }
            .onDisappear { inspection.cancel(); export.cancel() }
    }
}
