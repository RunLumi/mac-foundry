import Foundation
@preconcurrency import Speech
import FoundryCore

/// One recognition callback, reduced to Sendable values so it can cross to the main actor.
struct SpeechRecognitionUpdate: Sendable, Equatable {
    var text: String?
    var isFinal: Bool
    var words: [TimedWord]
    var failureMessage: String?
}

protocol SpeechRecognitionTaskHandle: AnyObject {
    func cancel()
}

protocol SpeechRecognitionEngine: AnyObject {
    var isAvailable: Bool { get }
    var supportsOnDeviceRecognition: Bool { get }
    func startRecognition(
        of url: URL,
        handler: @escaping @Sendable (SpeechRecognitionUpdate) -> Void
    ) -> any SpeechRecognitionTaskHandle
}

/// The Speech framework entry points TranscriptSession depends on. The system value is the real
/// framework; tests substitute a synthetic one so no permission prompt or recognition runs.
@MainActor struct SpeechServices {
    var requestAuthorization: (@escaping @Sendable (Bool) -> Void) -> Void
    var isAuthorized: () -> Bool
    var makeEngine: (Locale) -> (any SpeechRecognitionEngine)?

    static let system = SpeechServices(
        requestAuthorization: { completion in
            SFSpeechRecognizer.requestAuthorization { completion($0 == .authorized) }
        },
        isAuthorized: { SFSpeechRecognizer.authorizationStatus() == .authorized },
        makeEngine: { AppleSpeechEngine(locale: $0) }
    )
}

extension SFSpeechRecognitionTask: SpeechRecognitionTaskHandle {}

final class AppleSpeechEngine: SpeechRecognitionEngine {
    private let recognizer: SFSpeechRecognizer

    init?(locale: Locale) {
        guard let recognizer = SFSpeechRecognizer(locale: locale) else { return nil }
        self.recognizer = recognizer
    }

    var isAvailable: Bool { recognizer.isAvailable }
    var supportsOnDeviceRecognition: Bool { recognizer.supportsOnDeviceRecognition }

    func startRecognition(
        of url: URL,
        handler: @escaping @Sendable (SpeechRecognitionUpdate) -> Void
    ) -> any SpeechRecognitionTaskHandle {
        let request = SFSpeechURLRecognitionRequest(url: url)
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = true
        return recognizer.recognitionTask(with: request) { result, failure in
            handler(Self.update(result: result, failure: failure))
        }
    }

    static func update(result: SFSpeechRecognitionResult?, failure: (any Error)?) -> SpeechRecognitionUpdate {
        SpeechRecognitionUpdate(
            text: result?.bestTranscription.formattedString,
            isFinal: result?.isFinal ?? false,
            words: result?.bestTranscription.segments.map {
                TimedWord(text: $0.substring, start: $0.timestamp, duration: $0.duration)
            } ?? [],
            failureMessage: failure?.localizedDescription
        )
    }
}
