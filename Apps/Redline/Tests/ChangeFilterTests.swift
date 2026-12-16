import XCTest
import FoundryCompare
@testable import Redline

/// Filtering the margin notes to one kind of change; numbers and stepping stay consistent with the filter.
@MainActor
final class ChangeFilterTests: RedlineTestCase {
    /// The unchanged paragraph between the replacements and the deletion keeps the engine from merging them.
    private let oldText = "Alpha beta gamma.\n\nThe fee is ten.\n\nKeep the header here.\n\nDelete this sentence entirely now.\n\nMoved paragraph stays here."
    private let newText = "Alpha beta delta.\n\nThe fee is twelve.\n\nKeep the header here.\n\nMoved paragraph stays here.\n\nA brand new closing paragraph."

    /// A comparison with an insertion, a deletion and replacements, so every filter has something to hide.
    private func mixedModel() async throws -> CompareModel {
        let model = try await comparedModel(oldText, newText)
        let changes = try XCTUnwrap(model.result).changes
        let kinds = Set(changes.map(\.kind))
        XCTAssertTrue(kinds.isSuperset(of: [.insertion, .deletion, .replacement]),
                      "fixture must produce the kinds these tests rely on; got \(changes.map { "\($0.kind) [\($0.deletedText)] [\($0.insertedText)]" })")
        return model
    }

    func testApplyKeepsOrderAndChangeNumbers() async throws {
        let model = try await mixedModel()
        let changes = try XCTUnwrap(model.result?.changes)
        XCTAssertEqual(ChangeFilter.all.apply(to: changes), changes)
        for filter in ChangeFilter.allCases {
            let shown = filter.apply(to: changes)
            XCTAssertEqual(shown, changes.filter { filter.includes($0.kind) }, "\(filter)")
            XCTAssertEqual(shown.map(\.id), shown.map(\.id).sorted(), "reading order is kept for \(filter)")
            XCTAssertTrue(shown.allSatisfy { change in changes.contains { $0.id == change.id } })
        }
    }

    func testIncludesMatchesOnlyItsOwnKind() {
        for kind in ChangeKind.allCases {
            XCTAssertTrue(ChangeFilter.all.includes(kind))
        }
        let pairs: [(ChangeFilter, ChangeKind)] = [
            (.insertion, .insertion), (.deletion, .deletion), (.replacement, .replacement), (.move, .move),
        ]
        for (filter, kind) in pairs {
            for other in ChangeKind.allCases {
                XCTAssertEqual(filter.includes(other), other == kind, "\(filter) for \(other)")
            }
        }
    }

    func testVisibleChangesFollowTheFilter() async throws {
        let model = try await mixedModel()
        let changes = try XCTUnwrap(model.result?.changes)
        for filter in ChangeFilter.allCases {
            model.filter = filter
            XCTAssertEqual(model.visibleChanges, filter.apply(to: changes), "\(filter)")
        }
        model.filter = .deletion
        XCTAssertTrue(model.visibleChanges.allSatisfy { $0.kind == .deletion })
    }

    func testStepLandsOnlyOnVisibleChangesAndClamps() async throws {
        let model = try await mixedModel()
        model.filter = .deletion
        let visible = model.visibleChanges.map(\.id)
        XCTAssertFalse(visible.isEmpty)

        model.step(1)
        XCTAssertEqual(model.selected, visible.first, "first Next lands on the first visible change")
        for expected in visible.dropFirst() {
            model.step(1)
            XCTAssertEqual(model.selected, expected)
        }
        model.step(1)
        XCTAssertEqual(model.selected, visible.last, "cannot go past the last visible change")

        for expected in visible.dropLast().reversed() {
            model.step(-1)
            XCTAssertEqual(model.selected, expected)
        }
        model.step(-1)
        XCTAssertEqual(model.selected, visible.first, "cannot go before the first visible change")
    }

    func testFirstPreviousWithFilterLandsOnLastVisibleChange() async throws {
        let model = try await mixedModel()
        model.filter = .insertion
        model.step(-1)
        XCTAssertEqual(model.selected, model.visibleChanges.last?.id)
    }

    func testSwitchingToAFilterThatHidesTheSelectionClearsIt() async throws {
        let model = try await mixedModel()
        let changes = try XCTUnwrap(model.result?.changes)
        let insertion = try XCTUnwrap(changes.first { $0.kind == .insertion }).id
        let deletion = try XCTUnwrap(changes.first { $0.kind == .deletion }).id

        model.selected = insertion
        model.filter = .deletion
        XCTAssertNil(model.selected, "a hidden change is no longer selected")

        model.selected = deletion
        model.filter = .deletion
        XCTAssertEqual(model.selected, deletion, "a visible selection survives the same filter")

        model.filter = .all
        XCTAssertEqual(model.selected, deletion)
    }

    func testFilterResetsToAllAfterSwapFoldQuotesAndCompare() async throws {
        let model = try await mixedModel()

        model.filter = .insertion
        model.swap()
        XCTAssertEqual(model.filter, .all, "swap resets the filter")

        model.compare()
        await waitUntilIdle(model)
        model.filter = .replacement
        model.foldQuotes = false
        XCTAssertEqual(model.filter, .all, "changing an option resets the filter")

        model.compare()
        await waitUntilIdle(model)
        model.filter = .deletion
        model.compare()
        XCTAssertEqual(model.filter, .all, "comparing again resets the filter")
        await waitUntilIdle(model)
    }

    func testHasChangesIsFalseWhenFilterMatchesNothing() async throws {
        let model = try await comparedModel("The fee is ten.", "The fee is twelve.")
        XCTAssertTrue(model.hasChanges)
        model.filter = .move
        XCTAssertTrue(model.visibleChanges.isEmpty)
        XCTAssertFalse(model.hasChanges)
        XCTAssertEqual(model.result?.changes.isEmpty, false, "the changes still exist")
        model.filter = .all
        XCTAssertTrue(model.hasChanges)
    }

    func testPositionUnfilteredMatchesExistingWording() async throws {
        let model = try await mixedModel()
        let result = try XCTUnwrap(model.result)
        model.step(1)
        XCTAssertEqual(ChangeNavigation.position(selected: model.selected, in: result, filter: .all),
                       ChangeNavigation.position(selected: model.selected, in: result))
        XCTAssertEqual(ChangeNavigation.position(selected: model.selected, in: result, filter: .all), "Change 1 of \(result.changes.count)")
    }

    func testPositionUnderFilterCountsVisibleChanges() async throws {
        let model = try await mixedModel()
        let result = try XCTUnwrap(model.result)
        model.filter = .replacement
        let visible = model.visibleChanges
        XCTAssertGreaterThanOrEqual(visible.count, 2)

        XCTAssertNil(ChangeNavigation.position(selected: nil, in: result, filter: .replacement))
        model.step(1)
        XCTAssertEqual(ChangeNavigation.position(selected: model.selected, in: result, filter: .replacement),
                       "Change \(visible[0].id) · 1 of \(visible.count) shown")
        model.step(1)
        XCTAssertEqual(ChangeNavigation.position(selected: model.selected, in: result, filter: .replacement),
                       "Change \(visible[1].id) · 2 of \(visible.count) shown")
    }

    func testPositionIsNilForHiddenOrUnknownChanges() async throws {
        let model = try await mixedModel()
        let result = try XCTUnwrap(model.result)
        let insertion = try XCTUnwrap(result.changes.first { $0.kind == .insertion }).id
        XCTAssertNil(ChangeNavigation.position(selected: insertion, in: result, filter: .deletion))
        XCTAssertNil(ChangeNavigation.position(selected: 999, in: result, filter: .all))
        XCTAssertNil(ChangeNavigation.position(selected: 999, in: result, filter: .insertion))
        XCTAssertNil(ChangeNavigation.position(selected: 1, in: nil, filter: .insertion))
    }

    func testFilterTitlesSymbolsIDsAndEmptyMessages() {
        XCTAssertEqual(ChangeFilter.allCases.map(\.id), ["all", "insertion", "deletion", "replacement", "move"])
        XCTAssertEqual(ChangeFilter.allCases.map(\.title),
                       ["All Changes", "Insertions", "Deletions", "Replacements", "Moves"])
        XCTAssertEqual(ChangeFilter.allCases.map(\.systemImage),
                       ["list.bullet", "text.insert", "strikethrough", "arrow.left.arrow.right", "arrow.up.arrow.down"])
        XCTAssertEqual(ChangeFilter.allCases.map(\.emptyMessage), [
            "No changes",
            "No insertions in this comparison.",
            "No deletions in this comparison.",
            "No replacements in this comparison.",
            "No moved paragraphs in this comparison.",
        ])
    }
}
