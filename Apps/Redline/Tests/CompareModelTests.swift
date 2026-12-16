import XCTest
import FoundryCompare
@testable import Redline

/// Synthetic documents written to a per-test temp directory; nothing outside it is read.
@MainActor
class RedlineTestCase: XCTestCase {
    // Set in setUp/tearDown, which are nonisolated in older XCTest SDKs; XCTest runs them serially with the test.
    nonisolated(unsafe) var dir: URL!

    override func setUpWithError() throws {
        dir = FileManager.default.temporaryDirectory.appendingPathComponent("RedlineTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: dir)
    }

    func write(_ name: String, _ text: String) throws -> URL {
        let url = dir.appendingPathComponent(name)
        try text.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    func waitUntilIdle(_ model: CompareModel, file: StaticString = #filePath, line: UInt = #line) async {
        for _ in 0..<2000 where model.isBusy { try? await Task.sleep(for: .milliseconds(10)) }
        XCTAssertFalse(model.isBusy, "job did not finish", file: file, line: line)
    }

    /// Model with both slots placed and compared.
    func comparedModel(_ old: String, _ new: String) async throws -> CompareModel {
        let model = CompareModel()
        model.place(try write("old.txt", old), in: .original)
        model.place(try write("new.txt", new), in: .revised)
        model.compare()
        await waitUntilIdle(model)
        return model
    }
}

final class CompareModelTests: RedlineTestCase {
    func testSlotTitlesAndIDs() {
        XCTAssertEqual(Slot.original.title, "Original")
        XCTAssertEqual(Slot.revised.title, "Revised")
        XCTAssertEqual(Slot.original.id, "original")
        XCTAssertEqual(Slot.revised.id, "revised")
    }

    func testInitialStateOffersNothing() {
        let model = CompareModel()
        XCTAssertNil(model.result)
        XCTAssertFalse(model.isBusy)
        XCTAssertFalse(model.canCompare)
        XCTAssertFalse(model.hasChanges)
        XCTAssertFalse(model.canExport)
        XCTAssertNil(model.errorMessage)
        XCTAssertTrue(model.foldQuotes)
        XCTAssertNil(model.url(for: .original))
        XCTAssertNil(model.url(for: .revised))
    }

    func testPlaceAcceptsSupportedTypesCaseInsensitively() {
        let model = CompareModel()
        for ext in ["pdf", "DOCX", "doc", "rtf", "txt", "md"] {
            let url = URL(fileURLWithPath: "/nowhere/file.\(ext)")
            XCTAssertTrue(model.place(url, in: .original), ext)
            XCTAssertEqual(model.url(for: .original), url)
        }
        XCTAssertNil(model.slotMessage)
    }

    func testPlaceRejectsUnsupportedTypeAndKeepsExistingSlot() {
        let model = CompareModel()
        let good = URL(fileURLWithPath: "/nowhere/a.txt")
        model.place(good, in: .revised)
        XCTAssertFalse(model.place(URL(fileURLWithPath: "/nowhere/photo.png"), in: .revised))
        XCTAssertEqual(model.url(for: .revised), good)
        XCTAssertEqual(model.slotMessage, "“photo.png” is not a PDF, Word, RTF or text file.")
        // A different file: the same file in both slips is refused with its own message (SameFileGuardTests).
        XCTAssertTrue(model.place(URL(fileURLWithPath: "/nowhere/b.txt"), in: .original))
        XCTAssertNil(model.slotMessage, "a successful placement clears the previous message")
    }

    func testPlaceFillsTheRequestedSlotOnly() {
        let model = CompareModel()
        let a = URL(fileURLWithPath: "/x/a.txt"), b = URL(fileURLWithPath: "/x/b.txt")
        model.place(a, in: .original)
        XCTAssertNil(model.url(for: .revised))
        model.place(b, in: .revised)
        XCTAssertEqual(model.original, a)
        XCTAssertEqual(model.revised, b)
        XCTAssertTrue(model.canCompare)
    }

    /// SwiftUI's fileImporter sets `isPresented` to false — clearing `importing` through the
    /// binding — before it delivers the chosen file. The choice must still fill its slot.
    func testFinishImportSurvivesThePanelClearingTheRequestFirst() {
        let model = CompareModel()
        let url = URL(fileURLWithPath: "/x/revised.docx")
        model.importing = .revised
        model.importing = nil
        model.finishImport(.success(url))
        XCTAssertEqual(model.revised, url)
        XCTAssertNil(model.original)
        model.finishImport(.success(URL(fileURLWithPath: "/x/other.txt")))
        XCTAssertEqual(model.revised, url, "a delivered result is consumed once")
    }

    func testFinishImportFailureShowsTheMessageAndNothingRequestedIsIgnored() {
        let model = CompareModel()
        model.finishImport(.success(URL(fileURLWithPath: "/x/a.txt")))
        XCTAssertNil(model.original)
        model.importing = .original
        model.importing = nil
        model.finishImport(.failure(CocoaError(.fileReadNoPermission)))
        XCTAssertFalse(model.slotMessage?.isEmpty ?? true)
        XCTAssertNil(model.original)
    }

    func testClearEmptiesOneSlot() {
        let model = CompareModel()
        model.place(URL(fileURLWithPath: "/x/a.txt"), in: .original)
        model.place(URL(fileURLWithPath: "/x/b.txt"), in: .revised)
        model.clear(.original)
        XCTAssertNil(model.original)
        XCTAssertNotNil(model.revised)
        XCTAssertFalse(model.canCompare)
        model.clear(.revised)
        XCTAssertNil(model.revised)
    }

    func testSwapExchangesSlots() {
        let model = CompareModel()
        let a = URL(fileURLWithPath: "/x/a.txt"), b = URL(fileURLWithPath: "/x/b.txt")
        model.place(a, in: .original)
        model.place(b, in: .revised)
        model.swap()
        XCTAssertEqual(model.original, b)
        XCTAssertEqual(model.revised, a)
    }

    func testSwapDiscardsStaleResult() async throws {
        let model = try await comparedModel("One two.", "One three.")
        XCTAssertNotNil(model.result)
        model.swap()
        XCTAssertNil(model.result)
        XCTAssertEqual(model.original?.lastPathComponent, "new.txt")
    }

    func testSwapIsIgnoredWhileBusy() throws {
        let model = CompareModel()
        model.place(try write("old.txt", "a"), in: .original)
        model.place(try write("new.txt", "b"), in: .revised)
        model.compare()
        XCTAssertTrue(model.isBusy)
        model.swap()
        XCTAssertEqual(model.original?.lastPathComponent, "old.txt")
        model.cancel()
    }

    func testCompareRequiresBothSlots() {
        let model = CompareModel()
        model.place(URL(fileURLWithPath: "/x/a.txt"), in: .original)
        model.compare()
        XCTAssertFalse(model.isBusy)
        XCTAssertNil(model.result)
    }

    func testCompareProducesChangesAndSelectsNothingYet() async throws {
        let model = try await comparedModel("The Client shall pay.", "The Client shall promptly pay.")
        let result = try XCTUnwrap(model.result)
        XCTAssertEqual(result.changes.count, 1)
        XCTAssertEqual(result.changes.first?.insertedText, "promptly")
        XCTAssertTrue(model.hasChanges)
        XCTAssertTrue(model.canExport)
        XCTAssertTrue(model.canCompare)
        XCTAssertNil(model.selected)
        XCTAssertNil(model.errorMessage)
    }

    func testIdenticalDocumentsHaveNoChanges() async throws {
        let model = try await comparedModel("Same text.", "Same text.")
        XCTAssertEqual(model.result?.isIdentical, true)
        XCTAssertFalse(model.hasChanges)
        XCTAssertTrue(model.canExport)
    }

    func testFoldQuotesOptionControlsQuoteDifferences() async throws {
        let model = try await comparedModel("He said “yes” today.", "He said \"yes\" today.")
        XCTAssertEqual(model.result?.isIdentical, true, "curly and straight quotes are equal by default")
        model.foldQuotes = false
        XCTAssertNil(model.result, "changing an option discards the stale result")
        model.compare()
        await waitUntilIdle(model)
        XCTAssertEqual(model.result?.isIdentical, false)
    }

    func testMissingFileSurfacesErrorAndNoResult() async throws {
        let model = CompareModel()
        model.place(dir.appendingPathComponent("missing.txt"), in: .original)
        model.place(try write("new.txt", "hello"), in: .revised)
        model.compare()
        await waitUntilIdle(model)
        XCTAssertNil(model.result)
        let message = try XCTUnwrap(model.errorMessage)
        XCTAssertFalse(message.isEmpty)
        XCTAssertEqual(model.job.status, "Could not complete this job.")
        XCTAssertFalse(model.canExport)
        model.dismissError()
        XCTAssertNil(model.errorMessage)
    }

    func testCancelledCompareNeverPublishesResult() throws {
        let model = CompareModel()
        model.place(try write("old.txt", "alpha"), in: .original)
        model.place(try write("new.txt", "beta"), in: .revised)
        model.compare()
        XCTAssertTrue(model.isBusy)
        XCTAssertFalse(model.canCompare)
        model.cancel()
        XCTAssertEqual(model.job.status, "Cancellation requested…")
        let settled = expectation(description: "idle")
        Task { @MainActor in
            while model.isBusy { try? await Task.sleep(for: .milliseconds(10)) }
            settled.fulfill()
        }
        wait(for: [settled], timeout: 20)
        XCTAssertNil(model.result)
        XCTAssertNil(model.errorMessage)
        XCTAssertEqual(model.job.status, "Cancelled. No result published.")
    }

    func testChangingSlotWhileBusyCancelsTheJob() async throws {
        let model = CompareModel()
        model.place(try write("old.txt", "alpha"), in: .original)
        model.place(try write("new.txt", "beta"), in: .revised)
        model.compare()
        model.place(try write("other.txt", "gamma"), in: .revised)
        await waitUntilIdle(model)
        XCTAssertNil(model.result, "a result for the replaced file must never appear")
        XCTAssertEqual(model.revised?.lastPathComponent, "other.txt")
    }

    func testPlacingNewFileDiscardsResultAndSelection() async throws {
        let model = try await comparedModel("a b c", "a x c")
        model.selected = 1
        model.place(try write("third.txt", "z"), in: .revised)
        XCTAssertNil(model.result)
        XCTAssertNil(model.selected)
    }

    func testClearDiscardsResult() async throws {
        let model = try await comparedModel("a b c", "a x c")
        model.clear(.revised)
        XCTAssertNil(model.result)
    }

    func testStepClampsWithinChangeRange() async throws {
        let model = try await comparedModel("one\n\ntwo\n\nthree", "one!\n\ntwo!\n\nthree!")
        let count = try XCTUnwrap(model.result?.changes.count)
        XCTAssertGreaterThanOrEqual(count, 3)
        model.step(1)
        XCTAssertEqual(model.selected, 1, "first Next lands on the first change")
        model.step(1)
        XCTAssertEqual(model.selected, 2)
        model.step(-1)
        XCTAssertEqual(model.selected, 1)
        model.step(-1)
        XCTAssertEqual(model.selected, 1, "cannot go before the first change")
        for _ in 0..<(count + 3) { model.step(1) }
        XCTAssertEqual(model.selected, count, "cannot go past the last change")
        model.selected = nil
        model.step(-1)
        XCTAssertEqual(model.selected, count, "first Previous lands on the last change")
    }

    func testStepWithoutResultOrChangesDoesNothing() async throws {
        let empty = CompareModel()
        empty.step(1)
        XCTAssertNil(empty.selected)
        let same = try await comparedModel("same", "same")
        same.step(1)
        same.step(-1)
        XCTAssertNil(same.selected)
    }

    func testExportRendersPDFAndHandsItToSavePanel() async throws {
        let model = try await comparedModel("The fee is 10.", "The fee is 12.")
        model.export()
        XCTAssertTrue(model.isBusy)
        XCTAssertFalse(model.canExport)
        await waitUntilIdle(model)
        let data = try XCTUnwrap(model.exportJob.result)
        XCTAssertEqual(String(decoding: data.prefix(5), as: UTF8.self), "%PDF-")
        model.exportReady(data)
        XCTAssertEqual(model.exportDocument?.data, data)
        XCTAssertTrue(model.exporting)
    }

    func testExportWithoutResultIsIgnored() {
        let model = CompareModel()
        model.export()
        XCTAssertFalse(model.isBusy)
    }

    func testExportReadyIgnoresNilData() {
        let model = CompareModel()
        model.exportReady(nil)
        XCTAssertNil(model.exportDocument)
        XCTAssertFalse(model.exporting)
    }

    func testChangingOptionDropsPendingExportDocument() {
        let model = CompareModel()
        model.exportReady(Data("x".utf8))
        XCTAssertNotNil(model.exportDocument)
        model.foldQuotes = false
        XCTAssertNil(model.exportDocument)
    }

    func testCancelStopsExportJob() async throws {
        let model = try await comparedModel("a b", "a c")
        model.export()
        model.cancel()
        XCTAssertEqual(model.exportJob.status, "Cancellation requested…")
        await waitUntilIdle(model)
        XCTAssertNil(model.exportJob.result)
        XCTAssertNotNil(model.result, "cancelling an export keeps the comparison")
    }

    func testDismissErrorClearsBothJobs() {
        let model = CompareModel()
        model.job.error = "compare failed"
        XCTAssertEqual(model.errorMessage, "compare failed")
        model.exportJob.error = "export failed"
        XCTAssertEqual(model.errorMessage, "compare failed", "compare error wins")
        model.dismissError()
        XCTAssertNil(model.job.error)
        XCTAssertNil(model.exportJob.error)
        model.exportJob.error = "export failed"
        XCTAssertEqual(model.errorMessage, "export failed")
    }

    func testExportNameJoinsBaseNames() {
        let model = CompareModel()
        XCTAssertEqual(model.exportName, "Redline – .pdf")
        model.place(URL(fileURLWithPath: "/x/Contract v1.docx"), in: .original)
        XCTAssertEqual(model.exportName, "Redline – Contract v1.pdf")
        model.place(URL(fileURLWithPath: "/x/Contract v2.pdf"), in: .revised)
        XCTAssertEqual(model.exportName, "Redline – Contract v1 vs Contract v2.pdf",
                       "the save panel keeps a name without an extension as-is")
    }
}
