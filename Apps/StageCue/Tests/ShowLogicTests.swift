import XCTest
import SwiftUI
import FoundryCore
@testable import StageCue

@MainActor
final class ShowLogicTests: XCTestCase {
    // Set in setUp/tearDown, which are nonisolated in older XCTest SDKs; XCTest runs them serially with the test.
    nonisolated(unsafe) private var temp: URL!

    override func setUpWithError() throws {
        temp = FileManager.default.temporaryDirectory.appendingPathComponent("StageCueTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: temp, withIntermediateDirectories: true)
    }
    override func tearDownWithError() throws { try? FileManager.default.removeItem(at: temp) }

    private func write(_ text: String, as name: String = "show.csv") throws -> URL {
        let url = temp.appendingPathComponent(name)
        try Data(text.utf8).write(to: url)
        return url
    }

    // MARK: Clock tone

    func testClockToneBoundaries() {
        XCTAssertEqual(ClockTone(remaining: -1, warningSeconds: 30), .overtime)
        XCTAssertEqual(ClockTone(remaining: 0, warningSeconds: 30), .warning)
        XCTAssertEqual(ClockTone(remaining: 30, warningSeconds: 30), .warning)
        XCTAssertEqual(ClockTone(remaining: 31, warningSeconds: 30), .normal)
        XCTAssertEqual(ClockTone.overtime.color(normal: .white), .red)
        XCTAssertEqual(ClockTone.warning.color(normal: .white), .orange)
        XCTAssertEqual(ClockTone.normal.color(normal: .white), .white)
        XCTAssertEqual(ClockTone.normal.color(normal: .primary), .primary)
    }

    func testShowStateToneFollowsCountdownAndWarningThreshold() {
        let show = ShowState()
        XCTAssertEqual(show.clockTone, .normal)
        show.warningSeconds = 150
        XCTAssertEqual(show.clockTone, .warning, "120 s remaining is inside a 150 s warning")
        show.warningSeconds = 30
        show.addTime(-121)
        XCTAssertEqual(show.clockTone, .overtime)
    }

    // MARK: Selection

    func testPreviousAndNextAvailabilityAtEdgesAndWhileRunning() {
        let show = ShowState()
        XCTAssertFalse(show.canSelectPrevious)
        XCTAssertTrue(show.canSelectNext)
        show.select(1)
        XCTAssertTrue(show.canSelectPrevious)
        XCTAssertTrue(show.canSelectNext)
        show.select(2)
        XCTAssertTrue(show.canSelectPrevious)
        XCTAssertFalse(show.canSelectNext)
        show.select(1)
        show.toggle(at: .now)
        XCTAssertFalse(show.canSelectPrevious)
        XCTAssertFalse(show.canSelectNext)
        show.reset()
    }

    func testSelectOutOfRangeIsIgnoredAndSelectResetsTimer() {
        let show = ShowState()
        show.addTime(30)
        show.toggle(at: .now)
        show.select(9)
        XCTAssertTrue(show.running, "an invalid selection must not disturb the running clock")
        show.select(-1)
        XCTAssertTrue(show.running)
        show.select(2)
        XCTAssertFalse(show.running)
        XCTAssertEqual(show.index, 2)
        XCTAssertEqual(show.remaining(at: .now), 300, "selecting a cue clears elapsed time and adjustment")
    }

    func testToggleWithNoCuesDoesNothing() {
        let show = ShowState()
        show.replace([])
        XCTAssertNil(show.current)
        XCTAssertNil(show.next)
        show.toggle()
        XCTAssertFalse(show.running)
        XCTAssertEqual(show.remaining, 0)
        XCTAssertFalse(show.canMoveCurrentUp)
        XCTAssertFalse(show.canMoveCurrentDown)
    }

    func testMoveOutOfRangeDestinationIsIgnored() {
        let show = ShowState()
        let before = show.cues.map(\.id)
        show.moveCurrentCue(to: -1)
        show.moveCurrentCue(to: 3)
        XCTAssertEqual(show.cues.map(\.id), before)
        XCTAssertEqual(show.index, 0)
    }

    func testDefaultClockUsesNow() {
        let show = ShowState()
        XCTAssertEqual(show.elapsed, 0, accuracy: 0.001)
        XCTAssertEqual(show.remaining, 120)
        XCTAssertEqual(show.clockText(), ShowClock.format(remaining: 120))
        show.toggle()
        XCTAssertTrue(show.running)
        XCTAssertGreaterThanOrEqual(show.elapsed, 0)
        show.toggle()
        XCTAssertFalse(show.running)
    }

    func testRemoveCurrentDropsOnlyThatCueAndSelectsTheFirst() {
        let show = ShowState()
        show.select(1)
        show.removeCurrent()
        XCTAssertEqual(show.cues.map(\.title), ["Welcome", "Questions"])
        XCTAssertEqual(show.index, 0)
        XCTAssertFalse(show.running)
        show.removeCurrent(); show.removeCurrent()
        XCTAssertTrue(show.cues.isEmpty)
        XCTAssertNil(show.current)
    }

    // MARK: CSV export and import

    func testCSVExportRoundTripsThroughImport() throws {
        let source = ShowState()
        source.replace([ShowCue(title: "Quote, \"inline\"", speaker: "Ana", seconds: 61),
                        ShowCue(title: "Plain", speaker: "", seconds: 5)])
        let url = try write(String(decoding: source.csvData, as: UTF8.self))
        let target = ShowState()
        try target.importCues(from: url)
        XCTAssertEqual(target.cues.map(\.title), ["Quote, \"inline\"", "Plain"])
        XCTAssertEqual(target.cues.map(\.seconds), [61, 5])
        XCTAssertEqual(target.cues.map(\.speaker), ["Ana", ""])
    }

    func testImportReplacesCuesAndResetsSelection() throws {
        let show = ShowState()
        show.select(2)
        try show.importCues(from: write("title,speaker,seconds\nOpening,Host,60\n"))
        XCTAssertEqual(show.cues.map(\.title), ["Opening"])
        XCTAssertEqual(show.index, 0)
    }

    func testImportFailuresLeaveTheShowUntouched() throws {
        let show = ShowState()
        let before = show.cues.map(\.id)

        XCTAssertThrowsError(try show.importCues(from: write("title,speaker,seconds\n", as: "empty.csv"))) {
            XCTAssertEqual($0.localizedDescription, ShowCSVError.invalidRow(2).localizedDescription)
        }
        XCTAssertThrowsError(try show.importCues(from: write("name,who,secs\nA,B,5\n", as: "header.csv"))) {
            XCTAssertEqual($0.localizedDescription, ShowCSVError.invalidHeader.localizedDescription)
        }
        XCTAssertThrowsError(try show.importCues(from: write("title,speaker,seconds\nA,B,0\n", as: "range.csv")))
        XCTAssertThrowsError(try show.importCues(from: write("title,speaker,seconds\nA,B,86401\n", as: "range2.csv")))

        let binary = temp.appendingPathComponent("bad.csv")
        try Data([0xFF, 0xFE, 0xFD]).write(to: binary)
        XCTAssertThrowsError(try show.importCues(from: binary))

        XCTAssertThrowsError(try show.importCues(from: temp.appendingPathComponent("missing.csv")))

        let big = temp.appendingPathComponent("big.csv")
        try Data(repeating: 0x41, count: 1_000_001).write(to: big)
        XCTAssertThrowsError(try show.importCues(from: big), "files over 1 MB are refused")

        XCTAssertEqual(show.cues.map(\.id), before)
    }

    func testImportAcceptsFileExactlyAtTheSizeLimit() throws {
        var text = "title,speaker,seconds\nA,B,5\n"
        text += String(repeating: "\n", count: 1_000_000 - text.utf8.count)
        XCTAssertEqual(text.utf8.count, 1_000_000)
        let show = ShowState()
        try show.importCues(from: write(text, as: "limit.csv"))
        XCTAssertEqual(show.cues.map(\.title), ["A"])
    }

    // MARK: Cue editor

    func testEditorStartsAsNewCueWithDefaults() {
        var editor = CueEditor()
        XCTAssertEqual(editor.title, "New cue")
        XCTAssertFalse(editor.canSave)
        editor.prepare(nil, in: ShowState().cues)
        XCTAssertEqual(editor.title, "New cue")
        XCTAssertEqual(editor.seconds, 120)
        XCTAssertEqual(editor.cueTitle, "")
    }

    func testEditorPrefillsFromTheEditedCue() {
        let cues = ShowState().cues
        var editor = CueEditor()
        editor.prepare(1, in: cues)
        XCTAssertEqual(editor.title, "Edit cue")
        XCTAssertEqual(editor.cueTitle, "Keynote")
        XCTAssertEqual(editor.speaker, "Guest speaker")
        XCTAssertEqual(editor.seconds, 900)
        XCTAssertTrue(editor.canSave)
    }

    func testEditorWithStaleIndexFallsBackToBlankFormButStillSaysEdit() {
        var editor = CueEditor(cueTitle: "old", speaker: "old", seconds: 9)
        editor.prepare(7, in: ShowState().cues)
        XCTAssertEqual(editor.cueTitle, "")
        XCTAssertEqual(editor.speaker, "")
        XCTAssertEqual(editor.seconds, 120)
        XCTAssertEqual(editor.replacingIndex, 7)
    }

    func testEditorSaveValidation() {
        var editor = CueEditor(cueTitle: "  \n ", speaker: "S", seconds: 60)
        XCTAssertFalse(editor.canSave, "blank title")
        editor.cueTitle = "T"
        XCTAssertTrue(editor.canSave)
        editor.seconds = 0
        XCTAssertFalse(editor.canSave)
        editor.seconds = 1
        XCTAssertTrue(editor.canSave)
        editor.seconds = 86400
        XCTAssertTrue(editor.canSave)
        editor.seconds = 86401
        XCTAssertFalse(editor.canSave)
    }

    func testEditorSavingAppendsOrReplaces() {
        let cues = ShowState().cues
        var editor = CueEditor()
        editor.prepare(nil, in: cues)
        editor.cueTitle = "Closing"; editor.speaker = "Host"; editor.seconds = 45
        let appended = editor.saving(into: cues)
        XCTAssertEqual(appended.map(\.title), ["Welcome", "Keynote", "Questions", "Closing"])
        XCTAssertEqual(appended.last?.seconds, 45)

        editor.prepare(0, in: cues)
        editor.cueTitle = "Hello"
        let replaced = editor.saving(into: cues)
        XCTAssertEqual(replaced.map(\.title), ["Hello", "Keynote", "Questions"])
        XCTAssertEqual(replaced.count, cues.count)
        XCTAssertEqual(cues.first?.title, "Welcome", "the input array is not mutated")

        editor.replacingIndex = 99
        XCTAssertEqual(editor.saving(into: cues).count, cues.count + 1, "a stale index appends instead of crashing")
    }

    // MARK: Confidence layout

    func testConfidenceSizesScaleWithHeightAndHaveFloors() {
        XCTAssertEqual(ConfidenceLayout.titleSize(height: 1000), 75, accuracy: 0.001)
        XCTAssertEqual(ConfidenceLayout.clockSize(height: 1000), 320, accuracy: 0.001)
        XCTAssertEqual(ConfidenceLayout.speakerSize(height: 1000), 60, accuracy: 0.001)
        XCTAssertEqual(ConfidenceLayout.nextSize(height: 1000), 45, accuracy: 0.001)
        XCTAssertEqual(ConfidenceLayout.titleSize(height: 10), 18)
        XCTAssertEqual(ConfidenceLayout.clockSize(height: 10), 32)
        XCTAssertEqual(ConfidenceLayout.speakerSize(height: 10), 14)
        XCTAssertEqual(ConfidenceLayout.nextSize(height: 10), 12)
    }

    // MARK: Views render

    private func render<V: View>(_ view: V, size: CGSize = CGSize(width: 800, height: 500)) {
        let host = NSHostingView(rootView: view.frame(width: size.width, height: size.height))
        host.frame = CGRect(origin: .zero, size: size)
        host.layoutSubtreeIfNeeded()
        XCTAssertGreaterThan(host.fittingSize.width, 0)
    }

    func testConfidenceViewRendersEveryState() {
        let show = ShowState()
        render(ConfidenceView(show: show))
        show.lowerThird = false; show.showNextCue = false
        render(ConfidenceView(show: show))
        show.select(2)
        render(ConfidenceView(show: show))
        show.blackout = true
        render(ConfidenceView(show: show))
        show.replace([])
        show.blackout = false; show.lowerThird = true
        render(ConfidenceView(show: show))
    }

    func testCueEditorSheetRendersNewAndEditStates() {
        var editor = CueEditor()
        render(CueEditorSheet(editor: Binding(get: { editor }, set: { editor = $0 }), cancel: {}, save: {}))
        editor.prepare(0, in: ShowState().cues)
        render(CueEditorSheet(editor: Binding(get: { editor }, set: { editor = $0 }), cancel: {}, save: {}))
    }

    func testOperatorViewRendersWithCuesRunningAndEmpty() {
        let show = ShowState()
        render(OperatorView(show: show))
        show.toggle(at: .now)
        render(OperatorView(show: show))
        show.reset()
        show.replace([])
        render(OperatorView(show: show))
    }
}
