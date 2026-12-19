import XCTest
import FoundryCompare
@testable import Redline

/// Go to Change (⌘L) selects a change by its number, revealing it first when a filter or search hides it.
@MainActor
final class GoToChangeTests: RedlineTestCase {
    /// Same synthetic pair as FindAndCopyChangeTests: an insertion, a deletion and replacements.
    private let oldText = "Alpha beta gamma.\n\nThe fee is ten.\n\nKeep the header here.\n\nDelete this sentence entirely now.\n\nMoved paragraph stays here."
    private let newText = "Alpha beta delta.\n\nThe fee is twelve.\n\nKeep the header here.\n\nMoved paragraph stays here.\n\nA brand new closing paragraph."

    private func mixedModel() async throws -> CompareModel {
        let model = try await comparedModel(oldText, newText)
        let kinds = Set(try XCTUnwrap(model.result).changes.map(\.kind))
        XCTAssertTrue(kinds.isSuperset(of: [.insertion, .deletion, .replacement]),
                      "fixture must produce the kinds these tests rely on")
        return model
    }

    private func change(_ model: CompareModel, _ kind: ChangeKind) throws -> Change {
        try XCTUnwrap(model.result?.changes.first { $0.kind == kind })
    }

    // MARK: - Selecting by number

    func testValidNumberSelectsChange() async throws {
        let model = try await mixedModel()
        let target = try XCTUnwrap(model.result?.changes.last)
        XCTAssertTrue(model.goToChange("\(target.id)"))
        XCTAssertEqual(model.selected, target.id)
        XCTAssertNil(model.goToMessage)
    }

    func testWhitespacePaddedNumberIsAccepted() async throws {
        let model = try await mixedModel()
        XCTAssertTrue(model.goToChange("  2 \n"))
        XCTAssertEqual(model.selected, 2)
    }

    func testChangeHiddenByFilterResetsTheFilterAndSelects() async throws {
        let model = try await mixedModel()
        let insertion = try change(model, .insertion)
        model.filter = .deletion
        XCTAssertFalse(model.visibleChanges.contains { $0.id == insertion.id })

        XCTAssertTrue(model.goToChange("\(insertion.id)"))
        XCTAssertEqual(model.filter, .all)
        XCTAssertEqual(model.searchText, "")
        XCTAssertEqual(model.selected, insertion.id)
        XCTAssertNil(model.goToMessage)
    }

    func testChangeHiddenBySearchClearsTheSearchAndSelects() async throws {
        let model = try await mixedModel()
        let replacement = try XCTUnwrap(model.result?.changes.first { $0.insertedText.contains("twelve") })
        model.searchText = "entirely"
        XCTAssertFalse(model.visibleChanges.contains { $0.id == replacement.id })

        XCTAssertTrue(model.goToChange("\(replacement.id)"))
        XCTAssertEqual(model.searchText, "")
        XCTAssertEqual(model.filter, .all)
        XCTAssertEqual(model.selected, replacement.id)
    }

    // MARK: - Refusals

    func testRefusedInputsChangeNothingAndExplainTheRange() async throws {
        let model = try await mixedModel()
        let count = try XCTUnwrap(model.result).changes.count
        let deletion = try change(model, .deletion)
        model.filter = .deletion
        model.searchText = ""
        model.selected = deletion.id

        for input in ["0", "-1", "\(count + 1)", "abc", "", "1.5"] {
            XCTAssertFalse(model.goToChange(input), "input \"\(input)\"")
            XCTAssertEqual(model.goToMessage, "Enter a change number from 1 to \(count).", "input \"\(input)\"")
            XCTAssertEqual(model.selected, deletion.id, "input \"\(input)\" keeps the selection")
            XCTAssertEqual(model.filter, .deletion, "input \"\(input)\" keeps the filter")
            XCTAssertEqual(model.searchText, "", "input \"\(input)\" keeps the search")
        }
    }

    func testSuccessfulGoClearsThePreviousRefusal() async throws {
        let model = try await mixedModel()
        XCTAssertFalse(model.goToChange("abc"))
        XCTAssertNotNil(model.goToMessage)
        XCTAssertTrue(model.goToChange("1"))
        XCTAssertNil(model.goToMessage)
    }

    func testComparisonWithNoChangesRefusesWithItsOwnMessage() async throws {
        let model = try await comparedModel("Same text.", "Same text.")
        XCTAssertFalse(model.canGoToChange)
        XCTAssertFalse(model.goToChange("1"))
        XCTAssertEqual(model.goToMessage, "There are no changes to go to.")
        XCTAssertNil(model.selected)
    }

    func testNoResultRefusesWithNoChangesMessage() {
        let model = CompareModel()
        XCTAssertFalse(model.canGoToChange)
        XCTAssertFalse(model.goToChange("1"))
        XCTAssertEqual(model.goToMessage, "There are no changes to go to.")
    }

    // MARK: - Availability

    func testCanGoToChangeNeedsChangesAndIdleBench() async throws {
        let empty = CompareModel()
        XCTAssertFalse(empty.canGoToChange)

        let model = try await mixedModel()
        XCTAssertTrue(model.canGoToChange)

        model.export()
        XCTAssertTrue(model.isBusy)
        XCTAssertFalse(model.canGoToChange, "no jumping while a job is running")
        await waitUntilIdle(model)
        XCTAssertTrue(model.canGoToChange)
    }

    // MARK: - Reset

    func testChangingAnOptionClearsTheMessageAndTheSheet() async throws {
        let model = try await mixedModel()
        XCTAssertFalse(model.goToChange("abc"))
        model.goingToChange = true

        model.foldQuotes = false
        XCTAssertNil(model.goToMessage)
        XCTAssertFalse(model.goingToChange)
    }
}
