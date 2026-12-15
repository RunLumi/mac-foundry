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
        let fixedModificationDate = Date(timeIntervalSince1970: 1_700_000_000)
        try FileManager.default.setAttributes([.modificationDate: fixedModificationDate], ofItemAtPath: source.path)
        let original = try AudioSourceFingerprint.read(source)
        let replacement = Data([3, 2, 1])
        try replacement.write(to: source)
        try FileManager.default.setAttributes([.modificationDate: fixedModificationDate], ofItemAtPath: source.path)
        let changed = try AudioSourceFingerprint.read(source)
        XCTAssertEqual(changed.size, original.size)
        XCTAssertEqual(changed.modifiedAt, original.modifiedAt)
        XCTAssertEqual(changed.fileIdentifier, original.fileIdentifier)
        XCTAssertNotEqual(changed.contentSHA256, original.contentSHA256)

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

    func testPlaybackLifecycleIgnoresStaleFinishAfterStop() {
        var lifecycle = PlaybackLifecycle()
        let oldToken = lifecycle.start()
        lifecycle.stop()
        let activeToken = lifecycle.start()

        XCTAssertFalse(lifecycle.finish(token: oldToken))
        XCTAssertTrue(lifecycle.matches(token: activeToken))
        XCTAssertTrue(lifecycle.finish(token: activeToken))
        XCTAssertFalse(lifecycle.isPlaying)
    }

    @MainActor
    func testPlaybackDelegateForwardsDecodeFailure() async throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("VoiceLocal-PlaybackTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }
        let source = root.appendingPathComponent("playback.wav")
        try writeToneCodedWave(duration: 1, to: source)
        let player = try AVAudioPlayer(contentsOf: source)
        let token = UUID()
        let forwarded = expectation(description: "decode failure forwarded")
        let delegate = AudioPlaybackDelegate(
            token: token,
            onFinish: { _, _ in XCTFail("A decode failure must not report normal playback finish.") },
            onDecodeError: { receivedToken, message in
                XCTAssertEqual(receivedToken, token)
                XCTAssertEqual(message, "Synthetic decode failure.")
                forwarded.fulfill()
            }
        )

        delegate.audioPlayerDecodeErrorDidOccur(
            player,
            error: UtilityError.invalid("Synthetic decode failure.")
        )
        await fulfillment(of: [forwarded], timeout: 2)
    }

    @MainActor
    func testExporterCreatesBoundedAlignedAudioSegmentsAndLeavesSourceUntouched() async throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("VoiceLocal-ChunkTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }
        let source = root.appendingPathComponent("synthetic.wav")
        try writeToneCodedWave(duration: 125, to: source)
        let sourceData = try Data(contentsOf: source)
        let sourceHash = SHA256.hash(data: sourceData)
        let sourceFingerprint = try AudioSourceFingerprint.read(source)
        let chunks = try AudioRecognitionPlan.make(duration: 125)
        let workspace = try VoiceLocalChunkWorkspace.create()
        defer { _ = workspace.remove() }

        XCTAssertEqual(chunks.count, 3)
        let startMarkers = [880.0, 770.0, 660.0]
        let endMarkers = [550.0, 440.0, 330.0]
        for chunk in chunks {
            let output = try await AudioChunkExporter.export(
                source: source,
                chunk: chunk,
                expectedSource: sourceFingerprint,
                workspace: workspace
            )
            let asset = AVURLAsset(url: output)
            let duration = try await asset.load(.duration).seconds
            let hasAudioTrack = try await AudioTrackInspector.containsAudioTrack(in: asset)
            let attributes = try FileManager.default.attributesOfItem(atPath: output.path)
            let bytes = try XCTUnwrap((attributes[.size] as? NSNumber)?.int64Value)
            XCTAssertEqual(abs(duration - chunk.duration), 0, accuracy: 1.0)
            XCTAssertLessThanOrEqual(bytes, AudioRecognitionPlan.maximumChunkBytes)
            XCTAssertTrue(hasAudioTrack)
            XCTAssertEqual(
                try estimateFrequency(in: output, startingAt: 0.15, duration: 0.2),
                startMarkers[chunk.index],
                accuracy: 60,
                "The exported segment start did not align with source segment \(chunk.index)."
            )
            XCTAssertEqual(
                try estimateFrequency(in: output, startingAt: chunk.duration - 0.35, duration: 0.2),
                endMarkers[chunk.index],
                accuracy: 60,
                "The exported segment end did not align with source segment \(chunk.index)."
            )
            XCTAssertTrue(workspace.removeChunk(output))
        }
        XCTAssertEqual(SHA256.hash(data: try Data(contentsOf: source)), sourceHash)
    }

    private func writeToneCodedWave(duration: Int, to url: URL) throws {
        let sampleRate = 16_000.0
        let format = try XCTUnwrap(AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1))
        let file = try AVAudioFile(forWriting: url, settings: format.settings)
        let framesPerSecond = 16_000
        let startMarkers = [880.0, 770.0, 660.0]
        let endMarkers = [550.0, 440.0, 330.0]
        let bodyFrequencies = [220.0, 330.0, 440.0]
        for second in 0..<duration {
            let segmentIndex = min(second / 55, 2)
            let localSecond = second - segmentIndex * 55
            let segmentLength = segmentIndex == 2 ? 15 : 55
            let frequency = localSecond == 0
                ? startMarkers[segmentIndex]
                : localSecond == segmentLength - 1
                    ? endMarkers[segmentIndex]
                    : bodyFrequencies[segmentIndex]
            let buffer = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(framesPerSecond)))
            buffer.frameLength = AVAudioFrameCount(framesPerSecond)
            let channelData = try XCTUnwrap(buffer.floatChannelData)
            let samples = channelData[0]
            for index in 0..<framesPerSecond {
                let time = Double(second * framesPerSecond + index) / sampleRate
                samples[index] = Float(0.25 * sin(2 * .pi * frequency * time))
            }
            try file.write(from: buffer)
        }
    }

    private func estimateFrequency(in url: URL, startingAt start: Double, duration: Double) throws -> Double {
        let file = try AVAudioFile(forReading: url)
        let sampleRate = file.processingFormat.sampleRate
        file.framePosition = AVAudioFramePosition((start * sampleRate).rounded())
        let frameCount = AVAudioFrameCount((duration * sampleRate).rounded())
        let buffer = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: frameCount))
        try file.read(into: buffer, frameCount: frameCount)
        let channels = try XCTUnwrap(buffer.floatChannelData)
        let samples = channels[0]
        let count = Int(buffer.frameLength)
        guard count > 1 else { throw UtilityError.invalid("Audio fixture window was empty.") }
        var crossings = 0
        for index in 1..<count where samples[index - 1] < 0 && samples[index] >= 0 {
            crossings += 1
        }
        return Double(crossings) / (Double(count) / sampleRate)
    }
}
