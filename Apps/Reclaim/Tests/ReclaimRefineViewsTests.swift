import AppKit
import SwiftUI
import XCTest
@testable import Reclaim

/// Renders the folder summary and the age/folder filter row with synthetic values. Layout must produce a
/// real size; the visible strings come from the tested ReclaimText helpers.
@MainActor
final class ReclaimRefineViewsTests: XCTestCase {
    private let folders = [
        ReclaimFolderShare(name: "Photos", key: "Photos", bytes: 4_000_000),
        ReclaimFolderShare(name: "Docs", key: "Docs", bytes: 1_000_000),
        ReclaimFolderShare(name: "Top level", key: "", bytes: 10),
    ]

    private func fittingSize<V: View>(_ view: V) -> NSSize {
        let host = NSHostingView(rootView: VStack(alignment: .leading) { view }.frame(width: 640))
        host.frame = NSRect(x: 0, y: 0, width: 640, height: 200)
        host.layoutSubtreeIfNeeded()
        return host.fittingSize
    }

    func testLargestFoldersSummaryLaysOutItsFolders() {
        let size = fittingSize(LargestFoldersSummary(folders: folders) { _ in })
        XCTAssertGreaterThan(size.height, 30, "caption plus a row of folder links")
    }

    func testLargestFoldersSummaryWithNoFoldersShowsOnlyTheCaption() {
        let empty = fittingSize(LargestFoldersSummary(folders: []) { _ in })
        let full = fittingSize(LargestFoldersSummary(folders: folders) { _ in })
        XCTAssertLessThan(empty.height, full.height)
    }

    func testAgeFilterNoteAppearsOnlyWhenTheFilterIsOn() {
        let off = fittingSize(AgeAndFolderFilters(untouchedMonths: .constant(0), selectedFolder: nil) {})
        let on = fittingSize(AgeAndFolderFilters(untouchedMonths: .constant(12), selectedFolder: folders[0]) {})
        XCTAssertGreaterThan(on.height, off.height, "the hidden-files note adds a line")
    }
}
