import Foundation
import AVFoundation
import whisper
import FoundryCore

private final class WhisperCancellation: @unchecked Sendable {
    private let lock = NSLock()
    private var stopped = false
    func cancel() { lock.withLock { stopped = true } }
    var cancelled: Bool { lock.withLock { stopped } }
}
private final class WhisperHandle {
    let pointer: OpaquePointer
    init(path: URL) throws {
        var params = whisper_context_default_params()
        params.use_gpu = true
        guard let ptr = path.path.withCString({ whisper_init_from_file_with_params($0, params) }) else { throw LocalModelError.inference }
        pointer = ptr
    }
    deinit { whisper_free(pointer) }
}

struct WhisperChunkResult: Sendable {
    let text: String
    let words: [TimedWord]
}

/// One context per session, serial inference, no network and no raw audio logging.
actor WhisperLocalEngine {
    private let model: LocalSpeechModel
    private var handle: WhisperHandle?
    init(model: LocalSpeechModel) { self.model = model }
    func recognize(_ url: URL, language: String, duration: Double) async throws -> WhisperChunkResult {
        let token = WhisperCancellation()
        return try await withTaskCancellationHandler {
            try Task.checkCancellation()
            if handle == nil {
                let path = try SpeechModelFiles.path(model)
                try SpeechModelFiles.verify(path, model: model)
                handle = try WhisperHandle(path: path)
            }
            guard let ctx = handle?.pointer else { throw LocalModelError.inference }
            let samples = try Self.samples(url)
            try Task.checkCancellation()
            if !samples.contains(where: { abs($0) > 0.0005 }) { return WhisperChunkResult(text: "", words: []) }
            var params = whisper_full_default_params(WHISPER_SAMPLING_GREEDY)
            params.n_threads = Int32(min(6, max(1, ProcessInfo.processInfo.activeProcessorCount - 2)))
            params.print_special = false
            params.print_progress = false
            params.print_realtime = false
            params.print_timestamps = false
            params.no_context = true
            params.abort_callback = { context in
                guard let context else { return false }
                return Unmanaged<WhisperCancellation>.fromOpaque(context).takeUnretainedValue().cancelled
            }
            params.abort_callback_user_data = Unmanaged.passUnretained(token).toOpaque()
            let code = language.withCString { lang in
                params.language = lang
                return samples.withUnsafeBufferPointer { data in
                    whisper_full(ctx, params, data.baseAddress, Int32(data.count))
                }
            }
            try Task.checkCancellation()
            guard code == 0, !token.cancelled else { throw LocalModelError.inference }
            var pieces: [String] = []
            var words: [TimedWord] = []
            for index in 0..<whisper_full_n_segments(ctx) {
                guard let raw = whisper_full_get_segment_text(ctx, index) else { continue }
                let text = String(cString: raw).trimmingCharacters(in: .whitespacesAndNewlines)
                guard !text.isEmpty else { continue }
                pieces.append(text)
                let start = max(0, Double(whisper_full_get_segment_t0(ctx, index)) / 100)
                let end = min(duration, Double(whisper_full_get_segment_t1(ctx, index)) / 100)
                if end > start { words.append(TimedWord(text: text, start: start, duration: end - start)) }
            }
            return WhisperChunkResult(text: pieces.joined(separator: " "), words: words)
        } onCancel: { token.cancel() }
    }
    private static func samples(_ url: URL) throws -> [Float] {
        let file = try AVAudioFile(forReading: url)
        let source = file.processingFormat
        guard source.sampleRate > 0, source.channelCount > 0, file.length > 0,
              Double(file.length) / source.sampleRate <= 56,
              let buffer = AVAudioPCMBuffer(pcmFormat: source, frameCapacity: AVAudioFrameCount(file.length)),
              let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: 16000, channels: 1, interleaved: false),
              let converter = AVAudioConverter(from: source, to: format),
              let output = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(ceil(Double(file.length) * 16000 / source.sampleRate) + 1024))
        else { throw LocalModelError.decode }
        try file.read(into: buffer)
        var supplied = false
        var error: NSError?
        let status = converter.convert(to: output, error: &error) { _, state in
            if supplied { state.pointee = .endOfStream; return nil }
            supplied = true
            state.pointee = .haveData
            return buffer
        }
        guard status != .error, error == nil, let data = output.floatChannelData?[0], output.frameLength > 0 else { throw LocalModelError.decode }
        return Array(UnsafeBufferPointer(start: data, count: Int(output.frameLength)))
    }
}
