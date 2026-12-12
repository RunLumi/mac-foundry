import AppKit
import XCTest
import FoundryCompare
@testable import Redline

@MainActor
final class ChangeTextTests: RedlineTestCase {
    private let oldText = "The fee is 10. Payment within thirty days."
    private let newText = "The fee is 12. Payment within forty-five days."
    private let longSentence = "The Supplier shall indemnify the Client against all third-party claims arising "
        + "from the Supplier's negligent acts or omissions in performing the Services under this agreement."

    /// The compared result for two synthetic texts.
    private func compared(_ old: String, _ new: String) async throws -> CompareResult {
        let model = try await comparedModel(old, new)
        return try XCTUnwrap(model.result)
    }

    func testListHeaderNamesFilesAndCounts() async throws {
        let result = try await compared(oldText, newText)
        let lines = ChangeListText.text(for: result).components(separatedBy: "\n")
        XCTAssertEqual(lines[0], "Redline: old.txt → new.txt")
        XCTAssertEqual(lines[1], result.summary.countsLabel)
        XCTAssertEqual(lines[2], "")
    }

    func testEachChangeHasNumberedBlockWithKindAndText() async throws {
        let result = try await compared(oldText, newText)
        XCTAssertFalse(result.changes.isEmpty)
        let text = ChangeListText.text(for: result)
        for change in result.changes {
            XCTAssertTrue(text.contains("[\(change.id)] \(change.kind.label)"), "change \(change.id)")
            if !change.deletedText.isEmpty {
                XCTAssertTrue(text.contains("  − \(change.deletedText)\n"), "deleted \(change.id)")
            }
            if !change.insertedText.isEmpty {
                XCTAssertTrue(text.contains("  + \(change.insertedText)\n"), "inserted \(change.id)")
            }
        }
        let markers = text.components(separatedBy: "\n").filter { $0.hasPrefix("[") }
        XCTAssertEqual(markers.count, result.changes.count)
    }

    func testLongInsertionIsNotClipped() async throws {
        let result = try await compared("Short clause.", "Short clause. \(longSentence)")
        XCTAssertTrue(result.changes.contains { $0.insertedText.contains("indemnify") })
        XCTAssertTrue(ChangeListText.text(for: result).contains("  + \(longSentence)"))
    }

    func testIdenticalDocumentsSayNoDifferences() async throws {
        let result = try await compared(oldText, oldText)
        let text = ChangeListText.text(for: result)
        XCTAssertTrue(text.contains("No differences were found in the compared text."))
        XCTAssertFalse(text.contains("[1]"))
    }

    func testListEndsWithScopeNote() async throws {
        let result = try await compared(oldText, newText)
        XCTAssertTrue(ChangeListText.text(for: result)
            .hasSuffix("Text comparison only; formatting, tables and images were not compared."))
    }

    func testCopyWritesListToPasteboard() async throws {
        let result = try await compared(oldText, newText)
        let pasteboard = NSPasteboard(name: .init("RedlineTests-\(UUID())"))
        defer { pasteboard.releaseGlobally() }
        ChangeListText.copy(result, to: pasteboard)
        XCTAssertEqual(pasteboard.string(forType: .string), ChangeListText.text(for: result))
    }

    func testPositionIsNilWithoutSelectionOrResult() async throws {
        let result = try await compared(oldText, newText)
        XCTAssertNil(ChangeNavigation.position(selected: nil, in: result))
        XCTAssertNil(ChangeNavigation.position(selected: 1, in: nil))
    }

    func testPositionFollowsStepping() async throws {
        let model = try await comparedModel(oldText, newText)
        let count = try XCTUnwrap(model.result?.changes.count)
        XCTAssertGreaterThan(count, 0)
        model.step(1)
        XCTAssertEqual(ChangeNavigation.position(selected: model.selected, in: model.result),
                       "Change 1 of \(count)")
    }

    func testPositionIsNilForUnknownID() async throws {
        let result = try await compared(oldText, newText)
        XCTAssertNil(ChangeNavigation.position(selected: 999, in: result))
    }

    func testAnnouncementNamesKindAndLocation() async throws {
        let result = try await compared(oldText, newText)
        let change = try XCTUnwrap(result.changes.first)
        let spoken = try XCTUnwrap(ChangeNavigation.announcement(for: change.id, in: result))
        XCTAssertTrue(spoken.contains(change.kind.label))
        XCTAssertTrue(spoken.contains(change.locationLabel))
        XCTAssertEqual(spoken,
                       "Change \(change.id) of \(result.changes.count), \(change.kind.label), \(change.locationLabel)")
        XCTAssertNil(ChangeNavigation.announcement(for: 999, in: result))
    }

    func testFinishedSentenceForChangesAndIdentical() async throws {
        let changed = try await compared(oldText, newText)
        XCTAssertEqual(ChangeNavigation.finished(changed), "Comparison finished. \(changed.summary.countsLabel)")
        let same = try await compared(oldText, oldText)
        XCTAssertEqual(ChangeNavigation.finished(same),
                       "Comparison finished. No differences were found in the compared text.")
    }

    func testAnnounceWithoutWindowDoesNotCrash() {
        ChangeNavigation.announce("Change 1 of 1, Insertion")
    }
}
