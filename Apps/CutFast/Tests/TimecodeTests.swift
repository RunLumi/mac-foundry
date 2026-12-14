import XCTest
@testable import CutFast

final class TimecodeTests: XCTestCase {
    func testFormatsSecondsAsMinutesAndHundredths() {
        XCTAssertEqual(Timecode.string(0), "0:00.00")
        XCTAssertEqual(Timecode.string(4), "0:04.00")
        XCTAssertEqual(Timecode.string(83.5), "1:23.50")
    }

    func testRoundsToHundredthsBeforeFormatting() {
        XCTAssertEqual(Timecode.string(59.995), "1:00.00")
    }

    func testFormatsHoursFromOneHourOn() {
        XCTAssertEqual(Timecode.string(3723.5), "1:02:03.50")
        XCTAssertEqual(Timecode.string(14400), "4:00:00.00")
    }

    func testNegativeAndNonFiniteFormatAsZero() {
        XCTAssertEqual(Timecode.string(-1), "0:00.00")
        XCTAssertEqual(Timecode.string(.nan), "0:00.00")
        XCTAssertEqual(Timecode.string(.infinity), "0:00.00")
    }

    func testParsesPlainSeconds() {
        XCTAssertEqual(Timecode.parse("83.5"), 83.5)
        XCTAssertEqual(Timecode.parse(" 83 "), 83)
        XCTAssertEqual(Timecode.parse(".5"), 0.5)
        XCTAssertEqual(Timecode.parse("83,5"), 83.5)
    }

    func testParsesMinutesAndHours() {
        XCTAssertEqual(Timecode.parse("1:23.5"), 83.5)
        XCTAssertEqual(Timecode.parse("0:01:23.5"), 83.5)
        XCTAssertEqual(Timecode.parse("1:02:03.50"), 3723.5)
    }

    func testRejectsInvalidText() {
        for text in ["", "   ", "-3", "1:75", "abc", "1::2", "1:2:3:4", "nan", "inf", "1:60:00", "1.5:00"] {
            XCTAssertNil(Timecode.parse(text), "\"\(text)\" should not parse")
        }
    }

    func testRoundTripStaysWithinHalfHundredth() {
        for value in [0.0, 4, 8.25, 59.99, 83.5, 1234.56, 3723.5] {
            guard let parsed = Timecode.parse(Timecode.string(value)) else {
                return XCTFail("\(value) did not round-trip")
            }
            XCTAssertEqual(parsed, value, accuracy: 0.005)
        }
    }

    func testFormatStyleKeepsOldValueWhenTextDoesNotParse() {
        XCTAssertEqual(TimecodeFormat().format(4), "0:04.00")
        XCTAssertThrowsError(try TimecodeFormat().parseStrategy.parse("abc"))
        XCTAssertEqual(try TimecodeFormat().parseStrategy.parse("1:23.5"), 83.5)
    }
}
