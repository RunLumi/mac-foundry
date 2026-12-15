import XCTest
@testable import Traverse

final class TypoSearchTests: XCTestCase {
    func testFindsTheFlippedQuadrant() async throws {
        let check = try DescriptionCheck.run(Fixtures.harrowCreekTypo, threshold: 10_000)
        let suggestions = try await TypoSearch.suggestions(for: check)
        let best = try XCTUnwrap(suggestions.first)
        XCTAssertEqual(best.callIndex, 3, "boundary call 3 is the typo (tie call is not numbered)")
        XCTAssertEqual(best.kind, .flipNorthSouth)
        XCTAssertEqual(best.replacementText, #"S 29°58'14" E"#)
        XCTAssertGreaterThan(best.precision ?? .infinity, 10_000)
    }

    func testApplyingSuggestionEditsOnlyThatTextAndCloses() async throws {
        let check = try DescriptionCheck.run(Fixtures.harrowCreekTypo, threshold: 10_000)
        let suggestions = try await TypoSearch.suggestions(for: check)
        let best = try XCTUnwrap(suggestions.first)
        let fixed = best.applied(to: Fixtures.harrowCreekTypo)
        XCTAssertTrue(fixed.contains(#"S 29°58'14" E 307.77'"#))
        XCTAssertEqual(try DescriptionCheck.run(fixed, threshold: 10_000).verdict, .closes)
    }

    func testFindsTransposedDistanceDigits() async throws {
        let typo = Fixtures.harrowCreek.replacingOccurrences(of: "302.01 ft.", with: "320.01 ft.")
        let check = try DescriptionCheck.run(typo, threshold: 10_000)
        XCTAssertEqual(check.verdict, .open)
        let suggestions = try await TypoSearch.suggestions(for: check)
        let match = suggestions.first { $0.kind == .transposeDistanceDigits && $0.callIndex == 4 }
        XCTAssertEqual(match?.replacementText, "302.01")
    }

    func testSymmetricCaseReportsEveryCandidateInsteadOfGuessing() async throws {
        let typo = Fixtures.rectangle.replacingOccurrences(of: #"S 00°00'00" E 150.00"#, with: #"N 00°00'00" E 150.00"#)
        let check = try DescriptionCheck.run(typo, threshold: 10_000)
        let suggestions = try await TypoSearch.suggestions(for: check)
        let flips = suggestions.filter { $0.kind == .flipNorthSouth }.map(\.callIndex).sorted()
        XCTAssertEqual(flips, [1, 3])
    }

    func testNoSuggestionsWhenAlreadyClosedOrIncomplete() async throws {
        let closed = try DescriptionCheck.run(Fixtures.rectangle, threshold: 10_000)
        let none = try await TypoSearch.suggestions(for: closed)
        XCTAssertTrue(none.isEmpty)
        let incomplete = try DescriptionCheck.run(Fixtures.rectangle + " thence N 10°00'00\" E along the fence;", threshold: 10_000)
        let alsoNone = try await TypoSearch.suggestions(for: incomplete)
        XCTAssertTrue(alsoNone.isEmpty)
    }

    func testMissingCallIsNotInventedAsATypo() async throws {
        // Drop the last call: nothing but a missing call explains the gap.
        let text = """
        Beginning at a pin; thence N 00°00'00" E 150.00 feet; thence N 90°00'00" E 200.00 feet; \
        thence S 00°00'00" E 150.00 feet to a pin.
        """
        let check = try DescriptionCheck.run(text, threshold: 10_000)
        XCTAssertEqual(check.verdict, .open)
        let suggestions = try await TypoSearch.suggestions(for: check)
        XCTAssertTrue(suggestions.isEmpty)
        XCTAssertEqual(check.closure?.closingBearing?.text, #"S 90°00'00" W"#)
        XCTAssertEqual(check.closure?.errorFeet ?? 0, 200, accuracy: 1e-6)
    }

    func testCancellationStopsTheSearch() async throws {
        var text = "Beginning at a pin;"
        for i in 0..<400 { text += " thence N \(i % 80)°10'00\" E 123.45 feet;" }
        let check = try DescriptionCheck.run(text, threshold: 10_000)
        let task = Task { try await TypoSearch.suggestions(for: check) }
        task.cancel()
        do {
            _ = try await task.value
            XCTFail("expected cancellation")
        } catch is CancellationError {}
    }
}
