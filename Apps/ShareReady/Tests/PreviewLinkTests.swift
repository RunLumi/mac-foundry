import XCTest
import AppKit
@testable import ShareReady

/// The preview uses SwiftUI's VideoPlayer, which subclasses AVKit's AVPlayerView. If AVKit is not
/// loaded in the app process, opening any video crashes (found in the App Review walkthrough).
final class PreviewLinkTests: XCTestCase {
    func testAVKitPlayerViewIsLoadedInTheApp() {
        XCTAssertNotNil(NSClassFromString("AVPlayerView"), "AVKit must be linked so the video preview can appear")
    }
}
