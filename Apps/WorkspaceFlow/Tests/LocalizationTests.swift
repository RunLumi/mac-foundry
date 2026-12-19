import XCTest
@testable import WorkspaceFlow

final class LocalizationTests: XCTestCase {
    private let languages = ["de", "es", "fr", "it", "ja", "ko", "pt-BR", "zh-Hans", "vi"]
    private let sampleKeys = ["Workspace snapshot", "Capture windows", "Restore snapshot", "Open layout…", "Capture a layout", "Restore outcomes", "Reading accessible window frames…", "Restoring eligible windows…"]
    private var appBundle: Bundle { Bundle(for: WorkspaceFlowBundleToken.self) }
    func testCatalogCoversAllNineLanguages() {
        let shipped = Set(appBundle.localizations.map { $0.lowercased() })
        for language in languages { XCTAssertTrue(shipped.contains(language.lowercased()), "\(language) missing") }
    }
    func testSampleStringsAreTranslated() throws {
        for language in languages {
            let path = try XCTUnwrap(appBundle.path(forResource: language, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in sampleKeys {
                let value = bundle.localizedString(forKey: key, value: "MISSING", table: nil)
                XCTAssertNotEqual(value, "MISSING", "\(language): \(key)")
                XCTAssertNotEqual(value, key, "\(language): \(key) untranslated")
            }
        }
    }
    func testTablesCompleteWithMatchingPlaceholders() throws {
        var sets: [String: Set<String>] = [:]
        for language in languages {
            let path = try XCTUnwrap(appBundle.path(forResource: language, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            let table = try XCTUnwrap(bundle.path(forResource: "Localizable", ofType: "strings"))
            let strings = try XCTUnwrap(NSDictionary(contentsOfFile: table) as? [String: String])
            sets[language] = Set(strings.keys)
            for (k, v) in strings { XCTAssertFalse(v.isEmpty); XCTAssertEqual(try placeholders(v), try placeholders(k)) }
        }
        let union = sets.values.reduce(into: Set<String>()) { $0.formUnion($1) }
        XCTAssertGreaterThanOrEqual(union.count, 25)
        for (language, keys) in sets { XCTAssertEqual(keys, union, "\(language) missing") }
    }
    private func placeholders(_ text: String) throws -> [String] {
        let rx = try NSRegularExpression(pattern: #"%(\d+\$)?(lld|@|d)"#)
        return rx.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap { m in Range(m.range(at: 2), in: text).map { String(text[$0]) } }.sorted()
    }
}
