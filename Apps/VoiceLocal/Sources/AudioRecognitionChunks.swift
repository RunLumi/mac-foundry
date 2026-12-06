import AVFoundation
import CryptoKit
import Foundation
import FoundryCore

struct AudioRecognitionChunk: Sendable, Equatable {
    let index: Int
    let start: Double
    let duration: Double

    var end: Double { start + duration }

    var timeRange: CMTimeRange {
        CMTimeRange(
            start: CMTime(seconds: start, preferredTimescale: 600),
            duration: CMTime(seconds: duration, preferredTimescale: 600)
        )
    }
}

enum AudioRecognitionPlan {
    static let defaultChunkDuration = 55.0
    static let maximumRecordingDuration = 2 * 60 * 60.0
    static let maximumInputBytes: Int64 = 512 * 1024 * 1024
    static let maximumPlaybackBytes: Int64 = 64 * 1024 * 1024
    static let maximumChunkBytes: Int64 = 64 * 1024 * 1024
    static let maximumChunkCount = 131

    static func make(
        duration: Double,
        maximumDuration: Double = maximumRecordingDuration
    ) throws -> [AudioRecognitionChunk] {
        let chunkDuration = defaultChunkDuration
        guard duration.isFinite, duration > 0,
              maximumDuration.isFinite, maximumDuration > 0,
              duration <= maximumDuration else {
            throw UtilityError.invalid("Choose readable audio up to two hours long.")
        }

        let count = Int(ceil(duration / chunkDuration))
        guard count > 0, count <= maximumChunkCount else {
            throw UtilityError.invalid("Audio requires more segments than VoiceLocal can safely process.")
        }

        return (0..<count).map { index in
            let start = Double(index) * chunkDuration
            return AudioRecognitionChunk(
                index: index,
                start: start,
                duration: min(chunkDuration, duration - start)
            )
        }
    }

    static func offset(_ words: [TimedWord], by seconds: Double) throws -> [TimedWord] {
        guard seconds.isFinite, seconds >= 0 else {
            throw UtilityError.invalid("Invalid audio segment offset.")
        }
        return try words.map { word in
            guard word.start.isFinite, word.duration.isFinite,
                  word.start >= 0, word.duration >= 0,
                  word.start + seconds + word.duration <= maximumRecordingDuration else {
                throw UtilityError.invalid("Invalid segment timestamp.")
            }
            return TimedWord(text: word.text, start: word.start + seconds, duration: word.duration)
        }
    }
}

struct ChunkTranscription: Sendable, Equatable {
    let index: Int
    let text: String
    let words: [TimedWord]
}

struct RecognitionProgress: Sendable, Equatable {
    let chunks: [AudioRecognitionChunk]
    private(set) var completed: [ChunkTranscription] = []

    init(chunks: [AudioRecognitionChunk]) throws {
        guard !chunks.isEmpty,
              chunks.count <= AudioRecognitionPlan.maximumChunkCount,
              chunks.enumerated().allSatisfy({ pair in
                  let (index, chunk) = pair
                  return chunk.index == index && chunk.start.isFinite && chunk.duration.isFinite &&
                      chunk.start >= 0 && chunk.duration > 0 &&
                      chunk.duration <= AudioRecognitionPlan.defaultChunkDuration &&
                      chunk.end <= AudioRecognitionPlan.maximumRecordingDuration
              }), abs(chunks[0].start) <= 0.01 else {
            throw UtilityError.invalid("Invalid transcription checkpoint.")
        }
        for pair in zip(chunks, chunks.dropFirst()) where abs(pair.0.end - pair.1.start) > 0.01 {
            throw UtilityError.invalid("Transcription segments must cover the source without gaps or overlaps.")
        }
        self.chunks = chunks
    }

    var nextChunk: AudioRecognitionChunk? {
        completed.count < chunks.count ? chunks[completed.count] : nil
    }

    var fractionCompleted: Double {
        chunks.isEmpty ? 0 : Double(completed.count) / Double(chunks.count)
    }

    var isComplete: Bool { completed.count == chunks.count }

    var transcript: String {
        completed.map(\.text).filter { !$0.isEmpty }.joined(separator: " ")
    }

    var timedWords: [TimedWord] { completed.flatMap(\.words) }

    mutating func append(_ result: ChunkTranscription) throws {
        guard result.index == completed.count, result.index < chunks.count else {
            throw UtilityError.invalid("Transcription checkpoint is out of order.")
        }
        let chunk = chunks[result.index]
        var previousStart = completed.last?.words.last?.start ?? -1
        for word in result.words {
            guard !word.text.isEmpty, word.text.utf16.count <= 4096,
                  word.start.isFinite, word.duration.isFinite,
                  word.start >= previousStart, word.start >= chunk.start - 0.01,
                  word.start <= chunk.end + 0.5, word.duration >= 0,
                  word.start + word.duration <= AudioRecognitionPlan.maximumRecordingDuration else {
                throw UtilityError.invalid("Invalid transcription checkpoint timestamps.")
            }
            previousStart = word.start
        }
        completed.append(result)
    }
}

struct AudioSourceFingerprint: Sendable, Equatable {
    let size: Int64
    let modifiedAt: Date?
    let fileIdentifier: String?
    let contentSHA256: String

    static func read(_ url: URL) throws -> AudioSourceFingerprint {
        let values = try freshResourceValues(for: url)
        guard values.isRegularFile == true, values.isSymbolicLink != true,
              let fileSize = values.fileSize, fileSize >= 0,
              Int64(fileSize) <= AudioRecognitionPlan.maximumInputBytes else {
            throw UtilityError.invalid("Select a regular audio file of at most 512 MiB.")
        }
        let fileIdentifier = values.fileResourceIdentifier.map { String(describing: $0) }
        guard values.contentModificationDate != nil || fileIdentifier != nil else {
            throw UtilityError.invalid("This volume does not expose stable source identity metadata. Choose a file from a supported local volume.")
        }
        let contentSHA256 = try sha256(of: url, expectedBytes: Int64(fileSize))
        let after = try freshResourceValues(for: url)
        guard after.isRegularFile == true,
              after.isSymbolicLink != true,
              after.fileSize == fileSize,
              after.contentModificationDate == values.contentModificationDate,
              after.fileResourceIdentifier.map({ String(describing: $0) }) == fileIdentifier else {
            throw UtilityError.invalid("The audio source changed while it was being verified. Choose it again.")
        }
        return AudioSourceFingerprint(
            size: Int64(fileSize),
            modifiedAt: values.contentModificationDate,
            fileIdentifier: fileIdentifier,
            contentSHA256: contentSHA256
        )
    }

    /// Fast per-segment check. Full content hashes are computed only at start and resume.
    static func metadataMatches(_ url: URL, expected: AudioSourceFingerprint) throws -> Bool {
        let values = try freshResourceValues(for: url)
        guard values.isRegularFile == true,
              values.isSymbolicLink != true,
              values.fileSize.map(Int64.init) == expected.size,
              values.contentModificationDate == expected.modifiedAt,
              values.fileResourceIdentifier.map({ String(describing: $0) }) == expected.fileIdentifier,
              expected.modifiedAt != nil || expected.fileIdentifier != nil else {
            return false
        }
        return true
    }

    private static func freshResourceValues(for url: URL) throws -> URLResourceValues {
        let keys: Set<URLResourceKey> = [
            .isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey,
            .contentModificationDateKey, .fileResourceIdentifierKey
        ]
        var uncachedURL = url
        for key in keys { uncachedURL.removeCachedResourceValue(forKey: key) }
        return try uncachedURL.resourceValues(forKeys: keys)
    }

    private static func sha256(of url: URL, expectedBytes: Int64) throws -> String {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        var hasher = SHA256()
        var bytesRead: Int64 = 0
        while let chunk = try handle.read(upToCount: 1024 * 1024), !chunk.isEmpty {
            try Task.checkCancellation()
            let (next, overflow) = bytesRead.addingReportingOverflow(Int64(chunk.count))
            guard !overflow, next <= expectedBytes else {
                throw UtilityError.invalid("The audio source changed while it was being verified. Choose it again.")
            }
            bytesRead = next
            hasher.update(data: chunk)
        }
        guard bytesRead == expectedBytes else {
            throw UtilityError.invalid("The audio source changed while it was being verified. Choose it again.")
        }
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }
}

final class VoiceLocalChunkWorkspace {
    let directory: URL
    private var removed = false

    private init(directory: URL) { self.directory = directory }

    static func create() throws -> VoiceLocalChunkWorkspace {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("VoiceLocal-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: false,
            attributes: [.posixPermissions: 0o700]
        )
        return VoiceLocalChunkWorkspace(directory: directory)
    }

    func chunkURL(index: Int) -> URL {
        directory.appendingPathComponent("segment-\(index).m4a")
    }

    private func isOwnedDirectory() -> Bool {
        let temporary = FileManager.default.temporaryDirectory.standardizedFileURL
        let root = directory.standardizedFileURL
        let prefix = "VoiceLocal-"
        guard root.deletingLastPathComponent().path == temporary.path,
              root.lastPathComponent.hasPrefix(prefix),
              UUID(uuidString: String(root.lastPathComponent.dropFirst(prefix.count))) != nil,
              let values = try? root.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey]) else { return false }
        return values.isDirectory == true && values.isSymbolicLink != true
    }

    @discardableResult
    func removeChunk(_ url: URL) -> Bool {
        let root = directory.standardizedFileURL
        let file = url.standardizedFileURL
        if !FileManager.default.fileExists(atPath: file.path) { return true }
        guard isOwnedDirectory(), file.deletingLastPathComponent().path == root.path,
              file.lastPathComponent.hasPrefix("segment-"), file.pathExtension == "m4a" else { return false }
        guard let values = try? file.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey]),
              values.isRegularFile == true, values.isSymbolicLink != true else { return false }
        do { try FileManager.default.removeItem(at: file); return true }
        catch { return false }
    }

    @discardableResult
    func remove() -> Bool {
        guard !removed else { return true }
        let fileManager = FileManager.default
        let root = directory.standardizedFileURL
        if !fileManager.fileExists(atPath: root.path) { removed = true; return true }
        guard isOwnedDirectory() else { return false }
        guard let entries = try? fileManager.contentsOfDirectory(
            at: root, includingPropertiesForKeys: [.isRegularFileKey, .isSymbolicLinkKey]
        ) else { return false }
        for entry in entries {
            let name = entry.lastPathComponent
            guard name.hasPrefix("segment-"), name.hasSuffix(".m4a"),
                  let values = try? entry.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey]),
                  values.isRegularFile == true, values.isSymbolicLink != true else { return false }
        }
        do { try fileManager.removeItem(at: root); removed = true; return true }
        catch { return false }
    }

    deinit { _ = remove() }
}

@MainActor enum AudioTrackInspector {
    /// Keep AVAssetTrack values inside AVFoundation's callback and return only a Sendable value
    /// across the async boundary. AVFoundation's async loadTracks overload returns non-Sendable tracks.
    static func containsAudioTrack(in asset: AVAsset) async throws -> Bool {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Bool, any Error>) in
            asset.loadTracks(withMediaType: .audio) { tracks, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: !(tracks?.isEmpty ?? true))
                }
            }
        }
    }
}

@MainActor enum AudioChunkExporter {
    static func makeSession(
        source: URL,
        chunk: AudioRecognitionChunk,
        expectedSource: AudioSourceFingerprint,
        workspace: VoiceLocalChunkWorkspace
    ) throws -> (session: AVAssetExportSession, outputURL: URL) {
        guard try AudioSourceFingerprint.metadataMatches(source, expected: expectedSource) else {
            throw UtilityError.invalid("The source audio changed during transcription. Start again to avoid mixed results.")
        }
        let output = workspace.chunkURL(index: chunk.index)
        guard !FileManager.default.fileExists(atPath: output.path) else {
            throw UtilityError.invalid("A temporary segment already exists; the output was not replaced.")
        }
        let asset = AVURLAsset(url: source)
        guard let exporter = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A),
              exporter.supportedFileTypes.contains(.m4a) else {
            throw UtilityError.invalid("This audio format cannot be split for local recognition.")
        }
        exporter.outputURL = output
        exporter.outputFileType = .m4a
        exporter.timeRange = chunk.timeRange
        return (exporter, output)
    }

    static func finish(
        session: AVAssetExportSession,
        source: URL,
        chunk: AudioRecognitionChunk,
        expectedSource: AudioSourceFingerprint,
        workspace: VoiceLocalChunkWorkspace,
        outputURL: URL
    ) async throws -> URL {
        do {
            try Task.checkCancellation()
            try await session.export(to: outputURL, as: .m4a)
            try Task.checkCancellation()
            let outputValues = try outputURL.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey, .isSymbolicLinkKey])
            guard outputValues.isRegularFile == true, outputValues.isSymbolicLink != true,
                  let outputBytes = outputValues.fileSize,
                  Int64(outputBytes) <= AudioRecognitionPlan.maximumChunkBytes else {
                throw UtilityError.invalid("The temporary audio segment exceeds the 64 MiB safety limit.")
            }
            let result = AVURLAsset(url: outputURL)
            let duration = try await result.load(.duration).seconds
            let hasAudioTrack = try await AudioTrackInspector.containsAudioTrack(in: result)
            guard duration.isFinite, abs(duration - chunk.duration) <= 1.0, hasAudioTrack else {
                throw UtilityError.invalid("The exported audio segment failed duration or track verification.")
            }
            guard try AudioSourceFingerprint.metadataMatches(source, expected: expectedSource) else {
                throw UtilityError.invalid("The source audio changed during transcription. Start again to avoid mixed results.")
            }
            return outputURL
        } catch {
            _ = workspace.removeChunk(outputURL)
            throw error
        }
    }

    static func export(
        source: URL,
        chunk: AudioRecognitionChunk,
        expectedSource: AudioSourceFingerprint,
        workspace: VoiceLocalChunkWorkspace
    ) async throws -> URL {
        let (session, outputURL) = try makeSession(
            source: source,
            chunk: chunk,
            expectedSource: expectedSource,
            workspace: workspace
        )
        return try await finish(
            session: session,
            source: source,
            chunk: chunk,
            expectedSource: expectedSource,
            workspace: workspace,
            outputURL: outputURL
        )
    }
}
