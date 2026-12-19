import XCTest
@testable import CueSheet

final class TimecodeTests: XCTestCase {
    private func tc(_ text: String, _ rate: FrameRate = .fps24) -> Timecode {
        guard let timecode = Timecode.parse(text, rate: rate) else {
            XCTFail("Could not parse \(text)")
            return Timecode.fromSeconds(0, rate: rate)
        }
        return timecode
    }

    func testFrameRateMetadata() {
        XCTAssertEqual(FrameRate.allCases.count, 6)
        XCTAssertEqual(FrameRate.fps23976.nominalFrames, 24)
        XCTAssertEqual(FrameRate.fps25.nominalFrames, 25)
        XCTAssertEqual(FrameRate.fps2997DF.nominalFrames, 30)
        XCTAssertTrue(FrameRate.fps2997DF.isDropFrame)
        XCTAssertFalse(FrameRate.fps2997.isDropFrame)
        XCTAssertEqual(FrameRate.fps23976.framesPerSecond, 24_000.0 / 1_001.0, accuracy: 1e-9)
        XCTAssertEqual(FrameRate.fps2997DF.framesPerSecond, 30_000.0 / 1_001.0, accuracy: 1e-9)
        XCTAssertEqual(FrameRate.fps30.framesPerSecond, 30, accuracy: 1e-9)
    }

    func testNonDropRoundTripAtEveryRate() {
        let samples = [0, 1, 23, 24, 1_439, 86_399, 86_400, 1_000_001]
        for rate in FrameRate.allCases where !rate.isDropFrame {
            for frames in samples {
                guard let original = Timecode(frames: frames, rate: rate) else {
                    XCTFail("Frames \(frames) rejected")
                    continue
                }
                XCTAssertEqual(Timecode.parse(original.formatted(), rate: rate), original,
                               "\(rate.rawValue): \(frames) -> \(original.formatted())")
            }
        }
    }

    func testFormattedUsesSemicolonOnlyForDropFrame() {
        XCTAssertEqual(Timecode(frames: 86_400, rate: .fps24)?.formatted(), "01:00:00:00")
        XCTAssertEqual(Timecode(frames: 1_800, rate: .fps2997)?.formatted(), "00:01:00:00")
        XCTAssertEqual(Timecode(frames: 1_800, rate: .fps2997DF)?.formatted(), "00:01:00;02")
    }

    func testDropFrameKnownValues() {
        XCTAssertEqual(Timecode(frames: 0, rate: .fps2997DF)?.formatted(), "00:00:00;00")
        XCTAssertEqual(Timecode(frames: 1_800, rate: .fps2997DF)?.formatted(), "00:01:00;02")
        XCTAssertEqual(Timecode(frames: 17_981, rate: .fps2997DF)?.formatted(), "00:09:59;29")
        XCTAssertEqual(Timecode(frames: 17_982, rate: .fps2997DF)?.formatted(), "00:10:00;00")
        XCTAssertEqual(Timecode(frames: 107_892, rate: .fps2997DF)?.formatted(), "01:00:00;00")
        XCTAssertEqual(Timecode.parse("00:10:00;00", rate: .fps2997DF)?.frames, 17_982)
        XCTAssertEqual(Timecode.parse("00:01:00;02", rate: .fps2997DF)?.frames, 1_800)
        XCTAssertEqual(Timecode.parse("00:02:00;02", rate: .fps2997DF)?.frames, 3_598)
    }

    func testDropFrameLabelsThatDoNotExistAreRejected() {
        XCTAssertNil(Timecode.parse("00:01:00;00", rate: .fps2997DF))
        XCTAssertNil(Timecode.parse("00:01:00;01", rate: .fps2997DF))
        XCTAssertNil(Timecode.parse("00:02:00;01", rate: .fps2997DF))
        XCTAssertNotNil(Timecode.parse("00:10:00;00", rate: .fps2997DF))
    }

    func testDropFrameRoundTripAcrossLongRun() {
        for frames in stride(from: 0, to: 300_000, by: 997) {
            guard let original = Timecode(frames: frames, rate: .fps2997DF) else {
                XCTFail("Frames \(frames) rejected")
                return
            }
            XCTAssertEqual(Timecode.parse(original.formatted(), rate: .fps2997DF), original, "\(frames)")
        }
    }

    func testInvalidTimecodesRejected() {
        XCTAssertNil(Timecode.parse("00:00:60:00", rate: .fps24))
        XCTAssertNil(Timecode.parse("00:60:00:00", rate: .fps24))
        XCTAssertNil(Timecode.parse("00:00:00:24", rate: .fps24))
        XCTAssertNil(Timecode.parse("00:00:00:30", rate: .fps2997))
        XCTAssertNil(Timecode.parse("00:00:00:25", rate: .fps25))
        XCTAssertNotNil(Timecode.parse("00:00:00:24", rate: .fps25))
        XCTAssertNil(Timecode.parse("", rate: .fps24))
        XCTAssertNil(Timecode.parse("1:2:3", rate: .fps24))
        XCTAssertNil(Timecode.parse("00:00.00", rate: .fps24))
        XCTAssertNil(Timecode.parse("-1:00:00:00", rate: .fps24))
        XCTAssertNil(Timecode.parse("00:00:00:0a", rate: .fps24))
        XCTAssertNil(Timecode.parse("00:00:00.12", rate: .fps24))
        XCTAssertNil(Timecode.parse("00:00:00:00:00", rate: .fps24))
    }

    func testSemicolonAcceptedAtAnyRateWithoutDropFrameMath() {
        XCTAssertEqual(Timecode.parse("00:00:01;05", rate: .fps24)?.frames, 29)
        XCTAssertEqual(Timecode.parse("00:00:01;05", rate: .fps2997)?.frames, 35)
    }

    func testNegativeFramesRejected() {
        XCTAssertNil(Timecode(frames: -1, rate: .fps24))
    }

    func testFromSecondsRoundsToNearestFrame() {
        XCTAssertEqual(Timecode.fromSeconds(1, rate: .fps24).frames, 24)
        XCTAssertEqual(Timecode.fromSeconds(0.02, rate: .fps24).frames, 0)
        XCTAssertEqual(Timecode.fromSeconds(0.03, rate: .fps24).frames, 1)
        XCTAssertEqual(Timecode.fromSeconds(60, rate: .fps2997DF).frames, 1_798)
    }

    func testFromSecondsClampsInvalidInput() {
        XCTAssertEqual(Timecode.fromSeconds(-3, rate: .fps24).frames, 0)
        XCTAssertEqual(Timecode.fromSeconds(.nan, rate: .fps24).frames, 0)
        XCTAssertEqual(Timecode.fromSeconds(.infinity, rate: .fps24).frames, 0)
    }

    func testSecondsValue() {
        XCTAssertEqual(Timecode(frames: 48, rate: .fps24)?.seconds, 2)
    }

    func testParseFlexibleReaperStrings() {
        XCTAssertEqual(Timecode.parseFlexible("1:02.500", rate: .fps24)?.frames, 1_500)
        XCTAssertEqual(Timecode.parseFlexible("62.5", rate: .fps24)?.frames, 1_500)
        XCTAssertEqual(Timecode.parseFlexible("0:00.000", rate: .fps24)?.frames, 0)
        XCTAssertEqual(Timecode.parseFlexible("1:02:03.5", rate: .fps24)?.frames, 89_364)
        XCTAssertEqual(Timecode.parseFlexible("  62.5  ", rate: .fps24)?.frames, 1_500)
    }

    func testParseFlexibleAcceptsTimecodeFirst() {
        XCTAssertEqual(Timecode.parseFlexible("00:01:02:12", rate: .fps24)?.frames, 1_500)
    }

    func testParseFlexibleRejectsBadInput() {
        for text in ["", "   ", "-1", "nan", "inf", "1:75.000", "1.5:00", "abc", "1:2:3:4:5"] {
            XCTAssertNil(Timecode.parseFlexible(text, rate: .fps24), "Accepted \(text)")
        }
    }

    func testDurationAndRoundingUp() {
        let start = tc("01:00:00:00")
        XCTAssertEqual(Timecode.duration(from: start, to: tc("01:00:02:00"))?.wholeSecondsRoundedUp, 2)
        XCTAssertEqual(Timecode.duration(from: start, to: tc("01:00:02:01"))?.wholeSecondsRoundedUp, 3)
        XCTAssertEqual(Timecode.duration(from: start, to: tc("01:00:02:00"))?.mmss, "0:02")
        XCTAssertEqual(Timecode.duration(from: start, to: start)?.frames, 0)
    }

    func testDurationRejectsReversedAndMixedRates() {
        let start = tc("01:00:00:00")
        XCTAssertNil(Timecode.duration(from: tc("01:00:02:00"), to: start))
        XCTAssertNil(Timecode.duration(from: start, to: tc("01:00:02:00", .fps25)))
    }

    func testMmssFormatting() {
        XCTAssertEqual(Timecode(frames: 17_280, rate: .fps24)?.mmss, "12:00")
        XCTAssertEqual(Timecode(frames: 1_560, rate: .fps24)?.mmss, "1:05")
        XCTAssertEqual(Timecode.minutesAndSeconds(3_605), "60:05")
    }

    func testWholeSecondsAtNtscRates() {
        XCTAssertEqual(Timecode(frames: 1, rate: .fps2997)?.wholeSecondsRoundedUp, 1)
        // Non-drop NTSC durations count timecode labels, as a cue sheet reads them.
        XCTAssertEqual(Timecode(frames: 30_000, rate: .fps2997)?.wholeSecondsRoundedUp, 1_000)
        XCTAssertEqual(Timecode(frames: 24_000, rate: .fps23976)?.wholeSecondsRoundedUp, 1_000)
        XCTAssertEqual(Timecode(frames: 24_024, rate: .fps23976)?.wholeSecondsRoundedUp, 1_001)
    }

    func testCodableRoundTrip() throws {
        let original = tc("01:02:03:04", .fps2997DF)
        let data = try JSONEncoder().encode(original)
        XCTAssertEqual(try JSONDecoder().decode(Timecode.self, from: data), original)
    }

    func testDurationSecondsCountTimecodeLabelsAtNonDropRates() {
        // One second on the timecode is 24 frames at 23.976 and 30 frames at 29.97 NDF.
        XCTAssertEqual(Timecode(frames: 24, rate: .fps23976)?.wholeSecondsRoundedUp, 1)
        XCTAssertEqual(Timecode(frames: 25, rate: .fps23976)?.wholeSecondsRoundedUp, 2)
        XCTAssertEqual(Timecode(frames: 30, rate: .fps2997)?.wholeSecondsRoundedUp, 1)
        XCTAssertEqual(Timecode(frames: 24 * 65, rate: .fps23976)?.mmss, "1:05")
        // Drop-frame labels follow real time: ten minutes of labels is 600 s.
        XCTAssertEqual(Timecode(frames: 17_982, rate: .fps2997DF)?.wholeSecondsRoundedUp, 600)
        XCTAssertEqual(Timecode(frames: 0, rate: .fps25)?.wholeSecondsRoundedUp, 0)
    }
}
