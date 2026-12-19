import AppKit
import SwiftUI
import XCTest
@testable import PrivateScribe

/// Lays out the real workspace in each designed state at the compact minimum size, so the view bodies
/// (recording timer, review strip, gated controls) evaluate without a crash. Visual correctness is a
/// separate XCUITest/screenshot check.
final class ScribeWorkspaceRenderTests: ScribeTestCase {
    private func render(_ session: ScribeSession, file: StaticString = #filePath, line: UInt = #line) {
        let host = NSHostingView(rootView: ScribeWorkspace(model: session, router: ScribeCommandRouter())
            .frame(width: 850, height: 560))
        host.frame = NSRect(x: 0, y: 0, width: 850, height: 560)
        host.layoutSubtreeIfNeeded()
        host.display()
        XCTAssertGreaterThan(host.fittingSize.width, 0, file: file, line: line)
    }

    func testFreshAndConsentedStatesRender() {
        render(makeSession())
        render(makeConsentedSession())
    }

    func testRecordingStateRendersTheElapsedTimer() async {
        let session = makeConsentedSession()
        await session.beginRecording()
        XCTAssertNotNil(session.recordingStartedAt)
        render(session)
    }

    func testTemplateAndReviewedDraftStatesRender() {
        let session = makeConsentedSession()
        session.transcript = "Synthetic session text."
        session.transcriptChecked = true
        session.note = ScribeDrafting.manualTemplate(sections: ScribeDrafting.sections(for: "SOAP"))
        render(session)
        session.note = "Subjective: not documented"
        session.reviewed = true
        render(session)
    }
}
