import AppKit
import XCTest
import FoundryCompare
@testable import Redline

/// Copy Shown Changes (⇧⌥⌘C) copies the changes the filter and search show, with a header that says what narrowed them.
@MainActor
final class ChangeListTextShownTests: RedlineTestCase {
    private let oldText = "Alpha beta gamma.\n\nThe fee is ten.\n\nKeep the header here.\n\nDelete this sentence entirely now.\n\nMoved paragraph stays here."
    private let newText = "Alpha beta delta.\n\nThe fee is twelve.\n\nKeep the header here.\n\nMoved paragraph stays here.\n\nA brand new closing paragraph."
    private let scope = "Text comparison only; formatting, tables and images were not compared."

    private func mixedModel() async throws -> CompareModel {
        let model = try await comparedModel(oldText, newText)
        let kinds = Set(try XCTUnwrap(model.result).changes.map(\.kind))
        XCTAssertTrue(kinds.isSuperset(of: [.insertion, .deletion, .replacement]),
                      "fixture must produce the kinds these tests rely on")
        return model
    }

    // MARK: - Text

    func testFullListTextIsUnchanged() async throws {
        let model = try await mixedModel()
        let result = try XCTUnwrap(model.result)
        let summary = RedlineText.counts(result.summary)
        let blocks = result.changes.map { ChangeListText.text(for: $0) }
        let expected = "Redline: old.txt → new.txt\n\(summary)\n\n" + blocks.joined(separator: "\n\n") + "\n\n" + scope
        XCTAssertEqual(ChangeListText.text(for: result), expected)
    }

    func testFilterOnlyHeaderNamesTheFilterAndNoQuery() async throws {
        let model = try await mixedModel()
        let result = try XCTUnwrap(model.result)
        model.filter = .deletion
        let shown = model.visibleChanges
        let text = ChangeListText.text(for: result, shown: shown, filter: .deletion, query: "")

        let header = "Redline: old.txt → new.txt\n\(shown.count) of \(result.changes.count) changes shown\nShowing: Deletions"
        XCTAssertTrue(text.hasPrefix(header + "\n\n"), text)
        XCTAssertFalse(text.contains("Containing:"))
    }

    func testQueryOnlyHeaderNamesTheQueryAndNoFilter() async throws {
        let model = try await mixedModel()
        let result = try XCTUnwrap(model.result)
        model.searchText = "  twelve "
        let shown = model.visibleChanges
        let text = ChangeListText.text(for: result, shown: shown, filter: .all, query: model.searchText)

        let header = "Redline: old.txt → new.txt\n\(shown.count) of \(result.changes.count) changes shown\nContaining: “twelve”"
        XCTAssertTrue(text.hasPrefix(header + "\n\n"), text)
        XCTAssertFalse(text.contains("Showing:"))
    }

    func testFilterAndQueryHeaderListsBothInOrder() async throws {
        let model = try await mixedModel()
        let result = try XCTUnwrap(model.result)
        model.filter = .replacement
        model.searchText = "twelve"
        let shown = model.visibleChanges
        let text = ChangeListText.text(for: result, shown: shown, filter: .replacement, query: "twelve")

        let header = "Redline: old.txt → new.txt\n\(shown.count) of \(result.changes.count) changes shown\nShowing: Replacements\nContaining: “twelve”"
        XCTAssertTrue(text.hasPrefix(header + "\n\n"), text)
    }

    func testShownBlocksAreByteIdenticalAndScopeNoteEndsTheText() async throws {
        let model = try await mixedModel()
        let result = try XCTUnwrap(model.result)
        model.filter = .insertion
        let shown = model.visibleChanges
        let text = ChangeListText.text(for: result, shown: shown, filter: .insertion, query: "")

        for change in shown {
            XCTAssertTrue(text.contains(ChangeListText.text(for: change) + "\n\n"), "change \(change.id)")
        }
        XCTAssertTrue(text.hasSuffix("\n\n" + scope), text)

        let header = "Redline: old.txt → new.txt\n\(shown.count) of \(result.changes.count) changes shown\nShowing: Insertions"
        let expected = ([header] + shown.map { ChangeListText.text(for: $0) } + [scope]).joined(separator: "\n\n")
        XCTAssertEqual(text, expected)
    }

    func testEmptyShownListKeepsHeaderAndScopeNote() async throws {
        let model = try await mixedModel()
        let result = try XCTUnwrap(model.result)
        let text = ChangeListText.text(for: result, shown: [], filter: .move, query: "")
        XCTAssertEqual(text, "Redline: old.txt → new.txt\n0 of \(result.changes.count) changes shown\nShowing: Moves\n\n" + scope)
    }

    // MARK: - Availability

    func testNarrowedAndCopyTruthTable() async throws {
        let empty = CompareModel()
        XCTAssertFalse(empty.isNarrowed)
        XCTAssertFalse(empty.canCopyShownChanges)

        let model = try await mixedModel()
        XCTAssertFalse(model.isNarrowed)
        XCTAssertFalse(model.canCopyShownChanges, "nothing narrowed, so Copy Shown Changes adds nothing")

        model.searchText = "   \n"
        XCTAssertFalse(model.isNarrowed, "a blank query does not narrow")
        XCTAssertFalse(model.canCopyShownChanges)

        model.searchText = "twelve"
        XCTAssertTrue(model.isNarrowed)
        XCTAssertTrue(model.canCopyShownChanges)

        model.searchText = "zebra"
        XCTAssertTrue(model.isNarrowed)
        XCTAssertFalse(model.canCopyShownChanges, "nothing shown, so nothing to copy")

        model.searchText = ""
        model.filter = .deletion
        XCTAssertTrue(model.isNarrowed)
        XCTAssertTrue(model.canCopyShownChanges)

        model.filter = .move
        XCTAssertEqual(model.canCopyShownChanges, !model.visibleChanges.isEmpty,
                       "a kind filter that shows nothing has nothing to copy")
    }

    func testCopyShownIsOffWhileBusy() async throws {
        let model = try await mixedModel()
        model.filter = .deletion
        XCTAssertTrue(model.canCopyShownChanges)
        model.export()
        XCTAssertTrue(model.isBusy)
        XCTAssertFalse(model.canCopyShownChanges)
        model.cancel()
        await waitUntilIdle(model)
    }

    // MARK: - Pasteboard

    func testCopyShownWritesOnlyTheShownListAndReplacesPreviousContents() async throws {
        let model = try await mixedModel()
        let result = try XCTUnwrap(model.result)
        model.filter = .deletion
        let pasteboard = NSPasteboard(name: .init("redline-test-\(UUID())"))
        defer { pasteboard.releaseGlobally() }

        ChangeListText.copy(result, to: pasteboard)
        ChangeListText.copy(result, shown: model.visibleChanges, filter: model.filter, query: model.searchText,
                            to: pasteboard)
        let copied = try XCTUnwrap(pasteboard.string(forType: .string))
        XCTAssertEqual(copied, ChangeListText.text(for: result, shown: model.visibleChanges, filter: .deletion, query: ""))
        XCTAssertFalse(copied.contains("Insertion"), "changes the filter hides are not copied")
    }
}
