import XCTest
import FoundryCore
@testable import StageCue

final class ShowScheduleTests: XCTestCase {
    private func cues(_ seconds: [Int]) -> [ShowCue] {
        seconds.enumerated().map { ShowCue(title: "Cue \($0.offset)", speaker: "Speaker", seconds: $0.element) }
    }

    // MARK: Totals

    func testEmptyShowHasNoPlannedTime() {
        let schedule = ShowSchedule(cues: [])
        XCTAssertEqual(schedule.totalSeconds, 0)
        XCTAssertEqual(schedule.startOffset(of: 0), 0)
        XCTAssertEqual(schedule.plannedRemainingAfter(index: 0), 0)
        XCTAssertEqual(schedule.plannedRemainingAfter(index: -1), 0)
    }

    func testSingleCueIsItsOwnTotalWithNoRemainingAfterIt() {
        let schedule = ShowSchedule(cues: cues([120]))
        XCTAssertEqual(schedule.totalSeconds, 120)
        XCTAssertEqual(schedule.startOffset(of: 0), 0)
        XCTAssertEqual(schedule.plannedRemainingAfter(index: 0), 0)
    }

    func testMultipleCuesSumAndOffsetsFollowRunningOrder() {
        let schedule = ShowSchedule(cues: cues([120, 900, 300]))
        XCTAssertEqual(schedule.totalSeconds, 1320)
        XCTAssertEqual(schedule.startOffset(of: 0), 0)
        XCTAssertEqual(schedule.startOffset(of: 1), 120)
        XCTAssertEqual(schedule.startOffset(of: 2), 1020)
    }

    func testPlannedRemainingAfterCountsOnlyLaterCues() {
        let schedule = ShowSchedule(cues: cues([120, 900, 300]))
        XCTAssertEqual(schedule.plannedRemainingAfter(index: 0), 1200)
        XCTAssertEqual(schedule.plannedRemainingAfter(index: 1), 300)
        XCTAssertEqual(schedule.plannedRemainingAfter(index: 2), 0)
        XCTAssertEqual(schedule.plannedRemainingAfter(index: -1), 1320)
    }

    func testOutOfRangeIndexesAreClamped() {
        let schedule = ShowSchedule(cues: cues([120, 900, 300]))
        XCTAssertEqual(schedule.startOffset(of: -3), 0)
        XCTAssertEqual(schedule.startOffset(of: 99), 1320)
        XCTAssertEqual(schedule.plannedRemainingAfter(index: 99), 0)
    }

    func testNegativeDurationsCountAsZero() {
        let schedule = ShowSchedule(cues: cues([-5, 10]))
        XCTAssertEqual(schedule.totalSeconds, 10)
        XCTAssertEqual(schedule.startOffset(of: 1), 0)
    }

    func testOverflowSaturatesInsteadOfTrapping() {
        let schedule = ShowSchedule(cues: cues([Int.max, 5]))
        XCTAssertEqual(schedule.totalSeconds, Int.max)
        XCTAssertEqual(schedule.startOffset(of: 2), Int.max)
        XCTAssertEqual(schedule.startOffset(of: 1), Int.max)
        XCTAssertEqual(schedule.plannedRemainingAfter(index: 0), 5)
    }

    func testAllMaximumCuesSaturate() {
        let schedule = ShowSchedule(cues: cues([Int.max, Int.max, Int.max]))
        XCTAssertEqual(schedule.totalSeconds, Int.max)
        XCTAssertEqual(schedule.plannedRemainingAfter(index: 0), Int.max)
    }

    // MARK: Summary and offset text

    func testScheduleSummaryUsesSingularAndPluralCueCounts() {
        XCTAssertEqual(ShowText.scheduleSummary(cueCount: 0, totalSeconds: 0), "0 cues · 00:00 planned")
        XCTAssertEqual(ShowText.scheduleSummary(cueCount: 1, totalSeconds: 120), "1 cue · 02:00 planned")
        XCTAssertEqual(ShowText.scheduleSummary(cueCount: 3, totalSeconds: 1260), "3 cues · 21:00 planned")
    }

    func testScheduleSummaryUsesHoursAtOneHourOrMore() {
        XCTAssertEqual(ShowText.scheduleSummary(cueCount: 2, totalSeconds: 3599), "2 cues · 59:59 planned")
        XCTAssertEqual(ShowText.scheduleSummary(cueCount: 2, totalSeconds: 3600), "2 cues · 1:00:00 planned")
        XCTAssertEqual(ShowText.scheduleSummary(cueCount: 2, totalSeconds: 3723), "2 cues · 1:02:03 planned")
    }

    func testStartOffsetTextForAccessibilityAndVisibleBadge() {
        XCTAssertEqual(ShowText.startOffset(seconds: 0), "starts at 00:00")
        XCTAssertEqual(ShowText.startOffset(seconds: 120), "starts at 02:00")
        XCTAssertEqual(ShowText.startOffsetBadge(seconds: 0), "+00:00")
        XCTAssertEqual(ShowText.startOffsetBadge(seconds: 120), "+02:00")
        XCTAssertEqual(ShowText.startOffsetBadge(seconds: 3600), "+1:00:00")
    }

    func testCueRowWithPlannedStartExtendsTheAccessibilitySentence() {
        XCTAssertEqual(
            ShowText.cueRow(title: "Welcome", speaker: "Host", seconds: 120, isCurrent: true, plannedStart: 0),
            "Current cue: Welcome, Host, 120 seconds, starts at 00:00")
        XCTAssertEqual(
            ShowText.cueRow(title: "Welcome", speaker: "Host", seconds: 120, isCurrent: false, plannedStart: 120),
            "Welcome, Host, 120 seconds, starts at 02:00")
    }

    func testCueRowWithoutPlannedStartIsUnchanged() {
        XCTAssertEqual(
            ShowText.cueRow(title: "Welcome", speaker: "Host", seconds: 120, isCurrent: false),
            "Welcome, Host, 120 seconds")
    }

    // MARK: Overtime

    func testOvertimeLabelAppearsOnlyBelowZero() {
        XCTAssertTrue(ClockTone.showsOvertimeLabel(remaining: -1))
        XCTAssertFalse(ClockTone.showsOvertimeLabel(remaining: 0))
        XCTAssertFalse(ClockTone.showsOvertimeLabel(remaining: 1))
    }

    func testOvertimeLabelText() {
        XCTAssertEqual(ShowText.overtimeLabel, "Over time")
    }
}
