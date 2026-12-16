import Foundation
import XCTest
@testable import PrivateScribe

final class ScribeTemplateGuardTests: ScribeTestCase {
    func testManualTemplateCarriesOnePlaceholderPerSection() {
        let soap = ScribeDrafting.manualTemplate(sections: ScribeDrafting.sections(for: "SOAP"))
        let dap = ScribeDrafting.manualTemplate(sections: ScribeDrafting.sections(for: "DAP"))
        XCTAssertEqual(ScribeDrafting.unfilledPlaceholderCount(in: soap), 4)
        XCTAssertEqual(ScribeDrafting.unfilledPlaceholderCount(in: dap), 3)
    }

    func testUnfilledTemplateBlocksReviewAndExport() throws {
        let session = makeConsentedSession()
        session.transcript = "Patient reports mild headache."
        session.transcriptChecked = true
        session.note = ScribeDrafting.manualTemplate(sections: ScribeDrafting.sections(for: "SOAP"))
        session.reviewed = true

        XCTAssertFalse(session.canConfirmReview)
        XCTAssertFalse(session.canExport)
        XCTAssertNil(session.prepareExport())
    }

    func testReplacingEveryPlaceholderUnlocksExport() throws {
        let session = makeConsentedSession()
        session.transcript = "Patient reports mild headache."
        session.transcriptChecked = true
        let template = ScribeDrafting.manualTemplate(sections: ScribeDrafting.sections(for: "SOAP"))
        session.note = template.replacingOccurrences(of: ScribeDrafting.placeholder, with: "Not documented")
        session.reviewed = true

        XCTAssertEqual(session.unfilledPlaceholders, 0)
        XCTAssertTrue(session.canExport)
        let exported = try XCTUnwrap(session.prepareExport())
        XCTAssertEqual(exported.data, Data(session.note.utf8))
        XCTAssertFalse(String(decoding: exported.data, as: UTF8.self).contains(ScribeDrafting.placeholder))
    }

    func testPlaceholderCountEdgeCases() {
        XCTAssertEqual(ScribeDrafting.unfilledPlaceholderCount(in: ""), 0)
        XCTAssertEqual(ScribeDrafting.unfilledPlaceholderCount(in: "Not documented"), 0)
        let twice = "S: \(ScribeDrafting.placeholder) and \(ScribeDrafting.placeholder)"
        XCTAssertEqual(ScribeDrafting.unfilledPlaceholderCount(in: twice), 2)
    }
}
