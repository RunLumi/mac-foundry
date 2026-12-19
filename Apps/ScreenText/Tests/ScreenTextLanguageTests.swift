import XCTest
@testable import ScreenText

final class ScreenTextLanguageTests: XCTestCase {
    private let japanese = ScreenTextLanguageOption(title: "Japanese", identifier: "ja-JP")
    private let vietnamese = ScreenTextLanguageOption(title: "Vietnamese", identifier: "vi-VT")
    private let chinese = ScreenTextLanguageOption(title: "Simplified Chinese", identifier: "zh-Hans")

    func testGermanLocaleNamesJapaneseInGerman() {
        let title = ScreenTextLanguages.displayTitle(for: japanese, locale: Locale(identifier: "de"))
        XCTAssertTrue(title.contains("Japanisch"), "got \(title)")
    }

    func testEnglishLocaleNamesVietnameseWithoutItsVanuatuRegion() {
        let title = ScreenTextLanguages.displayTitle(for: vietnamese, locale: Locale(identifier: "en"))
        XCTAssertEqual(title, "Vietnamese")
    }

    func testScriptIsKeptForChinese() {
        let title = ScreenTextLanguages.displayTitle(for: chinese, locale: Locale(identifier: "en"))
        XCTAssertTrue(title.contains("Chinese"), "got \(title)")
        XCTAssertTrue(title.contains("Simplified"), "got \(title)")
    }

    func testUnknownIdentifierFallsBackToOptionTitle() {
        let option = ScreenTextLanguageOption(title: "Fallback", identifier: "xx-XX-invalid")
        let title = ScreenTextLanguages.displayTitle(for: option, locale: Locale(identifier: "en"))
        XCTAssertFalse(title.isEmpty)
    }

    func testAutoIsKeptWhenNothingIsStored() {
        XCTAssertEqual(ScreenTextLanguages.resolvedSelection(stored: "", available: [japanese]), "")
    }

    func testOfferedLanguageIsRemembered() {
        XCTAssertEqual(ScreenTextLanguages.resolvedSelection(stored: "ja-JP", available: [japanese, vietnamese]), "ja-JP")
    }

    func testUnofferedLanguageFallsBackToAuto() {
        XCTAssertEqual(ScreenTextLanguages.resolvedSelection(stored: "ko-KR", available: [japanese]), "")
        XCTAssertEqual(ScreenTextLanguages.resolvedSelection(stored: "ja-JP", available: []), "")
    }
}
