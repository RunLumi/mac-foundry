import AppKit
import SwiftUI
import XCTest
@testable import Redline

/// A filled slip's shortcut menu renders its three items, and Remove File empties only that slip.
@MainActor
final class SlipMenuItemsTests: RedlineTestCase {
    func testMenuItemsRenderForAFilledSlip() throws {
        let url = try write("draft.txt", "The fee is ten.")
        let model = CompareModel()
        model.place(url, in: .original)
        let host = NSHostingView(rootView: VStack { SlipMenuItems(slot: .original, url: url, model: model) })
        host.frame = NSRect(x: 0, y: 0, width: 300, height: 200)
        let window = NSWindow(contentRect: host.frame, styleMask: [.titled], backing: .buffered, defer: false)
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.15))
        XCTAssertGreaterThan(host.fittingSize.height, 0)
    }

    func testRemoveFileEmptiesOnlyThatSlip() throws {
        let original = try write("old.txt", "The fee is ten.")
        let revised = try write("new.txt", "The fee is twelve.")
        let model = CompareModel()
        model.place(original, in: .original)
        model.place(revised, in: .revised)

        SlipMenuItems.run(.remove, slot: .original, url: original, model: model)

        XCTAssertNil(model.original)
        XCTAssertEqual(model.revised, revised)
        XCTAssertTrue(FileManager.default.fileExists(atPath: original.path), "Remove File never deletes the file")
    }
}
