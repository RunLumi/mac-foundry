import Foundation
import Speech
import XCTest
import FoundryCore
@testable import VoiceLocal

@MainActor
final class TranscriptDeskModelTests: TranscriptSessionTestCase {
    private func finishedSession() async throws {
        try makeSession(seconds: 20)
        await startAndAwaitFirstRecognition()
        engine.finish("hello world", words: [word("hello", at: 1), word("world", at: 1.6)])
        await waitUntil("final") { session.final }
    }

    func testFreshSessionControls() throws {
        try makeSession()
        XCTAssertTrue(session.canPickAudio)
        XCTAssertTrue(session.canEditConsent)
        XCTAssertTrue(session.canChangeLanguage)
        XCTAssertTrue(session.isTranscriptEditable)
        XCTAssertFalse(session.canMarkReviewed)
        XCTAssertFalse(session.exportControlsEnabled)
        XCTAssertFalse(session.canSaveTimedSRT)
        XCTAssertFalse(session.showsEditedSRTNotice)
        XCTAssertEqual(session.playbackButtonTitle, "Play source audio")
        XCTAssertEqual(session.pauseButtonTitle, "Pause after segment")

        session.consent = false
        XCTAssertFalse(session.canPickAudio)
    }

    func testControlsLockWhileRecognitionRuns() async throws {
        try makeSession()
        await startAndAwaitFirstRecognition()
        XCTAssertFalse(session.canPickAudio)
        XCTAssertFalse(session.canEditConsent)
        XCTAssertFalse(session.canChangeLanguage)
        XCTAssertFalse(session.isTranscriptEditable)
        XCTAssertFalse(session.exportControlsEnabled)
    }

    func testExportNeedsReviewAndEditsInvalidateIt() async throws {
        try await finishedSession()
        XCTAssertTrue(session.canMarkReviewed)
        XCTAssertFalse(session.exportControlsEnabled, "Export stays locked until the transcript is reviewed.")

        session.reviewed = true
        XCTAssertTrue(session.exportControlsEnabled)
        XCTAssertTrue(session.canSaveTimedSRT)
        XCTAssertFalse(session.showsEditedSRTNotice)

        session.consent = false
        XCTAssertFalse(session.exportControlsEnabled, "Withdrawing consent locks export.")
        session.consent = true

        session.transcript = "hello there"
        session.transcriptEdited()
        XCTAssertFalse(session.reviewed)
        XCTAssertFalse(session.canSaveTimedSRT, "Timings no longer align once the text is edited.")
        XCTAssertTrue(session.showsEditedSRTNotice)
    }

    func testSaveTranscriptWritesTheTextAndNeverOverwrites() async throws {
        try await finishedSession()
        let destination = root.appendingPathComponent("out.txt")
        session.saveTranscript(to: destination)
        XCTAssertNil(session.error)
        XCTAssertEqual(try String(contentsOf: destination, encoding: .utf8), "hello world")

        session.transcript = "changed"
        session.saveTranscript(to: destination)
        XCTAssertNotNil(session.error)
        XCTAssertEqual(try String(contentsOf: destination, encoding: .utf8), "hello world")
    }

    func testSaveSubtitleWritesSRTOnlyWhileTimingsStillAlign() async throws {
        try await finishedSession()
        let destination = root.appendingPathComponent("out.srt")
        session.saveSubtitle(to: destination)
        let written = try String(contentsOf: destination, encoding: .utf8)
        XCTAssertTrue(written.contains("00:00:01,000 --> 00:00:02,100\nhello world"), written)

        session.saveSubtitle(to: destination)
        XCTAssertNotNil(session.error, "An existing file is not overwritten.")

        let edited = root.appendingPathComponent("edited.srt")
        session.error = nil
        session.transcript = "edited"
        session.saveSubtitle(to: edited)
        XCTAssertFalse(FileManager.default.fileExists(atPath: edited.path))
        XCTAssertNil(session.error)
    }

    func testSaveSubtitleDoesNothingWithoutTimedWords() async throws {
        try makeSession(seconds: 20)
        await startAndAwaitFirstRecognition()
        engine.finish("no timing")
        await waitUntil("final") { session.final }
        let destination = root.appendingPathComponent("none.srt")
        session.saveSubtitle(to: destination)
        XCTAssertFalse(FileManager.default.fileExists(atPath: destination.path))
    }

    func testConsentWithdrawalDiscardsTheSession() async throws {
        try await finishedSession()
        XCTAssertFalse(session.consentChanged(to: true))
        XCTAssertEqual(session.transcript, "hello world")

        session.consent = false
        XCTAssertTrue(session.consentChanged(to: false))
        XCTAssertEqual(session.transcript, "")
        XCTAssertEqual(session.status, "Session cleared.")
        XCTAssertFalse(session.final)
    }

    func testSupportedLanguagesAreUniqueAndSelectableByLocale() {
        let languages = TranscriptLanguage.supported
        XCTAssertEqual(languages.count, 11)
        XCTAssertEqual(Set(languages.map(\.code)).count, languages.count)
        XCTAssertEqual(languages.first, TranscriptLanguage(code: "en-US", name: "English (US)"))
        XCTAssertTrue(languages.allSatisfy { !$0.name.isEmpty && $0.id == $0.code })
        XCTAssertTrue(languages.map(\.code).contains("vi-VN"))
    }
}

@MainActor
final class SpeechServicesTests: XCTestCase {
    func testUpdateCarriesTheRecognizerFailureAndDefaultsEverythingElse() {
        let failed = AppleSpeechEngine.update(result: nil, failure: UtilityError.invalid("Recognizer failed."))
        XCTAssertEqual(failed.failureMessage, "Recognizer failed.")
        XCTAssertNil(failed.text)
        XCTAssertFalse(failed.isFinal)
        XCTAssertEqual(failed.words, [])

        let empty = AppleSpeechEngine.update(result: nil, failure: nil)
        XCTAssertEqual(empty, SpeechRecognitionUpdate(text: nil, isFinal: false, words: [], failureMessage: nil))
    }

    func testSystemServicesWrapTheSpeechFramework() throws {
        let services = SpeechServices.system
        XCTAssertEqual(services.isAuthorized(), SFSpeechRecognizer.authorizationStatus() == .authorized)
        XCTAssertNil(services.makeEngine(Locale(identifier: "zz-ZZ")))
        XCTAssertNil(AppleSpeechEngine(locale: Locale(identifier: "zz-ZZ")))

        let engine = try XCTUnwrap(services.makeEngine(Locale(identifier: "en-US")))
        let reference = try XCTUnwrap(SFSpeechRecognizer(locale: Locale(identifier: "en-US")))
        XCTAssertEqual(engine.isAvailable, reference.isAvailable)
        XCTAssertEqual(engine.supportsOnDeviceRecognition, reference.supportsOnDeviceRecognition)
    }
}
