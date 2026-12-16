import XCTest
@testable import PrivateScribe

final class LocalizationTests: XCTestCase {
    private let languages = ["de", "es", "fr", "it", "ja", "ko", "pt-BR", "zh-Hans", "vi"]
    private let sampleKeys = [
        "I have permission from all participants to record or process this audio.",
        "Check the transcript against the recording.",
        "Clear transcript, notes and app-created recording?",
        "English local recognition only. Obtain informed consent. Drafts are not medical advice or final records.",
        "Replace the %lld remaining template placeholders.",
        "Recording %@",
        "Review and correct the draft, then confirm.",
        "This cannot be undone. Imported source audio is never deleted.",
    ]

    private var appBundle: Bundle { Bundle(for: PrivateScribeBundleToken.self) }

    func testCatalogCoversAllNineLanguages() {
        let shipped = Set(appBundle.localizations.map { $0.lowercased() })
        for language in languages { XCTAssertTrue(shipped.contains(language.lowercased()), "\(language) missing") }
    }

    func testSampleStringsAreTranslatedInEveryLanguage() throws {
        for language in languages {
            let path = try XCTUnwrap(appBundle.path(forResource: language, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in sampleKeys {
                let value = bundle.localizedString(forKey: key, value: "MISSING", table: nil)
                XCTAssertNotEqual(value, "MISSING", "\(language): \(key)")
                XCTAssertNotEqual(value, key, "\(language): \(key)")
            }
        }
    }

    func testEveryLanguageTableIsCompleteWithMatchingPlaceholders() throws {
        var keySets: [String: Set<String>] = [:]
        for language in languages {
            let path = try XCTUnwrap(appBundle.path(forResource: language, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            let table = try XCTUnwrap(bundle.path(forResource: "Localizable", ofType: "strings"))
            let strings = try XCTUnwrap(NSDictionary(contentsOfFile: table) as? [String: String])
            keySets[language] = Set(strings.keys)
            for (key, value) in strings {
                XCTAssertFalse(value.isEmpty, "\(key) [\(language)] empty")
                XCTAssertEqual(try placeholders(in: value), try placeholders(in: key), "\(key) [\(language)] placeholders")
            }
        }
        let union = keySets.values.reduce(into: Set<String>()) { $0.formUnion($1) }
        XCTAssertGreaterThanOrEqual(union.count, 51)
        for (language, keys) in keySets { XCTAssertEqual(keys, union, "\(language) missing keys") }
    }

    private func placeholders(in text: String) throws -> [String] {
        let pattern = try NSRegularExpression(pattern: #"%(\d+\$)?(lld|@|d)"#)
        let matches = pattern.matches(in: text, range: NSRange(text.startIndex..., in: text))
        return matches.compactMap { match in Range(match.range(at: 2), in: text).map { String(text[$0]) } }.sorted()
    }
}
