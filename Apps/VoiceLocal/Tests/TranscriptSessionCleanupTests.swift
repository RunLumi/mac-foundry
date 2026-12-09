import Foundation
import XCTest
import FoundryCore
@testable import VoiceLocal

/// Cleanup is verified, never assumed: a workspace that cannot be proven empty of foreign files
/// is kept, resume is disabled and the user is told. A stray file in the workspace simulates that.
@MainActor
final class TranscriptSessionCleanupTests: TranscriptSessionTestCase {
    private let cleanupMessage = "VoiceLocal could not confirm temporary audio cleanup."

    private func dropStrayFile() throws -> URL {
        let directory = try XCTUnwrap(session.workspace?.directory)
        let stray = directory.appendingPathComponent("stray.txt")
        try Data("not ours".utf8).write(to: stray)
        return stray
    }

    func testFailureWithUnverifiableCleanupDisablesResumeUntilCleared() async throws {
        try makeSession()
        await startAndAwaitFirstRecognition()
        let stray = try dropStrayFile()

        engine.fail("boom")
        await waitUntil("failure") { !session.busy }

        XCTAssertEqual(session.error, "boom \(cleanupMessage)")
        XCTAssertEqual(session.status, "Incomplete transcript. Temporary audio cleanup needs attention; Resume is disabled.")
        XCTAssertFalse(session.canResume)
        XCTAssertFalse(session.canChooseAudio)
        XCTAssertTrue(FileManager.default.fileExists(atPath: stray.path), "A foreign file is never deleted.")

        session.start(audio)
        XCTAssertEqual(speech.authorizationRequests, 1, "A new file cannot start while cleanup is unresolved.")

        session.clear()
        XCTAssertEqual(session.error, "VoiceLocal could not confirm temporary audio cleanup. The session was kept so it can be retried.")
        XCTAssertEqual(session.status, "Temporary audio cleanup needs attention.")

        try FileManager.default.removeItem(at: stray)
        session.clear()
        XCTAssertEqual(session.status, "Session cleared.")
        XCTAssertNil(session.workspace)
        XCTAssertTrue(session.canChooseAudio)
    }

    func testCancelWithUnverifiableCleanupDisablesResume() async throws {
        try makeSession()
        await startAndAwaitFirstRecognition()
        let stray = try dropStrayFile()

        session.cancel()

        XCTAssertEqual(session.error, "\(cleanupMessage) Clear the session before starting another file.")
        XCTAssertEqual(session.status, "Paused, but temporary audio cleanup needs attention; Resume is disabled.")
        XCTAssertFalse(session.canResume)
        try FileManager.default.removeItem(at: stray)
    }

    func testPauseWithUnverifiableCleanupDisablesResume() async throws {
        try makeSession()
        await startAndAwaitFirstRecognition()
        let stray = try dropStrayFile()

        session.pauseAfterCurrentSegment()
        engine.finish("one", words: [word("one", at: 1)])
        await waitUntil("paused") { !session.busy }

        XCTAssertEqual(session.error, "\(cleanupMessage) Clear the session before starting another file.")
        XCTAssertEqual(session.status, "Paused, but temporary audio cleanup needs attention.")
        XCTAssertFalse(session.canResume)
        XCTAssertEqual(session.transcript, "one", "Completed text is kept even when cleanup needs attention.")
        try FileManager.default.removeItem(at: stray)
    }

    func testCompletionWithUnverifiableCleanupStillDeliversTheTranscript() async throws {
        try makeSession(seconds: 20)
        await startAndAwaitFirstRecognition()
        let stray = try dropStrayFile()

        engine.finish("done", words: [word("done", at: 1)])
        await waitUntil("final") { session.final }

        XCTAssertEqual(session.transcript, "done")
        XCTAssertEqual(session.error, "\(cleanupMessage) Clear the session before starting another file.")
        XCTAssertEqual(session.status, "Recognition completed, but temporary audio cleanup needs attention.")
        try FileManager.default.removeItem(at: stray)
    }

    func testCancelledExportWithUnverifiableCleanupDisablesResume() async throws {
        try makeSession()
        session.start(audio)
        await waitUntil("export in flight", tight: true) { session.status.hasPrefix("Exporting local segment 1") }
        let stray = try dropStrayFile()
        session.cancel()
        await waitUntil("export settled") { session.canChooseAudio || session.error != nil }
        await waitUntil("settled status") { session.status == "Paused, but temporary audio cleanup needs attention." }

        XCTAssertEqual(session.error, "\(cleanupMessage) Clear the session before starting another file.")
        XCTAssertFalse(session.canResume)
        try FileManager.default.removeItem(at: stray)
    }
}
