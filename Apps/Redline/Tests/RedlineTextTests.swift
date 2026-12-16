import XCTest
import FoundryCompare
@testable import Redline

/// The localized wording must read exactly as the engine's English labels do, so existing English output
/// and the change list stay byte-identical.
final class RedlineTextTests: RedlineTestCase {
    private let oldText = "The fee is 10. Payment within thirty days.\n\nThe term is one year.\n\nNotices go by post."
    private let newText = "The fee is 12. Payment within forty-five days.\n\nA new clause applies.\n\n"
        + "The term is one year.\n\nNotices go by email."

    func testKindMatchesEngineLabelForEveryKind() {
        for kind in ChangeKind.allCases {
            XCTAssertEqual(RedlineText.kind(kind), kind.label, "\(kind)")
        }
    }

    func testChangeCountUsesSingularOnlyForExactlyOne() {
        XCTAssertEqual(RedlineText.changeCount(0), "0 changes")
        XCTAssertEqual(RedlineText.changeCount(1), "1 change")
        XCTAssertEqual(RedlineText.changeCount(2), "2 changes")
    }

    func testCountsMatchEngineLabelForSeveralResults() async throws {
        for (old, new) in [(oldText, newText), (oldText, oldText), ("Alpha.", "Beta.")] {
            let model = try await comparedModel(old, new)
            let result = try XCTUnwrap(model.result)
            XCTAssertEqual(RedlineText.counts(result.summary), result.summary.countsLabel, "\(old) → \(new)")
        }
    }

    func testLocationMatchesEngineLabelForEveryChange() async throws {
        let model = try await comparedModel(oldText, newText)
        let result = try XCTUnwrap(model.result)
        XCTAssertFalse(result.changes.isEmpty, "the sample must produce changes")
        for change in result.changes {
            XCTAssertEqual(RedlineText.location(change), change.locationLabel, "change \(change.id)")
            XCTAssertEqual(RedlineText.kind(change.kind), change.kind.label, "change \(change.id)")
        }
    }

    func testListSeparatorIsCommaInEnglish() {
        XCTAssertEqual(RedlineText.listSeparator, ", ")
    }

    func testGermanBundleTranslatesTheKindLabel() throws {
        let path = try XCTUnwrap(Bundle(for: RedlineBundleToken.self).path(forResource: "de", ofType: "lproj"))
        let german = try XCTUnwrap(Bundle(path: path))
        let value = german.localizedString(forKey: "Deletion", value: "MISSING", table: nil)
        XCTAssertEqual(value, "Löschung")
        XCTAssertNotEqual(value, "Deletion")
    }
}
