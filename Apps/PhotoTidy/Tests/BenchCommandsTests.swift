import Foundation
import XCTest
@testable import PhotoTidy

final class BenchCommandsTests: XCTestCase {
    func testBenchOrderAndShortcutNumbers() {
        XCTAssertEqual(Bench.allCases, [.exact, .similar])
        XCTAssertEqual(Bench.allCases.map(\.id), ["exact", "similar"])
        XCTAssertEqual(Bench.allCases.map(\.shortcutNumber), [1, 2])
    }

    func testBenchTitles() {
        XCTAssertEqual(String(localized: Bench.exact.title), "Exact Duplicates")
        XCTAssertEqual(String(localized: Bench.similar.title), "Similar Photos")
    }

    func testRescanTargetIsNilBeforeAnyScan() {
        XCTAssertNil(RescanTarget.target(lastFolder: nil, busy: false))
    }

    func testRescanTargetIsNilWhileBusy() {
        let folder = URL(fileURLWithPath: "/tmp/phototidy-rescan-busy", isDirectory: true)
        XCTAssertNil(RescanTarget.target(lastFolder: folder, busy: true))
        XCTAssertNil(RescanTarget.target(lastFolder: nil, busy: true))
    }

    func testRescanTargetKeepsLastFolderWhenIdle() {
        let folder = URL(fileURLWithPath: "/tmp/phototidy-rescan-idle", isDirectory: true)
        XCTAssertEqual(RescanTarget.target(lastFolder: folder, busy: false), RescanTarget(folder: folder))
        XCTAssertEqual(RescanTarget.target(lastFolder: folder, busy: false)?.folder, folder)
    }
}
