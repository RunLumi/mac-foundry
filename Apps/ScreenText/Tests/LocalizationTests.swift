import XCTest
@testable import ScreenText

/// Checks that the built app ships every language and that every compiled language table is complete.
final class LocalizationTests: XCTestCase {
    private let languages = ["de", "es", "fr", "it", "ja", "ko", "pt-BR", "zh-Hans", "vi", "nl", "pl", "tr", "sv"]
    private let sampleKeys = [
        "Image → text",
        "Open image",
        "Paste screenshot",
        "Recognition language",
        "Recognized text",
        "Save text…",
        "%lld characters · %lld words · %lld lines",
        "Vision could not complete local text recognition. Your source image is unchanged; try again or choose Auto.",
    ]
    /// Product names and short loanwords that legitimately read the same in some languages.
    private let identicalAllowed: Set<String> = ["ScreenText", "Auto"]

    /// A class from the app module, so this resolves to ScreenText.app even when the tests run hosted.
    private var appBundle: Bundle { Bundle(for: ScreenTextBundleToken.self) }

    func testCatalogCoversAllThirteenLanguages() {
        let shipped = Set(appBundle.localizations.map { $0.lowercased() })
        for language in languages {
            XCTAssertTrue(
                shipped.contains(language.lowercased()),
                "\(language) is missing from the catalog; the app ships \(appBundle.localizations)"
            )
        }
    }

    func testEveryLanguageHasAnLprojInTheBuiltApp() {
        for language in languages {
            XCTAssertNotNil(
                lprojBundle(for: language),
                "\(language).lproj is missing; the app ships \(appBundle.localizations)"
            )
        }
    }

    func testSampleStringsAreTranslatedInEveryLanguage() throws {
        for language in languages {
            let bundle = try XCTUnwrap(lprojBundle(for: language), "\(language).lproj is missing")
            for key in sampleKeys {
                let value = bundle.localizedString(forKey: key, value: "MISSING", table: nil)
                XCTAssertNotEqual(value, "MISSING", "\(language): \"\(key)\" has no translation")
                if !identicalAllowed.contains(key) {
                    XCTAssertNotEqual(value, key, "\(language): \"\(key)\" was not translated")
                }
            }
        }
    }

    /// Reads the compiled tables inside the built app: every language carries the same keys, and each
    /// value keeps the key's placeholders.
    func testEveryLanguageTableIsCompleteWithMatchingPlaceholders() throws {
        var keySets: [String: Set<String>] = [:]
        for language in languages {
            let bundle = try XCTUnwrap(lprojBundle(for: language), "\(language).lproj is missing")
            let table = try XCTUnwrap(bundle.path(forResource: "Localizable", ofType: "strings"),
                                      "\(language): no compiled Localizable.strings")
            let strings = try XCTUnwrap(NSDictionary(contentsOfFile: table) as? [String: String])
            keySets[language] = Set(strings.keys)
            for (key, value) in strings {
                XCTAssertFalse(value.isEmpty, "\(key) [\(language)] is empty")
                XCTAssertEqual(try placeholders(in: value), try placeholders(in: key), "\(key) [\(language)] placeholders")
            }
        }
        let union = keySets.values.reduce(into: Set<String>()) { $0.formUnion($1) }
        // 44 keys in the catalog; the floor leaves room for keys added or moved to a plural form.
        XCTAssertGreaterThanOrEqual(union.count, 36, "the catalog lost strings")
        for (language, keys) in keySets {
            XCTAssertEqual(keys, union, "\(language) is missing \(union.subtracting(keys).sorted())")
        }
    }

    private func lprojBundle(for language: String) -> Bundle? {
        guard let localization = appBundle.localizations.first(where: {
            $0.caseInsensitiveCompare(language) == .orderedSame
        }), let path = appBundle.path(forResource: localization, ofType: "lproj") else {
            return nil
        }
        return Bundle(path: path)
    }

    /// The printf-style placeholder types in order of appearance, ignoring positional indexes.
    private func placeholders(in text: String) throws -> [String] {
        let pattern = try NSRegularExpression(pattern: #"%(\d+\$)?(lld|@|d)"#)
        let matches = pattern.matches(in: text, range: NSRange(text.startIndex..., in: text))
        return matches.compactMap { match in
            Range(match.range(at: 2), in: text).map { String(text[$0]) }
        }.sorted()
    }
}
