import XCTest
@testable import FoundryCore

final class TranscriptTimingTests: XCTestCase {
    func testSRTAndInvalidTimestamps() throws {
        let words = [TimedWord(text: "Hello", start: 1.25, duration: 0.5),
                     TimedWord(text: "world", start: 1.8, duration: 0.4),
                     TimedWord(text: "Again", start: 5, duration: 0.5)]
        let srt = try TranscriptTiming.srt(words)
        XCTAssertTrue(srt.contains("00:00:01,250 --> 00:00:02,200\nHello world"))
        XCTAssertTrue(srt.contains("00:00:05,000 --> 00:00:05,500\nAgain"))
        XCTAssertThrowsError(try TranscriptTiming.srt(Array(words.reversed())))
        XCTAssertThrowsError(try TranscriptTiming.srt([TimedWord(text: "bad", start: .infinity, duration: 1)]))
    }
}
