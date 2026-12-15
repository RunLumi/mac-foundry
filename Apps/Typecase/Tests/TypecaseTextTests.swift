import XCTest
@testable import Typecase

final class TypecaseTextTests: XCTestCase {
    func testSpecimenAndRemoveAccessibilitySentences() {
        XCTAssertEqual(TypecaseText.specimenIn("Andale Mono Regular"), "Specimen in Andale Mono Regular")
        XCTAssertEqual(TypecaseText.removeFromProject("Andale Mono Regular"), "Remove Andale Mono Regular from this project")
    }
}
