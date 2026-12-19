import AppKit
import SwiftUI
import XCTest
import FoundryCompare
@testable import Redline

/// Renders the margin notes and slot bar in states the older render smoke tests did not reach:
/// the order warning, filled and empty slips, search with and without matches, a kind filter with
/// nothing to show, and a focus request. Synthetic files only.
@MainActor
final class NewStateRenderTests: RedlineTestCase {
    private let oldText = "Alpha beta gamma.\n\nThe fee is ten.\n\nKeep the header here.\n\nDelete this sentence entirely now.\n\nMoved paragraph stays here."
    private let newText = "Alpha beta delta.\n\nThe fee is twelve.\n\nKeep the header here.\n\nMoved paragraph stays here.\n\nA brand new closing paragraph."

    private func render<V: View>(_ view: V, width: CGFloat = 900, height: CGFloat = 600) -> NSHostingView<V> {
        let host = NSHostingView(rootView: view)
        host.frame = NSRect(x: 0, y: 0, width: width, height: height)
        let window = NSWindow(contentRect: host.frame, styleMask: [.titled], backing: .buffered, defer: false)
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.15))
        host.layoutSubtreeIfNeeded()
        return host
    }

    private func setModified(_ url: URL, _ date: Date) throws {
        try FileManager.default.setAttributes([.modificationDate: date], ofItemAtPath: url.path)
    }

    // MARK: Slot bar and slips

    func testOrderWarningAddsARowToTheSlotBar() throws {
        let older = try write("older.txt", "older text")
        let newer = try write("newer.txt", "newer text, a little longer")
        try setModified(older, Date(timeIntervalSince1970: 1_000_000))
        try setModified(newer, Date(timeIntervalSince1970: 2_000_000))

        let ordered = CompareModel()
        ordered.place(older, in: .original)
        ordered.place(newer, in: .revised)
        XCTAssertFalse(ordered.showsOrderWarning)

        let inverted = CompareModel()
        inverted.place(newer, in: .original)
        inverted.place(older, in: .revised)
        XCTAssertTrue(inverted.showsOrderWarning)

        let plainHeight = render(SlotBar(model: ordered), height: 200).fittingSize.height
        let warnedHeight = render(SlotBar(model: inverted), height: 200).fittingSize.height
        XCTAssertGreaterThan(warnedHeight, plainHeight, "the order warning row takes space")
    }

    func testFilledAndEmptySlipsRenderTheirCaption() throws {
        let file = try write("filled.txt", "Some synthetic text.")
        try setModified(file, Date(timeIntervalSince1970: 1_234_567))
        let model = CompareModel()
        model.place(file, in: .original)
        XCTAssertNotNil(model.info(for: .original)?.modified)

        let filled = render(SlotSlip(slot: .original, model: model), width: 420, height: 120)
        let empty = render(SlotSlip(slot: .revised, model: model), width: 420, height: 120)
        XCTAssertGreaterThan(filled.fittingSize.height, 0)
        XCTAssertGreaterThan(empty.fittingSize.height, 0)
        XCTAssertNil(model.url(for: .revised), "the revised slip renders its empty prompt")
    }

    // MARK: Margin notes

    func testMarginNotesRenderWithEmptySearch() async throws {
        let model = try await comparedModel(oldText, newText)
        let result = try XCTUnwrap(model.result)
        XCTAssertGreaterThanOrEqual(result.changes.count, 2)
        _ = render(MarginNotes(result: result, selected: .constant(nil), searchText: .constant("")),
                   width: 340, height: 500)
    }

    func testMarginNotesRenderMatchingSearchAndNarrowedCount() async throws {
        let model = try await comparedModel(oldText, newText)
        let result = try XCTUnwrap(model.result)
        XCTAssertEqual(ChangeFilter.all.apply(to: result.changes, query: "twelve").count, 1,
                       "exactly one change matches the query")
        _ = render(MarginNotes(result: result, selected: .constant(nil), searchText: .constant("twelve")),
                   width: 340, height: 500)
    }

    func testMarginNotesRenderNoSearchMatch() async throws {
        let model = try await comparedModel(oldText, newText)
        let result = try XCTUnwrap(model.result)
        XCTAssertTrue(ChangeFilter.all.apply(to: result.changes, query: "zzzz").isEmpty)
        _ = render(MarginNotes(result: result, selected: .constant(nil), searchText: .constant("zzzz")),
                   width: 340, height: 500)
    }

    func testMarginNotesRenderEmptyKindFilter() async throws {
        let model = try await comparedModel(oldText, newText)
        let result = try XCTUnwrap(model.result)
        XCTAssertFalse(result.changes.contains { $0.kind == .move }, "the fixture has no moves")
        XCTAssertTrue(ChangeFilter.move.apply(to: result.changes, query: "").isEmpty)
        _ = render(MarginNotes(result: result, selected: .constant(nil), filter: .constant(.move)),
                   width: 340, height: 500)
    }

    func testMarginNotesUpdateWhenFocusIsRequested() async throws {
        let model = try await comparedModel(oldText, newText)
        let result = try XCTUnwrap(model.result)
        let host = render(MarginNotes(result: result, selected: .constant(nil), focusRequest: 0),
                          width: 340, height: 500)
        host.rootView = MarginNotes(result: result, selected: .constant(nil), focusRequest: 1)
        host.layoutSubtreeIfNeeded()
        try await Task.sleep(for: .milliseconds(50))
        host.layoutSubtreeIfNeeded()
        XCTAssertGreaterThan(host.fittingSize.height, 0)
    }

    // MARK: Model action behind Find in Changes

    func testFindInChangesRequestCountsUp() {
        let model = CompareModel()
        XCTAssertEqual(model.searchFocusRequest, 0)
        model.searchFocusRequest += 1
        model.searchFocusRequest += 1
        XCTAssertEqual(model.searchFocusRequest, 2)
    }
}
