@preconcurrency import AVFoundation
import AudioToolbox
import CoreGraphics
import CoreMedia
import CoreVideo
import CryptoKit
import Foundation
import XCTest
@testable import CutFast

final class VideoTrimTests: XCTestCase {
    func testPassthroughExportTrimsPlayableAudioVideoAndLeavesSourceUntouched() async throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("CutFast-VideoTrimTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }

        let source = root.appendingPathComponent("source.mov")
        let destination = root.appendingPathComponent("trimmed.mov")
        try await makeAudioVideoSource(at: source, in: root)
        let originalBytes = try Data(contentsOf: source)
        let originalHash = SHA256.hash(data: originalBytes)
        let sourceInfo = try await VideoTrim.inspect(source)
        XCTAssertEqual(sourceInfo.duration, 4.0, accuracy: 0.2)

        let result = try await VideoTrim.export(
            source,
            start: 1.0,
            end: 3.0,
            destination: destination,
            format: .mov
        )
        XCTAssertEqual(result.destination, destination)
        XCTAssertEqual(result.requested, 2.0, accuracy: 0.001)
        XCTAssertTrue(FileManager.default.fileExists(atPath: destination.path))

        let output = AVURLAsset(url: destination)
        let actualDuration = try await output.load(.duration).seconds
        XCTAssertTrue(actualDuration.isFinite)
        XCTAssertGreaterThan(actualDuration, 0)
        XCTAssertEqual(result.duration, actualDuration, accuracy: 0.05)
        XCTAssertEqual(actualDuration, result.requested, accuracy: 0.5)

        let videoTracks = try await output.loadTracks(withMediaType: .video)
        XCTAssertFalse(videoTracks.isEmpty)
        let generator = AVAssetImageGenerator(asset: output)
        generator.appliesPreferredTrackTransform = true
        let frame = try await generator.image(at: CMTime(seconds: actualDuration / 2, preferredTimescale: 600)).image
        XCTAssertGreaterThan(frame.width, 0)
        XCTAssertGreaterThan(frame.height, 0)

        let audioTracks = try await output.loadTracks(withMediaType: .audio)
        XCTAssertFalse(audioTracks.isEmpty)
        let reader = try AVAssetReader(asset: output)
        let audioOutput = AVAssetReaderTrackOutput(
            track: try XCTUnwrap(audioTracks.first),
            outputSettings: [
                AVFormatIDKey: kAudioFormatLinearPCM,
                AVLinearPCMBitDepthKey: 16,
                AVLinearPCMIsBigEndianKey: false,
                AVLinearPCMIsFloatKey: false
            ]
        )
        XCTAssertTrue(reader.canAdd(audioOutput))
        reader.add(audioOutput)
        XCTAssertTrue(reader.startReading())
        let sample = try XCTUnwrap(audioOutput.copyNextSampleBuffer())
        XCTAssertGreaterThan(CMSampleBufferGetNumSamples(sample), 0)
        let sampleData = try XCTUnwrap(CMSampleBufferGetDataBuffer(sample))
        XCTAssertGreaterThan(CMBlockBufferGetDataLength(sampleData), 0)
        XCTAssertEqual(SHA256.hash(data: try Data(contentsOf: source)), originalHash)
    }

    func testCompatibleMP4PassthroughKeepsAudioAndVideo() async throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("CutFast-MP4TrimTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }

        let source = root.appendingPathComponent("source.mov")
        let destination = root.appendingPathComponent("trimmed.mp4")
        try await makeAudioVideoSource(at: source, in: root)
        let sourceHash = SHA256.hash(data: try Data(contentsOf: source))

        let result = try await VideoTrim.export(
            source,
            start: 1.0,
            end: 3.0,
            destination: destination,
            format: .mp4
        )

        let output = AVURLAsset(url: destination)
        let duration = try await output.load(.duration).seconds
        let videoTracks = try await output.loadTracks(withMediaType: .video)
        let audioTracks = try await output.loadTracks(withMediaType: .audio)
        XCTAssertEqual(result.destination, destination)
        XCTAssertEqual(duration, result.requested, accuracy: 0.5)
        XCTAssertFalse(videoTracks.isEmpty)
        XCTAssertFalse(audioTracks.isEmpty)
        XCTAssertEqual(SHA256.hash(data: try Data(contentsOf: source)), sourceHash)
    }

    func testExistingDestinationIsNeverReplaced() async throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("CutFast-DestinationTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: root) }

        let source = root.appendingPathComponent("source.mov")
        let destination = root.appendingPathComponent("existing.mov")
        try await makeAudioVideoSource(at: source, in: root)
        let existing = Data("keep existing destination".utf8)
        try existing.write(to: destination)

        do {
            _ = try await VideoTrim.export(source, start: 1, end: 2, destination: destination, format: .mov)
            XCTFail("Expected export to reject an existing destination.")
        } catch {
            XCTAssertEqual(try Data(contentsOf: destination), existing)
        }
    }

    private func makeAudioVideoSource(at destination: URL, in directory: URL) async throws {
        let videoOnly = directory.appendingPathComponent("video-only.mov")
        let audioFile = directory.appendingPathComponent("tone.wav")
        try await writeVideo(to: videoOnly)
        try writeTone(to: audioFile, duration: 4)

        let videoAsset = AVURLAsset(url: videoOnly)
        let audioAsset = AVURLAsset(url: audioFile)
        let videoTracks = try await videoAsset.loadTracks(withMediaType: .video)
        let audioTracks = try await audioAsset.loadTracks(withMediaType: .audio)
        let videoTrack = try XCTUnwrap(videoTracks.first)
        let audioTrack = try XCTUnwrap(audioTracks.first)
        let duration = try await videoAsset.load(.duration)
        let audioDuration = try await audioAsset.load(.duration)
        let clipDuration = CMTimeCompare(duration, audioDuration) <= 0 ? duration : audioDuration

        let composition = AVMutableComposition()
        let destinationVideo = try XCTUnwrap(composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid))
        let destinationAudio = try XCTUnwrap(composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid))
        try destinationVideo.insertTimeRange(CMTimeRange(start: .zero, duration: clipDuration), of: videoTrack, at: .zero)
        try destinationAudio.insertTimeRange(CMTimeRange(start: .zero, duration: clipDuration), of: audioTrack, at: .zero)

        let exporter = try XCTUnwrap(AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality))
        guard exporter.supportedFileTypes.contains(.mov) else { throw XCTSkip("MOV fixture export is unavailable.") }
        try await exporter.export(to: destination, as: .mov)
    }

    private func writeVideo(to url: URL) async throws {
        let width = 160
        let height = 120
        let frameRate: Int32 = 24
        let writer = try AVAssetWriter(outputURL: url, fileType: .mov)
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: width,
            AVVideoHeightKey: height,
            AVVideoCompressionPropertiesKey: [
                AVVideoAverageBitRateKey: 250_000,
                AVVideoMaxKeyFrameIntervalKey: frameRate
            ]
        ])
        input.expectsMediaDataInRealTime = false
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA),
            kCVPixelBufferWidthKey as String: width,
            kCVPixelBufferHeightKey as String: height,
            kCVPixelBufferCGImageCompatibilityKey as String: true,
            kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
        ])
        guard writer.canAdd(input) else { throw fixtureError("Video fixture input is unsupported.") }
        writer.add(input)
        guard writer.startWriting() else { throw writer.error ?? fixtureError("Could not start video fixture writer.") }
        writer.startSession(atSourceTime: .zero)
        defer { if writer.status == .writing { writer.cancelWriting() } }
        guard let pool = adaptor.pixelBufferPool else { throw fixtureError("Video fixture pixel-buffer pool is unavailable.") }

        for frameIndex in 0..<96 {
            try Task.checkCancellation()
            while !input.isReadyForMoreMediaData {
                try await Task.sleep(for: .milliseconds(2))
                try Task.checkCancellation()
            }
            var pixelBuffer: CVPixelBuffer?
            let status = CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &pixelBuffer)
            guard status == kCVReturnSuccess, let pixelBuffer else {
                throw fixtureError("Could not allocate a video fixture frame.")
            }
            guard CVPixelBufferLockBaseAddress(pixelBuffer, []) == kCVReturnSuccess else {
                throw fixtureError("Could not lock a video fixture frame.")
            }
            defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, []) }
            guard let base = CVPixelBufferGetBaseAddress(pixelBuffer) else {
                throw fixtureError("Could not access a video fixture frame.")
            }
            let bytes = base.assumingMemoryBound(to: UInt8.self)
            let rowBytes = CVPixelBufferGetBytesPerRow(pixelBuffer)
            for y in 0..<height {
                for x in 0..<width {
                    let offset = y * rowBytes + x * 4
                    bytes[offset] = UInt8((x + frameIndex * 3) & 0xff)
                    bytes[offset + 1] = UInt8((y * 2 + frameIndex) & 0xff)
                    bytes[offset + 2] = 180
                    bytes[offset + 3] = 255
                }
            }
            let presentationTime = CMTime(value: Int64(frameIndex), timescale: frameRate)
            guard adaptor.append(pixelBuffer, withPresentationTime: presentationTime) else {
                throw writer.error ?? fixtureError("Could not append a video fixture frame.")
            }
        }
        input.markAsFinished()
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            writer.finishWriting { continuation.resume() }
        }
        guard writer.status == .completed else {
            throw writer.error ?? fixtureError("Could not finish the video fixture.")
        }
    }

    private func fixtureError(_ message: String) -> NSError {
        NSError(domain: "CutFastTests", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
    }

    private func writeTone(to url: URL, duration: Int) throws {
        let sampleRate: UInt32 = 44_100
        let frameCount = Int(sampleRate) * duration
        let byteCount = frameCount * 2
        var data = Data()
        data.append(contentsOf: Array("RIFF".utf8))
        data.appendLittleEndian(UInt32(byteCount + 36))
        data.append(contentsOf: Array("WAVEfmt ".utf8))
        data.appendLittleEndian(UInt32(16))
        data.appendLittleEndian(UInt16(1))
        data.appendLittleEndian(UInt16(1))
        data.appendLittleEndian(sampleRate)
        data.appendLittleEndian(sampleRate * 2)
        data.appendLittleEndian(UInt16(2))
        data.appendLittleEndian(UInt16(16))
        data.append(contentsOf: Array("data".utf8))
        data.appendLittleEndian(UInt32(byteCount))
        for index in 0..<frameCount {
            let phase = 2.0 * Double.pi * 440.0 * Double(index) / Double(sampleRate)
            var sample = UInt16(bitPattern: Int16(sin(phase) * 5000)).littleEndian
            Swift.withUnsafeBytes(of: &sample) { data.append(contentsOf: $0) }
        }
        try data.write(to: url)
    }
}

private extension Data {
    mutating func appendLittleEndian(_ value: UInt16) {
        var value = value.littleEndian
        Swift.withUnsafeBytes(of: &value) { append(contentsOf: $0) }
    }

    mutating func appendLittleEndian(_ value: UInt32) {
        var value = value.littleEndian
        Swift.withUnsafeBytes(of: &value) { append(contentsOf: $0) }
    }
}
