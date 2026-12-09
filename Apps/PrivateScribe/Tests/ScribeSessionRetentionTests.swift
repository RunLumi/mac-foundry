import Foundation
import XCTest
@testable import PrivateScribe

@MainActor
final class ScribeSessionRetentionTests: XCTestCase {
    func testClosingWindowStopsCaptureButPreservesSessionAndAudio() throws {
        let directory = try makeRecordingDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let recording = directory.appendingPathComponent("pending.m4a")
        let sourceBytes = Data("synthetic audio placeholder".utf8)
        try sourceBytes.write(to: recording, options: .withoutOverwriting)
        let session = ScribeSession(recordingsDirectory: directory)
        session.recording = true
        session.consent = true
        session.transcript = "Synthetic transcript"
        session.note = "Synthetic draft"
        session.transcriptChecked = true
        session.reviewed = true

        session.windowDidDisappear()

        XCTAssertFalse(session.recording)
        XCTAssertTrue(session.hasRecording)
        XCTAssertTrue(session.consent)
        XCTAssertEqual(session.transcript, "Synthetic transcript")
        XCTAssertEqual(session.note, "Synthetic draft")
        XCTAssertTrue(session.transcriptChecked)
        XCTAssertTrue(session.reviewed)
        XCTAssertEqual(try Data(contentsOf: recording), sourceBytes)
    }

    func testRelaunchRecoversPendingAudioWithoutConsentOrUnsavedText() throws {
        let directory = try makeRecordingDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let recording = directory.appendingPathComponent("pending.m4a")
        try Data("synthetic audio placeholder".utf8).write(to: recording, options: .withoutOverwriting)

        let relaunchedSession = ScribeSession(recordingsDirectory: directory)

        XCTAssertTrue(relaunchedSession.hasRecording)
        XCTAssertFalse(relaunchedSession.consent)
        XCTAssertFalse(relaunchedSession.deleteAfterExport)
        XCTAssertTrue(relaunchedSession.transcript.isEmpty)
        XCTAssertTrue(relaunchedSession.note.isEmpty)
        XCTAssertTrue(relaunchedSession.status.contains("Recovered app-created audio"))
    }

    func testExplicitDeleteRemovesOnlyThePendingAppRecording() throws {
        let directory = try makeRecordingDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let recording = directory.appendingPathComponent("pending.m4a")
        try Data("synthetic audio placeholder".utf8).write(to: recording, options: .withoutOverwriting)
        let imported = directory.appendingPathComponent("imported-source.m4a")
        let importedBytes = Data("imported source remains untouched".utf8)
        try importedBytes.write(to: imported, options: .withoutOverwriting)
        let session = ScribeSession(recordingsDirectory: directory)

        session.removeRecording()

        XCTAssertFalse(FileManager.default.fileExists(atPath: recording.path))
        XCTAssertEqual(try Data(contentsOf: imported), importedBytes)
        XCTAssertFalse(session.hasRecording)
        XCTAssertTrue(session.canRecord)
    }

    func testUnavailablePrivateStorageDisablesRecording() throws {
        let directory = try makeRecordingDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let fileInsteadOfDirectory = directory.appendingPathComponent("not-a-folder")
        try Data("blocker".utf8).write(to: fileInsteadOfDirectory, options: .withoutOverwriting)

        let session = ScribeSession(recordingsDirectory: fileInsteadOfDirectory)

        XCTAssertFalse(session.canRecord)
        XCTAssertFalse(session.hasRecording)
        XCTAssertNotNil(session.error)
    }

    private func makeRecordingDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("PrivateScribe-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        return directory
    }
}
