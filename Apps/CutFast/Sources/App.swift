import SwiftUI
@preconcurrency import AVFoundation
import AVKit
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

enum TrimFormat: String, CaseIterable, Identifiable, Sendable {
    case mov = "MOV", mp4 = "MP4"
    var id: String { rawValue }
    var fileType: AVFileType { self == .mov ? .mov : .mp4 }
    var type: UTType { self == .mov ? .quickTimeMovie : .mpeg4Movie }
    var ext: String { rawValue.lowercased() }
}
struct MediaInfo: Sendable {
    let duration: Double
    let bytes: Int
}
struct TrimResult: Sendable {
    let destination: URL
    let duration: Double
    let requested: Double
}

enum VideoTrim {
    static func inspect(_ url: URL) async throws -> MediaInfo {
        let granted = url.startAccessingSecurityScopedResource()
        defer { if granted { url.stopAccessingSecurityScopedResource() } }
        let info = try url.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey, .isSymbolicLinkKey])
        guard info.isRegularFile == true, info.isSymbolicLink != true,
              let bytes = info.fileSize, bytes <= 2 * 1024 * 1024 * 1024 else {
            throw UtilityError.invalid(String(localized: "Select a regular video file of at most 2 GiB."))
        }
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration).seconds
        let video = try await asset.loadTracks(withMediaType: .video)
        guard duration.isFinite, duration > 0, duration <= 14_400, !video.isEmpty else {
            throw UtilityError.invalid(String(localized: "Select a readable video up to four hours long."))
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
            throw UtilityError.invalid(String(localized: "Choose a new destination. Existing files are never replaced."))
        }
        let info = try await inspect(url)
        guard start.isFinite, end.isFinite, start >= 0, end > start, end <= info.duration,
              end - start >= 0.1 else { throw UtilityError.invalid(String(localized: "Choose an interval of at least 0.1 seconds within the video.")) }
        let required = ExportSpace.estimateBytes(sourceBytes: info.bytes, duration: info.duration, length: end - start)
        let available = (try? FileManager.default.temporaryDirectory.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey]))?.volumeAvailableCapacityForImportantUsage
        if case .failure(let error) = ExportSpace.check(required: required, available: available) {
            throw UtilityError.invalid(error.message)
        }
        let asset = AVURLAsset(url: url)
        let sourceAudioTracks = try await asset.loadTracks(withMediaType: .audio)
        guard let exporter = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetPassthrough),
              exporter.supportedFileTypes.contains(format.fileType) else {
            throw UtilityError.invalid(String(localized: "This video cannot be exported in the selected format using passthrough. No re-encoding fallback."))
        }
        let jobID = UUID()
        let root = try CutFastTempRecovery.makeJobDirectory(in: FileManager.default.temporaryDirectory, id: jobID)
        defer { try? FileManager.default.removeItem(at: root) }
        let temp = root.appendingPathComponent("trim-\(jobID.uuidString)." + format.ext)
        exporter.timeRange = CMTimeRange(start: CMTime(seconds: start, preferredTimescale: 60000),
                                          end: CMTime(seconds: end, preferredTimescale: 60000))
        try Task.checkCancellation()
        try await exporter.export(to: temp, as: format.fileType)
        try Task.checkCancellation()
        let outputAsset = AVURLAsset(url: temp)
        let actual = try await outputAsset.load(.duration).seconds
        let tracks = try await outputAsset.loadTracks(withMediaType: .video)
        let outputAudioTracks = try await outputAsset.loadTracks(withMediaType: .audio)
        guard actual.isFinite, actual > 0, !tracks.isEmpty,
              sourceAudioTracks.isEmpty || !outputAudioTracks.isEmpty else {
            throw UtilityError.invalid(String(localized: "Export did not retain the required tracks or pass basic video readback. No destination published."))
        }
        try Task.checkCancellation()
        // The Save panel grants the chosen file only, not its folder: a sibling stage fails in the sandbox.
        // LocalFiles stages in the system's replacement folder and never replaces an existing file.
        try LocalFiles.exportNew(copying: temp, to: destination)
        return TrimResult(destination: destination, duration: actual, requested: end - start)
    }
}
@main struct CutFastApp: App {
    init() {
        TelemetryRuntime.start()
        Task.detached(priority: .utility) {
            CutFastTempRecovery.removeStale()
        }
    }

    var body: some Scene {
        WindowGroup { TrimDesk().frame(minWidth: 720, minHeight: 620).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "scissors", red: 0.74, green: 0.31, blue: 0.113)) }
            .defaultSize(width: 900, height: 780)
            .commands { TrimCommands() }
        Settings {
            TelemetrySettingsPane()
        }
    }
}
struct TrimDesk: View {
    @State private var session = TrimSession()
    @State private var dropTargeted = false
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                WorkspaceTitle(String(localized: "Trim a video"), subtitle: session.source?.lastPathComponent)
                Spacer()
                Button("Open video", systemImage: "film") { session.chooseAndOpen() }
                    .disabled(session.busy)
            }
            // Scrolls so the minimum window still reaches the result. The title and status line stay pinned.
            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 16) {
                    if let dropError = session.dropError {
                        Label {
                            Text(dropError).foregroundStyle(.primary).textSelection(.enabled)
                        } icon: {
                            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                        }
                    }
                    ProductNotice(String(localized: "Passthrough MOV or compatible MP4. No re-encoding fallback. Keyframes and container behavior may change the exact interval; check the exported clip before relying on it."))
                    if let info = session.inspection.result, let source = session.source, let range = session.range {
                        Text(source.lastPathComponent).font(.headline).textSelection(.enabled)
                        Text("\(info.duration, format: .number.precision(.fractionLength(2))) seconds · \(Timecode.string(info.duration))").foregroundStyle(.foundrySecondary)
                        if let player = session.player {
                            VideoPlayer(player: player).frame(height: 230)
                                .accessibilityLabel("Source video preview")
                            HStack {
                                Button("Mark start at playhead") { session.markStartAtPlayhead() }
                                Button("Mark end at playhead") { session.markEndAtPlayhead() }
                                Button("Go to start") { session.goToStart() }
                                Button("Go to end") { session.goToEnd() }
                                Button("Play range", systemImage: "play") { session.playRange() }
                                    .disabled(!session.canExportClip)
                                    .help("Play from the start bracket and pause at the end bracket (⌘↩)")
                            }.disabled(session.export.busy)
                        }
                        RangeTrack(range: range, adjust: { session.nudgeEnd(by: $0) })
                        GroupBox("Trim range") {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Start")
                                    Slider(value: startBinding, in: 0...info.duration).accessibilityLabel("Start time")
                                    TextField("Start seconds", value: startBinding, format: TimecodeFormat()).frame(width: 110)
                                }
                                HStack {
                                    Text("End")
                                    Slider(value: endBinding, in: 0...info.duration).accessibilityLabel("End time")
                                    TextField("End seconds", value: endBinding, format: TimecodeFormat()).frame(width: 110)
                                }
                                Text("Requested length: \(range.length, format: .number.precision(.fractionLength(2))) s (\(Timecode.string(range.length)))").monospacedDigit()
                            }.padding(8).disabled(session.export.busy)
                        }
                        HStack {
                            Picker("Container", selection: Bindable(session).format) {
                                ForEach(TrimFormat.allCases) { item in Text(item.rawValue).tag(item) }
                            }.fixedSize().disabled(session.export.busy)
                            Button("Export new clip…") { session.exportNewClip() }
                                .buttonStyle(.borderedProminent).disabled(!session.canExportClip)
                            Spacer()
                        }
                        if let result = session.export.result {
                            Text("Saved \(result.destination.lastPathComponent). Readback duration: \(result.duration, format: .number.precision(.fractionLength(2))) s; requested: \(result.requested, format: .number.precision(.fractionLength(2))) s.")
                                .textSelection(.enabled)
                            let assessment = TrimReadback.assess(requested: result.requested, actual: result.duration)
                            Label {
                                Text(TrimReadback.summary(requested: result.requested, actual: result.duration))
                                    .foregroundStyle(.primary).textSelection(.enabled)
                            } icon: {
                                if assessment == .close {
                                    Image(systemName: "checkmark.circle").foregroundStyle(.secondary)
                                } else {
                                    Image(systemName: "info.circle").foregroundStyle(.orange)
                                }
                            }
                            Button("Reveal exported video") { UtilityPicker.reveal(result.destination) }
                        }
                    } else {
                        WorkspaceEmptyState(String(localized: "Choose a local video"), systemImage: "film", detail: String(localized: "Drop a video here or choose Open video. Set start and end times; save a separate clip."))
                            .frame(maxWidth: .infinity, minHeight: 300)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            // One status line: the export's once it has started, otherwise the video inspection's.
            if session.export.hasActivity { UtilityJobStatus(session.export) } else { UtilityJobStatus(session.inspection) }
        }
        .foundryWorkspace()
        .onDrop(of: [.fileURL], isTargeted: $dropTargeted) { providers, _ in acceptDrop(providers) }
        .overlay { if dropTargeted { dropHighlight } }
        .onChange(of: session.inspection.result?.duration) { _, duration in
            if let duration { session.inspected(duration: duration) }
        }
        .onChange(of: session.format) { _, _ in session.resetExportIfIdle() }
        .focusedSceneValue(\.trimSession, session)
        .onDisappear { session.teardown() }
    }

    private var startBinding: Binding<Double> {
        Binding(get: { session.range?.start ?? 0 }, set: { session.setStart($0) })
    }

    private var endBinding: Binding<Double> {
        Binding(get: { session.range?.end ?? 0 }, set: { session.setEnd($0) })
    }

    /// Stroke and words, not colour alone. No animation, so Reduce Motion has nothing to respect.
    private var dropHighlight: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(Color.accentColor, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
            Label("Drop to open this video", systemImage: "film")
                .padding(12)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        }
        .padding(8)
        .allowsHitTesting(false)
    }

    private func acceptDrop(_ providers: [NSItemProvider]) -> Bool {
        let urlProviders = providers.filter { $0.canLoadObject(ofClass: URL.self) }
        guard !urlProviders.isEmpty else { return false }
        Task { @MainActor in
            var urls: [URL] = []
            for provider in urlProviders {
                if let url = await Self.loadFileURL(from: provider) { urls.append(url) }
            }
            session.handleDrop(urls)
        }
        return true
    }

    private static func loadFileURL(from provider: NSItemProvider) async -> URL? {
        await withCheckedContinuation { continuation in
            _ = provider.loadObject(ofClass: URL.self) { url, _ in
                continuation.resume(returning: url)
            }
        }
    }
}
