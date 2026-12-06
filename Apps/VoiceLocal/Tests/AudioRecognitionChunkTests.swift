import AVFoundation
import CryptoKit
import Foundation
import XCTest
import FoundryCore
@testable import VoiceLocal

final class AudioRecognitionChunkTests: XCTestCase {
    func testPlanCoversLongDurationWithBoundedContiguousSegments() throws {
        let chunks = try AudioRecognitionPlan.make(duration: 3_605)

        XCTAssertEqual(chunks.count, 66)
        XCTAssertEqual(chunks.first?.start, 0)
        XCTAssertEqual(chunks.last?.duration, 30)
        XCTAssertEqual(chunks.reduce(0) { $0 + $1.duration }, 3_605, accuracy: 0.001)
        for (index, chunk) in chunks.enumerated() {
            XCTAssertEqual(chunk.index, index)
            XCTAssertLessThanOrEqual(chunk.duration, AudioRecognitionPlan.defaultChunkDuration)
            if index > 0 {
                XCTAssertEqual(chunks[index - 1].end, chunk.start, accuracy: 0.001)
            }
        }
    }

    func testPlannerRejectsInvalidAndUnsupportedDurations() {
        XCTAssertThrowsError(try AudioRecognitionPlan.make(duration: 0))
        XCTAssertThrowsError(try AudioRecognitionPlan.make(duration: .infinity))
        XCTAssertThrowsError(try AudioRecognitionPlan.make(duration: 7_201))
        XCTAssertThrowsError(try AudioRecognitionPlan.make(duration: 10, maximumDuration: 5))
    }

    func testCheckpointResumesAtFirstUnfinishedSegmentAndOffsetsWords() throws {
        let chunks = try AudioRecognitionPlan.make(duration: 115)
        var checkpoint = try RecognitionProgress(chunks: chunks)
        let firstWords = try AudioRecognitionPlan.offset(
            [TimedWord(text: "first", start: 1.25, duration: 0.5)], by: chunks[0].start
        )
        try checkpoint.append(ChunkTranscription(index: 0, text: "first", words: firstWords))

        XCTAssertEqual(checkpoint.nextChunk?.index, 1)
        XCTAssertEqual(checkpoint.fractionCompleted, 1.0 / 3.0, accuracy: 0.001)

        var resumed = checkpoint
        let secondWords = try AudioRecognitionPlan.offset(
            [TimedWord(text: "second", start: 2, duration: 0.4)], by: chunks[1].start
        )
        try resumed.append(ChunkTranscription(index: 1, text: "second", words: secondWords))
        XCTAssertEqual(resumed.nextChunk?.index, 2)
        XCTAssertEqual(resumed.timedWords.map(\.start), [1.25, 57])

        try resumed.append(ChunkTranscription(index: 2, text: "last", words: []))
        XCTAssertTrue(resumed.isComplete)
        XCTAssertNil(resumed.nextChunk)
        XCTAssertEqual(resumed.transcript, "first second last")
    }

    func testCheckpointRejectsOutOfOrderAndOutOfRangeWords() throws {
        let chunks = try AudioRecognitionPlan.make(duration: 110)
        var progress = try RecognitionProgress(chunks: chunks)
        XCTAssertThrowsError(try progress.append(ChunkTranscription(index: 1, text: "late", words: [])))
        XCTAssertThrowsError(try progress.append(ChunkTranscription(
            index: 0,
            text: "outside",
            words: [TimedWord(text: "outside", start: 56, duration: 0.5)]
        )))
    }

    func testSourceFingerprintDetectsChangesAndRejectsSymlinks() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("VoiceLocal-SourceTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }
        let source = root.appendingPathComponent("audio.wav")
        try Data([1, 2, 3]).write(to: source)
        let original = try AudioSourceFingerprint.read(source)
        try Data([1, 2, 3, 4]).write(to: source)
        XCTAssertNotEqual(try AudioSourceFingerprint.read(source), original)

        let link = root.appendingPathComponent("linked-audio.wav")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: source)
        XCTAssertThrowsError(try AudioSourceFingerprint.read(link))
    }

    func testWorkspaceIsPrivateAndRefusesSymlinkCleanup() throws {
        let workspace = try VoiceLocalChunkWorkspace.create()
        defer { _ = workspace.remove() }
        let attributes = try FileManager.default.attributesOfItem(atPath: workspace.directory.path)
        let permissions = try XCTUnwrap((attributes[.posixPermissions] as? NSNumber)?.intValue)
        XCTAssertEqual(permissions & 0o777, 0o700)

        let external = FileManager.default.temporaryDirectory
            .appendingPathComponent("VoiceLocal-outside-\(UUID().uuidString).m4a")
        defer { try? FileManager.default.removeItem(at: external) }
        try Data([1, 2, 3]).write(to: external)
        let symlink = workspace.chunkURL(index: 0)
        try FileManager.default.createSymbolicLink(at: symlink, withDestinationURL: external)

        XCTAssertFalse(workspace.removeChunk(symlink))
        XCTAssertFalse(workspace.remove())
        XCTAssertTrue(FileManager.default.fileExists(atPath: external.path))
        try FileManager.default.removeItem(at: symlink)
        XCTAssertTrue(workspace.remove())
    }

    @MainActor
    func testExporterCreatesBoundedAudioSegmentsAndLeavesSourceUntouched() async throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("VoiceLocal-ChunkTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }
        let source = root.appendingPathComponent("synthetic.wav")
        try writeSilentWave(duration: 125, to: source)
        let sourceData = try Data(contentsOf: source)
        let sourceHash = SHA256.hash(data: sourceData)
        let sourceFingerprint = try AudioSourceFingerprint.read(source)
        let chunks = try AudioRecognitionPlan.make(duration: 125)
        let workspace = try VoiceLocalChunkWorkspace.create()
        defer { _ = workspace.remove() }

        XCTAssertEqual(chunks.count, 3)
        for chunk in chunks {
            let output = try await AudioChunkExporter.export(
                source: source,
                chunk: chunk,
                expectedSource: sourceFingerprint,
                workspace: workspace
            )
            let asset = AVURLAsset(url: output)
            let duration = try await asset.load(.duration).seconds
            let hasAudioTrack = try await VoiceLocalMediaInspection.hasAudioTrack(at: output)
            let attributes = try FileManager.default.attributesOfItem(atPath: output.path)
            let bytes = try XCTUnwrap((attributes[.size] as? NSNumber)?.int64Value)
            XCTAssertEqual(abs(duration - chunk.duration), 0, accuracy: 1.0)
            XCTAssertLessThanOrEqual(bytes, AudioRecognitionPlan.maximumChunkBytes)
            XCTAssertTrue(hasAudioTrack)
            XCTAssertTrue(workspace.removeChunk(output))
        }
        XCTAssertEqual(SHA256.hash(data: try Data(contentsOf: source)), sourceHash)
    }

    private func writeSilentWave(duration: Int, to url: URL) throws {
        let sampleRate = 16_000.0
        let format = try XCTUnwrap(AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1))
        let file = try AVAudioFile(forWriting: url, settings: format.settings)
        let framesPerSecond = 16_000
        for _ in 0..<duration {
            let buffer = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(framesPerSecond)))
            buffer.frameLength = AVAudioFrameCount(framesPerSecond)
            let channelData = try XCTUnwrap(buffer.floatChannelData)
            let samples = channelData[0]
            for index in 0..<framesPerSecond { samples[index] = 0 }
            try file.write(from: buffer)
        }
    }
}
