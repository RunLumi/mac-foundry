import XCTest
@testable import VoiceLocal

final class VoiceLocalPresentationTests: XCTestCase {
    private func state(consent: Bool = true, ready: Bool = true, busy: Bool = false,
                       canChoose: Bool = true, canClear: Bool = true, final: Bool = true,
                       reviewed: Bool = true, hasText: Bool = true, subtitle: Bool = true) -> TranscriptCommandState {
        TranscriptCommandState.make(consent: consent, ready: ready, busy: busy,
            canChooseAudio: canChoose, canClear: canClear, final: final, reviewed: reviewed,
            hasTranscript: hasText, subtitleAvailable: subtitle)
    }

    func testReadyReviewedTranscriptEnablesAllActions() {
        let s = state()
        XCTAssertTrue(s.canChooseAudio && s.canClear && s.canCopy && s.canSaveText && s.canSaveSRT)
    }

    func testConsentMissingDisablesAudioAndExportButNotClear() {
        let s = state(consent: false)
        XCTAssertFalse(s.canChooseAudio); XCTAssertFalse(s.canCopy); XCTAssertFalse(s.canSaveText)
        XCTAssertFalse(s.canSaveSRT); XCTAssertTrue(s.canClear)
    }

    func testUnreviewedOrBusyDisablesExports() {
        XCTAssertFalse(state(reviewed: false).canCopy)
        XCTAssertFalse(state(reviewed: false).canSaveText)
        XCTAssertFalse(state(busy: true).canChooseAudio)
        XCTAssertFalse(state(final: false).canSaveSRT)
        XCTAssertFalse(state(hasText: false).canCopy)
    }

    func testEditedTranscriptDisablesOnlySRT() {
        let s = state(subtitle: false)
        XCTAssertTrue(s.canCopy && s.canSaveText); XCTAssertFalse(s.canSaveSRT)
    }

    func testTextHelpersUseCountsAndPlaceholders() {
        XCTAssertEqual(VoiceLocalText.segments(completed: 2, total: 7), "2 / 7 segments")
        XCTAssertEqual(VoiceLocalText.statusMessage("Ready"), "Status message: Ready")
        XCTAssertEqual(VoiceLocalText.modelButton("Base"), "Model: Base")
    }
}
