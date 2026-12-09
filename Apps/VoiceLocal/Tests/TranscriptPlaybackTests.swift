import AppKit
import AVFoundation
import Foundation
import XCTest
@testable import VoiceLocal

@MainActor
final class TranscriptPlaybackTests: TranscriptSessionTestCase {
    /// Gives the session an audio URL (start records it) without running recognition.
    private func selectAudio(_ url: URL? = nil) {
        speech.deferAuthorization = true
        session.start(url ?? audio)
        session.cancel()
    }

    private func beginPlayback() throws {
        try makeSession(seconds: 3)
        selectAudio()
        session.playAudio()
        guard session.player != nil else {
            throw XCTSkip("This machine could not start audio playback: \(session.error ?? "no error").")
        }
    }

    func testPlaybackStartsAndStopsAndCanReplay() throws {
        try beginPlayback()
        XCTAssertTrue(session.playing)
        XCTAssertEqual(session.playbackButtonTitle, "Stop audio")
        XCTAssertEqual(session.status, "Playing source audio. Press Stop when finished.")
        let first = session.player

        session.playAudio()
        XCTAssertTrue(session.playing)
        XCTAssertFalse(session.player === first, "Replaying stops the previous player first.")

        session.togglePlayback()
        XCTAssertFalse(session.playing)
        XCTAssertNil(session.player)
        XCTAssertEqual(session.playbackButtonTitle, "Play source audio")

        session.togglePlayback()
        XCTAssertTrue(session.playing)
        session.stopPlayback()
        session.stopPlayback()
        XCTAssertFalse(session.playing)
    }

    func testNaturalFinishReturnsToIdle() async throws {
        try beginPlayback()
        let delegate = try XCTUnwrap(session.playbackDelegate)
        delegate.audioPlayerDidFinishPlaying(try XCTUnwrap(session.player), successfully: true)
        await waitUntil("finish") { !session.playing }
        XCTAssertEqual(session.status, "Source audio playback finished.")
        XCTAssertNil(session.player)
    }

    func testUnsuccessfulFinishIsReportedHonestly() async throws {
        try beginPlayback()
        let delegate = try XCTUnwrap(session.playbackDelegate)
        delegate.audioPlayerDidFinishPlaying(try XCTUnwrap(session.player), successfully: false)
        await waitUntil("finish") { !session.playing }
        XCTAssertEqual(session.status, "Source audio playback did not finish.")
    }

    func testDecodeErrorStopsPlaybackAndShowsTheMessage() async throws {
        try beginPlayback()
        let delegate = try XCTUnwrap(session.playbackDelegate)
        delegate.audioPlayerDecodeErrorDidOccur(try XCTUnwrap(session.player), error: nil)
        await waitUntil("decode failure") { !session.playing }
        XCTAssertEqual(session.error, "The source audio could not be decoded.")
        XCTAssertEqual(session.status, "Playback stopped. The source audio remains unchanged.")
        XCTAssertNil(session.player)
    }

    func testStaleFinishAfterStopDoesNotDisturbTheSession() async throws {
        try beginPlayback()
        let delegate = try XCTUnwrap(session.playbackDelegate)
        let player = try XCTUnwrap(session.player)
        session.stopPlayback()
        delegate.audioPlayerDidFinishPlaying(player, successfully: true)
        delegate.audioPlayerDecodeErrorDidOccur(player, error: nil)
        try await Task.sleep(for: .milliseconds(100))

        XCTAssertEqual(session.status, "Playing source audio. Press Stop when finished.")
        XCTAssertNil(session.error)
    }

    func testSystemSleepStopsPlayback() async throws {
        try beginPlayback()
        NSWorkspace.shared.notificationCenter.post(name: NSWorkspace.willSleepNotification, object: NSWorkspace.shared)
        await waitUntil("sleep stop") { !session.playing }
        XCTAssertEqual(session.status, "Playback stopped before this Mac goes to sleep.")
        XCTAssertNil(session.player)
    }

    func testPlaybackRequiresConsentAndASelectedFile() throws {
        try makeSession(seconds: 3)
        session.playAudio()
        XCTAssertFalse(session.playing)
        XCTAssertEqual(session.status, "Choose audio you have permission to process.")

        selectAudio()
        session.consent = false
        session.playAudio()
        XCTAssertFalse(session.playing)
        XCTAssertNil(session.player)
    }

    func testPlaybackIsRefusedWhileRecognitionRuns() async throws {
        try makeSession(seconds: 20)
        await startAndAwaitFirstRecognition()
        session.playAudio()
        XCTAssertFalse(session.playing)
        XCTAssertNil(session.player)
    }

    func testPlaybackRefusesLargeFilesSymlinksAndUndecodableData() async throws {
        try makeSession(seconds: 3)
        let huge = root.appendingPathComponent("huge.wav")
        try SyntheticAudio.writeSparse(bytes: UInt64(AudioRecognitionPlan.maximumPlaybackBytes) + 1, to: huge)
        session.start(huge)
        await waitUntil("huge rejected by recognition") { !session.busy }
        session.playAudio()
        XCTAssertEqual(session.error, "Source playback is limited to 64 MiB; transcription accepts files up to 512 MiB.")
        XCTAssertFalse(session.playing)

        let link = root.appendingPathComponent("link.wav")
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: audio)
        session.start(link)
        await waitUntil("symlink rejected") { !session.busy }
        session.playAudio()
        XCTAssertEqual(session.error, "Source playback is limited to 64 MiB; transcription accepts files up to 512 MiB.")

        let junk = root.appendingPathComponent("junk.wav")
        try Data("not audio".utf8).write(to: junk)
        session.start(junk)
        await waitUntil("junk rejected") { !session.busy }
        session.playAudio()
        XCTAssertNotNil(session.error)
        XCTAssertFalse(session.playing)
        XCTAssertNil(session.player)
    }
}
