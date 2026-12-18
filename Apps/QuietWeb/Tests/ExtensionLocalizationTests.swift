import XCTest
@testable import QuietWeb

final class ExtensionLocalizationTests: XCTestCase {
    private static let languages = [
        "de", "es", "fr", "it", "ja", "ko", "pt-BR", "vi",
        "zh-Hans", "zh-Hant", "nl", "pl", "tr", "sv", "id"
    ]
    private static let ignoredLprojNames: Set<String> = ["Base.lproj", "en.lproj"]

    private struct ExtensionFolder {
        let name: String
        /// Site name that a localized description is expected to mention, besides "Safari".
        let siteName: String?
    }

    private static let extensions = [
        ExtensionFolder(name: "Blocker", siteName: "YouTube"),
        ExtensionFolder(name: "SocialBlocker", siteName: nil)
    ]

    private var appRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    private func resourcesURL(_ ext: ExtensionFolder) -> URL {
        appRoot
            .appendingPathComponent(ext.name)
            .appendingPathComponent("Resources")
    }

    private func englishDescription(_ ext: ExtensionFolder) throws -> String {
        let url = appRoot
            .appendingPathComponent(ext.name)
            .appendingPathComponent("Info.plist")
        let data = try Data(contentsOf: url)
        let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
        let dict = try XCTUnwrap(plist as? [String: Any])
        return try XCTUnwrap(dict["NSHumanReadableDescription"] as? String)
    }

    func testEveryLanguageHasOneLocalizedDescriptionPerExtension() throws {
        for ext in Self.extensions {
            let english = try englishDescription(ext)

            for lang in Self.languages {
                let url = resourcesURL(ext)
                    .appendingPathComponent("\(lang).lproj")
                    .appendingPathComponent("InfoPlist.strings")
                let context = "\(ext.name)/\(lang)"

                guard let strings = NSDictionary(contentsOf: url) as? [String: String] else {
                    XCTFail("\(context): InfoPlist.strings is missing or does not parse")
                    continue
                }

                XCTAssertEqual(Set(strings.keys), ["NSHumanReadableDescription"], context)

                let value = strings["NSHumanReadableDescription"] ?? ""
                XCTAssertFalse(
                    value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                    "\(context): description is empty"
                )
                XCTAssertNotEqual(value, english, "\(context): description is still English")

                let mentionsSafari = value.contains("Safari")
                let mentionsSite = ext.siteName.map { value.contains($0) } ?? false
                XCTAssertTrue(
                    mentionsSafari || mentionsSite,
                    "\(context): description should mention Safari or \(ext.siteName ?? "Safari")"
                )
            }
        }
    }

    func testNoUnexpectedLprojDirectories() throws {
        let expected = Set(Self.languages.map { "\($0).lproj" })

        for ext in Self.extensions {
            let names = try FileManager.default
                .contentsOfDirectory(atPath: resourcesURL(ext).path)
                .filter { $0.hasSuffix(".lproj") && !Self.ignoredLprojNames.contains($0) }

            XCTAssertEqual(Set(names), expected, "\(ext.name): unexpected .lproj set")
        }
    }
}
