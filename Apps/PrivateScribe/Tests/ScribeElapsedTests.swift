import Foundation
import XCTest
@testable import PrivateScribe

final class ScribeElapsedTests: ScribeTestCase {
    func testElapsedLabelUsesMinutesUnderAnHourAndHoursFromOneHour() {
        XCTAssertEqual(ScribeElapsed.label(0), "0:00")
        XCTAssertEqual(ScribeElapsed.label(59.9), "0:59")
        XCTAssertEqual(ScribeElapsed.label(61), "1:01")
        XCTAssertEqual(ScribeElapsed.label(599), "9:59")
        XCTAssertEqual(ScribeElapsed.label(3599.99), "59:59")
        XCTAssertEqual(ScribeElapsed.label(3600), "1:00:00")
        XCTAssertEqual(ScribeElapsed.label(3723), "1:02:03")
    }

    func testInvalidIntervalsRenderAsZero() {
        XCTAssertEqual(ScribeElapsed.label(-5), "0:00")
        XCTAssertEqual(ScribeElapsed.label(.nan), "0:00")
        XCTAssertEqual(ScribeElapsed.label(.infinity), "0:00")
    }

    func testRecordingRecordsItsStartAndClearsItOnStop() async {
        let session = makeConsentedSession()
        XCTAssertNil(session.recordingStartedAt)

        await session.beginRecording()
        XCTAssertTrue(session.recording)
        XCTAssertEqual(session.recordingStartedAt, harness.clock)

        harness.clock = harness.clock.addingTimeInterval(42)
        XCTAssertEqual(session.recordingStartedAt, harness.clock.addingTimeInterval(-42), "The start is fixed, not moving with the clock.")

        session.stopRecording()
        XCTAssertFalse(session.recording)
        XCTAssertNil(session.recordingStartedAt)
    }
}
