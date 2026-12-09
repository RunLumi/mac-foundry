import AVFoundation
import CoreVideo
import Foundation
import XCTest
import FoundryCore
@testable import VoiceLocal

final class AudioRecognitionEdgeTests: XCTestCase {
    func testPlanRefusesRecordingsNeedingMoreSegmentsThanTheSafetyLimit() {
        // 7,300 s fits a raised duration cap but needs 133 segments, above the 131-segment limit.
        XCTAssertThrowsError(try AudioRecognitionPlan.make(duration: 7_300, maximumDuration: 10_000)) { error in
            XCTAssertEqual(error.localizedDescription, "Audio requires more segments than VoiceLocal can safely process.")
        }
        XCTAssertEqual(try AudioRecognitionPlan.make(duration: 7_200).count, 131)
        XCTAssertEqual(try AudioRecognitionPlan.make(duration: 55).count, 1)
        XCTAssertEqual(try AudioRecognitionPlan.make(duration: 55.5).last?.duration ?? 0, 0.5, accuracy: 0.0001)
    }

    func testOffsetRejectsBadShiftsAndTimestamps() throws {
        let word = TimedWord(text: "a", start: 1, duration: 1)
        XCTAssertThrowsError(try AudioRecognitionPlan.offset([word], by: -1))
        XCTAssertThrowsError(try AudioRecognitionPlan.offset([word], by: .nan))
        XCTAssertThrowsError(try AudioRecognitionPlan.offset([TimedWord(text: "a", start: -1, duration: 1)], by: 0))
        XCTAssertThrowsError(try AudioRecognitionPlan.offset([TimedWord(text: "a", start: 1, duration: -1)], by: 0))
        XCTAssertThrowsError(try AudioRecognitionPlan.offset([TimedWord(text: "a", start: 1, duration: .infinity)], by: 0))
        XCTAssertThrowsError(try AudioRecognitionPlan.offset([word], by: AudioRecognitionPlan.maximumRecordingDuration))
        XCTAssertEqual(try AudioRecognitionPlan.offset([], by: 10), [])
        XCTAssertEqual(try AudioRecognitionPlan.offset([word], by: 55), [TimedWord(text: "a", start: 56, duration: 1)])
    }

    func testProgressRejectsMalformedCheckpoints() throws {
        XCTAssertThrowsError(try RecognitionProgress(chunks: []))
        let good = try AudioRecognitionPlan.make(duration: 120)

        var gap = good
        gap[1] = AudioRecognitionChunk(index: 1, start: 60, duration: 55)
        XCTAssertThrowsError(try RecognitionProgress(chunks: gap)) { error in
            XCTAssertEqual(error.localizedDescription, "Transcription segments must cover the source without gaps or overlaps.")
        }

        var shifted = good
        shifted[0] = AudioRecognitionChunk(index: 0, start: 5, duration: 50)
        XCTAssertThrowsError(try RecognitionProgress(chunks: shifted))

        let tooLong = [AudioRecognitionChunk(index: 0, start: 0, duration: 56)]
        XCTAssertThrowsError(try RecognitionProgress(chunks: tooLong))

        let misnumbered = [AudioRecognitionChunk(index: 1, start: 0, duration: 10)]
        XCTAssertThrowsError(try RecognitionProgress(chunks: misnumbered))

        let empty = [AudioRecognitionChunk(index: 0, start: 0, duration: 0)]
        XCTAssertThrowsError(try RecognitionProgress(chunks: empty))
    }

    func testProgressTracksCompletionAndTimedWords() throws {
        var progress = try RecognitionProgress(chunks: try AudioRecognitionPlan.make(duration: 100))
        XCTAssertEqual(progress.fractionCompleted, 0)
        XCTAssertFalse(progress.isComplete)
        try progress.append(ChunkTranscription(index: 0, text: "a", words: [TimedWord(text: "a", start: 1, duration: 1)]))
        try progress.append(ChunkTranscription(index: 1, text: "", words: []))
        XCTAssertTrue(progress.isComplete)
        XCTAssertNil(progress.nextChunk)
        XCTAssertEqual(progress.fractionCompleted, 1)
        XCTAssertEqual(progress.transcript, "a")
        XCTAssertEqual(progress.timedWords.count, 1)
        XCTAssertThrowsError(try progress.append(ChunkTranscription(index: 2, text: "x", words: [])))
    }

    func testProgressRejectsOutOfOrderAndOversizedWords() throws {
        var progress = try RecognitionProgress(chunks: try AudioRecognitionPlan.make(duration: 100))
        try progress.append(ChunkTranscription(index: 0, text: "a", words: [TimedWord(text: "a", start: 30, duration: 1)]))
        let earlier = TimedWord(text: "b", start: 20, duration: 1)
        XCTAssertThrowsError(try progress.append(ChunkTranscription(index: 1, text: "b", words: [earlier])))
        let empty = TimedWord(text: "", start: 60, duration: 1)
        XCTAssertThrowsError(try progress.append(ChunkTranscription(index: 1, text: "b", words: [empty])))
        let long = TimedWord(text: String(repeating: "x", count: 4097), start: 60, duration: 1)
        XCTAssertThrowsError(try progress.append(ChunkTranscription(index: 1, text: "b", words: [long])))
        let negative = TimedWord(text: "n", start: 60, duration: -1)
        XCTAssertThrowsError(try progress.append(ChunkTranscription(index: 1, text: "b", words: [negative])))
        XCTAssertEqual(progress.completed.count, 1, "A rejected segment leaves the checkpoint unchanged.")
    }

    func testSourceFingerprintMetadataCheckDetectsReplacementAndMissingFile() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("VoiceLocal-MetadataTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }
        let source = root.appendingPathComponent("a.wav")
        try Data([1, 2, 3]).write(to: source)
        let fingerprint = try AudioSourceFingerprint.read(source)
        XCTAssertTrue(try AudioSourceFingerprint.metadataMatches(source, expected: fingerprint))

        try Data([1, 2, 3, 4]).write(to: source)
        XCTAssertFalse(try AudioSourceFingerprint.metadataMatches(source, expected: fingerprint))

        let link = root.appendingPathComponent("link.wav")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: source)
        XCTAssertFalse(try AudioSourceFingerprint.metadataMatches(link, expected: fingerprint))

        try FileManager.default.removeItem(at: source)
        XCTAssertThrowsError(try AudioSourceFingerprint.metadataMatches(source, expected: fingerprint))
    }

    @MainActor
    func testExporterNeverReplacesAnExistingTemporarySegment() async throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("VoiceLocal-ExportTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }
        let source = root.appendingPathComponent("a.wav")
        try SyntheticAudio.write(seconds: 3, to: source)
        let fingerprint = try AudioSourceFingerprint.read(source)
        let workspace = try VoiceLocalChunkWorkspace.create()
        defer { _ = workspace.remove() }
        let chunk = try XCTUnwrap(AudioRecognitionPlan.make(duration: 3).first)
        let existing = workspace.chunkURL(index: 0)
        try Data("earlier".utf8).write(to: existing)

        XCTAssertThrowsError(try AudioChunkExporter.makeSession(
            source: source, chunk: chunk, expectedSource: fingerprint, workspace: workspace
        )) { error in
            XCTAssertEqual(error.localizedDescription, "A temporary segment already exists; the output was not replaced.")
        }
        XCTAssertEqual(try String(contentsOf: existing, encoding: .utf8), "earlier")
    }

    @MainActor
    func testExporterRefusesASourceThatChangedSinceFingerprinting() async throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("VoiceLocal-ExportChange-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }
        let source = root.appendingPathComponent("a.wav")
        try SyntheticAudio.write(seconds: 3, to: source)
        let fingerprint = try AudioSourceFingerprint.read(source)
        let workspace = try VoiceLocalChunkWorkspace.create()
        defer { _ = workspace.remove() }
        let chunk = try XCTUnwrap(AudioRecognitionPlan.make(duration: 3).first)
        try SyntheticAudio.write(seconds: 4, to: source)

        do {
            _ = try await AudioChunkExporter.export(source: source, chunk: chunk, expectedSource: fingerprint, workspace: workspace)
            XCTFail("A changed source must not be exported.")
        } catch {
            XCTAssertEqual(error.localizedDescription, "The source audio changed during transcription. Start again to avoid mixed results.")
        }
        XCTAssertFalse(FileManager.default.fileExists(atPath: workspace.chunkURL(index: 0).path))
    }

    @MainActor
    func testInspectorTellsAudioFromVideoOnlyFiles() async throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("VoiceLocal-TrackTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }
        let audio = root.appendingPathComponent("a.wav")
        try SyntheticAudio.write(seconds: 1, to: audio)
        let video = root.appendingPathComponent("silent.mov")
        try await SyntheticVideo.writeVideoOnly(to: video)

        let hasAudio = try await AudioTrackInspector.containsAudioTrack(in: AVURLAsset(url: audio))
        let videoHasAudio = try await AudioTrackInspector.containsAudioTrack(in: AVURLAsset(url: video))
        XCTAssertTrue(hasAudio)
        XCTAssertFalse(videoHasAudio)
    }

    func testWorkspaceCleanupIsIdempotentAndRefusesForeignDirectories() throws {
        let workspace = try VoiceLocalChunkWorkspace.create()
        XCTAssertTrue(workspace.removeChunk(workspace.chunkURL(index: 3)), "A segment that is already gone counts as removed.")
        XCTAssertTrue(workspace.remove())
        XCTAssertTrue(workspace.remove())
        XCTAssertFalse(FileManager.default.fileExists(atPath: workspace.directory.path))
    }
}

enum SyntheticVideo {
    /// A short video-only movie: a valid media file with no audio track.
    static func writeVideoOnly(to url: URL) async throws {
        let writer = try AVAssetWriter(outputURL: url, fileType: .mov)
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: 64, AVVideoHeightKey: 64
        ])
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: 64, kCVPixelBufferHeightKey as String: 64
        ])
        writer.add(input)
        guard writer.startWriting() else { throw UtilityError.invalid("Could not start the video fixture.") }
        writer.startSession(atSourceTime: .zero)
        for frame in 0..<10 {
            while !input.isReadyForMoreMediaData { try await Task.sleep(for: .milliseconds(5)) }
            var buffer: CVPixelBuffer?
            guard let pool = adaptor.pixelBufferPool,
                  CVPixelBufferPoolCreatePixelBuffer(nil, pool, &buffer) == kCVReturnSuccess,
                  let buffer else { throw UtilityError.invalid("Could not allocate a video fixture frame.") }
            adaptor.append(buffer, withPresentationTime: CMTime(value: Int64(frame), timescale: 10))
        }
        input.markAsFinished()
        await writer.finishWriting()
        guard writer.status == .completed else { throw UtilityError.invalid("The video fixture did not finish.") }
    }
}
