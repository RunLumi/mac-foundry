import AppKit
import XCTest
import FoundryCompare
@testable import Redline

/// Find in changes (⌘F) narrows the margin notes by text; Copy Selected Change (⌥⌘C) copies one block.
@MainActor
final class FindAndCopyChangeTests: RedlineTestCase {
    /// Same synthetic pair as ChangeFilterTests: an insertion, a deletion and replacements.
    private let oldText = "Alpha beta gamma.\n\nThe fee is ten.\n\nKeep the header here.\n\nDelete this sentence entirely now.\n\nMoved paragraph stays here."
    private let newText = "Alpha beta delta.\n\nThe fee is twelve.\n\nKeep the header here.\n\nMoved paragraph stays here.\n\nA brand new closing paragraph."
    /// A paragraph moved from the top to the bottom, so the comparison produces a move change.
    private let movedOriginal = "Alpha clause one governs the delivery schedule for all goods.\n\nBeta clause two governs payment terms and invoicing periods.\n\nGamma clause three governs confidentiality of shared material."
    private let movedRevised = "Beta clause two governs payment terms and invoicing periods.\n\nGamma clause three governs confidentiality of shared material.\n\nAlpha clause one governs the delivery schedule for all goods."

    private func mixedModel() async throws -> CompareModel {
        let model = try await comparedModel(oldText, newText)
        let kinds = Set(try XCTUnwrap(model.result).changes.map(\.kind))
        XCTAssertTrue(kinds.isSuperset(of: [.insertion, .deletion, .replacement]),
                      "fixture must produce the kinds these tests rely on")
        return model
    }

    private func changes(_ old: String, _ new: String) async throws -> [Change] {
        let model = try await comparedModel(old, new)
        return try XCTUnwrap(model.result).changes
    }

    // MARK: - Matching

    func testBlankQueryMatchesEveryChange() async throws {
        let all = try await changes(oldText, newText)
        for change in all {
            XCTAssertTrue(ChangeFilter.matches(change, query: ""))
            XCTAssertTrue(ChangeFilter.matches(change, query: "   \n\t "))
        }
    }

    func testMatchesIgnoreCase() async throws {
        let all = try await changes("The cap is set.", "The liability cap is set.")
        let inserted = try XCTUnwrap(all.first { $0.insertedText.contains("liability") })
        XCTAssertTrue(ChangeFilter.matches(inserted, query: "LIABILITY"))
        XCTAssertTrue(ChangeFilter.matches(inserted, query: "Liability"))
    }

    func testMatchesIgnoreDiacritics() async throws {
        let all = try await changes("Send the file.", "Send your résumé today.")
        let inserted = try XCTUnwrap(all.first { $0.insertedText.contains("résumé") })
        XCTAssertTrue(ChangeFilter.matches(inserted, query: "resume"))
        XCTAssertTrue(ChangeFilter.matches(inserted, query: "RÉSUMÉ"))
    }

    func testMatchesTrimSurroundingWhitespace() async throws {
        let all = try await mixedModel().result?.changes ?? []
        let replacement = try XCTUnwrap(all.first { $0.insertedText.contains("twelve") })
        XCTAssertTrue(ChangeFilter.matches(replacement, query: "  twelve \n"))
    }

    func testMatchesDeletedInsertedAndMovedText() async throws {
        let model = try await mixedModel()
        let all = try XCTUnwrap(model.result).changes
        let deletion = try XCTUnwrap(all.first { $0.deletedText.contains("entirely") })
        XCTAssertTrue(ChangeFilter.matches(deletion, query: "entirely"))
        let insertion = try XCTUnwrap(all.first { $0.insertedText.contains("closing paragraph") })
        XCTAssertTrue(ChangeFilter.matches(insertion, query: "closing paragraph"))

        let moved = try await comparedModel(movedOriginal, movedRevised)
        let move = try XCTUnwrap(moved.result?.changes.first { $0.kind == .move })
        XCTAssertTrue(move.movedText.contains("delivery schedule"))
        XCTAssertTrue(ChangeFilter.matches(move, query: "DELIVERY schedule"))
    }

    func testNonMatchingQueryReturnsFalse() async throws {
        let all = try await mixedModel().result?.changes ?? []
        XCTAssertFalse(all.isEmpty)
        for change in all {
            XCTAssertFalse(ChangeFilter.matches(change, query: "zebra"), "change \(change.id)")
        }
    }

    // MARK: - Combining with the kind filter

    func testApplyCombinesKindFilterAndQueryInOrderWithOriginalIDs() async throws {
        let model = try await mixedModel()
        let all = try XCTUnwrap(model.result).changes
        XCTAssertEqual(ChangeFilter.all.apply(to: all, query: ""), all)
        XCTAssertEqual(ChangeFilter.all.apply(to: all, query: "zzz"), [])

        for filter in ChangeFilter.allCases {
            for query in ["e", "entirely", "twelve", "zzz"] {
                let shown = filter.apply(to: all, query: query)
                let expected = all.filter { filter.includes($0.kind) && ChangeFilter.matches($0, query: query) }
                XCTAssertEqual(shown, expected, "\(filter) / \(query)")
                XCTAssertEqual(shown.map(\.id), shown.map(\.id).sorted(), "reading order kept for \(filter) / \(query)")
            }
        }

        let deletion = try XCTUnwrap(all.first { $0.deletedText.contains("entirely") })
        XCTAssertEqual(ChangeFilter.deletion.apply(to: all, query: "entirely"), [deletion])
        XCTAssertTrue(ChangeFilter.insertion.apply(to: all, query: "entirely").isEmpty,
                      "the kind filter still applies when the text matches")
    }

    // MARK: - Position under a query

    func testPositionWithQueryCountsOverNarrowedList() async throws {
        let model = try await mixedModel()
        let result = try XCTUnwrap(model.result)
        let deletion = try XCTUnwrap(result.changes.first { $0.deletedText.contains("entirely") })
        XCTAssertEqual(ChangeNavigation.position(selected: deletion.id, in: result, filter: .all, query: "entirely"),
                       "Change \(deletion.id) · 1 of 1 shown")
    }

    func testPositionWithQueryIsNilWhenSelectionIsHiddenOrMissing() async throws {
        let model = try await mixedModel()
        let result = try XCTUnwrap(model.result)
        let replacement = try XCTUnwrap(result.changes.first { $0.insertedText.contains("twelve") })
        XCTAssertNil(ChangeNavigation.position(selected: replacement.id, in: result, filter: .all, query: "entirely"))
        XCTAssertNil(ChangeNavigation.position(selected: nil, in: result, filter: .all, query: "entirely"))
        XCTAssertNil(ChangeNavigation.position(selected: 999, in: result, filter: .all, query: "entirely"))
    }

    func testBlankQueryKeepsUnfilteredWording() async throws {
        let model = try await mixedModel()
        let result = try XCTUnwrap(model.result)
        model.step(1)
        XCTAssertEqual(ChangeNavigation.position(selected: model.selected, in: result, filter: .all, query: "  "),
                       ChangeNavigation.position(selected: model.selected, in: result))
    }

    // MARK: - CompareModel

    func testSearchClearsSelectionThatIsNoLongerVisible() async throws {
        let model = try await mixedModel()
        let all = try XCTUnwrap(model.result).changes
        let deletion = try XCTUnwrap(all.first { $0.deletedText.contains("entirely") })
        let replacement = try XCTUnwrap(all.first { $0.insertedText.contains("twelve") })

        model.selected = deletion.id
        model.searchText = "twelve"
        XCTAssertNil(model.selected, "a change hidden by the search is deselected")

        model.selected = replacement.id
        model.searchText = "twelve"
        XCTAssertEqual(model.selected, replacement.id, "a visible selection survives the search")
        model.searchText = ""
        XCTAssertEqual(model.selected, replacement.id)
    }

    func testStepWalksOnlyChangesThatMatchTheSearch() async throws {
        let model = try await mixedModel()
        let all = try XCTUnwrap(model.result).changes
        let deletion = try XCTUnwrap(all.first { $0.deletedText.contains("entirely") })
        model.searchText = "entirely"
        XCTAssertEqual(model.visibleChanges.map(\.id), [deletion.id])

        model.step(1)
        XCTAssertEqual(model.selected, deletion.id, "first Next lands on the only match")
        model.step(1)
        XCTAssertEqual(model.selected, deletion.id, "Next cannot leave the matches")
        model.step(-1)
        XCTAssertEqual(model.selected, deletion.id, "Previous cannot leave the matches")

        model.searchText = ""
        model.selected = nil
        model.step(1)
        XCTAssertEqual(model.selected, all.first?.id, "clearing the search steps through every change again")
    }

    func testCompareAndInvalidateResetSearchText() async throws {
        let model = try await mixedModel()
        model.searchText = "entirely"
        model.swap()
        XCTAssertEqual(model.searchText, "", "swap resets the search")

        model.searchText = "twelve"
        model.foldQuotes = false
        XCTAssertEqual(model.searchText, "", "changing an option resets the search")

        model.compare()
        await waitUntilIdle(model)
        model.searchText = "entirely"
        model.compare()
        XCTAssertEqual(model.searchText, "", "comparing again resets the search")
        await waitUntilIdle(model)
    }

    func testSelectedChangeFollowsSelection() async throws {
        let model = try await mixedModel()
        let change = try XCTUnwrap(model.result?.changes.last)
        XCTAssertNil(model.selectedChange)
        model.selected = change.id
        XCTAssertEqual(model.selectedChange, change)
        model.selected = 999
        XCTAssertNil(model.selectedChange)
    }

    // MARK: - Copy one change

    func testSingleChangeTextIsItsBlockInTheFullList() async throws {
        let model = try await mixedModel()
        let result = try XCTUnwrap(model.result)
        let full = ChangeListText.text(for: result)
        for change in result.changes {
            let block = ChangeListText.text(for: change)
            XCTAssertTrue(block.hasPrefix("[\(change.id)] "), "change \(change.id)")
            XCTAssertFalse(block.contains("\n\n"), "a block is a single paragraph")
            XCTAssertTrue(full.contains(block + "\n\n"), "change \(change.id) is byte-identical in the full list")
        }
    }

    func testCopyChangeWritesOnlyThatBlockAndReplacesPreviousContents() async throws {
        let model = try await mixedModel()
        let result = try XCTUnwrap(model.result)
        let change = try XCTUnwrap(result.changes.first)
        let pasteboard = NSPasteboard(name: .init("redline-test-\(UUID())"))
        defer { pasteboard.releaseGlobally() }

        ChangeListText.copy(result, to: pasteboard)
        ChangeListText.copy(change: change, to: pasteboard)
        let copied = try XCTUnwrap(pasteboard.string(forType: .string))
        XCTAssertEqual(copied, ChangeListText.text(for: change))
        XCTAssertFalse(copied.contains("Redline:"), "the header of the full list is not copied")
    }
}
