import Foundation
import SwiftUI
import XCTest
@testable import PrivateScribe

/// The Session menu runs every item through `perform(_:router:)`, so the dispatch and its gate are tested here.
final class ScribeCommandDispatchTests: ScribeTestCase {
    private final class RouterLog {
        var imports = 0, exports = 0, clears = 0
    }

    private func makeRouter(_ log: RouterLog) -> ScribeCommandRouter {
        let router = ScribeCommandRouter()
        router.requestImport = { log.imports += 1 }
        router.requestExport = { log.exports += 1 }
        router.requestClear = { log.clears += 1 }
        return router
    }

    func testMenuGroupsListEveryCommandOnce() {
        let listed = ScribeCommand.menuGroups.flatMap { $0 }
        XCTAssertEqual(listed.count, ScribeCommand.allCases.count)
        XCTAssertEqual(Set(listed.map { "\($0)" }), Set(ScribeCommand.allCases.map { "\($0)" }))
    }

    func testTitlesAndShortcuts() {
        XCTAssertEqual(ScribeCommand.recordOrStop.menuTitle(recording: false), "Start Recording")
        XCTAssertEqual(ScribeCommand.recordOrStop.menuTitle(recording: true), "Stop Recording")
        XCTAssertEqual(ScribeCommand.importAudio.menuTitle(recording: false), "Import Audio…")
        XCTAssertEqual(ScribeCommand.transcribe.menuTitle(recording: false), "Transcribe Recording")
        XCTAssertEqual(ScribeCommand.cancelTranscription.menuTitle(recording: false), "Cancel Transcription")
        XCTAssertEqual(ScribeCommand.draft.menuTitle(recording: false), "Draft Locally")
        XCTAssertEqual(ScribeCommand.export.menuTitle(recording: false), "Export Reviewed Note…")
        XCTAssertEqual(ScribeCommand.deleteRecording.menuTitle(recording: false), "Delete Local Recording")
        XCTAssertEqual(ScribeCommand.clearSession.menuTitle(recording: false), "Clear Session…")

        XCTAssertEqual(ScribeCommand.recordOrStop.shortcut, KeyboardShortcut("r", modifiers: [.command, .shift]))
        XCTAssertEqual(ScribeCommand.importAudio.shortcut, KeyboardShortcut("o", modifiers: .command))
        XCTAssertEqual(ScribeCommand.transcribe.shortcut, KeyboardShortcut("t", modifiers: .command))
        XCTAssertEqual(ScribeCommand.cancelTranscription.shortcut, KeyboardShortcut(".", modifiers: .command))
        XCTAssertEqual(ScribeCommand.draft.shortcut, KeyboardShortcut("d", modifiers: [.command, .shift]))
        XCTAssertEqual(ScribeCommand.export.shortcut, KeyboardShortcut("e", modifiers: .command))
        XCTAssertNil(ScribeCommand.deleteRecording.shortcut, "Deleting the recording is never one keystroke away.")
        XCTAssertEqual(ScribeCommand.clearSession.shortcut, KeyboardShortcut(.delete, modifiers: [.command, .shift]))
    }

    func testDisabledCommandsDoNothing() async {
        let log = RouterLog()
        let session = makeSession()
        for command in ScribeCommand.allCases where !session.isEnabled(command) {
            await session.perform(command, router: makeRouter(log))
        }
        XCTAssertEqual(log.imports + log.exports, 0)
        XCTAssertFalse(session.recording)
        XCTAssertEqual(harness.recorderURLs.count, 0)
    }

    func testRecordThenStopThroughTheMenu() async {
        let router = makeRouter(RouterLog())
        let session = makeConsentedSession()
        await session.perform(.recordOrStop, router: router)
        XCTAssertTrue(session.recording)
        await session.perform(.recordOrStop, router: router)
        XCTAssertFalse(session.recording)
        XCTAssertEqual(harness.recorder.stopCalls, 1)
        XCTAssertTrue(session.hasRecording, "Stopping keeps the app-created recording.")
    }

    func testRouterCommandsReachTheWorkspace() async {
        let log = RouterLog()
        let router = makeRouter(log)
        let session = makeConsentedSession()
        await session.perform(.importAudio, router: router)
        await session.perform(.clearSession, router: router)
        await session.perform(.export, router: router)
        XCTAssertEqual(log.imports, 1)
        XCTAssertEqual(log.clears, 1)
        XCTAssertEqual(log.exports, 0, "Export stays disabled until the note is reviewed.")

        session.transcript = "Synthetic session text."
        session.transcriptChecked = true
        session.note = "Data: synthetic"
        session.reviewed = true
        await session.perform(.export, router: router)
        XCTAssertEqual(log.exports, 1)
    }

    func testTranscribeCancelDraftAndDeleteThroughTheMenu() async throws {
        try writePending()
        let router = makeRouter(RouterLog())
        let session = makeConsentedSession()

        await session.perform(.transcribe, router: router)
        await waitUntil { session.transcribing && !self.harness.engine.startedURLs.isEmpty }
        XCTAssertTrue(session.transcribing)
        await session.perform(.cancelTranscription, router: router)
        XCTAssertFalse(session.transcribing)

        session.transcript = "Synthetic session text."
        session.transcriptChecked = true
        await session.perform(.draft, router: router)
        XCTAssertEqual(session.note, "Local note")

        await session.perform(.deleteRecording, router: router)
        XCTAssertFalse(session.hasRecording)
        XCTAssertFalse(FileManager.default.fileExists(atPath: pendingFile.path))
    }
}
