import SwiftUI
import XCTest
@testable import Redline

@MainActor
final class AppSceneTests: XCTestCase {
    func testSceneAndMenuCommandsBuildWithoutAFocusedModel() {
        // With no focused window the menu bodies must still build (items disable themselves).
        _ = RedlineApp().body
        _ = CompareCommands().body
    }
}
