import Foundation
import XCTest
@testable import PrivateScribe

final class ScribeDraftAndReviewGateTests: ScribeTestCase {
    private let soapTemplate = """
    Subjective:
    [Clinician to complete from transcript]

    Objective:
    [Clinician to complete from transcript]

    Assessment:
    [Clinician to complete from transcript]

    Plan:
    [Clinician to complete from transcript]
    """
    private let dapTemplate = """
    Data:
    [Clinician to complete from transcript]

    Assessment:
    [Clinician to complete from transcript]

    Plan:
    [Clinician to complete from transcript]
    """

    private func makeCheckedSession(transcript: String = "Patient reports mild headache.") -> ScribeSession {
        let session = makeConsentedSession()
        session.transcript = transcript
        session.transcriptChecked = true
        return session
    }

    // MARK: Drafting gates

    func testDraftNeverRunsWithoutConsentACheckedTranscriptAndRealText() async {
        let noConsent = makeCheckedSession(); noConsent.consent = false
        let unchecked = makeCheckedSession(); unchecked.transcriptChecked = false
        let blank = makeCheckedSession(transcript: "  \n\t ")
        let busy = makeCheckedSession(); busy.transcribing = true

        for session in [noConsent, unchecked, blank, busy] {
            session.note = "untouched"
            await session.draft()
            XCTAssertEqual(session.note, "untouched")
            XCTAssertFalse(session.drafting)
        }
        XCTAssertTrue(harness.draftRequests.isEmpty)
    }

    func testLocalDraftIsUsedAndStillRequiresHumanReview() async {
        harness.draftOutcome = .success("S: headache\nO: not documented")
        let session = makeCheckedSession()
        session.format = "SOAP"
        session.reviewed = true
        session.note = "previous"

        await session.draft()

        XCTAssertEqual(session.note, "S: headache\nO: not documented")
        XCTAssertEqual(session.status, "Local AI draft — review and correct before export.")
        XCTAssertFalse(session.reviewed, "A fresh draft always needs a fresh review.")
        XCTAssertFalse(session.drafting)
        XCTAssertNil(session.error)
        XCTAssertEqual(harness.draftRequests, [ScribeDraftRequest(
            format: "SOAP",
            sections: ["Subjective", "Objective", "Assessment", "Plan"],
            transcript: "Patient reports mild headache."
        )])
        XCTAssertFalse(session.canExport)
    }

    func testDAPFormatRequestsItsOwnSections() async {
        let session = makeCheckedSession()
        session.format = "DAP"

        await session.draft()

        XCTAssertEqual(harness.draftRequests.first?.sections, ["Data", "Assessment", "Plan"])
        XCTAssertEqual(harness.draftRequests.first?.format, "DAP")
    }

    func testUnavailableModelFallsBackToAnEmptyManualTemplate() async {
        harness.draftOutcome = .success(nil)
        let soap = makeCheckedSession()
        await soap.draft()
        XCTAssertEqual(soap.note, soapTemplate)
        XCTAssertEqual(soap.status, "Manual template — local AI unavailable or transcript exceeds preview limit.")
        XCTAssertNil(soap.error)
        XCTAssertFalse(soap.reviewed)

        let dap = makeCheckedSession()
        dap.format = "DAP"
        await dap.draft()
        XCTAssertEqual(dap.note, dapTemplate)
    }

    func testModelFailureReportsTheErrorAndProvidesTheManualTemplate() async {
        harness.draftOutcome = .failure(ScribeTestFailure(message: "model crashed"))
        let session = makeCheckedSession()

        await session.draft()

        XCTAssertEqual(session.error, "On-device drafting unavailable: model crashed. Manual template provided.")
        XCTAssertEqual(session.note, soapTemplate)
        XCTAssertEqual(session.status, "Manual template — local AI unavailable or transcript exceeds preview limit.")
        XCTAssertFalse(session.drafting)
    }

    func testTranscriptAtTheByteLimitIsDraftedAndOneByteOverIsNot() async {
        let atLimit = makeCheckedSession(transcript: String(repeating: "a", count: ScribeDrafting.transcriptByteLimit))
        await atLimit.draft()
        XCTAssertEqual(harness.draftRequests.count, 1)

        let overLimit = makeCheckedSession(transcript: String(repeating: "a", count: ScribeDrafting.transcriptByteLimit + 1))
        await overLimit.draft()
        XCTAssertEqual(harness.draftRequests.count, 1, "Long clinical transcripts must not be silently truncated by the model.")
        XCTAssertEqual(overLimit.note, soapTemplate)
        XCTAssertEqual(overLimit.status, "Manual template — local AI unavailable or transcript exceeds preview limit.")
    }

    func testTheLimitCountsUTF8BytesNotCharacters() async {
        let multibyte = String(repeating: "é", count: 4501)
        XCTAssertLessThan(multibyte.count, ScribeDrafting.transcriptByteLimit)
        XCTAssertGreaterThan(multibyte.utf8.count, ScribeDrafting.transcriptByteLimit)
        let session = makeCheckedSession(transcript: multibyte)

        await session.draft()

        XCTAssertTrue(harness.draftRequests.isEmpty)
        XCTAssertEqual(session.note, soapTemplate)
    }

    func testSessionIsBusyAndNothingIsExportableWhileDrafting() async {
        let session = makeCheckedSession()
        session.reviewed = true
        session.note = "old reviewed note"
        var observed: (drafting: Bool, busy: Bool, canExport: Bool, note: String, reviewed: Bool)?
        harness.onDraft = {
            observed = (session.drafting, session.busy, session.canExport, session.note, session.reviewed)
        }

        await session.draft()

        let during = try? XCTUnwrap(observed)
        XCTAssertEqual(during?.drafting, true)
        XCTAssertEqual(during?.busy, true)
        XCTAssertEqual(during?.canExport, false)
        XCTAssertEqual(during?.note, "", "The previous note is cleared before drafting starts.")
        XCTAssertEqual(during?.reviewed, false)
        XCTAssertFalse(session.drafting)
    }

    func testDraftingHelpersUseTheExactTemplates() {
        XCTAssertEqual(ScribeDrafting.sections(for: "SOAP"), ["Subjective", "Objective", "Assessment", "Plan"])
        XCTAssertEqual(ScribeDrafting.sections(for: "DAP"), ["Data", "Assessment", "Plan"])
        XCTAssertEqual(ScribeDrafting.sections(for: "anything else"), ["Data", "Assessment", "Plan"])
        XCTAssertEqual(ScribeDrafting.manualTemplate(sections: ["A", "B"]),
                       "A:\n[Clinician to complete from transcript]\n\nB:\n[Clinician to complete from transcript]")
        XCTAssertEqual(ScribeDrafting.manualTemplate(sections: []), "")
    }

    // MARK: Control gates

    func testEveryControlGateFollowsConsentBusyAndReviewState() throws {
        try writePending()
        let session = makeSession()
        // Recovered audio, no consent.
        XCTAssertFalse(session.canStartRecording)
        XCTAssertFalse(session.canImportAudio)
        XCTAssertFalse(session.canTranscribeRecording)
        XCTAssertTrue(session.canDeleteRecording)
        XCTAssertTrue(session.canChooseDeleteAfterExport)
        XCTAssertFalse(session.canConfirmTranscript)
        XCTAssertFalse(session.canDraft)
        XCTAssertFalse(session.canConfirmReview)
        XCTAssertFalse(session.canExport)

        session.consent = true
        XCTAssertTrue(session.canImportAudio)
        XCTAssertTrue(session.canTranscribeRecording)
        XCTAssertFalse(session.canStartRecording, "A recording is already held.")

        session.transcript = "text"
        XCTAssertTrue(session.canConfirmTranscript)
        XCTAssertFalse(session.canDraft, "Drafting needs the transcript check.")
        session.transcriptChecked = true
        XCTAssertTrue(session.canDraft)

        session.note = "note"
        XCTAssertTrue(session.canConfirmReview)
        XCTAssertFalse(session.canExport, "Export needs the review check.")
        session.reviewed = true
        XCTAssertTrue(session.canExport)

        session.recording = true
        for gate in [session.canImportAudio, session.canTranscribeRecording, session.canDeleteRecording,
                     session.canChooseDeleteAfterExport, session.canConfirmTranscript, session.canDraft,
                     session.canConfirmReview, session.canExport, session.canStartRecording] {
            XCTAssertFalse(gate, "Nothing may proceed while busy.")
        }
    }

    func testStartRecordingGateIsOpenOnlyWithConsentAndFreeStorage() {
        let session = makeSession()
        XCTAssertFalse(session.canStartRecording)
        session.consent = true
        XCTAssertTrue(session.canStartRecording)
    }

    func testEditingTheTranscriptRevokesCheckReviewAndDraft() {
        let session = makeCheckedSession()
        session.note = "draft"
        session.reviewed = true
        XCTAssertTrue(session.canExport)

        session.transcriptDidChange()

        XCTAssertFalse(session.transcriptChecked)
        XCTAssertFalse(session.reviewed)
        XCTAssertTrue(session.note.isEmpty)
        XCTAssertFalse(session.canExport)
    }

    func testChangingFormatDiscardsTheDraftAndReview() {
        let session = makeCheckedSession()
        session.note = "draft"
        session.reviewed = true

        session.formatDidChange()

        XCTAssertTrue(session.note.isEmpty)
        XCTAssertFalse(session.reviewed)
        XCTAssertTrue(session.transcriptChecked, "The transcript itself is unchanged.")
    }

    func testEditingTheNoteRevokesReview() {
        let session = makeCheckedSession()
        session.note = "draft"
        session.reviewed = true

        session.noteDidChange()

        XCTAssertFalse(session.reviewed)
        XCTAssertEqual(session.note, "draft")
        XCTAssertFalse(session.canExport)
    }

    // MARK: Export

    func testExportIsRefusedUntilEveryGateIsSatisfied() {
        func session(consent: Bool, checked: Bool, reviewed: Bool, note: String, busy: Bool) -> ScribeSession {
            let value = makeSession()
            value.consent = consent; value.transcript = "text"; value.transcriptChecked = checked
            value.reviewed = reviewed; value.note = note; value.drafting = busy
            return value
        }
        XCTAssertNil(session(consent: false, checked: true, reviewed: true, note: "n", busy: false).prepareExport())
        XCTAssertNil(session(consent: true, checked: false, reviewed: true, note: "n", busy: false).prepareExport())
        XCTAssertNil(session(consent: true, checked: true, reviewed: false, note: "n", busy: false).prepareExport())
        XCTAssertNil(session(consent: true, checked: true, reviewed: true, note: "", busy: false).prepareExport())
        XCTAssertNil(session(consent: true, checked: true, reviewed: true, note: "n", busy: true).prepareExport())
    }

    func testReviewedNoteExportsItsExactUTF8AndHonoursTheDeleteChoice() throws {
        let session = makeCheckedSession()
        session.note = "S: café — headache"
        session.reviewed = true

        let keep = try XCTUnwrap(session.prepareExport())
        XCTAssertEqual(keep.data, Data("S: café — headache".utf8))
        XCTAssertFalse(keep.deleteRecordingAfterExport)

        session.deleteAfterExport = true
        XCTAssertTrue(try XCTUnwrap(session.prepareExport()).deleteRecordingAfterExport)
    }

    func testSuccessfulExportDeletesTheAppRecordingOnlyWhenAsked() throws {
        try writePending()
        let session = makeSession()
        session.exportFinished(.success(directory), deleteRecordingAfterExport: false)
        XCTAssertTrue(FileManager.default.fileExists(atPath: pendingFile.path))
        XCTAssertTrue(session.hasRecording)

        session.exportFinished(.success(directory), deleteRecordingAfterExport: true)
        XCTAssertFalse(FileManager.default.fileExists(atPath: pendingFile.path))
        XCTAssertFalse(session.hasRecording)
    }

    func testFailedExportKeepsTheRecordingAndReportsTheError() throws {
        try writePending()
        let session = makeSession()

        session.exportFinished(.failure(ScribeTestFailure(message: "Save panel failed")), deleteRecordingAfterExport: true)

        XCTAssertEqual(session.error, "Save panel failed")
        XCTAssertTrue(FileManager.default.fileExists(atPath: pendingFile.path))
        XCTAssertTrue(session.hasRecording, "A failed export must never delete the source audio.")
    }

    func testEndToEndReviewFlowOnlyUnlocksExportAfterEveryHumanCheck() async throws {
        let audio = try importedAudio()
        let session = makeSession()
        XCTAssertFalse(session.canImportAudio)
        session.consent = true

        session.importFinished(.success(audio))
        await waitUntil { !self.harness.engine.startedURLs.isEmpty }
        harness.engine.emit(text: "Patient reports mild headache.", isFinal: true)
        await waitUntil { !session.transcribing }
        XCTAssertFalse(session.canDraft)

        session.transcriptChecked = true
        await session.draft()
        XCTAssertFalse(session.canExport)

        session.reviewed = true
        XCTAssertTrue(session.canExport)
        session.noteDidChange()
        XCTAssertFalse(session.canExport)
        session.reviewed = true
        session.transcriptDidChange()
        XCTAssertFalse(session.canExport)
        XCTAssertTrue(session.note.isEmpty)
    }
}
