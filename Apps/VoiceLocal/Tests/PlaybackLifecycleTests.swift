import XCTest
@testable import VoiceLocal

final class PlaybackLifecycleTests: XCTestCase {
    func testNaturalCompletionReturnsToIdleAndAllowsReplay() {
        var lifecycle = PlaybackLifecycle()

        let firstPlayback = lifecycle.start()
        XCTAssertTrue(lifecycle.isPlaying)
        XCTAssertTrue(lifecycle.finish(token: firstPlayback))
        XCTAssertFalse(lifecycle.isPlaying)

        let replay = lifecycle.start()
        XCTAssertTrue(lifecycle.isPlaying)
        XCTAssertTrue(lifecycle.finish(token: replay))
        XCTAssertFalse(lifecycle.isPlaying)
    }

    func testStaleCompletionCannotStopNewPlayback() {
        var lifecycle = PlaybackLifecycle()
        let oldPlayback = lifecycle.start()
        XCTAssertTrue(lifecycle.finish(token: oldPlayback))

        let currentPlayback = lifecycle.start()
        XCTAssertFalse(lifecycle.finish(token: oldPlayback))
        XCTAssertTrue(lifecycle.isPlaying)
        XCTAssertTrue(lifecycle.finish(token: currentPlayback))
        XCTAssertFalse(lifecycle.isPlaying)
    }

    func testManualStopMakesPendingCompletionStale() {
        var lifecycle = PlaybackLifecycle()
        let playback = lifecycle.start()

        lifecycle.stop()

        XCTAssertFalse(lifecycle.isPlaying)
        XCTAssertFalse(lifecycle.finish(token: playback))
    }
}
