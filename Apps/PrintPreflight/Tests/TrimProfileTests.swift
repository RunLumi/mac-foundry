import XCTest
@testable import PrintPreflight

final class TrimProfileTests: XCTestCase {
    func testPresetSizes() throws {
        let a4 = try XCTUnwrap(TrimPreset.a4.size)
        XCTAssertEqual(a4.width, 210)
        XCTAssertEqual(a4.height, 297)
        let card = try XCTUnwrap(TrimPreset.businessCard.size)
        XCTAssertEqual(card.width, 85)
        XCTAssertEqual(card.height, 55)
        let any = try XCTUnwrap(TrimPreset.any.size)
        XCTAssertEqual(any.width, 0)
        XCTAssertEqual(any.height, 0)
        XCTAssertNil(TrimPreset.custom.size)
    }

    func testPresetTitles() {
        XCTAssertEqual(String(localized: TrimPreset.usLetter.title), "US Letter")
        XCTAssertEqual(String(localized: TrimPreset.custom.title), "Custom")
    }

    func testMatchingPresets() {
        XCTAssertEqual(TrimPreset.matching(width: 210, height: 297), .a4)
        XCTAssertEqual(TrimPreset.matching(width: 0, height: 0), .any)
        XCTAssertEqual(TrimPreset.matching(width: 210.005, height: 297), .a4)
        XCTAssertEqual(TrimPreset.matching(width: 100, height: 100), .custom)
        // Orientation matters: landscape A4 is not A4 and reports as custom.
        XCTAssertEqual(TrimPreset.matching(width: 297, height: 210), .custom)
    }

    func testValidProfiles() {
        XCTAssertNil(ProfileCheck.problem(bleed: 3, width: 0, height: 0))
        XCTAssertNil(ProfileCheck.problem(bleed: 3, width: 210, height: 297))
        XCTAssertNil(ProfileCheck.problem(bleed: 0, width: 2000, height: 2000))
        XCTAssertNil(ProfileCheck.problem(bleed: 30, width: 210, height: 297))
    }

    func testInvalidBleed() {
        let message = "Minimum bleed must be between 0 and 30 mm."
        XCTAssertEqual(ProfileCheck.problem(bleed: -1, width: 0, height: 0), message)
        XCTAssertEqual(ProfileCheck.problem(bleed: 31, width: 0, height: 0), message)
        XCTAssertEqual(ProfileCheck.problem(bleed: .nan, width: 0, height: 0), message)
        XCTAssertEqual(ProfileCheck.problem(bleed: .infinity, width: 0, height: 0), message)
    }

    func testInvalidTrimSize() {
        let message = "Trim width and height must be between 0 and 2000 mm."
        XCTAssertEqual(ProfileCheck.problem(bleed: 3, width: 2001, height: 297), message)
        XCTAssertEqual(ProfileCheck.problem(bleed: 3, width: 210, height: -1), message)
        XCTAssertEqual(ProfileCheck.problem(bleed: 3, width: .nan, height: 297), message)
    }

    func testOnlyOneSideSet() {
        XCTAssertEqual(ProfileCheck.problem(bleed: 3, width: 210, height: 0),
                       "Set both trim width and height, or leave both at 0 for any size.")
    }
}
