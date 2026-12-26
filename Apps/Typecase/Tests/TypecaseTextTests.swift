import XCTest
@testable import Typecase

final class TypecaseTextTests: XCTestCase {
    func testSpecimenAndRemoveAccessibilitySentences() {
        XCTAssertEqual(TypecaseText.specimenIn("Andale Mono Regular"), "Specimen in Andale Mono Regular")
        XCTAssertEqual(TypecaseText.removeFromProject("Andale Mono Regular"), "Remove Andale Mono Regular from this project")
    }

    func testLicenceStatusAccessibilitySentence() {
        XCTAssertEqual(TypecaseText.licenceStatus("Covered"), "Licence status: Covered")
    }

    func testAddStatusWithOnlyNewFonts() {
        XCTAssertEqual(TypecaseText.addStatus(added: 1, alreadyThere: 0, project: "P"), "1 font added to P.")
        XCTAssertEqual(TypecaseText.addStatus(added: 2, alreadyThere: 0, project: "P"), "2 fonts added to P.")
        XCTAssertEqual(TypecaseText.addStatus(added: 0, alreadyThere: 0, project: "P"), "0 fonts added to P.")
    }

    func testAddStatusMixesNewAndExisting() {
        XCTAssertEqual(TypecaseText.addStatus(added: 2, alreadyThere: 1, project: "P"), "2 fonts added to P, 1 already there.")
    }

    func testAddStatusWhenNothingIsNew() {
        XCTAssertEqual(TypecaseText.addStatus(added: 0, alreadyThere: 1, project: "P"), "The font was already in P.")
        XCTAssertEqual(TypecaseText.addStatus(added: 0, alreadyThere: 3, project: "P"), "All 3 fonts were already in P.")
    }

    func testAddSelectionMenuTitle() {
        XCTAssertEqual(TypecaseText.addSelectionToProject, "Add Selection to Project")
    }
}
