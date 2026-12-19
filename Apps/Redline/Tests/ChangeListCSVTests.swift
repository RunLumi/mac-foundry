import Foundation
import UniformTypeIdentifiers
import XCTest
@testable import FoundryCompare
@testable import Redline

/// The spreadsheet negotiation log: one CSV row per change, spreadsheet-safe cells, BOM-prefixed bytes.
/// Fixtures are synthetic `Change` values built directly, so no document is read.
final class ChangeListCSVTests: XCTestCase {
    private let header = "Change,Kind,Original location,Revised location,Deleted text,Inserted text,Moved text"

    private func change(
        _ id: Int,
        _ kind: ChangeKind,
        deleted: String = "",
        inserted: String = "",
        moved: String = "",
        original: DocumentLocation? = nil,
        revised: DocumentLocation? = nil
    ) -> Change {
        Change(
            id: id, kind: kind, deletedText: deleted, insertedText: inserted, movedText: moved,
            original: original, revised: revised, contextBefore: "", contextAfter: "",
            wordsRemoved: 0, wordsAdded: 0, redlineParagraph: 0)
    }

    private func info(_ name: String) -> DocumentInfo {
        DocumentInfo(name: name, format: .plainText, sha256: "0", pageCount: nil, paragraphCount: 1, wordCount: 1)
    }

    private func result(_ changes: [Change]) -> CompareResult {
        CompareResult(
            original: info("old.txt"), revised: info("new.txt"), paragraphs: [],
            changes: changes, summary: CompareSummary(changes))
    }

    /// Four changes covering every kind, a comma and a formula trigger in the cells, and both location shapes.
    private var fixture: [Change] {
        [
            change(1, .insertion, inserted: "Alpha clause", revised: DocumentLocation(paragraph: 2, page: nil)),
            change(2, .deletion, deleted: "Beta, gamma",
                   original: DocumentLocation(paragraph: 3, page: 2)),
            change(3, .replacement, deleted: "fee is 10", inserted: "=fee is 12",
                   original: DocumentLocation(paragraph: 4, page: nil),
                   revised: DocumentLocation(paragraph: 4, page: nil)),
            change(4, .move, moved: "Gamma governs",
                   original: DocumentLocation(paragraph: 1, page: nil),
                   revised: DocumentLocation(paragraph: 5, page: nil)),
        ]
    }

    private func rows(_ lines: [String]) -> String {
        lines.map { $0 + "\r\n" }.joined()
    }

    // MARK: - Layout

    func testHeaderRowIsExactEnglishText() {
        XCTAssertEqual(ChangeListCSV.text(for: result([])), rows([header]))
    }

    func testZeroChangesIsHeaderOnly() {
        let text = ChangeListCSV.text(for: result([]))
        XCTAssertEqual(text.components(separatedBy: "\r\n").count, 2, "header plus the empty tail after the final CRLF")
    }

    func testOneRowPerChangeInIdOrderWithAllColumns() {
        let text = ChangeListCSV.text(for: result(fixture))
        XCTAssertEqual(text, rows([
            header,
            "1,Insertion,,¶2,,Alpha clause,",
            "2,Deletion,\"¶3, p. 2\",,\"Beta, gamma\",,",
            "3,Replacement,¶4,¶4,fee is 10,'=fee is 12,",
            "4,Moved paragraph,¶1,¶5,,,Gamma governs",
        ]))
    }

    func testEveryRowEndsWithCRLFIncludingTheLast() {
        let text = ChangeListCSV.text(for: result(fixture))
        XCTAssertTrue(text.hasSuffix("\r\n"))
        XCTAssertEqual(text.components(separatedBy: "\r\n").count, fixture.count + 2)
        let bareLineFeeds = text.replacingOccurrences(of: "\r\n", with: "")
        XCTAssertFalse(bareLineFeeds.contains("\n"), "no LF without its CR")
    }

    func testChangesAreNeverFilteredOut() {
        let text = ChangeListCSV.text(for: result(fixture))
        for change in fixture {
            XCTAssertTrue(text.contains("\r\n\(change.id),"), "change \(change.id) has a row")
        }
    }

    // MARK: - Locations

    func testLocationWithPageAndWithoutPage() {
        let text = ChangeListCSV.text(for: result([
            change(1, .replacement, deleted: "a", inserted: "b",
                   original: DocumentLocation(paragraph: 3, page: 2),
                   revised: DocumentLocation(paragraph: 5, page: nil)),
            change(2, .replacement, deleted: "c", inserted: "d",
                   original: DocumentLocation(paragraph: 6, page: nil),
                   revised: DocumentLocation(paragraph: 7, page: 1)),
        ]))
        XCTAssertTrue(text.contains("1,Replacement,\"¶3, p. 2\",¶5,a,b,\r\n"))
        XCTAssertTrue(text.contains("2,Replacement,¶6,\"¶7, p. 1\",c,d,\r\n"))
    }

    func testMissingLocationsLeaveEmptyCells() {
        let text = ChangeListCSV.text(for: result([
            change(1, .insertion, inserted: "new", revised: nil),
            change(2, .deletion, deleted: "gone", original: nil, revised: nil),
        ]))
        XCTAssertTrue(text.contains("1,Insertion,,,,new,\r\n"))
        XCTAssertTrue(text.contains("2,Deletion,,,gone,,\r\n"))
    }

    // MARK: - Escaping

    func testCommaQuoteAndNewlineAreQuotedAndDoubled() {
        XCTAssertEqual(ChangeListCSV.field("a,b"), "\"a,b\"")
        XCTAssertEqual(ChangeListCSV.field("say \"hi\""), "\"say \"\"hi\"\"\"")
        XCTAssertEqual(ChangeListCSV.field("line1\nline2"), "\"line1\nline2\"")
        XCTAssertEqual(ChangeListCSV.field("a\rb"), "\"a\rb\"")
    }

    func testPlainValuesAreNotQuoted() {
        XCTAssertEqual(ChangeListCSV.field("Total"), "Total")
        XCTAssertEqual(ChangeListCSV.field(""), "")
        XCTAssertEqual(ChangeListCSV.field("¶3"), "¶3")
    }

    func testRowWithNewlineInCellKeepsRowCount() {
        let text = ChangeListCSV.text(for: result([
            change(1, .insertion, inserted: "He said \"no\",\nthen left", revised: DocumentLocation(paragraph: 1, page: nil)),
        ]))
        XCTAssertTrue(text.hasSuffix("1,Insertion,,¶1,,\"He said \"\"no\"\",\nthen left\",\r\n"))
        XCTAssertEqual(text.components(separatedBy: "\r\n").count, 3, "header, one row, empty tail")
    }

    // MARK: - Formula guard

    func testEveryFormulaTriggerIsPrefixedWithApostrophe() {
        XCTAssertEqual(ChangeListCSV.field("=1+1"), "'=1+1")
        XCTAssertEqual(ChangeListCSV.field("+1"), "'+1")
        XCTAssertEqual(ChangeListCSV.field("-1"), "'-1")
        XCTAssertEqual(ChangeListCSV.field("@SUM(A1)"), "'@SUM(A1)")
        XCTAssertEqual(ChangeListCSV.field("\tcmd"), "'\tcmd")
    }

    func testCarriageReturnTriggerIsGuardedThenQuoted() {
        XCTAssertEqual(ChangeListCSV.field("\rcmd"), "\"'\rcmd\"")
    }

    func testValuesThatMerelyContainTriggersAreNotGuarded() {
        XCTAssertEqual(ChangeListCSV.field("a=b"), "a=b")
        XCTAssertEqual(ChangeListCSV.field("x -1"), "x -1")
        XCTAssertEqual(ChangeListCSV.field("pay 5 @ home"), "pay 5 @ home")
    }

    func testGuardAndQuotingCombine() {
        XCTAssertEqual(ChangeListCSV.field("=1,2"), "\"'=1,2\"")
    }

    // MARK: - Data

    func testDataStartsWithByteOrderMarkAndDecodesToText() {
        let accented = result([
            change(1, .insertion, inserted: "Send your résumé today", revised: DocumentLocation(paragraph: 1, page: nil)),
        ])
        let data = ChangeListCSV.data(for: accented)
        XCTAssertEqual(Array(data.prefix(3)), [0xEF, 0xBB, 0xBF])
        let body = String(data: data.dropFirst(3), encoding: .utf8)
        XCTAssertEqual(body, ChangeListCSV.text(for: accented))
        XCTAssertTrue(body?.contains("résumé") == true)
    }

    // MARK: - Export document and name

    func testExportNameUsesDocumentNamesAndCSVExtension() {
        XCTAssertEqual(ChangeListCSV.exportName(original: "old.txt", revised: "new.txt"),
                       "Redline – old.txt vs new.txt.csv")
    }
}
