import Foundation
import XCTest
@testable import PrivateScribe

final class ScribeReviewProgressTests: ScribeTestCase {
    private func progress(
        consent: Bool = true, hasTranscript: Bool = true, checked: Bool = true, hasNote: Bool = true,
        placeholders: Int = 0, reviewed: Bool = true, busy: Bool = false
    ) -> ScribeReviewProgress {
        .make(consent: consent, hasTranscript: hasTranscript, transcriptChecked: checked, hasNote: hasNote,
              unfilledPlaceholders: placeholders, reviewed: reviewed, busy: busy)
    }

    func testEveryRuleProducesItsSentence() {
        XCTAssertEqual(progress(consent: false, busy: true).nextStep, "Wait for the current step to finish.")
        XCTAssertEqual(progress(consent: false, hasTranscript: false).nextStep, "Confirm participant permission to begin.")
        XCTAssertEqual(progress(hasTranscript: false, checked: false).nextStep, "Record, import or type a transcript.")
        XCTAssertEqual(progress(checked: false, hasNote: false).nextStep, "Check the transcript against the recording.")
        XCTAssertEqual(progress(hasNote: false, reviewed: false).nextStep, "Draft locally or write the note.")
        XCTAssertEqual(progress(placeholders: 1, reviewed: false).nextStep, "Replace the 1 remaining template placeholder.")
        XCTAssertEqual(progress(placeholders: 3, reviewed: false).nextStep, "Replace the 3 remaining template placeholders.")
        XCTAssertEqual(progress(reviewed: false).nextStep, "Review and correct the draft, then confirm.")
        XCTAssertEqual(progress().nextStep, "Ready to export the reviewed note.")
    }

    func testBusyTakesPrecedenceOverEveryOtherRule() {
        XCTAssertEqual(progress(consent: false, hasTranscript: false, checked: false, hasNote: false,
                                placeholders: 2, reviewed: false, busy: true).nextStep,
                       "Wait for the current step to finish.")
    }

    func testStepsKeepTheirOrderAndDoneFlags() {
        let value = progress(checked: false, hasNote: true, reviewed: false)
        XCTAssertEqual(value.steps, [
            ScribeReviewStep(title: "Consent", done: true),
            ScribeReviewStep(title: "Transcript checked", done: false),
            ScribeReviewStep(title: "Draft", done: true),
            ScribeReviewStep(title: "Reviewed", done: false),
        ])
    }

    func testAccessibilitySummaryNamesEveryStepAndTheNextAction() {
        let value = progress(checked: false, reviewed: false)
        XCTAssertEqual(value.accessibilitySummary,
                       "Review path: Consent done, Transcript checked not done, Draft done, Reviewed not done. Next: Check the transcript against the recording.")
    }

    /// The strip's "ready" sentence must appear exactly when the workspace allows export.
    func testReadySentenceAppearsExactlyWhenExportIsAllowed() {
        let ready = "Ready to export the reviewed note."
        func assertInvariant(_ session: ScribeSession, expectReady: Bool, file: StaticString = #filePath, line: UInt = #line) {
            XCTAssertEqual(session.reviewProgress.nextStep == ready, session.canExport, file: file, line: line)
            XCTAssertEqual(session.canExport, expectReady, file: file, line: line)
        }

        let fresh = makeSession()
        assertInvariant(fresh, expectReady: false)

        let consentOnly = makeConsentedSession()
        assertInvariant(consentOnly, expectReady: false)

        let checked = makeConsentedSession()
        checked.transcript = "Patient reports mild headache."
        checked.transcriptChecked = true
        assertInvariant(checked, expectReady: false)

        let template = makeConsentedSession()
        template.transcript = "Patient reports mild headache."
        template.transcriptChecked = true
        template.note = ScribeDrafting.manualTemplate(sections: ScribeDrafting.sections(for: "SOAP"))
        template.reviewed = true
        assertInvariant(template, expectReady: false)

        let unreviewed = makeConsentedSession()
        unreviewed.transcript = "Patient reports mild headache."
        unreviewed.transcriptChecked = true
        unreviewed.note = "S: headache\nO: not documented"
        assertInvariant(unreviewed, expectReady: false)

        let filled = makeConsentedSession()
        filled.transcript = "Patient reports mild headache."
        filled.transcriptChecked = true
        filled.note = "S: headache\nO: not documented"
        filled.reviewed = true
        assertInvariant(filled, expectReady: true)
    }
}
