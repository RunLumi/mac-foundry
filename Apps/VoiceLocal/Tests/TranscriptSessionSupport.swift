import AVFoundation
import Foundation
import XCTest
import FoundryCore
@testable import VoiceLocal

/// A recognition task that records whether the session cancelled it.
final class FakeRecognitionTask: SpeechRecognitionTaskHandle, @unchecked Sendable {
    private(set) var cancelled = false
    func cancel() { cancelled = true }
}

/// A synthetic engine: no Speech framework, no permission prompt, results are pushed by the test.
final class FakeSpeechEngine: SpeechRecognitionEngine, @unchecked Sendable {
    var isAvailable = true
    var supportsOnDeviceRecognition = true
    private(set) var requests: [URL] = []
    private(set) var requestFileExisted: [Bool] = []
    private(set) var tasks: [FakeRecognitionTask] = []
    private var handlers: [@Sendable (SpeechRecognitionUpdate) -> Void] = []

    var requestCount: Int { requests.count }

    func startRecognition(
        of url: URL,
        handler: @escaping @Sendable (SpeechRecognitionUpdate) -> Void
    ) -> any SpeechRecognitionTaskHandle {
        requests.append(url)
        requestFileExisted.append(FileManager.default.fileExists(atPath: url.path))
        handlers.append(handler)
        let task = FakeRecognitionTask()
        tasks.append(task)
        return task
    }

    func emit(_ update: SpeechRecognitionUpdate, request index: Int? = nil) {
        handlers[index ?? handlers.count - 1](update)
    }

    func finish(_ text: String, words: [TimedWord] = [], request index: Int? = nil) {
        emit(SpeechRecognitionUpdate(text: text, isFinal: true, words: words, failureMessage: nil), request: index)
    }

    func partial(_ text: String) {
        emit(SpeechRecognitionUpdate(text: text, isFinal: false, words: [], failureMessage: nil))
    }

    func fail(_ message: String) {
        emit(SpeechRecognitionUpdate(text: nil, isFinal: false, words: [], failureMessage: message))
    }
}

@MainActor final class FakeSpeech {
    var authorized = true
    var deferAuthorization = false
    var engine: FakeSpeechEngine? = FakeSpeechEngine()
    private(set) var authorizationRequests = 0
    private(set) var requestedLocales: [String] = []
    private var pending: [@Sendable (Bool) -> Void] = []

    var services: SpeechServices {
        SpeechServices(
            requestAuthorization: { [self] completion in
                authorizationRequests += 1
                if deferAuthorization { pending.append(completion) } else { completion(authorized) }
            },
            isAuthorized: { [self] in authorized },
            makeEngine: { [self] locale in
                requestedLocales.append(locale.identifier)
                return engine
            }
        )
    }

    func releasePendingAuthorization(_ value: Bool) {
        let callbacks = pending
        pending = []
        for callback in callbacks { callback(value) }
    }
}

enum SyntheticAudio {
    /// Writes silent mono PCM of the given length, so exports have a real audio track.
    static func write(seconds: Int, to url: URL) throws {
        let format = try XCTUnwrap(AVAudioFormat(standardFormatWithSampleRate: 16_000, channels: 1))
        let file = try AVAudioFile(forWriting: url, settings: format.settings)
        let buffer = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 16_000))
        buffer.frameLength = 16_000
        let samples = try XCTUnwrap(buffer.floatChannelData)[0]
        for index in 0..<16_000 { samples[index] = 0 }
        for _ in 0..<seconds { try file.write(from: buffer) }
    }

    /// A sparse regular file: reports a large size without using disk.
    static func writeSparse(bytes: UInt64, to url: URL) throws {
        XCTAssertTrue(FileManager.default.createFile(atPath: url.path, contents: Data()))
        let handle = try FileHandle(forWritingTo: url)
        try handle.truncate(atOffset: bytes)
        try handle.close()
    }
}

@MainActor class TranscriptSessionTestCase: XCTestCase {
    var root: URL!
    var audio: URL!
    var speech: FakeSpeech!
    var session: TranscriptSession!

    /// Builds a session over a fresh synthetic recording. Three 55-second segments for 120 seconds.
    func makeSession(seconds: Int = 120, consent: Bool = true) throws {
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("VoiceLocal-SessionTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        audio = root.appendingPathComponent("recording.wav")
        try SyntheticAudio.write(seconds: seconds, to: audio)
        speech = FakeSpeech()
        session = TranscriptSession(services: speech.services)
        session.consent = consent
        addTeardownBlock { @MainActor [session = session!, root = root!] in
            session.cancel()
            session.clear()
            try? FileManager.default.removeItem(at: root)
        }
    }

    var engine: FakeSpeechEngine { speech.engine! }

    func waitUntil(
        _ description: String,
        timeout: TimeInterval = 20,
        tight: Bool = false,
        file: StaticString = #filePath,
        line: UInt = #line,
        _ condition: () -> Bool
    ) async {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition(), Date() < deadline {
            if tight { await Task.yield() } else { try? await Task.sleep(for: .milliseconds(10)) }
        }
        XCTAssertTrue(condition(), "Timed out waiting for: \(description)", file: file, line: line)
    }

    func word(_ text: String, at start: Double, duration: Double = 0.5) -> TimedWord {
        TimedWord(text: text, start: start, duration: duration)
    }

    /// Starts the session and waits until the first segment is handed to the recognizer.
    func startAndAwaitFirstRecognition() async {
        session.start(audio)
        await waitUntil("first segment recognition") { engine.requestCount == 1 }
    }

    /// Delivers a final result for the current request and waits for the next request.
    func completeSegment(_ text: String, words: [TimedWord] = [], expectingRequests count: Int) async {
        engine.finish(text, words: words)
        await waitUntil("request \(count)") { engine.requestCount == count || !session.busy }
    }
}
