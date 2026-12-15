import Foundation
import SwiftUI
import XCTest
@testable import QuietWeb

final class RulePackTests: XCTestCase {
    private var appRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    func testPacksOwnDistinctStableExtensionIdentifiers() {
        XCTAssertEqual(RulePack.youtube.identifier, "com.runlumi.quietweb.blocker")
        XCTAssertEqual(RulePack.social.identifier, "com.runlumi.quietweb.socialblocker")
        XCTAssertEqual(Set(RulePack.allCases.map(\.identifier)).count, 2)
        XCTAssertEqual(RulePack.allCases.map(\.id), RulePack.allCases.map(\.identifier))
    }

    func testExtensionNamesMatchTheBundledExtensionPlistNames() throws {
        let plists = [
            (RulePack.youtube, "Blocker/Info.plist"),
            (RulePack.social, "SocialBlocker/Info.plist"),
        ]
        for (pack, path) in plists {
            let data = try Data(contentsOf: appRoot.appendingPathComponent(path))
            let object = try PropertyListSerialization.propertyList(from: data, format: nil)
            let info = try XCTUnwrap(object as? [String: Any])
            XCTAssertEqual(info["CFBundleDisplayName"] as? String, pack.extensionName)
        }
    }

    func testInstructionsNameTheSelectedExtension() {
        for pack in RulePack.allCases {
            XCTAssertTrue(pack.instructions.contains(pack.extensionName))
            XCTAssertFalse(pack.title.isEmpty)
        }
    }

    func testEachPackListsThreeTargetsWithDistinctIDsAndSymbols() {
        for pack in RulePack.allCases {
            XCTAssertEqual(pack.targets.count, 3)
            XCTAssertEqual(Set(pack.targets.map(\.id)).count, 3)
            XCTAssertTrue(pack.targets.allSatisfy { !$0.title.isEmpty && !$0.systemImage.isEmpty })
        }
        XCTAssertEqual(RulePack.youtube.targets.map(\.id), ["home", "shorts", "related"])
        XCTAssertEqual(RulePack.social.targets.map(\.id), ["instagram", "x", "reddit"])
    }

    func testShortcutsUseOneAndTwo() {
        XCTAssertEqual(RulePack.youtube.shortcut, "1")
        XCTAssertEqual(RulePack.social.shortcut, "2")
    }

    func testReportMapsSafariStateToSymbolAndWord() {
        XCTAssertEqual(ExtensionReport(isEnabled: true), .enabled)
        XCTAssertEqual(ExtensionReport(isEnabled: false), .notEnabled)
        XCTAssertEqual(ExtensionReport(isEnabled: nil), .unknown)
        XCTAssertEqual(ExtensionReport.enabled.systemImage, "checkmark.circle")
        XCTAssertEqual(ExtensionReport.notEnabled.systemImage, "minus.circle")
        XCTAssertEqual(ExtensionReport.unknown.systemImage, "questionmark.circle")
        XCTAssertFalse(ExtensionReport.enabled.title.isEmpty)
        XCTAssertNotEqual(ExtensionReport.enabled.title, ExtensionReport.notEnabled.title)
    }
}
