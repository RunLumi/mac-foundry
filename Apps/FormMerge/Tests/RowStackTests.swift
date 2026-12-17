import AppKit
import SwiftUI
import XCTest
import FoundryMerge
@testable import FormMerge

/// The proof row's copy, the file-name token insert and the filtered row stack, on a real loaded job.
@MainActor
final class RowStackTests: XCTestCase {
    nonisolated(unsafe) private var directory: URL!

    override func setUpWithError() throws { directory = try Fixtures.directory() }
    override func tearDownWithError() throws { try? FileManager.default.removeItem(at: directory) }

    func testCopyRowTextNamesTheRowItsValuesAndItsProblems() async throws {
        let model = try await loadedModel(in: directory)
        XCTAssertTrue(model.canCopyRow)
        XCTAssertEqual(model.copyRowText(), "Row 1\nfirst_name: Ada\nAmount: 120\nmember: yes")

        model.showRow(3)
        await waitUntil("issues") { !model.previewIssues.isEmpty }
        let text = try XCTUnwrap(model.copyRowText())
        XCTAssertTrue(text.hasPrefix("Row 3\nfirst_name: Grace\nAmount: 12345678\nmember: yes\n\nProblems:\n- Amount: "), text)
    }

    func testCopyRowWritesOnlyToTheGivenPasteboard() async throws {
        let model = try await loadedModel(in: directory)
        let pasteboard = NSPasteboard(name: NSPasteboard.Name("formmerge-tests-" + UUID().uuidString))
        defer { pasteboard.releaseGlobally() }
        model.copyRowToPasteboard(pasteboard)
        XCTAssertEqual(pasteboard.string(forType: .string), model.copyRowText())

        let empty = WorkspaceModel()
        let untouched = NSPasteboard(name: NSPasteboard.Name("formmerge-tests-" + UUID().uuidString))
        defer { untouched.releaseGlobally() }
        untouched.clearContents()
        untouched.setString("keep", forType: .string)
        empty.copyRowToPasteboard(untouched)
        XCTAssertEqual(untouched.string(forType: .string), "keep", "no row: the pasteboard is left alone")
    }

    func testInsertIntoNamePatternAppendsTokensThatTheEngineReads() async throws {
        let model = try await loadedModel(in: directory)
        model.settings.namePattern = ""
        model.insertIntoNamePattern(NamePatternTokens.token(for: "first_name"))
        model.insertIntoNamePattern(NamePatternTokens.rowToken)
        XCTAssertEqual(model.settings.namePattern, "{first_name} - {row}")
        XCTAssertEqual(model.plan?.previewFileNames(1), ["Ada - 1.pdf"])
    }

    func testRowStackRendersFilteredAndNoMatchStates() async throws {
        let model = try await loadedModel(in: directory)
        model.setIncluded(false, row: 2)
        let states: [(String, RowScope)] = [("", .all), ("grace", .all), ("2", .excluded), ("", .problems), ("zzz", .all)]
        for (query, scope) in states {
            let host = NSHostingView(rootView: RowsTray(model: model, query: query, scope: scope))
            host.frame = CGRect(x: 0, y: 0, width: 400, height: 500)
            let window = NSWindow(contentRect: host.frame, styleMask: [.titled], backing: .buffered, defer: false)
            window.contentView = host
            host.layoutSubtreeIfNeeded()
            try await Task.sleep(for: .milliseconds(100))
            host.layoutSubtreeIfNeeded()
            let rep = try XCTUnwrap(host.bitmapImageRepForCachingDisplay(in: host.bounds), "\(query) \(scope)")
            host.cacheDisplay(in: host.bounds, to: rep)
            window.contentView = nil
        }
        model.showRow(3, announce: true)
        let host = NSHostingView(rootView: RowsTray(model: model))
        host.frame = CGRect(x: 0, y: 0, width: 400, height: 500)
        host.layoutSubtreeIfNeeded()
        XCTAssertEqual(model.previewRow, 3)
    }
}
