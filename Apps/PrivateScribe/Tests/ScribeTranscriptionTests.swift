import Foundation
import XCTest
@testable import PrivateScribe

final class ScribeTranscriptionTests: ScribeTestCase {
    private let unavailableMessage = "English on-device speech recognition is unavailable. No cloud fallback."

    func testTranscriptionRequiresConsentAndAnIdleSession() throws {
        let audio = try importedAudio()
        let withoutConsent = makeSession()
        withoutConsent.transcribe(audio)
        XCTAssertFalse(withoutConsent.transcribing)
        XCTAssertEqual(harness.authCalls, 0)

        let busy = makeConsentedSession()
        busy.drafting = true
        busy.transcribe(audio)
        XCTAssertFalse(busy.transcribing)
        XCTAssertEqual(harness.authCalls, 0)
    }

    func testHappyPathStreamsPartialTextThenFinishesWithAReviewPrompt() async throws {
        let audio = try importedAudio()
        let session = makeConsentedSession()
        session.transcript = "old"
        session.note = "old note"
        session.reviewed = true
        session.transcriptChecked = true

        session.transcribe(audio)
        XCTAssertTrue(session.transcribing)
        XCTAssertTrue(session.busy)
        XCTAssertTrue(session.transcript.isEmpty)
        XCTAssertTrue(session.note.isEmpty)
        XCTAssertFalse(session.reviewed)
        XCTAssertFalse(session.transcriptChecked)

        await waitUntil { !self.harness.engine.startedURLs.isEmpty }
        XCTAssertEqual(harness.engine.startedURLs, [audio])
        XCTAssertEqual(session.status, "Transcribing on this Mac…")

        harness.engine.emit(text: "Patient reports")
        await waitUntil { session.transcript == "Patient reports" }
        XCTAssertTrue(session.transcribing, "A partial result is not the end of transcription.")

        harness.engine.emit(text: "Patient reports mild headache", isFinal: true)
        await waitUntil { !session.transcribing }
        XCTAssertEqual(session.transcript, "Patient reports mild headache")
        XCTAssertEqual(session.status, "Review the transcript against the recording before drafting.")
        XCTAssertNil(session.error)
        XCTAssertFalse(session.transcriptChecked, "A person must still confirm the transcript is accurate.")
        XCTAssertFalse(session.canDraft)
    }

    func testPermissionDeniedFinishesWithAnErrorAndNoEngine() async throws {
        harness.authorized = false
        let session = makeConsentedSession()

        session.transcribe(try importedAudio())
        await waitUntil { !session.transcribing }

        XCTAssertEqual(session.error, "Speech recognition permission denied or consent withdrawn.")
        XCTAssertEqual(session.status, "Recognition failed or incomplete. Verify every word before drafting.")
        XCTAssertEqual(harness.engine.availabilityChecks, 0)
        XCTAssertTrue(harness.engine.startedURLs.isEmpty)
    }

    func testConsentWithdrawnWhilePermissionPromptIsOpenNeverStartsRecognition() async throws {
        harness.deferAuthorization = true
        let session = makeConsentedSession()
        session.transcribe(try importedAudio())
        XCTAssertEqual(session.status, "Checking local recognition availability.")

        session.consent = false
        harness.completeAuthorization(true)
        await waitUntil { !session.transcribing }

        XCTAssertEqual(session.error, "Speech recognition permission denied or consent withdrawn.")
        XCTAssertTrue(harness.engine.startedURLs.isEmpty)
    }

    func testUnavailableOnDeviceRecognitionNeverFallsBackToTheCloud() async throws {
        harness.engine.available = false
        let session = makeConsentedSession()

        session.transcribe(try importedAudio())
        await waitUntil { !session.transcribing }

        XCTAssertEqual(session.error, unavailableMessage)
        XCTAssertTrue(harness.engine.startedURLs.isEmpty)
        XCTAssertEqual(harness.engine.availabilityChecks, 1)
    }

    func testEngineThatCannotStartIsReportedInsteadOfHangingUntilTimeout() async throws {
        harness.engine.returnsTask = false
        let session = makeConsentedSession()

        session.transcribe(try importedAudio())
        await waitUntil { !session.transcribing }

        XCTAssertEqual(session.error, unavailableMessage)
        XCTAssertFalse(session.transcribing)
    }

    func testRecognitionFailureKeepsThePartialTranscriptButMarksItIncomplete() async throws {
        let session = makeConsentedSession()
        session.transcribe(try importedAudio())
        await waitUntil { !self.harness.engine.startedURLs.isEmpty }

        harness.engine.emit(text: "Patient reports", failure: "Recognition was interrupted")
        await waitUntil { !session.transcribing }

        XCTAssertEqual(session.transcript, "Patient reports")
        XCTAssertEqual(session.error, "Recognition was interrupted")
        XCTAssertEqual(session.status, "Recognition failed or incomplete. Verify every word before drafting.")
        XCTAssertFalse(session.transcriptChecked)
    }

    func testFailureWithoutAnyTextDoesNotInventATranscript() async throws {
        let session = makeConsentedSession()
        session.transcribe(try importedAudio())
        await waitUntil { !self.harness.engine.startedURLs.isEmpty }

        harness.engine.emit(failure: "No speech detected")
        await waitUntil { !session.transcribing }

        XCTAssertTrue(session.transcript.isEmpty)
        XCTAssertEqual(session.error, "No speech detected")
    }

    func testCancellingStopsTheEngineAndIgnoresLateResults() async throws {
        let session = makeConsentedSession()
        session.transcribe(try importedAudio())
        await waitUntil { !self.harness.engine.startedURLs.isEmpty }
        harness.engine.emit(text: "Partial")
        await waitUntil { session.transcript == "Partial" }

        session.cancelTranscription()

        XCTAssertFalse(session.transcribing)
        XCTAssertEqual(harness.engine.task.cancelCalls, 1)
        XCTAssertEqual(session.status, "Cancelled — partial transcript may remain.")
        XCTAssertNil(session.error)
        XCTAssertEqual(session.transcript, "Partial")

        harness.engine.emit(text: "Late stale result", isFinal: true)
        await settle()
        XCTAssertEqual(session.transcript, "Partial", "A cancelled job must not publish a stale result.")
        XCTAssertFalse(session.transcribing)
    }

    func testCancelWhenIdleChangesNothing() {
        let session = makeConsentedSession()
        let status = session.status

        session.cancelTranscription()

        XCTAssertEqual(session.status, status)
        XCTAssertEqual(harness.engine.task.cancelCalls, 0)
    }

    func testClosingTheWindowStopsRecordingAndCancelsTranscription() async throws {
        let session = makeConsentedSession()
        await session.beginRecording()
        session.stopRecording()
        session.transcribe(try importedAudio())
        await waitUntil { !self.harness.engine.startedURLs.isEmpty }

        session.windowDidDisappear()

        XCTAssertFalse(session.transcribing)
        XCTAssertEqual(harness.engine.task.cancelCalls, 1)
    }

    func testTimeoutCancelsRecognitionAndWarnsTheTranscriptIsIncomplete() async throws {
        harness.timeout = .milliseconds(80)
        let session = makeConsentedSession()
        session.transcribe(try importedAudio())
        await waitUntil { !self.harness.engine.startedURLs.isEmpty }
        harness.engine.emit(text: "Half a sentence")
        await waitUntil { session.transcript == "Half a sentence" }

        await waitUntil { !session.transcribing }

        XCTAssertEqual(session.error, "Recognition timed out. Any transcript is incomplete; verify it against the recording before use.")
        XCTAssertEqual(harness.engine.task.cancelCalls, 1)
        XCTAssertEqual(session.transcript, "Half a sentence")
        XCTAssertFalse(session.transcriptChecked)
    }

    func testFinishingEarlyDisarmsTheTimeout() async throws {
        harness.timeout = .milliseconds(120)
        let session = makeConsentedSession()
        session.transcribe(try importedAudio())
        await waitUntil { !self.harness.engine.startedURLs.isEmpty }
        harness.engine.emit(text: "Done", isFinal: true)
        await waitUntil { !session.transcribing }

        try await Task.sleep(for: .milliseconds(250))

        XCTAssertNil(session.error, "A stale timer must not report a timeout after a normal finish.")
        XCTAssertEqual(session.status, "Review the transcript against the recording before drafting.")
    }

    func testImportResultStartsTranscriptionOrReportsTheFailure() async throws {
        let session = makeConsentedSession()
        session.importFinished(.failure(ScribeTestFailure(message: "File could not be opened")))
        XCTAssertEqual(session.error, "File could not be opened")
        XCTAssertFalse(session.transcribing)

        session.error = nil
        let audio = try importedAudio()
        session.importFinished(.success(audio))
        XCTAssertTrue(session.transcribing)
        await waitUntil { !self.harness.engine.startedURLs.isEmpty }
        XCTAssertEqual(harness.engine.startedURLs, [audio])
    }

    func testImportedAudioIsNeverDeletedByRemoveOrReset() async throws {
        let audio = try importedAudio()
        let session = makeConsentedSession()
        session.transcribe(audio)
        await waitUntil { !self.harness.engine.startedURLs.isEmpty }
        harness.engine.emit(text: "Words", isFinal: true)
        await waitUntil { !session.transcribing }

        session.removeRecording()
        session.reset()

        XCTAssertTrue(FileManager.default.fileExists(atPath: audio.path))
        XCTAssertFalse(session.hasRecording)
    }
}
