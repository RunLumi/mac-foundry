import SwiftUI
import Darwin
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

private struct CutFastTempMarker: Codable {
    let version: Int
    let jobID: UUID
    let processIdentifier: Int32
    let createdAt: Date
}

enum CutFastTempRecovery {
    static let retention: TimeInterval = 24 * 60 * 60
    static let markerName = ".cutfast-owner.json"
    private static let prefix = "CutFast-"

    static func makeJobDirectory(
        in temporaryDirectory: URL,
        id: UUID = UUID(),
        processIdentifier: Int32 = Int32(ProcessInfo.processInfo.processIdentifier),
        createdAt: Date = Date()
    ) throws -> URL {
        let parent = temporaryDirectory.resolvingSymlinksInPath().standardizedFileURL
        guard let parentInfo = fileStatus(parent), isOwnedDirectory(parentInfo) else {
            throw UtilityError.invalid("The system temporary folder is unavailable.")
        }

        let directory = parent.appendingPathComponent(prefix + id.uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: false,
            attributes: [.posixPermissions: 0o700]
        )

        let markerURL = directory.appendingPathComponent(markerName, isDirectory: false)
        do {
            let marker = CutFastTempMarker(version: 1, jobID: id, processIdentifier: processIdentifier, createdAt: createdAt)
            let data = try JSONEncoder().encode(marker)
            try data.write(to: markerURL, options: .withoutOverwriting)
            try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: markerURL.path)
            return directory
        } catch {
            _ = unlinkPath(markerURL)
            _ = removeDirectory(directory)
            throw error
        }
    }

    @discardableResult
    static func removeStale(
        in temporaryDirectory: URL = FileManager.default.temporaryDirectory,
        now: Date = Date(),
        isProcessActive: (Int32) -> Bool = processIsActive,
        beforeDelete: (String) -> Void = { _ in }
    ) -> Int {
        let parent = temporaryDirectory.resolvingSymlinksInPath().standardizedFileURL
        let parentDescriptor = openDirectory(parent)
        guard parentDescriptor >= 0 else { return 0 }
        defer { _ = close(parentDescriptor) }

        var parentInfo = stat()
        guard fstat(parentDescriptor, &parentInfo) == 0, isOwnedDirectory(parentInfo),
              let children = directoryEntries(in: parentDescriptor) else { return 0 }

        var removed = 0
        for name in children {
            guard let id = jobID(from: name),
                  removeStaleJob(
                    named: name,
                    id: id,
                    parentDescriptor: parentDescriptor,
                    now: now,
                    isProcessActive: isProcessActive,
                    beforeDelete: beforeDelete
                  ) else { continue }
            removed += 1
        }
        return removed
    }

    private static func removeStaleJob(
        named name: String,
        id: UUID,
        parentDescriptor: Int32,
        now: Date,
        isProcessActive: (Int32) -> Bool,
        beforeDelete: (String) -> Void
    ) -> Bool {
        let jobDescriptor = openDirectory(named: name, relativeTo: parentDescriptor)
        guard jobDescriptor >= 0 else { return false }
        defer { _ = close(jobDescriptor) }

        var directoryInfo = stat()
        guard fstat(jobDescriptor, &directoryInfo) == 0,
              isOwnedDirectory(directoryInfo),
              directoryInfo.st_mode & 0o777 == 0o700,
              age(of: directoryInfo, at: now) >= retention,
              let entries = directoryEntries(in: jobDescriptor),
              entries.count <= 3,
              Set(entries).count == entries.count,
              entries.contains(markerName),
              entries.allSatisfy(allowedOutputNames(for: id).contains),
              let marker = readMarker(in: jobDescriptor),
              isEligible(marker, for: id, at: now, isProcessActive: isProcessActive) else { return false }

        // This seam lets tests swap the path after validation. All following access stays relative
        // to the already-open directory descriptor, then verifies the name still points there.
        beforeDelete(name)

        guard directoryEntryMatches(name, parentDescriptor: parentDescriptor, openedInfo: directoryInfo),
              let currentEntries = directoryEntries(in: jobDescriptor),
              currentEntries.sorted() == entries.sorted(),
              let currentMarker = readMarker(in: jobDescriptor),
              isEligible(currentMarker, for: id, at: now, isProcessActive: isProcessActive),
              currentMarker.jobID == marker.jobID,
              currentMarker.processIdentifier == marker.processIdentifier,
              currentMarker.createdAt == marker.createdAt,
              fstat(jobDescriptor, &directoryInfo) == 0,
              isOwnedDirectory(directoryInfo),
              directoryInfo.st_mode & 0o777 == 0o700,
              age(of: directoryInfo, at: now) >= retention else { return false }

        let outputs = currentEntries.filter { $0 != markerName }.sorted()
        for output in outputs {
            guard let info = fileStatus(at: output, relativeTo: jobDescriptor), isOwnedRegularFile(info) else { return false }
        }
        guard let markerInfo = fileStatus(at: markerName, relativeTo: jobDescriptor),
              isOwnedRegularFile(markerInfo) else { return false }

        for output in outputs {
            guard unlinkAt(output, relativeTo: jobDescriptor) else { return false }
        }
        guard unlinkAt(markerName, relativeTo: jobDescriptor),
              directoryEntryMatches(name, parentDescriptor: parentDescriptor, openedInfo: directoryInfo),
              removeDirectory(named: name, relativeTo: parentDescriptor) else { return false }
        return true
    }

    private static func isEligible(
        _ marker: CutFastTempMarker,
        for id: UUID,
        at now: Date,
        isProcessActive: (Int32) -> Bool
    ) -> Bool {
        marker.version == 1 && marker.jobID == id && marker.processIdentifier > 0 &&
            now.timeIntervalSince(marker.createdAt) >= retention && now >= marker.createdAt &&
            !isProcessActive(marker.processIdentifier)
    }

    private static func directoryEntryMatches(_ name: String, parentDescriptor: Int32, openedInfo: stat) -> Bool {
        guard let namedInfo = fileStatus(at: name, relativeTo: parentDescriptor) else { return false }
        return isOwnedDirectory(namedInfo) && namedInfo.st_dev == openedInfo.st_dev && namedInfo.st_ino == openedInfo.st_ino
    }

    private static func jobID(from name: String) -> UUID? {
        guard name.hasPrefix(prefix) else { return nil }
        let suffix = String(name.dropFirst(prefix.count))
        guard let id = UUID(uuidString: suffix), id.uuidString == suffix else { return nil }
        return id
    }

    private static func allowedOutputNames(for id: UUID) -> Set<String> {
        [markerName, "trim-\(id.uuidString).mov", "trim-\(id.uuidString).mp4"]
    }

    private static func age(of info: stat, at now: Date) -> TimeInterval {
        let modified = Date(timeIntervalSince1970:
            TimeInterval(info.st_mtimespec.tv_sec) + TimeInterval(info.st_mtimespec.tv_nsec) / 1_000_000_000)
        return now.timeIntervalSince(modified)
    }

    private static func fileStatus(_ url: URL) -> stat? {
        var info = stat()
        let result: Int32 = url.withUnsafeFileSystemRepresentation { path -> Int32 in
            guard let path else { return -1 }
            return lstat(path, &info)
        }
        return result == 0 ? info : nil
    }

    private static func fileStatus(at name: String, relativeTo directoryDescriptor: Int32) -> stat? {
        var info = stat()
        let result = name.withCString { fstatat(directoryDescriptor, $0, &info, AT_SYMLINK_NOFOLLOW) }
        return result == 0 ? info : nil
    }

    private static func openDirectory(_ url: URL) -> Int32 {
        url.withUnsafeFileSystemRepresentation { path in
            guard let path else { return -1 }
            return open(path, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
        }
    }

    private static func openDirectory(named name: String, relativeTo parentDescriptor: Int32) -> Int32 {
        name.withCString { openat(parentDescriptor, $0, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC) }
    }

    private static func directoryEntries(in descriptor: Int32) -> [String]? {
        let reader = openat(descriptor, ".", O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
        guard reader >= 0 else { return nil }
        guard let stream = fdopendir(reader) else {
            _ = close(reader)
            return nil
        }
        defer { _ = closedir(stream) }

        var names: [String] = []
        errno = 0
        while let entry = readdir(stream) {
            let name = withUnsafePointer(to: &entry.pointee.d_name) { pointer in
                pointer.withMemoryRebound(to: CChar.self, capacity: Int(NAME_MAX) + 1) { String(cString: $0) }
            }
            if name != "." && name != ".." { names.append(name) }
            errno = 0
        }
        return errno == 0 ? names : nil
    }

    private static func isOwnedDirectory(_ info: stat) -> Bool {
        info.st_mode & S_IFMT == S_IFDIR && info.st_uid == getuid()
    }

    private static func isOwnedRegularFile(_ info: stat) -> Bool {
        info.st_mode & S_IFMT == S_IFREG && info.st_uid == getuid()
    }

    private static func readMarker(in directoryDescriptor: Int32) -> CutFastTempMarker? {
        let descriptor = markerName.withCString {
            openat(directoryDescriptor, $0, O_RDONLY | O_NOFOLLOW | O_CLOEXEC)
        }
        guard descriptor >= 0 else { return nil }
        defer { _ = close(descriptor) }

        var info = stat()
        guard fstat(descriptor, &info) == 0, isOwnedRegularFile(info), info.st_size > 0, info.st_size <= 1024 else { return nil }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 512)
        while true {
            let count = buffer.withUnsafeMutableBytes { bytes -> Int in
                guard let base = bytes.baseAddress else { return -1 }
                return read(descriptor, base, bytes.count)
            }
            if count == 0 { break }
            if count < 0 {
                if errno == EINTR { continue }
                return nil
            }
            guard data.count + count <= 1024 else { return nil }
            data.append(contentsOf: buffer.prefix(count))
        }
        return try? JSONDecoder().decode(CutFastTempMarker.self, from: data)
    }


    private static func unlinkAt(_ name: String, relativeTo directoryDescriptor: Int32) -> Bool {
        name.withCString { unlinkat(directoryDescriptor, $0, 0) == 0 }
    }

    private static func unlinkPath(_ url: URL) -> Bool {
        url.withUnsafeFileSystemRepresentation { path in
            guard let path else { return false }
            return unlink(path) == 0
        }
    }

    private static func removeDirectory(_ url: URL) -> Bool {
        url.withUnsafeFileSystemRepresentation { path in
            guard let path else { return false }
            return rmdir(path) == 0
        }
    }

    private static func removeDirectory(named name: String, relativeTo parentDescriptor: Int32) -> Bool {
        name.withCString { unlinkat(parentDescriptor, $0, AT_REMOVEDIR) == 0 }
    }

    private static func processIsActive(_ processIdentifier: Int32) -> Bool {
        guard processIdentifier > 0 else { return false }
        if kill(processIdentifier, 0) == 0 { return true }
        return errno == EPERM
    }
}

enum VideoTrim {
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
        let sourceAudioTracks = try await asset.loadTracks(withMediaType: .audio)
        guard let exporter = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetPassthrough),
              exporter.supportedFileTypes.contains(format.fileType) else {
            throw UtilityError.invalid("This video cannot be exported in the selected format using passthrough. No re-encoding fallback.")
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
            throw UtilityError.invalid("Export did not retain the required tracks or pass basic video readback. No destination published.")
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
    init() {
        Task.detached(priority: .utility) {
            CutFastTempRecovery.removeStale()
        }
    }

    var body: some Scene { WindowGroup { TrimDesk().frame(minWidth: 720, minHeight: 620).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "scissors", red: 0.74, green: 0.31, blue: 0.113)) }.defaultSize(width: 900, height: 780) }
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
                WorkspaceTitle("Trim a video", subtitle: source?.lastPathComponent)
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
                Text("\(info.duration, format: .number.precision(.fractionLength(2))) seconds").foregroundStyle(.foundrySecondary)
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
            } else { WorkspaceEmptyState("Choose a local video", systemImage: "film", detail: "Set start and end times; save a separate clip.") }
            UtilityJobStatus(inspection)
            UtilityJobStatus(export)
        }.foundryWorkspace().onChange(of: inspection.result?.duration) { _, duration in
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
