import AVFoundation
import Foundation
import XCTest
@testable import PrivateScribe

final class ScribeRecordingTests: ScribeTestCase {
    // MARK: Storage preparation

    func testDefaultStorageLivesUnderSupportDirectoryWithOwnerOnlyPermissions() throws {
        let session = ScribeSession(dependencies: harness.dependencies())

        let folder = harness.support.appendingPathComponent("PrivateScribe/Recordings", isDirectory: true)
        var isDirectory: ObjCBool = false
        XCTAssertTrue(FileManager.default.fileExists(atPath: folder.path, isDirectory: &isDirectory))
        XCTAssertTrue(isDirectory.boolValue)
        let permissions = try FileManager.default.attributesOfItem(atPath: folder.path)[.posixPermissions] as? Int
        XCTAssertEqual(permissions, 0o700)
        XCTAssertTrue(session.canRecord)
        XCTAssertFalse(session.hasRecording)
        XCTAssertNil(session.error)
        XCTAssertEqual(session.status, "Ready — nothing is sent to a cloud service.")
    }

    func testSupportDirectoryFailureDisablesRecordingWithClearMessage() async {
        harness.supportError = ScribeTestFailure(message: "disk is read-only")
        let session = ScribeSession(dependencies: harness.dependencies())
        session.consent = true

        XCTAssertFalse(session.canRecord)
        XCTAssertEqual(session.error, "Private Scribe could not prepare local recording storage: disk is read-only")
        XCTAssertEqual(session.status, "Recording is unavailable because local storage could not be prepared.")

        session.error = nil
        await session.beginRecording()
        XCTAssertEqual(session.error, "Private Scribe local recording storage is unavailable.")
        XCTAssertFalse(session.recording)
        XCTAssertEqual(harness.micCalls, 0, "Unavailable storage must not even ask for the microphone.")
    }

    func testPendingDirectoryIsNeverOpenedOrReplaced() throws {
        try FileManager.default.createDirectory(at: pendingFile, withIntermediateDirectories: true)

        let session = makeSession()

        XCTAssertFalse(session.hasRecording)
        XCTAssertFalse(session.canRecord)
        XCTAssertEqual(session.error, "A pending recording file could not be verified. It was not opened or replaced.")
        XCTAssertEqual(session.status, "Local recording storage needs attention.")
        var isDirectory: ObjCBool = false
        XCTAssertTrue(FileManager.default.fileExists(atPath: pendingFile.path, isDirectory: &isDirectory))
        XCTAssertTrue(isDirectory.boolValue)
    }

    func testPendingSymlinkIsNeverRecoveredOrFollowed() throws {
        try FileManager.default.createDirectory(at: recordings, withIntermediateDirectories: true)
        let target = directory.appendingPathComponent("elsewhere.m4a")
        try Data("not ours".utf8).write(to: target)
        try FileManager.default.createSymbolicLink(at: pendingFile, withDestinationURL: target)

        let session = makeSession()
        session.consent = true
        session.removeRecording()

        XCTAssertFalse(session.hasRecording)
        XCTAssertNotNil(session.error)
        XCTAssertEqual(try Data(contentsOf: target), Data("not ours".utf8))
    }

    // MARK: beginRecording

    func testBeginRecordingRequiresConsent() async {
        let session = makeSession()

        await session.beginRecording()

        XCTAssertFalse(session.recording)
        XCTAssertEqual(harness.micCalls, 0)
        XCTAssertTrue(harness.recorderURLs.isEmpty)
        XCTAssertNil(session.error)
    }

    func testBeginRecordingIgnoredWhileBusyOrAlreadyHoldingARecording() async throws {
        let session = makeConsentedSession()
        session.transcribing = true
        await session.beginRecording()
        XCTAssertEqual(harness.micCalls, 0)

        session.transcribing = false
        try writePending()
        let relaunched = makeConsentedSession()
        await relaunched.beginRecording()
        XCTAssertEqual(harness.micCalls, 0)
        XCTAssertTrue(relaunched.hasRecording)
        XCTAssertEqual(try Data(contentsOf: pendingFile), Data("synthetic audio placeholder".utf8))
    }

    func testBeginRecordingRefusesToReplaceAPendingFileThatAppearedAfterLaunch() async throws {
        let session = makeConsentedSession()
        try writePending("someone else's audio")

        await session.beginRecording()

        XCTAssertEqual(session.error, "A pending recording file already exists; it was not replaced.")
        XCTAssertEqual(session.status, "Review or delete the existing local recording before starting another.")
        XCTAssertEqual(harness.micCalls, 0)
        XCTAssertFalse(session.recording)
        XCTAssertEqual(try Data(contentsOf: pendingFile), Data("someone else's audio".utf8))
    }

    func testMicrophoneDenialStopsBeforeAnyRecorderIsCreated() async {
        harness.micGranted = false
        let session = makeConsentedSession()

        await session.beginRecording()

        XCTAssertEqual(session.error, "Microphone permission denied.")
        XCTAssertFalse(session.recording)
        XCTAssertTrue(harness.recorderURLs.isEmpty)
        XCTAssertFalse(session.hasRecording)
    }

    func testConsentWithdrawnWhilePermissionPromptIsOpenNeverRecords() async {
        let session = makeConsentedSession()
        harness.onMicPrompt = { session.consent = false }

        await session.beginRecording()

        XCTAssertFalse(session.recording)
        XCTAssertTrue(harness.recorderURLs.isEmpty)
        XCTAssertNil(session.error)
    }

    func testPendingFileAppearingWhilePermissionPromptIsOpenIsNotReplaced() async throws {
        let session = makeConsentedSession()
        let promptFile = pendingFile
        harness.onMicPrompt = { try? Data("raced".utf8).write(to: promptFile) }

        await session.beginRecording()

        XCTAssertEqual(session.error, "A pending recording file appeared before recording could begin; it was not replaced.")
        XCTAssertEqual(session.status, "Review or delete the existing local recording before starting another.")
        XCTAssertFalse(session.recording)
        XCTAssertTrue(harness.recorderURLs.isEmpty)
        XCTAssertEqual(try Data(contentsOf: pendingFile), Data("raced".utf8))
    }

    func testTranscriptionStartingWhilePermissionPromptIsOpenWinsTheRace() async {
        let session = makeConsentedSession()
        harness.onMicPrompt = { session.transcribing = true }

        await session.beginRecording()

        XCTAssertFalse(session.recording)
        XCTAssertTrue(harness.recorderURLs.isEmpty)
    }

    func testSuccessfulRecordingClearsThePreviousSessionAndTracksTheRecording() async {
        let session = makeConsentedSession()
        session.transcript = "Previous patient"
        session.note = "Previous draft"
        session.reviewed = true
        session.transcriptChecked = true

        await session.beginRecording()

        XCTAssertTrue(session.recording)
        XCTAssertTrue(session.hasRecording)
        XCTAssertTrue(session.busy)
        XCTAssertEqual(session.status, "Recording microphone locally.")
        XCTAssertEqual(harness.recorderURLs, [pendingFile])
        XCTAssertEqual(harness.recorder.recordCalls, 1)
        XCTAssertTrue(session.transcript.isEmpty)
        XCTAssertTrue(session.note.isEmpty)
        XCTAssertFalse(session.reviewed)
        XCTAssertFalse(session.transcriptChecked)
        XCTAssertFalse(session.canStartRecording)
        XCTAssertNil(session.error)
    }

    func testSecondRecordingCannotStartOverTheFirst() async {
        let session = makeConsentedSession()
        await session.beginRecording()
        await session.beginRecording()

        XCTAssertEqual(harness.recorderURLs.count, 1)
        XCTAssertEqual(harness.micCalls, 1)
    }

    func testRecorderCreationFailureRemovesPartialFileAndReportsTheError() async {
        let session = makeConsentedSession()
        let file = pendingFile
        harness.recorderError = ScribeTestFailure(message: "no input device")
        harness.onMakeRecorder = { _ in try? Data("partial".utf8).write(to: file) }

        await session.beginRecording()

        XCTAssertEqual(session.error, "no input device")
        XCTAssertFalse(session.recording)
        XCTAssertFalse(session.hasRecording)
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.path))
        XCTAssertTrue(session.canRecord)
    }

    func testRecorderThatCannotStartRemovesPartialFile() async {
        let session = makeConsentedSession()
        let file = pendingFile
        harness.recorder.recordResult = false
        harness.onMakeRecorder = { _ in try? Data("partial".utf8).write(to: file) }

        await session.beginRecording()

        XCTAssertNotNil(session.error)
        XCTAssertFalse(session.recording)
        XCTAssertFalse(session.hasRecording)
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.path))
    }

    // MARK: stopRecording and transcribeRecording

    func testStopRecordingStopsTheRecorderOnce() async {
        let session = makeConsentedSession()
        await session.beginRecording()

        session.stopRecording()
        session.stopRecording()

        XCTAssertFalse(session.recording)
        XCTAssertTrue(session.hasRecording)
        XCTAssertEqual(harness.recorder.stopCalls, 1)
        XCTAssertEqual(session.status, "Recording stopped. Transcribe or delete the local audio.")
    }

    func testStopRecordingWhenIdleChangesNothing() {
        let session = makeConsentedSession()
        let before = session.status

        session.stopRecording()

        XCTAssertEqual(session.status, before)
    }

    func testTranscribeRecordingNeedsAStoppedRecording() async {
        let session = makeConsentedSession()
        session.transcribeRecording()
        XCTAssertEqual(harness.authCalls, 0, "Nothing to transcribe yet.")

        await session.beginRecording()
        session.transcribeRecording()
        XCTAssertEqual(harness.authCalls, 0, "A recording in progress must not be transcribed.")

        session.stopRecording()
        session.transcribeRecording()
        XCTAssertTrue(session.transcribing)
        XCTAssertEqual(harness.authCalls, 1)
        await waitUntil { !self.harness.engine.startedURLs.isEmpty }
        XCTAssertEqual(harness.engine.startedURLs, [pendingFile])
    }

    // MARK: Removing and clearing

    func testRemoveRecordingIsBlockedWhileRecordingOrTranscribing() async {
        let session = makeConsentedSession()
        await session.beginRecording()
        try? Data("audio".utf8).write(to: pendingFile)

        session.removeRecording()
        XCTAssertTrue(FileManager.default.fileExists(atPath: pendingFile.path), "Never delete audio being captured.")

        session.stopRecording()
        session.transcribing = true
        session.removeRecording()
        XCTAssertTrue(FileManager.default.fileExists(atPath: pendingFile.path), "Never delete audio being transcribed.")
        XCTAssertTrue(session.hasRecording)

        session.transcribing = false
        session.removeRecording()
        XCTAssertFalse(FileManager.default.fileExists(atPath: pendingFile.path))
        XCTAssertEqual(session.status, "App-created recording deleted.")
    }

    func testRemoveRecordingFailureKeepsTheRecordingAndReportsIt() throws {
        try writePending()
        let session = makeSession()
        try FileManager.default.setAttributes([.posixPermissions: 0o500], ofItemAtPath: recordings.path)

        session.removeRecording()

        XCTAssertNotNil(session.error)
        XCTAssertTrue(session.hasRecording, "A failed delete must not claim the audio is gone.")
        XCTAssertTrue(FileManager.default.fileExists(atPath: pendingFile.path))
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: recordings.path)
    }

    func testResetIsRefusedWhileBusy() throws {
        try writePending()
        let session = makeConsentedSession()
        session.transcript = "Keep me"
        session.note = "Keep me too"
        session.drafting = true

        session.reset()

        XCTAssertEqual(session.transcript, "Keep me")
        XCTAssertEqual(session.note, "Keep me too")
        XCTAssertTrue(session.consent)
        XCTAssertTrue(FileManager.default.fileExists(atPath: pendingFile.path))
    }

    func testResetClearsEverythingIncludingConsentAndAppRecordingButNotImportedAudio() throws {
        try writePending()
        let imported = try importedAudio()
        let session = makeConsentedSession()
        session.transcript = "Text"
        session.note = "Note"
        session.reviewed = true
        session.transcriptChecked = true

        session.reset()

        XCTAssertTrue(session.transcript.isEmpty)
        XCTAssertTrue(session.note.isEmpty)
        XCTAssertFalse(session.reviewed)
        XCTAssertFalse(session.transcriptChecked)
        XCTAssertFalse(session.consent, "A cleared session needs fresh consent.")
        XCTAssertFalse(session.hasRecording)
        XCTAssertFalse(FileManager.default.fileExists(atPath: pendingFile.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: imported.path))
        XCTAssertEqual(session.status, "Session cleared.")
    }

    // MARK: System edges

    func testSystemRecorderFactoryBuildsAnIdleAACRecorderWithoutStartingIt() throws {
        let file = directory.appendingPathComponent("system-recorder.m4a")
        let recorder = try XCTUnwrap(ScribeDependencies.system.makeRecorder(file) as? AVAudioRecorder)

        XCTAssertFalse(recorder.isRecording)
        try? FileManager.default.removeItem(at: file)
    }

    func testSystemSpeechEngineCannotStartBeforeAvailabilityIsConfirmed() {
        let engine = ScribeDependencies.system.makeSpeechEngine()
        let task = engine.start(directory.appendingPathComponent("none.m4a")) { _ in
            XCTFail("An unprepared engine must never produce updates.")
        }

        XCTAssertNil(task)
    }

    func testSystemSpeechEngineAvailabilityCheckIsStableAndNeverStartsRecognition() {
        let engine = ScribeDependencies.system.makeSpeechEngine()

        // Whether on-device English is installed depends on this Mac; the answer must not flip between calls.
        XCTAssertEqual(engine.isAvailableOnDevice(), engine.isAvailableOnDevice())
    }
}
