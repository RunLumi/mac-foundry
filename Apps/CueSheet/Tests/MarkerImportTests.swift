import XCTest
@testable import CueSheet

final class MarkerImportTests: XCTestCase {
    private func fixture(_ name: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Fixtures/\(name)")
        return try String(contentsOf: url, encoding: .utf8)
    }

    private func seconds(_ value: Int) -> Timecode {
        Timecode.fromSeconds(Double(value), rate: .fps24)
    }

    // MARK: - Pro Tools

    func testProToolsPointMarkersImportAndSkipBadRows() throws {
        let result = try MarkerImporter.importMarkers(text: fixture("protools-session.txt"), rate: .fps24)
        XCTAssertEqual(result.format, .proToolsText)
        XCTAssertEqual(result.markers.map(\.name), ["1M1 Cold Open", "1M2 Wrong Turn", "2M2 Chase"])
        XCTAssertEqual(result.markers.map { $0.start.frames }, [86_400, 87_804, 90_960])
        XCTAssertTrue(result.markers.allSatisfy { $0.end == nil })
        XCTAssertEqual(result.skippedLines, [9, 10])
    }

    func testProToolsCuesChainEndsAndLeaveLastOpen() throws {
        let result = try MarkerImporter.importMarkers(text: fixture("protools-session.txt"), rate: .fps24)
        let cues = MarkerImporter.cues(from: result)
        XCTAssertEqual(cues.count, 3)
        guard cues.count == 3 else { return }
        XCTAssertEqual(cues[0].end, cues[1].start)
        XCTAssertEqual(cues[1].end, cues[2].start)
        XCTAssertNil(cues[2].end)
        XCTAssertEqual(cues.map(\.number), ["1M1", "1M2", "2M2"])
        XCTAssertEqual(cues.map(\.title), ["Cold Open", "Wrong Turn", "Chase"])
    }

    // MARK: - Delimited tables

    func testReaperRegionExportWithEndAndSkippedRows() throws {
        let result = try MarkerImporter.importMarkers(text: fixture("reaper-regions.csv"), rate: .fps24)
        XCTAssertEqual(result.format, .table)
        XCTAssertEqual(result.markers.map(\.name), ["1M1 Cold Open", "2M03A - Chase, Night", "4M1 Reprise"])
        XCTAssertEqual(result.skippedLines, [4, 5])
        XCTAssertEqual(result.markers[0].start.frames, 0)
        XCTAssertEqual(result.markers[0].end?.frames, 1_500)
        XCTAssertEqual(result.markers[1].start.frames, 1_500)
        XCTAssertEqual(result.markers[1].end?.frames, 130 * 24)
        XCTAssertEqual(result.markers[2].end?.frames, 270 * 24)
    }

    func testLengthColumnDerivesEndWhenEndMissing() throws {
        let text = "Name,Start,Length\nCue A,0:10.000,0:05.000\n"
        let result = try MarkerImporter.importMarkers(text: text, rate: .fps24)
        XCTAssertEqual(result.markers.first?.start.frames, 240)
        XCTAssertEqual(result.markers.first?.end?.frames, 360)
    }

    func testSemicolonDelimitedCSV() throws {
        let text = "Marker;Timecode;End\nSemi Cue;00:00:01:00;00:00:03:00\n"
        let result = try MarkerImporter.importMarkers(text: text, rate: .fps24)
        XCTAssertEqual(result.markers.first?.start.frames, 24)
        XCTAssertEqual(result.markers.first?.end?.frames, 72)
    }

    func testTabDelimitedCSV() throws {
        let text = "title\tin\tout\nTab Cue\t00:00:02:00\t00:00:04:12\n"
        let result = try MarkerImporter.importMarkers(text: text, rate: .fps24)
        XCTAssertEqual(result.markers.first?.name, "Tab Cue")
        XCTAssertEqual(result.markers.first?.start.frames, 48)
        XCTAssertEqual(result.markers.first?.end?.frames, 108)
    }

    func testPointCSVChainsEndsAndSkipsBlankName() throws {
        let result = try MarkerImporter.importMarkers(text: fixture("markers-points.csv"), rate: .fps24)
        XCTAssertEqual(result.markers.count, 3)
        XCTAssertEqual(result.skippedLines, [5])
        let cues = MarkerImporter.cues(from: result)
        XCTAssertEqual(cues.count, 3)
        guard cues.count == 3 else { return }
        XCTAssertEqual(cues[0].end, cues[1].start)
        XCTAssertEqual(cues[1].end, cues[2].start)
        XCTAssertNil(cues[2].end)
    }

    // MARK: - Errors and limits

    func testUnrecognizedFileThrows() {
        XCTAssertThrowsError(try MarkerImporter.importMarkers(text: "hello world\nnot a table at all", rate: .fps24)) { error in
            XCTAssertEqual(error as? MarkerImportError, .unrecognized)
        }
        XCTAssertThrowsError(try MarkerImporter.importMarkers(text: "Name,Notes\nA,B\n", rate: .fps24)) { error in
            XCTAssertEqual(error as? MarkerImportError, .unrecognized)
        }
    }

    func testEmptyFileThrows() {
        XCTAssertThrowsError(try MarkerImporter.importMarkers(text: "   \n  ", rate: .fps24)) { error in
            XCTAssertEqual(error as? MarkerImportError, .empty)
        }
    }

    func testNoUsableMarkersThrows() {
        XCTAssertThrowsError(try MarkerImporter.importMarkers(text: "Name,Start\n", rate: .fps24)) { error in
            XCTAssertEqual(error as? MarkerImportError, .noMarkers)
        }
        XCTAssertThrowsError(try MarkerImporter.importMarkers(text: "Name,Start\nBlank,not a time\n", rate: .fps24)) { error in
            XCTAssertEqual(error as? MarkerImportError, .noMarkers)
        }
    }

    func testOversizedFileThrows() {
        let text = String(repeating: "x", count: MarkerImporter.maxBytes + 1)
        XCTAssertThrowsError(try MarkerImporter.importMarkers(text: text, rate: .fps24)) { error in
            XCTAssertEqual(error as? MarkerImportError, .tooLarge)
        }
    }

    func testMoreThanMaxMarkersThrows() {
        var text = "Name,Start\n"
        for index in 0...MarkerImporter.maxMarkers {
            text += "M\(index),00:00:00:00\n"
        }
        XCTAssertThrowsError(try MarkerImporter.importMarkers(text: text, rate: .fps24)) { error in
            XCTAssertEqual(error as? MarkerImportError, .tooLarge)
        }
    }

    // MARK: - Names and ordering

    func testCueNumberSplitting() {
        XCTAssertEqual(MarkerImporter.splitName("1M1 Cold Open").number, "1M1")
        XCTAssertEqual(MarkerImporter.splitName("1M1 Cold Open").title, "Cold Open")
        XCTAssertEqual(MarkerImporter.splitName("2M03A - Chase").number, "2M03A")
        XCTAssertEqual(MarkerImporter.splitName("2M03A - Chase").title, "Chase")
        XCTAssertEqual(MarkerImporter.splitName("3M2: Night Walk").title, "Night Walk")
        XCTAssertEqual(MarkerImporter.splitName("4M10 – Dawn").number, "4M10")
        XCTAssertEqual(MarkerImporter.splitName("4M10 – Dawn").title, "Dawn")
        XCTAssertEqual(MarkerImporter.splitName("  5M1   Spaces  ").title, "Spaces")
        XCTAssertEqual(MarkerImporter.splitName("1M1").title, "")
        XCTAssertEqual(MarkerImporter.splitName("Opening Titles").number, "")
        XCTAssertEqual(MarkerImporter.splitName("Opening Titles").title, "Opening Titles")
    }

    func testCuesSortDropBlankNamesAndChainEnds() {
        let result = MarkerImportResult(
            markers: [
                ImportedMarker(name: "2M1 Second", start: seconds(10), end: nil),
                ImportedMarker(name: "   ", start: seconds(5), end: nil),
                ImportedMarker(name: "1M1 First", start: seconds(0), end: nil),
                ImportedMarker(name: "3M1 Third", start: seconds(20), end: seconds(25))
            ],
            format: .table,
            skippedLines: []
        )
        let cues = MarkerImporter.cues(from: result)
        XCTAssertEqual(cues.map(\.title), ["First", "Second", "Third"])
        XCTAssertEqual(cues.map(\.end), [seconds(10), seconds(20), seconds(25)])
    }
}
