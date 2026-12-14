import XCTest
@testable import CutFast

final class TrimReadbackTests: XCTestCase {
    private func name(_ file: String, start: Double = 4, end: Double = 12, format: TrimFormat = .mov) -> String {
        TrimNaming.suggestedName(source: URL(fileURLWithPath: "/clips/\(file)"), start: start, end: end, format: format)
    }

    func testSuggestsSourceStemWithInterval() {
        XCTAssertEqual(name("Rehearsal Take 3.mov"), "Rehearsal Take 3 (0m04s–0m12s).mov")
    }

    func testUsesMp4Extension() {
        XCTAssertEqual(name("Rehearsal Take 3.mov", format: .mp4), "Rehearsal Take 3 (0m04s–0m12s).mp4")
    }

    func testReplacesColonInStem() {
        XCTAssertEqual(name("Take 3: final.mov"), "Take 3- final (0m04s–0m12s).mov")
    }

    func testEmptyStemFallsBackToClip() {
        XCTAssertEqual(name("   .mov"), "Clip (0m04s–0m12s).mov")
    }

    func testTruncatesStemToTwoHundredCharacters() {
        let long = String(repeating: "a", count: 300)
        XCTAssertEqual(name(long + ".mov"), String(repeating: "a", count: 200) + " (0m04s–0m12s).mov")
    }

    func testShowsHoursForBothEndsWhenEndPassesOneHour() {
        XCTAssertEqual(name("Lecture.mov", start: 4, end: 3723), "Lecture (0h00m04s–1h02m03s).mov")
    }

    func testAssessmentAtToleranceBoundaryIsClose() {
        XCTAssertEqual(TrimReadback.assess(requested: 4, actual: 4.1), .close)
    }

    func testAssessmentBeyondToleranceDiffers() {
        XCTAssertNotEqual(TrimReadback.assess(requested: 4, actual: 4.1001), .close)
        guard case .differs = TrimReadback.assess(requested: 4, actual: 4.1001) else {
            return XCTFail("0.1001 s over should differ")
        }
    }

    func testShorterClipReportsNegativeDifference() {
        XCTAssertEqual(TrimReadback.assess(requested: 8, actual: 7.5), .differs(by: -0.5))
    }

    func testCloseSummaryNamesTolerance() {
        XCTAssertTrue(TrimReadback.summary(requested: 8, actual: 8.03).contains("within 0.1 s"))
    }

    func testDifferingSummaryReportsKeyframeShift() {
        let summary = TrimReadback.summary(requested: 8, actual: 9.47)
        // Formatted with the same locale-aware formatter as the app: "1.47" on en, "1,47" on comma-decimal locales.
        let shift = (9.47 - 8.0).formatted(.number.precision(.fractionLength(2)))
        XCTAssertTrue(summary.contains("The length differs by \(shift) s"), summary)
    }

    func testSpokenValueReadsIntervalAndLength() {
        let value = RangeTrack.spokenValue(TrimRange(start: 4, end: 12, duration: 20))
        XCTAssertTrue(value.contains("from 0:04.00 to 0:12.00"), value)
    }
}
