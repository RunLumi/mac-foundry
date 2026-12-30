import XCTest
@testable import StageCue

/// Checks that the built app ships every language and that every compiled language table is complete.
final class LocalizationTests: XCTestCase {
    private let languages = ["de", "es", "fr", "it", "ja", "ko", "pt-BR", "zh-Hans", "vi"]
    private let sampleKeys = [
        "Run of show",
        "Move up",
        "Open confidence monitor",
        "Show next cue on monitor",
        "Warning: %lld s",
        "Current cue: %@, %@, %lld seconds",
        "%lld seconds remaining",
        "%lld cue · %@ planned",
        "%lld cues · %@ planned",
        "starts at %@",
        "%@, %@, %lld seconds, starts at %@",
        "Current cue: %@, %@, %lld seconds, starts at %@",
        "Over time",
    ]
    /// Product name and the CSV header example legitimately stay the same in every language.
    private let identicalAllowed: Set<String> = ["Stage Cue", "Stage Cue for Mac", "title,speaker,seconds"]

    private var appBundle: Bundle { Bundle(for: StageCueBundleToken.self) }

    func testCatalogCoversAllNineLanguages() {
        let shipped = Set(appBundle.localizations.map { $0.lowercased() })
        for language in languages {
            XCTAssertTrue(
                shipped.contains(language.lowercased()),
                "\(language) is missing from the catalog; the app ships \(appBundle.localizations)")
        }
    }

    func testEveryLanguageHasAnLprojInTheBuiltApp() {
        for language in languages {
            XCTAssertNotNil(lprojBundle(for: language), "\(language).lproj is missing")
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
        // 52 keys in the catalog; the floor leaves room for keys added or moved to a plural form.
        XCTAssertGreaterThanOrEqual(union.count, 44, "the catalog lost strings")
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

    private func placeholders(in text: String) throws -> [String] {
        let pattern = try NSRegularExpression(pattern: #"%(\d+\$)?(lld|@|d)"#)
        let matches = pattern.matches(in: text, range: NSRange(text.startIndex..., in: text))
        return matches.compactMap { match in
            Range(match.range(at: 2), in: text).map { String(text[$0]) }
        }.sorted()
    }
}
