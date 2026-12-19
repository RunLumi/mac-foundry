import AppKit
import SwiftUI
import XCTest
@testable import Redline

/// Renders the Go to Change sheet with and without a refusal message, and with no comparison. Synthetic files only.
@MainActor
final class GoToChangeSheetRenderTests: RedlineTestCase {
    private func height(_ model: CompareModel) -> CGFloat {
        let host = NSHostingView(rootView: GoToChangeSheet(model: model))
        host.frame = NSRect(x: 0, y: 0, width: 300, height: 220)
        let window = NSWindow(contentRect: host.frame, styleMask: [.titled], backing: .buffered, defer: false)
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.15))
        host.layoutSubtreeIfNeeded()
        return host.fittingSize.height
    }

    func testRefusalMessageAddsALine() async throws {
        let model = try await comparedModel("The fee is ten.", "The fee is twelve.")
        let plain = height(model)
        XCTAssertFalse(model.goToChange("99"))
        XCTAssertNotNil(model.goToMessage)
        XCTAssertGreaterThan(height(model), plain, "the refusal message takes space")
    }

    func testSheetWithoutAComparisonHidesTheRange() async throws {
        let empty = height(CompareModel())
        let model = try await comparedModel("The fee is ten.", "The fee is twelve.")
        XCTAssertGreaterThan(height(model), empty, "the 1–N range line appears only with changes")
    }
}
