import XCTest
@testable import Parity

@MainActor
final class SessionTests: XCTestCase {
    func testAddChecksFilesAndKeepsPreviousResultWhileRechecking() async throws {
        let session = ProofSession()
        XCTAssertEqual(session.title, "Parity")
        await session.add([Fixtures.url("brochure.en-de.xlf")])?.value
        XCTAssertFalse(session.isChecking)
        XCTAssertEqual(session.title, "brochure.en-de.xlf")
        XCTAssertEqual(session.result?.segmentCount, 13)
        let before = session.findings.count
        let task = session.recheck()
        XCTAssertEqual(session.findings.count, before, "the old result stays while checking")
        await task.value
        XCTAssertEqual(session.findings.count, before)
    }

    func testRejectsNonXLIFFExtensionsAndReportsUnreadableFiles() async throws {
        let session = ProofSession()
        XCTAssertNil(session.add([Fixtures.url("terms.en-de.csv")]))
        XCTAssertEqual(session.problem?.title, "One file was not added")
        session.problem = nil
        await session.add([Fixtures.url("brochure.en-de.xlf"), Fixtures.url("truncated.xlf")])?.value
        XCTAssertEqual(session.problem?.title, "A file could not be checked")
        XCTAssertTrue(session.problem?.message.contains("truncated.xlf") ?? false)
        XCTAssertEqual(session.sources.map(\.lastPathComponent), ["brochure.en-de.xlf"], "the unreadable file is dropped")
        XCTAssertEqual(session.result?.files.count, 1)
    }

    func testSameNameReplacesAndRemoveClears() async throws {
        let session = ProofSession()
        await session.add([Fixtures.url("brochure.en-de.xlf"), Fixtures.url("manual.en-fr.xlf")])?.value
        XCTAssertEqual(session.title, "brochure.en-de.xlf and 1 more")
        await session.add([Fixtures.url("brochure.en-de.xlf")])?.value
        XCTAssertEqual(session.sources.count, 2)
        session.remove(Fixtures.url("manual.en-fr.xlf"))
        XCTAssertEqual(session.sources.count, 1)
        session.remove(Fixtures.url("brochure.en-de.xlf"))
        XCTAssertNil(session.result)
        XCTAssertFalse(session.isChecking)
    }

    func testFiltersCountsAndDismissWithUndo() async throws {
        let session = ProofSession()
        let undo = UndoManager()
        undo.groupsByEvent = false
        session.undoManager = undo
        await session.add([Fixtures.url("brochure.en-de.xlf")])?.value
        XCTAssertEqual(session.openCount(.numbers), 1)
        session.filter = .kind(.numbers)
        XCTAssertEqual(session.visibleFindings.map(\.kind), [.numbers])
        session.filter = .all
        let all = session.visibleFindings
        session.selection = all[0].id

        undo.beginUndoGrouping()
        session.toggleDismissed(all[0].id)
        undo.endUndoGrouping()
        XCTAssertTrue(session.isDismissed(all[0].id))
        XCTAssertEqual(session.selection, all[1].id, "selection moves on so the keyboard flow continues")
        XCTAssertEqual(session.dismissedCount, 1)
        XCTAssertEqual(session.report?.verdict.errors, (session.report?.count(.error, open: false) ?? 0) - 1)
        session.filter = .dismissed
        XCTAssertEqual(session.visibleFindings.map(\.id), [all[0].id])

        undo.undo()
        XCTAssertFalse(session.isDismissed(all[0].id))
        XCTAssertEqual(session.selection, all[0].id)
        XCTAssertEqual(undo.redoActionName, "Mark Not an Error")
        undo.redo()
        XCTAssertTrue(session.isDismissed(all[0].id))
    }

    func testDismissalsSurviveRecheck() async throws {
        let session = ProofSession()
        await session.add([Fixtures.url("brochure.en-de.xlf")])?.value
        let id = session.findings[0].id
        session.toggleDismissed(id)
        await session.recheck().value
        XCTAssertTrue(session.isDismissed(id))
        XCTAssertEqual(session.report?.dismissed, [id])
    }

    func testNextAndPreviousWalkTheVisibleFindings() async throws {
        let session = ProofSession()
        session.selectNext()
        XCTAssertNil(session.selection)
        await session.add([Fixtures.url("brochure.en-de.xlf")])?.value
        let visible = session.visibleFindings
        session.selectPrevious()
        XCTAssertEqual(session.selection, visible.last?.id)
        session.selection = nil
        session.selectNext()
        XCTAssertEqual(session.selection, visible[0].id)
        session.selectNext()
        XCTAssertEqual(session.selectedFinding?.id, visible[1].id)
        session.selectPrevious(); session.selectPrevious()
        XCTAssertEqual(session.selection, visible[0].id, "stops at the first finding")
    }

    func testGlossaryAddsAndRemovesTerminologyFindings() async throws {
        let session = ProofSession()
        await session.add([Fixtures.url("brochure.en-de.xlf")])?.value
        XCTAssertEqual(session.openCount(.glossary), 0)
        session.setGlossary(Fixtures.url("terms.en-de.csv"))
        await session.recheck().value
        XCTAssertEqual(session.openCount(.glossary), 2)
        session.clearGlossary()
        await session.recheck().value
        XCTAssertEqual(session.openCount(.glossary), 0)
        session.setGlossary(Fixtures.url("brochure.en-de.xlf"))
        XCTAssertEqual(session.problem?.title, "The glossary could not be loaded")
    }

    func testCancelStopsChecking() async throws {
        let session = ProofSession()
        let task = session.add([Fixtures.url("brochure.en-de.xlf")])
        session.cancel()
        XCTAssertFalse(session.isChecking)
        await task?.value
        XCTAssertNil(session.result, "a cancelled check never replaces the result")
        session.close()
    }

    func testReportErrorUsesRecoverySuggestion() {
        let session = ProofSession()
        session.report(XLIFFReadError.notXLIFF("a.xml"), title: "T")
        XCTAssertEqual(session.problem?.title, "T")
        XCTAssertTrue(session.problem?.message.contains("Export a bilingual XLIFF") ?? false)
    }

    func testStyleHelpers() {
        XCTAssertEqual(ParityStyle.languageLabel("en-US", fallback: "SRC"), "EN")
        XCTAssertEqual(ParityStyle.languageLabel("", fallback: "SRC"), "SRC")
        let marked = ParityStyle.marked("Order 1,250 ⟨1⟩now", marks: ["1,250", "missing"], tint: .red)
        XCTAssertEqual(String(marked.characters), "Order 1,250 ⟨1⟩now")
        XCTAssertNotNil(marked.runs.first { $0.backgroundColor != nil })
        for level in [Verdict.Level.blocked, .review, .clean] { XCTAssertFalse(ParityStyle.symbol(level).isEmpty) }
        for severity in Severity.allCases { XCTAssertFalse(ParityStyle.symbol(severity).isEmpty) }
    }

    func testFilterChangeDropsAHiddenSelection() async throws {
        let session = ProofSession()
        await session.add([Fixtures.url("brochure.en-de.xlf")])?.value
        session.selection = session.findings.first { $0.kind == .tags }?.id
        session.filter = .kind(.tags)
        XCTAssertNotNil(session.selection, "still visible")
        session.filter = .kind(.numbers)
        XCTAssertNil(session.selection)
    }

    func testRemovingTheLastFileWhileCheckingLeavesNoResult() async throws {
        let session = ProofSession()
        let task = session.add([Fixtures.url("brochure.en-de.xlf")])
        session.remove(Fixtures.url("brochure.en-de.xlf"))
        await task?.value
        XCTAssertNil(session.result)
        XCTAssertTrue(session.sources.isEmpty)
    }

    func testGlossaryReplaceAndClear() async throws {
        let session = ProofSession()
        session.setGlossary(Fixtures.url("terms.en-de.csv"))
        XCTAssertEqual(session.glossaryURL?.lastPathComponent, "terms.en-de.csv")
        session.clearGlossary()
        XCTAssertNil(session.glossaryURL)
        XCTAssertNil(session.glossary)
    }
}
