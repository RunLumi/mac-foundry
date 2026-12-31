import Foundation
import XCTest
@testable import CueSheet

@MainActor
final class SheetStoreTests: XCTestCase {
    private func fixtureURL(_ name: String) -> URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Fixtures/\(name)")
    }

    private func fixture(_ name: String) throws -> String {
        try String(contentsOf: fixtureURL(name), encoding: .utf8)
    }

    /// Three cues with explicit out-times at 24 fps: 1M1 0-1500, 2M03A 1500-3120, 4M1 4320-6480.
    private func reaperStore() throws -> SheetStore {
        let store = SheetStore(sheet: CueSheet(production: "Harbor Lights", episode: "104", rate: .fps24))
        store.importText(try fixture("reaper-regions.csv"))
        XCTAssertNil(store.errorMessage)
        return store
    }

    /// Four rows: A and B overlap, C is clean, D has no out-time.
    private func issueStore() -> SheetStore {
        let store = SheetStore()
        store.importText("Name,Start,End\nA,0:00,0:05\nB,0:10,0:30\nC,0:20,0:25\nD,0:26,\n")
        return store
    }

    private func composer(_ share: Int) -> Party {
        Party(name: "Ada", role: .composer, shareBasisPoints: share)
    }

    // MARK: - Import

    func testImportSetsCuesAndNoteForSkippedRows() throws {
        let store = try reaperStore()
        XCTAssertEqual(store.sheet.cues.map(\.number), ["1M1", "2M03A", "4M1"])
        XCTAssertEqual(store.importNote, "Skipped 2 rows that had no name or start time (lines 4, 5).")
        XCTAssertNil(store.selection)
    }

    func testImportWithoutSkippedRowsHasNoNote() {
        let store = SheetStore()
        store.importText("Name,Start\nA,0:00\nB,0:10\n")
        XCTAssertEqual(store.sheet.cues.count, 2)
        XCTAssertNil(store.importNote)
    }

    func testFailedImportKeepsPreviousSheet() throws {
        let store = try reaperStore()
        let before = store.sheet
        let beforeNote = store.importNote
        store.importText("")
        XCTAssertEqual(store.sheet, before)
        XCTAssertEqual(store.importNote, beforeNote)
        XCTAssertEqual(store.errorMessage, MarkerImportError.empty.localizedDescription)
    }

    func testImportFileReadsFixtureOffTheMainActor() async throws {
        let store = SheetStore()
        await store.importFile(at: fixtureURL("protools-session.txt"))
        XCTAssertNil(store.errorMessage)
        XCTAssertEqual(store.sheet.cues.map(\.number), ["1M1", "1M2", "2M2"])
        XCTAssertEqual(store.importNote, "Skipped 2 rows that had no name or start time (lines 9, 10).")
    }

    func testImportFileMissingLeavesSheetUnchanged() async throws {
        let store = try reaperStore()
        let before = store.sheet
        await store.importFile(at: URL(fileURLWithPath: "/nonexistent-cuesheet-folder/markers.csv"))
        XCTAssertEqual(store.sheet, before)
        XCTAssertEqual(store.errorMessage, "CueSheet could not read this file.")
    }

    func testDecodeStripsByteOrderMark() {
        let bytes: [UInt8] = [0xEF, 0xBB, 0xBF] + Array("Name,Start".utf8)
        XCTAssertEqual(SheetFileReader.decode(Data(bytes)), "Name,Start")
    }

    func testDecodeFallsBackToLatin1ForInvalidUTF8() {
        let data = Data([0x43, 0x61, 0x66, 0xE9])
        XCTAssertEqual(SheetFileReader.decode(data), "Café")
    }

    // MARK: - Frame rate

    func testSetRateReimportsAndKeepsEditedTitleAndUsage() throws {
        let store = try reaperStore()
        let first = try XCTUnwrap(store.sheet.cues.first)
        store.setTitle("Opening", for: first.id)
        store.setUsage(.mt, for: first.id)
        store.setRate(.fps25)
        XCTAssertEqual(store.sheet.rate, .fps25)
        XCTAssertEqual(store.sheet.cues.count, 3)
        XCTAssertEqual(store.sheet.cues[0].title, "Opening")
        XCTAssertEqual(store.sheet.cues[0].usage, .mt)
        XCTAssertEqual(store.sheet.cues[0].id, first.id)
        XCTAssertEqual(store.sheet.cues[1].start.frames, 1_563)
    }

    func testSetRateWithoutSourceOnlyChangesRate() {
        let store = SheetStore()
        store.setRate(.fps30)
        XCTAssertEqual(store.sheet.rate, .fps30)
        XCTAssertTrue(store.sheet.cues.isEmpty)
    }

    // MARK: - Next Issue

    func testSelectNextIssueOrderWrapsAroundAndSkipsCleanCues() {
        let store = issueStore()
        XCTAssertEqual(store.cueIssues.map(\.kind), [.overlapsNext, .missingEnd])
        let cues = store.sheet.cues
        store.selectNextIssue()
        XCTAssertEqual(store.selection, cues[1].id)
        store.selectNextIssue()
        XCTAssertEqual(store.selection, cues[3].id)
        store.selectNextIssue()
        XCTAssertEqual(store.selection, cues[1].id)
    }

    func testSelectNextIssueDoesNothingWhenNoIssues() {
        let store = SheetStore()
        store.importText("Name,Start,End\nA,0:00,0:05\nB,0:10,0:15\n")
        XCTAssertTrue(store.cueIssues.isEmpty)
        store.selectNextIssue()
        XCTAssertNil(store.selection)
        XCTAssertFalse(store.canSelectIssue)
    }

    // MARK: - Status

    func testStatusTextForEmptySheet() {
        XCTAssertEqual(SheetStore().statusText, "Import a marker file to start a cue sheet.")
    }

    func testStatusTextListsIssueCountAndFirstSheetIssue() {
        let store = issueStore()
        XCTAssertEqual(store.issueCount, 3)
        XCTAssertTrue(store.statusText.hasPrefix("3 issues · "))
        XCTAssertTrue(store.statusText.contains("Add at least one composer"))
    }

    func testStatusTextReadyToExport() throws {
        let store = try reaperStore()
        store.replaceParties([composer(10_000)])
        XCTAssertTrue(store.issueCount == 0)
        XCTAssertEqual(store.statusText, "Ready to export: 3 cues, 3:41 of music.")
    }

    func testSummaryTextCountsCuesAndMusic() throws {
        let store = try reaperStore()
        XCTAssertEqual(store.summaryText, "3 cues · 3:41 of music")
    }

    // MARK: - Credits

    func testMeterTextAndShareTotal() {
        let store = SheetStore()
        store.replaceParties([
            composer(5_000),
            Party(name: "Bo", role: .composer, shareBasisPoints: 4_000),
            Party(name: "Northwind", role: .publisher, shareBasisPoints: 10_000)
        ])
        XCTAssertEqual(store.shareTotal(for: .composer), 9_000)
        XCTAssertEqual(store.meterText(for: .composer), "Composers 90% of 100%")
        XCTAssertEqual(store.shareTotal(for: .publisher), 10_000)
        XCTAssertEqual(store.meterText(for: .publisher), "Publishers 100%")
    }

    func testMeterTextForEmptyRole() {
        let store = SheetStore()
        XCTAssertEqual(store.shareTotal(for: .publisher), 0)
        XCTAssertEqual(store.meterText(for: .publisher), "Publishers 0% of 100%")
    }

    func testMeterTextShowsFractionalShares() {
        let store = SheetStore()
        store.replaceParties([Party(name: "Ada", role: .composer, shareBasisPoints: 3_333)])
        XCTAssertEqual(store.meterText(for: .composer), "Composers 33.33% of 100%")
    }

    func testEditingPartyNameAndCuesLeavesOtherStateIntact() throws {
        let store = try reaperStore()
        store.setProduction("Low Tide")
        store.setEpisode("105")
        XCTAssertEqual(store.sheet.production, "Low Tide")
        XCTAssertEqual(store.sheet.episode, "105")
        XCTAssertEqual(store.sheet.cues.count, 3)
    }

    // MARK: - Export

    func testSuggestedNameUsesProductionAndEpisode() {
        let store = SheetStore(sheet: CueSheet(production: "Harbor Lights", episode: "104"))
        XCTAssertEqual(store.suggestedName(ext: "csv"), "Harbor Lights 104 Cue Sheet.csv")
    }

    func testSuggestedNameSanitizesSeparatorsAndFallsBack() {
        let store = SheetStore(sheet: CueSheet(production: "Harbor/Lights", episode: ""))
        XCTAssertEqual(store.suggestedName(ext: "pdf"), "Harbor-Lights Cue Sheet.pdf")
        XCTAssertEqual(SheetStore().suggestedName(ext: "pdf"), "Cue Sheet.pdf")
    }

    func testCSVExportStartsWithHeaderAndHasRows() throws {
        let store = try reaperStore()
        let text = String(decoding: store.csvData(), as: UTF8.self)
        let lines = text.components(separatedBy: "\r\n")
        XCTAssertEqual(lines.first, "Cue,Title,Usage,In,Out,Duration,Seconds,Composers,Publishers,Library")
        XCTAssertEqual(lines.count, 5)
    }

    func testPDFExportBeginsWithPDFSignature() throws {
        let store = try reaperStore()
        let data = store.pdfData()
        XCTAssertFalse(data.isEmpty)
        XCTAssertEqual(String(decoding: data.prefix(4), as: UTF8.self), "%PDF")
    }

    func testExportFileCarriesFormatAndName() throws {
        let store = try reaperStore()
        let csv = store.exportFile(.csv)
        XCTAssertEqual(csv.contentType, .commaSeparatedText)
        XCTAssertEqual(csv.fileName, "Harbor Lights 104 Cue Sheet.csv")
        XCTAssertEqual(csv.data, store.csvData())
        let pdf = store.exportFile(.pdf)
        XCTAssertEqual(pdf.contentType, .pdf)
        XCTAssertEqual(pdf.fileName, "Harbor Lights 104 Cue Sheet.pdf")
    }

    func testReportExportFailureLeavesSheetUnchanged() throws {
        let store = try reaperStore()
        let before = store.sheet
        store.reportExportFailure()
        XCTAssertEqual(store.sheet, before)
        XCTAssertNotNil(store.errorMessage)
    }
}
