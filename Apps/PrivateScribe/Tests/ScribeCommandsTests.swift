import Foundation
import XCTest
@testable import PrivateScribe

final class ScribeCommandsTests: ScribeTestCase {
    /// Each menu command must match its workspace gate exactly.
    private func assertMenuMatchesGates(_ session: ScribeSession, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(session.isEnabled(.recordOrStop), session.recording || session.canStartRecording, file: file, line: line)
        XCTAssertEqual(session.isEnabled(.importAudio), session.canImportAudio, file: file, line: line)
        XCTAssertEqual(session.isEnabled(.transcribe), session.canTranscribeRecording, file: file, line: line)
        XCTAssertEqual(session.isEnabled(.cancelTranscription), session.transcribing, file: file, line: line)
        XCTAssertEqual(session.isEnabled(.draft), session.canDraft, file: file, line: line)
        XCTAssertEqual(session.isEnabled(.export), session.canExport, file: file, line: line)
        XCTAssertEqual(session.isEnabled(.deleteRecording), session.canDeleteRecording, file: file, line: line)
        XCTAssertEqual(session.isEnabled(.clearSession), !session.busy, file: file, line: line)
    }

    func testEveryCommandCaseIsCovered() {
        XCTAssertEqual(ScribeCommand.allCases.count, 8)
    }

    func testFreshSessionDisablesTheWorkCommands() {
        let session = makeSession()
        assertMenuMatchesGates(session)
        XCTAssertFalse(session.isEnabled(.export))
        XCTAssertFalse(session.isEnabled(.draft))
        XCTAssertFalse(session.isEnabled(.transcribe))
        XCTAssertFalse(session.isEnabled(.importAudio))
        XCTAssertFalse(session.isEnabled(.recordOrStop))
    }

    func testConsentOnlyEnablesRecordingAndImportButNotDrafting() {
        let session = makeConsentedSession()
        assertMenuMatchesGates(session)
        XCTAssertTrue(session.isEnabled(.recordOrStop))
        XCTAssertTrue(session.isEnabled(.importAudio))
        XCTAssertFalse(session.isEnabled(.draft))
        XCTAssertFalse(session.isEnabled(.export))
    }

    func testWhileRecordingStopIsEnabledAndClearIsNot() async {
        let session = makeConsentedSession()
        await session.beginRecording()
        XCTAssertTrue(session.recording)

        assertMenuMatchesGates(session)
        XCTAssertTrue(session.isEnabled(.recordOrStop))
        XCTAssertFalse(session.isEnabled(.clearSession))
        XCTAssertFalse(session.isEnabled(.importAudio))
        XCTAssertFalse(session.isEnabled(.deleteRecording))
    }

    func testRecoveredRecordingWithConsentCanBeTranscribedAndDeleted() throws {
        try writePending()
        let session = makeConsentedSession()
        assertMenuMatchesGates(session)
        XCTAssertTrue(session.isEnabled(.transcribe))
        XCTAssertTrue(session.isEnabled(.deleteRecording))
        XCTAssertFalse(session.isEnabled(.recordOrStop), "A recovered recording blocks a new one.")
    }

    func testReviewedFilledNoteEnablesExportAndMatchesGates() {
        let session = makeConsentedSession()
        session.transcript = "Patient reports mild headache."
        session.transcriptChecked = true
        session.note = "S: headache\nO: not documented"
        session.reviewed = true

        assertMenuMatchesGates(session)
        XCTAssertTrue(session.isEnabled(.export))
        XCTAssertTrue(session.isEnabled(.draft))
    }

    func testTemplateNoteKeepsExportDisabled() {
        let session = makeConsentedSession()
        session.transcript = "Patient reports mild headache."
        session.transcriptChecked = true
        session.note = ScribeDrafting.manualTemplate(sections: ScribeDrafting.sections(for: "DAP"))
        session.reviewed = true

        assertMenuMatchesGates(session)
        XCTAssertFalse(session.isEnabled(.export))
    }
}
