import Foundation
import XCTest
import FoundryCore
@testable import VoiceLocal

@MainActor
final class TranscriptSessionFlowTests: TranscriptSessionTestCase {
    func testCompleteRecognitionJoinsSegmentsOffsetsTimingsAndCleansUp() async throws {
        try makeSession()
        XCTAssertEqual(session.status, "Choose audio you have permission to process.")
        await startAndAwaitFirstRecognition()

        XCTAssertTrue(session.busy)
        XCTAssertEqual(speech.requestedLocales, ["en-US"])
        XCTAssertEqual(session.status, "Recognizing segment 1 of 3 locally.")
        XCTAssertEqual(session.totalSegmentCount, 3)
        XCTAssertEqual(session.nextSegmentNumber, 1)
        XCTAssertEqual(engine.requestFileExisted, [true])
        XCTAssertEqual(engine.requests[0].pathExtension, "m4a")
        XCTAssertTrue(session.canRequestPause)
        XCTAssertFalse(session.canChooseAudio)

        engine.partial("hel")
        await waitUntil("partial text") { session.transcript == "hel" }
        XCTAssertFalse(session.reviewed)

        await completeSegment("hello", words: [word("hello", at: 1)], expectingRequests: 2)
        XCTAssertEqual(session.transcript, "hello")
        XCTAssertEqual(session.completedSegmentCount, 1)
        XCTAssertEqual(session.progressFraction, 1.0 / 3.0, accuracy: 0.0001)
        XCTAssertEqual(session.nextSegmentNumber, 2)
        XCTAssertFalse(FileManager.default.fileExists(atPath: engine.requests[0].path),
                       "A recognized segment's temporary audio is removed.")

        engine.partial("again")
        await waitUntil("second partial appended") { session.transcript == "hello again" }
        await completeSegment("again", words: [word("again", at: 2)], expectingRequests: 3)
        await completeSegment("", words: [], expectingRequests: 3)
        await waitUntil("final") { session.final }

        XCTAssertFalse(session.busy)
        XCTAssertEqual(session.transcript, "hello again")
        XCTAssertEqual(session.rawTranscript, "hello again")
        XCTAssertEqual(session.status, "Recognition completed in 3 local segments. Review against the source audio before export.")
        XCTAssertNil(session.error)
        XCTAssertNil(session.workspace, "The temporary workspace is gone once recognition completes.")
        let subtitle = try XCTUnwrap(session.subtitle)
        XCTAssertTrue(subtitle.contains("00:00:01,000 --> 00:00:01,500\nhello"), subtitle)
        XCTAssertTrue(subtitle.contains("00:00:57,000 --> 00:00:57,500\nagain"),
                      "Words from segment two are offset by the 55-second segment start.")
        XCTAssertTrue(session.canChooseAudio)
        XCTAssertFalse(session.canResume)
        XCTAssertEqual(session.progressFraction, 1)
    }

    func testResultWithoutTimedWordsCompletesWithoutSubtitle() async throws {
        try makeSession(seconds: 20)
        await startAndAwaitFirstRecognition()
        engine.finish("untimed")
        await waitUntil("final") { session.final }

        XCTAssertEqual(session.transcript, "untimed")
        XCTAssertNil(session.subtitle)
        XCTAssertEqual(session.status, "Recognition completed in 1 local segments. Review against the source audio before export.")
        XCTAssertFalse(session.canSaveTimedSRT)
    }

    func testStartIsIgnoredWithoutConsentAndWhileBusy() async throws {
        try makeSession(consent: false)
        session.start(audio)
        XCTAssertEqual(speech.authorizationRequests, 0)
        XCTAssertFalse(session.busy)
        XCTAssertEqual(session.status, "Choose audio you have permission to process.")

        session.consent = true
        await startAndAwaitFirstRecognition()
        session.start(audio)
        XCTAssertEqual(speech.authorizationRequests, 1)
        XCTAssertEqual(engine.requestCount, 1)
    }

    func testDeniedPermissionStopsBeforePlanning() async throws {
        try makeSession()
        speech.authorized = false
        session.start(audio)
        await waitUntil("denial") { !session.busy }

        XCTAssertEqual(session.error, "Speech permission denied or consent withdrawn.")
        XCTAssertEqual(session.status, "Recognition did not start. No cloud fallback was used.")
        XCTAssertEqual(session.totalSegmentCount, 0)
        XCTAssertEqual(engine.requestCount, 0)
        XCTAssertTrue(session.canChooseAudio)
    }

    func testConsentWithdrawnWhilePermissionPromptIsOpenStopsTheStart() async throws {
        try makeSession()
        speech.deferAuthorization = true
        session.start(audio)
        XCTAssertEqual(session.status, "Checking speech permission…")
        XCTAssertTrue(session.busy)

        session.consent = false
        speech.releasePendingAuthorization(true)
        await waitUntil("consent failure") { !session.busy }

        XCTAssertEqual(session.error, "Speech permission denied or consent withdrawn.")
        XCTAssertEqual(engine.requestCount, 0)
    }

    func testCancelWhilePermissionPromptIsOpenIgnoresTheLateAnswer() async throws {
        try makeSession()
        speech.deferAuthorization = true
        session.start(audio)
        session.cancel()

        XCTAssertFalse(session.busy)
        XCTAssertEqual(session.status, "Cancelled before any segments were prepared. Choose audio to try again.")
        speech.releasePendingAuthorization(true)
        try await Task.sleep(for: .milliseconds(100))

        XCTAssertFalse(session.busy, "A stale permission answer must not restart the cancelled session.")
        XCTAssertEqual(engine.requestCount, 0)
        XCTAssertEqual(session.status, "Cancelled before any segments were prepared. Choose audio to try again.")
    }

    func testUnavailableOnDeviceRecognitionNeverFallsBackToCloud() async throws {
        try makeSession()
        engine.supportsOnDeviceRecognition = false
        session.start(audio)
        await waitUntil("unavailable") { !session.busy }
        XCTAssertEqual(session.error, "On-device recognition for the selected language is unavailable. No cloud fallback.")
        XCTAssertEqual(engine.requestCount, 0)

        try await expectStartFails(engineAvailable: false)
        speech.engine = nil
        session.clear()
        session.start(audio)
        await waitUntil("no engine") { !session.busy && session.error != nil }
        XCTAssertEqual(session.error, "On-device recognition for the selected language is unavailable. No cloud fallback.")
    }

    private func expectStartFails(engineAvailable: Bool) async throws {
        engine.supportsOnDeviceRecognition = true
        engine.isAvailable = engineAvailable
        session.clear()
        session.start(audio)
        await waitUntil("engine unavailable") { !session.busy && session.error != nil }
        XCTAssertEqual(session.error, "On-device recognition for the selected language is unavailable. No cloud fallback.")
    }

    func testFileWithoutReadableAudioFailsBeforePlanning() async throws {
        try makeSession()
        let notAudio = root.appendingPathComponent("notes.wav")
        try Data("not audio".utf8).write(to: notAudio)
        session.start(notAudio)
        await waitUntil("invalid audio") { !session.busy }

        XCTAssertNotNil(session.error)
        XCTAssertEqual(session.status, "Recognition did not start. No cloud fallback was used.")
        XCTAssertEqual(engine.requestCount, 0)
    }

    func testOversizedAndNonRegularSourcesAreRejected() async throws {
        try makeSession()
        let huge = root.appendingPathComponent("huge.wav")
        try SyntheticAudio.writeSparse(bytes: UInt64(AudioRecognitionPlan.maximumInputBytes) + 1, to: huge)
        session.start(huge)
        await waitUntil("oversized") { !session.busy }
        XCTAssertEqual(session.error, "Select a regular audio file of at most 512 MiB.")

        session.start(root)
        await waitUntil("directory") { !session.busy && session.error == "Select a regular audio file of at most 512 MiB." }
        XCTAssertEqual(engine.requestCount, 0)
    }

    func testPauseAfterSegmentStopsAtTheBoundaryAndResumeContinues() async throws {
        try makeSession()
        await startAndAwaitFirstRecognition()

        session.pauseAfterCurrentSegment()
        XCTAssertTrue(session.pauseRequested)
        XCTAssertEqual(session.status, "Pause requested. Finishing the current segment first.")
        XCTAssertEqual(session.pauseButtonTitle, "Pause queued")
        XCTAssertFalse(session.canRequestPause)
        session.pauseAfterCurrentSegment()
        XCTAssertEqual(session.status, "Pause requested. Finishing the current segment first.")

        engine.finish("one", words: [word("one", at: 1)])
        await waitUntil("paused") { !session.busy }

        XCTAssertEqual(session.status, "Paused after segment 1 of 3. Resume continues with the next segment.")
        XCTAssertFalse(session.pauseRequested)
        XCTAssertEqual(session.pauseButtonTitle, "Pause after segment")
        XCTAssertTrue(session.canResume)
        XCTAssertNil(session.workspace)
        XCTAssertEqual(session.transcript, "one")
        XCTAssertFalse(session.canChangeLanguage, "The language is locked while a session can resume.")
        XCTAssertFalse(session.isTranscriptEditable)
        XCTAssertEqual(engine.requestCount, 1)

        await session.resume()
        XCTAssertTrue(session.busy)
        await waitUntil("second request") { engine.requestCount == 2 }
        await completeSegment("two", words: [word("two", at: 1)], expectingRequests: 3)
        await completeSegment("three", words: [word("three", at: 1)], expectingRequests: 3)
        await waitUntil("final") { session.final }

        XCTAssertEqual(session.transcript, "one two three")
        XCTAssertEqual(session.completedSegmentCount, 3)
    }

    func testPauseIsIgnoredWhenIdleOrOnTheLastSegment() async throws {
        try makeSession(seconds: 20)
        session.pauseAfterCurrentSegment()
        XCTAssertFalse(session.pauseRequested)

        await startAndAwaitFirstRecognition()
        XCTAssertTrue(session.canRequestPause)
        engine.finish("only", words: [word("only", at: 1)])
        await waitUntil("final") { session.final }
        session.pauseAfterCurrentSegment()
        XCTAssertFalse(session.pauseRequested)
        XCTAssertFalse(session.canRequestPause)
    }

    func testResumeRefusesASourceThatChangedAndNeverMixesTranscripts() async throws {
        try makeSession()
        await startAndAwaitFirstRecognition()
        session.pauseAfterCurrentSegment()
        engine.finish("one", words: [word("one", at: 1)])
        await waitUntil("paused") { !session.busy }
        XCTAssertTrue(session.canResume)

        let handle = try FileHandle(forWritingTo: audio)
        try handle.seekToEnd()
        try handle.write(contentsOf: Data([0, 0]))
        try handle.close()
        await session.resume()

        XCTAssertEqual(session.error, "The source audio changed. Choose it again to start a new transcription.")
        XCTAssertEqual(session.status, "The source changed; the saved partial transcript cannot be resumed.")
        XCTAssertFalse(session.canResume)
        XCTAssertFalse(session.busy)
        XCTAssertEqual(engine.requestCount, 1)
    }

    func testResumeKeepsThePausedStateWhenRecognitionBecomesUnavailable() async throws {
        try makeSession()
        await startAndAwaitFirstRecognition()
        session.pauseAfterCurrentSegment()
        engine.finish("one", words: [word("one", at: 1)])
        await waitUntil("paused") { !session.busy }

        speech.authorized = false
        await session.resume()
        XCTAssertEqual(session.error, "On-device recognition for this language is unavailable. No cloud fallback.")
        XCTAssertEqual(session.status, "Paused. Fix the file or recognition availability, then try Resume.")
        XCTAssertTrue(session.canResume)
        XCTAssertFalse(session.busy)

        speech.authorized = true
        await session.resume()
        XCTAssertNil(session.error)
        await waitUntil("segment two recognition") { engine.requestCount == 2 }
        XCTAssertEqual(speech.requestedLocales.last, "en-US", "Resume uses the language the session started with.")
    }

    func testResumeIsIgnoredWithoutAResumableSession() async throws {
        try makeSession()
        await session.resume()
        XCTAssertEqual(speech.authorizationRequests, 0)
        XCTAssertFalse(session.busy)
        XCTAssertFalse(session.canResume)
    }

    func testResumeKeepsStateWhenTheSourceCannotBeRead() async throws {
        try makeSession()
        await startAndAwaitFirstRecognition()
        session.pauseAfterCurrentSegment()
        engine.finish("one", words: [word("one", at: 1)])
        await waitUntil("paused") { !session.busy }

        try FileManager.default.removeItem(at: audio)
        await session.resume()
        XCTAssertNotNil(session.error)
        XCTAssertEqual(session.status, "Paused. Fix the file or recognition availability, then try Resume.")
        XCTAssertTrue(session.canResume)
    }

    func testCancelDuringRecognitionKeepsCompletedSegmentsAndIgnoresLateResults() async throws {
        try makeSession()
        await startAndAwaitFirstRecognition()
        await completeSegment("one", words: [word("one", at: 1)], expectingRequests: 2)
        let workspaceDirectory = try XCTUnwrap(session.workspace?.directory)
        XCTAssertTrue(FileManager.default.fileExists(atPath: workspaceDirectory.path))

        session.cancel()

        XCTAssertFalse(session.busy)
        XCTAssertTrue(engine.tasks[1].cancelled)
        XCTAssertEqual(session.status, "Paused at segment 2 of 3. Resume restarts the unfinished segment.")
        XCTAssertNil(session.workspace)
        XCTAssertFalse(FileManager.default.fileExists(atPath: workspaceDirectory.path))
        XCTAssertTrue(session.canResume)

        engine.finish("late", words: [word("late", at: 1)])
        try await Task.sleep(for: .milliseconds(100))
        XCTAssertEqual(session.transcript, "one", "A result that arrives after Cancel is discarded.")
        XCTAssertEqual(session.completedSegmentCount, 1)

        session.cancel()
        XCTAssertEqual(session.status, "Paused at segment 2 of 3. Resume restarts the unfinished segment.")
    }

    func testCancelWhileExportingSettlesAfterTheExportStops() async throws {
        try makeSession()
        session.start(audio)
        await waitUntil("export in flight", tight: true) { session.status.hasPrefix("Exporting local segment 1") }
        session.cancel()

        XCTAssertEqual(session.status, "Stopping the current segment. Completed segments will be kept in this window.")
        XCTAssertFalse(session.busy)
        XCTAssertFalse(session.canChooseAudio)
        XCTAssertFalse(session.canClear)
        XCTAssertFalse(session.canResume)

        await waitUntil("export settled") { session.canChooseAudio }
        XCTAssertEqual(session.status, "Paused. Completed segments remain in this window; Resume retries the unfinished segment.")
        XCTAssertNil(session.workspace)
        XCTAssertEqual(engine.requestCount, 0)
        XCTAssertTrue(session.canResume)
    }

    func testRecognitionFailureKeepsCompletedTextAndAllowsRetryOfTheSameSegment() async throws {
        try makeSession()
        await startAndAwaitFirstRecognition()
        await completeSegment("one", words: [word("one", at: 1)], expectingRequests: 2)
        engine.partial("half")
        await waitUntil("partial") { session.transcript == "one half" }

        engine.fail("Recognizer went away.")
        await waitUntil("failure") { !session.busy }

        XCTAssertEqual(session.error, "Recognizer went away.")
        XCTAssertEqual(session.status, "Incomplete transcript at segment 2 of 3. Completed segments remain in this window; Resume retries the unfinished segment.")
        XCTAssertTrue(engine.tasks[1].cancelled)
        XCTAssertNil(session.workspace)
        XCTAssertTrue(session.canResume)

        await session.resume()
        await waitUntil("retry") { engine.requestCount == 3 }
        XCTAssertEqual(session.status, "Recognizing segment 2 of 3 locally.")
        XCTAssertNil(session.error)
    }

    func testSegmentRecognitionTimeoutFailsTheSegmentNotTheSession() async throws {
        try makeSession()
        session.recognitionTimeout = .milliseconds(60)
        await startAndAwaitFirstRecognition()
        await waitUntil("timeout") { !session.busy }

        XCTAssertEqual(session.error, "This audio segment timed out; completed segments are kept in this window.")
        XCTAssertTrue(engine.tasks[0].cancelled)
        XCTAssertTrue(session.canResume)
    }

    func testExportTimeoutStopsTheExportAndCleansUp() async throws {
        try makeSession()
        session.exportTimeout = .milliseconds(1)
        session.start(audio)
        await waitUntil("export timeout") { session.error == "Audio segment export timed out." }
        await waitUntil("export settled") { session.canChooseAudio }

        XCTAssertEqual(session.status, "Paused. Completed segments remain in this window; Resume retries the unfinished segment.")
        XCTAssertNil(session.workspace)
        XCTAssertEqual(engine.requestCount, 0)
    }

    func testSourceChangedBetweenSegmentsStopsBeforeMixingResults() async throws {
        try makeSession()
        await startAndAwaitFirstRecognition()
        let handle = try FileHandle(forWritingTo: audio)
        try handle.seekToEnd()
        try handle.write(contentsOf: Data([0]))
        try handle.close()

        engine.finish("one", words: [word("one", at: 1)])
        await waitUntil("source change detected") { !session.busy }

        XCTAssertEqual(session.error, "The source audio changed during transcription. Start again to avoid mixed results.")
        XCTAssertEqual(session.status, "Incomplete transcript at segment 2 of 3. Completed segments remain in this window; Resume retries the unfinished segment.")
        XCTAssertEqual(engine.requestCount, 1)
    }

    func testInvalidWordTimingFailsTheSegment() async throws {
        try makeSession()
        await startAndAwaitFirstRecognition()
        engine.finish("bad", words: [word("bad", at: .infinity)])
        await waitUntil("invalid timing") { !session.busy }

        XCTAssertEqual(session.error, "Invalid segment timestamp.")
        XCTAssertEqual(session.completedSegmentCount, 0)
        XCTAssertTrue(session.canResume)
    }

    func testClearDiscardsTheSessionAndStartRestartsCleanly() async throws {
        try makeSession(seconds: 20)
        await startAndAwaitFirstRecognition()
        session.clear()
        XCTAssertTrue(session.busy, "Clear is refused while recognition is running.")
        session.cancel()
        session.clear()

        XCTAssertEqual(session.status, "Session cleared.")
        XCTAssertEqual(session.transcript, "")
        XCTAssertEqual(session.totalSegmentCount, 0)
        XCTAssertFalse(session.canResume)

        session.start(audio)
        await waitUntil("restart") { engine.requestCount == 2 }
        engine.finish("fresh", words: [word("fresh", at: 1)])
        await waitUntil("final") { session.final }
        XCTAssertEqual(session.transcript, "fresh")

        session.start(audio)
        await waitUntil("third request") { engine.requestCount == 3 }
        XCTAssertEqual(session.transcript, "", "Starting over discards the previous result.")
        XCTAssertFalse(session.final)
    }
}
