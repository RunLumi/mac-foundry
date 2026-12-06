import SwiftUI
@preconcurrency import AVFoundation
import AVKit
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

private enum TrimFormat: String, CaseIterable, Identifiable, Sendable {
    case mov = "MOV", mp4 = "MP4"
    var id: String { rawValue }
    var fileType: AVFileType { self == .mov ? .mov : .mp4 }
    var type: UTType { self == .mov ? .quickTimeMovie : .mpeg4Movie }
    var ext: String { rawValue.lowercased() }
}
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
    static func export(_ url: URL, start: Double, end: Double, destination: URL, format: TrimFormat) async throws -> TrimResult {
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
              exporter.supportedFileTypes.contains(format.fileType) else {
            throw UtilityError.invalid("This video cannot be exported in the selected format using passthrough. No re-encoding fallback.")
        }
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("CutFast-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }
        let temp = root.appendingPathComponent("trim." + format.ext)
        exporter.timeRange = CMTimeRange(start: CMTime(seconds: start, preferredTimescale: 60000),
                                          end: CMTime(seconds: end, preferredTimescale: 60000))
        try Task.checkCancellation()
        try await exporter.export(to: temp, as: format.fileType)
        try Task.checkCancellation()
        let outputAsset = AVURLAsset(url: temp)
        let actual = try await outputAsset.load(.duration).seconds
        let tracks = try await outputAsset.loadTracks(withMediaType: .video)
        guard actual.isFinite, actual > 0, !tracks.isEmpty else {
            throw UtilityError.invalid("Export did not pass basic video readback. No destination published.")
        }
        // Stage in the chosen destination directory, then publish without replacing another file.
        // Signed sandbox access to the staging location must be verified before release.
        let stage = destination.deletingLastPathComponent().appendingPathComponent(".cutfast-\(UUID().uuidString)." + format.ext)
        defer { try? FileManager.default.removeItem(at: stage) }
        try FileManager.default.copyItem(at: temp, to: stage)
        try Task.checkCancellation()
        try FileManager.default.moveItem(at: stage, to: destination)
        return TrimResult(destination: destination, duration: actual, requested: end - start)
    }
}
@main struct CutFastApp: App {
    var body: some Scene { WindowGroup { TrimDesk().frame(minWidth: 720, minHeight: 620) }.defaultSize(width: 900, height: 780) }
}
struct TrimDesk: View {
    @State private var inspection = UtilityJob<MediaInfo>()
    @State private var export = UtilityJob<TrimResult>()
    @State private var source: URL?
    @State private var start = 0.0
    @State private var end = 0.0
    @State private var player: AVPlayer?
    @State private var previewScope: URL?
    @State private var format = TrimFormat.mov
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Trim a video").font(.title2.weight(.semibold))
                Spacer()
                Button("Open video", systemImage: "film") {
                    guard let url = UtilityPicker.files([.movie]).first else { return }
                    closePreview(); source = url; start = 0; end = 0; export.reset()
                    inspection.run("Reading video duration and tracks…") { try await VideoTrim.inspect(url) }
                }.keyboardShortcut("o", modifiers: .command).disabled(inspection.busy || export.busy)
            }
            ProductNotice("Passthrough MOV or compatible MP4. No re-encoding fallback. Keyframes and container behavior may change the exact interval; check the exported clip before relying on it.")
            if let info = inspection.result, let source {
                Text(source.lastPathComponent).font(.headline).textSelection(.enabled)
                Text("\(info.duration, format: .number.precision(.fractionLength(2))) seconds").foregroundStyle(.secondary)
                if let player {
                    VideoPlayer(player: player).frame(minHeight: 140, idealHeight: 230, maxHeight: 290)
                        .accessibilityLabel("Source video preview")
                    HStack {
                        Button("Mark start at playhead") {
                            let time = player.currentTime().seconds
                            if time.isFinite { start = max(0, min(time, info.duration)) }
                        }
                        Button("Mark end at playhead") {
                            let time = player.currentTime().seconds
                            if time.isFinite { end = max(0, min(time, info.duration)) }
                        }
                        Button("Go to start") { if start.isFinite { player.seek(to: CMTime(seconds: max(0, min(start, info.duration)), preferredTimescale: 600)) } }
                        Button("Go to end") { if end.isFinite { player.seek(to: CMTime(seconds: max(0, min(end, info.duration)), preferredTimescale: 600)) } }
                    }.disabled(export.busy)
                }
                GeometryReader { geometry in
                    let a = start.isFinite ? max(0, min(1, start / info.duration)) : 0
                    let b = end.isFinite ? max(a, min(1, end / info.duration)) : a
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 5).fill(.quaternary)
                        RoundedRectangle(cornerRadius: 5).fill(Color.accentColor.opacity(0.6))
                            .frame(width: geometry.size.width * CGFloat(b - a))
                            .offset(x: geometry.size.width * CGFloat(a))
                    }
                }.frame(height: 14).accessibilityLabel("Selected time interval")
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
                HStack {
                    Picker("Container", selection: $format) {
                        ForEach(TrimFormat.allCases) { item in Text(item.rawValue).tag(item) }
                    }.fixedSize().disabled(export.busy)
                    Button("Export new clip…") {
                        guard let destination = UtilityPicker.destination("Trimmed." + format.ext, type: format.type) else { return }
                        let from = start, to = end, container = format
                        player?.pause()
                        export.run("Exporting with passthrough…", publishesExternalChanges: true) {
                            try await VideoTrim.export(source, start: from, end: to, destination: destination, format: container)
                        }
                    }.buttonStyle(.borderedProminent).disabled(export.busy || start < 0 || end > info.duration || end - start < 0.1 || !start.isFinite || !end.isFinite)
                    Spacer()
                }
                if let result = export.result {
                    Text("Saved \(result.destination.lastPathComponent). Readback duration: \(result.duration, format: .number.precision(.fractionLength(2))) s; requested: \(result.requested, format: .number.precision(.fractionLength(2))) s.")
                        .textSelection(.enabled)
                    Button("Reveal exported video") { UtilityPicker.reveal(result.destination) }
                }
                Spacer()
            } else { ContentUnavailableView("Choose a local video", systemImage: "film", description: Text("Set start and end times; save a separate clip.")) }
            UtilityJobStatus(inspection)
            UtilityJobStatus(export)
        }.padding(20).onChange(of: inspection.result?.duration) { _, duration in
            if let duration, let source { start = 0; end = duration; openPreview(source) }
        }
            .onChange(of: start) { _, _ in if !export.busy { export.reset() } }
            .onChange(of: end) { _, _ in if !export.busy { export.reset() } }
            .onChange(of: format) { _, _ in if !export.busy { export.reset() } }
            .onDisappear { inspection.cancel(); export.cancel(); closePreview() }
    }
    private func openPreview(_ url: URL) {
        closePreview()
        if url.startAccessingSecurityScopedResource() { previewScope = url }
        player = AVPlayer(url: url)
    }
    private func closePreview() {
        player?.pause(); player = nil
        previewScope?.stopAccessingSecurityScopedResource(); previewScope = nil
    }
}
