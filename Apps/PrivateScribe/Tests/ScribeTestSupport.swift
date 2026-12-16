import Foundation
import XCTest
@testable import PrivateScribe

final class FakeRecorder: ScribeAudioRecording {
    var recordResult = true
    private(set) var recordCalls = 0
    private(set) var stopCalls = 0
    func record() -> Bool { recordCalls += 1; return recordResult }
    func stop() { stopCalls += 1 }
}

final class FakeRecognitionTask: ScribeRecognitionTask {
    private(set) var cancelCalls = 0
    func cancel() { cancelCalls += 1 }
}

@MainActor final class FakeSpeechEngine: ScribeSpeechEngine {
    var available = true
    var returnsTask = true
    let task = FakeRecognitionTask()
    private(set) var availabilityChecks = 0
    private(set) var startedURLs: [URL] = []
    private(set) var handler: (@Sendable (ScribeRecognitionUpdate) -> Void)?

    func isAvailableOnDevice() -> Bool { availabilityChecks += 1; return available }
    func start(_ url: URL, handler: @escaping @Sendable (ScribeRecognitionUpdate) -> Void) -> (any ScribeRecognitionTask)? {
        startedURLs.append(url)
        self.handler = handler
        return returnsTask ? task : nil
    }
    func emit(text: String? = nil, isFinal: Bool = false, failure: String? = nil) {
        handler?(ScribeRecognitionUpdate(text: text, isFinal: isFinal, failure: failure))
    }
}

struct ScribeTestFailure: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

/// Fake system edges: no microphone, no permission prompt, no speech engine and no language model.
@MainActor final class ScribeHarness {
    var support: URL
    var supportError: Error?
    var micGranted = true
    private(set) var micCalls = 0
    var onMicPrompt: (() -> Void)?
    var recorder = FakeRecorder()
    var recorderError: Error?
    var onMakeRecorder: ((URL) -> Void)?
    private(set) var recorderURLs: [URL] = []
    var authorized = true
    var deferAuthorization = false
    private(set) var authCalls = 0
    private(set) var pendingAuthorization: (@Sendable (Bool) -> Void)?
    let engine = FakeSpeechEngine()
    var draftOutcome: Result<String?, Error> = .success("Local note")
    var onDraft: (() -> Void)?
    private(set) var draftRequests: [ScribeDraftRequest] = []
    var timeout: Duration = .seconds(60)
    var clock = Date(timeIntervalSince1970: 1_000_000)

    init(support: URL) { self.support = support }

    func dependencies() -> ScribeDependencies {
        ScribeDependencies(
            supportDirectory: { [self] in
                if let supportError { throw supportError }
                return support
            },
            microphoneAccess: { [self] in
                micCalls += 1
                onMicPrompt?()
                return micGranted
            },
            makeRecorder: { [self] file in
                recorderURLs.append(file)
                onMakeRecorder?(file)
                if let recorderError { throw recorderError }
                return recorder
            },
            speechAuthorization: { [self] completion in
                authCalls += 1
                if deferAuthorization { pendingAuthorization = completion } else { completion(authorized) }
            },
            makeSpeechEngine: { [self] in engine },
            localDraft: { [self] request in
                draftRequests.append(request)
                onDraft?()
                return try draftOutcome.get()
            },
            transcriptionTimeout: timeout,
            now: { [self] in clock }
        )
    }

    func completeAuthorization(_ allowed: Bool) { pendingAuthorization?(allowed) }
}

@MainActor class ScribeTestCase: XCTestCase {
    var directory: URL!
    var harness: ScribeHarness!

    override func setUp() async throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("PrivateScribe-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        harness = ScribeHarness(support: directory.appendingPathComponent("Support", isDirectory: true))
    }

    override func tearDown() async throws {
        try? FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: directory.path)
        try? FileManager.default.removeItem(at: directory)
    }

    var recordings: URL { directory.appendingPathComponent("Recordings", isDirectory: true) }
    var pendingFile: URL { recordings.appendingPathComponent("pending.m4a") }

    func makeSession() -> ScribeSession {
        ScribeSession(recordingsDirectory: recordings, dependencies: harness.dependencies())
    }

    /// A session with consent given, ready to record or transcribe.
    func makeConsentedSession() -> ScribeSession {
        let session = makeSession()
        session.consent = true
        return session
    }

    func writePending(_ text: String = "synthetic audio placeholder") throws {
        try FileManager.default.createDirectory(at: recordings, withIntermediateDirectories: true)
        try Data(text.utf8).write(to: pendingFile)
    }

    func importedAudio() throws -> URL {
        let url = directory.appendingPathComponent("imported-\(UUID().uuidString).m4a")
        try Data("imported audio".utf8).write(to: url)
        return url
    }

    func waitUntil(timeout: TimeInterval = 3, _ condition: @escaping @MainActor () -> Bool) async {
        let end = Date().addingTimeInterval(timeout)
        while !condition(), Date() < end { try? await Task.sleep(for: .milliseconds(5)) }
    }

    /// Lets queued main-actor hops run so a negative assertion ("nothing changed") is meaningful.
    func settle() async { try? await Task.sleep(for: .milliseconds(60)) }
}
