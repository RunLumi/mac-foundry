import XCTest
import SwiftUI
import AppKit
import UniformTypeIdentifiers
@testable import FoundryUI

@MainActor final class ViewTests: XCTestCase {
    /// Hosts a view at a fixed width and returns its laid-out content size.
    private func fittingSize<V: View>(_ view: V, width: CGFloat = 400) -> CGSize {
        let host = NSHostingView(rootView: view.frame(width: width))
        host.frame = NSRect(x: 0, y: 0, width: width, height: 600)
        host.layoutSubtreeIfNeeded()
        return host.fittingSize
    }

    // MARK: Spacing and identity

    func testSpacingRhythmIsFourPointGrid() {
        let steps = [FoundrySpace.tight, FoundrySpace.related, FoundrySpace.group, FoundrySpace.section, FoundrySpace.workspace, FoundrySpace.major]
        XCTAssertEqual(steps, [4, 8, 12, 16, 24, 32])
        for step in steps { XCTAssertEqual(step.truncatingRemainder(dividingBy: 4), 0) }
    }

    func testIdentityKeepsSymbolAndNeutralFallback() {
        let identity = FoundryIdentity(symbol: "star", red: 0.1, green: 0.2, blue: 0.3)
        XCTAssertEqual(identity.symbol, "star")
        XCTAssertEqual(FoundryIdentity.neutral.symbol, "square.dashed")
        var values = EnvironmentValues()
        XCTAssertEqual(values.foundryIdentity.symbol, "square.dashed", "default identity is the neutral one")
        values.foundryIdentity = identity
        XCTAssertEqual(values.foundryIdentity.symbol, "star")
    }

    func testIdentityMarkScalesWithSize() {
        let small = fittingSize(IdentityMark(size: 20), width: 100)
        let large = fittingSize(IdentityMark(), width: 100)
        XCTAssertEqual(small.height, 20, accuracy: 0.5)
        XCTAssertEqual(large.height, 32, accuracy: 0.5)
    }

    func testWorkspaceTitleSubtitleOnlyAddsHeightWhenNonEmpty() {
        let bare = fittingSize(WorkspaceTitle("Title"))
        let nilSubtitle = fittingSize(WorkspaceTitle("Title", subtitle: nil))
        let emptySubtitle = fittingSize(WorkspaceTitle("Title", subtitle: ""))
        let withSubtitle = fittingSize(WorkspaceTitle("Title", subtitle: "Context line").foundryIdentity(.neutral))
        XCTAssertEqual(bare.height, nilSubtitle.height, accuracy: 0.5)
        XCTAssertEqual(bare.height, emptySubtitle.height, accuracy: 0.5)
        XCTAssertGreaterThanOrEqual(withSubtitle.height, bare.height)
        XCTAssertGreaterThan(bare.height, 0)
    }

    func testWorkspaceModifierPadsAndFillsFromTopLeading() {
        let host = NSHostingView(rootView: Text("x").foundryWorkspace())
        host.frame = NSRect(x: 0, y: 0, width: 500, height: 300)
        host.layoutSubtreeIfNeeded()
        XCTAssertEqual(host.frame.size.width, 500)
        XCTAssertGreaterThan(host.fittingSize.width, 2 * FoundrySpace.workspace)
    }

    // MARK: Empty states

    func testPlaceholderAndEmptyStateRenderWithAndWithoutOptionalParts() {
        var tapped = 0
        let placeholder = WorkspacePlaceholder(title: "Nothing", detail: "Add one", actionTitle: "Add") { tapped += 1 }
        XCTAssertGreaterThan(fittingSize(placeholder).height, 0)
        let withImage = WorkspacePlaceholder(title: "Nothing", detail: "Add one", actionTitle: "Add", systemImage: "plus") {}
        XCTAssertGreaterThan(fittingSize(withImage).height, 0)
        XCTAssertEqual(tapped, 0, "rendering must not fire the action")

        XCTAssertGreaterThan(fittingSize(WorkspaceEmptyState("Empty")).height, 0)
        XCTAssertGreaterThan(fittingSize(WorkspaceEmptyState("Empty", systemImage: "tray", detail: "Drop files")).height, 0)
        XCTAssertGreaterThan(fittingSize(WorkspaceEmptyState("Empty").foundryIdentity(.neutral)).height, 0)
    }

    func testProductNoticeRendersItsText() {
        XCTAssertGreaterThan(fittingSize(ProductNotice("Runs locally")).height, 0)
    }

    // MARK: UtilityJobStatus

    func testStatusTakesNoSpaceWhileIdle() {
        let job = UtilityJob<Int>()
        XCTAssertEqual(fittingSize(UtilityJobStatus(job)).height, 0, accuracy: 0.5)
    }

    func testStatusShowsForBusyFinishedAndErrorStates() async throws {
        let idle = UtilityJob<Int>()
        let idleHeight = fittingSize(UtilityJobStatus(idle)).height

        let busy = UtilityJob<Int>()
        busy.run("Working…") { try await Task.sleep(for: .seconds(60)); return 1 }
        XCTAssertGreaterThan(fittingSize(UtilityJobStatus(busy)).height, idleHeight)
        busy.cancel()
        for _ in 0..<2000 where busy.busy { try await Task.sleep(for: .milliseconds(5)) }

        let finished = UtilityJob<Int>()
        finished.run("x") { 1 }
        for _ in 0..<2000 where finished.busy { try await Task.sleep(for: .milliseconds(5)) }
        XCTAssertGreaterThan(fittingSize(UtilityJobStatus(finished)).height, idleHeight)

        let failed = UtilityJob<Int>()
        failed.run("x") { throw CocoaError(.fileWriteOutOfSpace) }
        for _ in 0..<2000 where failed.busy { try await Task.sleep(for: .milliseconds(5)) }
        XCTAssertNotNil(failed.error)
        let errorHeight = fittingSize(UtilityJobStatus(failed)).height
        XCTAssertGreaterThan(errorHeight, fittingSize(UtilityJobStatus(finished)).height - 1,
                             "an error adds its message line under the status")
    }

    // MARK: ExportDocument

    func testExportDocumentHoldsDataAndAcceptsAnyContentType() {
        let payload = Data([1, 2, 3])
        XCTAssertEqual(ExportDocument(data: payload).data, payload)
        XCTAssertEqual(ExportDocument.readableContentTypes, [.data])
    }

    // MARK: System pasteboard seam

    func testSystemPasteboardWriterRoundTripsOnAPrivateBoard() {
        let board = NSPasteboard(name: NSPasteboard.Name("foundry.test.\(UUID().uuidString)"))
        defer { board.releaseGlobally() }
        let writer = SystemPasteboardTextWriter(board: board)
        board.clearContents()
        XCTAssertNil(writer.plainText)
        let before = writer.changeCount
        let prepared = writer.prepareForStringWrite()
        XCTAssertGreaterThan(prepared, before)
        XCTAssertEqual(writer.changeCount, prepared)
        XCTAssertTrue(writer.setPlainText("hello"))
        XCTAssertEqual(writer.plainText, "hello")
        XCTAssertTrue(UtilityPicker.copy("replaced", to: writer))
        XCTAssertEqual(board.string(forType: .string), "replaced")
    }
}
