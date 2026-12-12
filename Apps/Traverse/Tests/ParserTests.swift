import XCTest
@testable import Traverse

final class ParserTests: XCTestCase {
    func testParsesSymbolBearingAndFeet() throws {
        let parsed = try DescriptionParser.parse(#"thence N 05°16'48" E, a distance of 414.13 feet to an iron rod;"#)
        XCTAssertEqual(parsed.calls.count, 1)
        let call = try XCTUnwrap(parsed.calls.first)
        XCTAssertEqual(call.bearing, Bearing(north: true, degrees: 5, minutes: 16, seconds: 48, east: true))
        XCTAssertEqual(call.distance, 414.13, accuracy: 1e-9)
        XCTAssertEqual(call.unit, .feet)
        XCTAssertTrue(parsed.issues.isEmpty)
    }

    func testParsesWordedBearing() throws {
        let text = "thence North 78 degrees 42 minutes 42 seconds East 268.97 feet along Mill Road;"
        let call = try XCTUnwrap(DescriptionParser.parse(text).calls.first)
        XCTAssertEqual(call.bearing, Bearing(north: true, degrees: 78, minutes: 42, seconds: 42, east: true))
        XCTAssertEqual(call.distance, 268.97, accuracy: 1e-9)
    }

    func testParsesDashedCompactBearingAndFootMark() throws {
        let call = try XCTUnwrap(DescriptionParser.parse("thence S29-58-14E 307.77' to a fence post;").calls.first)
        XCTAssertEqual(call.bearing, Bearing(north: false, degrees: 29, minutes: 58, seconds: 14, east: true))
        XCTAssertEqual(call.distance, 307.77, accuracy: 1e-9)
        XCTAssertEqual(call.unit, .feet)
    }

    func testParsesDegreesOnlyAndOtherUnits() throws {
        let parsed = try DescriptionParser.parse("""
        thence S 45° W 10 chains; thence N 10°30' W 4 rods; thence N 90° E 25.5 meters; thence S 0° E 100 varas;
        """)
        XCTAssertEqual(parsed.calls.map(\.unit), [.chains, .rods, .meters, .varas])
        XCTAssertEqual(parsed.calls[0].feet, 660, accuracy: 1e-9)
        XCTAssertEqual(parsed.calls[1].feet, 66, accuracy: 1e-9)
        XCTAssertEqual(parsed.calls[2].feet, 25.5 / 0.3048, accuracy: 1e-9)
        XCTAssertEqual(parsed.calls[3].feet, 100 * 100 / 36, accuracy: 1e-9)
        XCTAssertEqual(parsed.calls[1].bearing.minutes, 30)
    }

    func testThousandsSeparatorDistance() throws {
        let call = try XCTUnwrap(DescriptionParser.parse("thence N 00°00'00\" E 1,234.56 feet;").calls.first)
        XCTAssertEqual(call.distance, 1234.56, accuracy: 1e-9)
    }

    func testRangesPointAtSourceText() throws {
        let text = #"Beginning at a pin; thence S 40°20'53" W, 302.01 ft. to a monument;"#
        let call = try XCTUnwrap(DescriptionParser.parse(text).calls.first)
        let ns = text as NSString
        XCTAssertEqual(ns.substring(with: call.bearingRange), #"S 40°20'53" W"#)
        XCTAssertEqual(ns.substring(with: call.distanceNumberRange), "302.01")
        XCTAssertTrue(ns.substring(with: call.range).hasPrefix("S 40"))
    }

    func testRejectsImpossibleBearingWithIssueNotCall() throws {
        let parsed = try DescriptionParser.parse("thence N 95°10'00\" E 100 feet; thence S 10°75'00\" W 100 feet;")
        XCTAssertTrue(parsed.calls.isEmpty)
        XCTAssertEqual(parsed.issues.count, 2)
        XCTAssertTrue(parsed.issues.allSatisfy { $0.kind == .malformedBearing })
    }

    func testBearingWithoutDistanceIsAnIssue() throws {
        let parsed = try DescriptionParser.parse("thence N 10°00'00\" E along the fence to a post; thence S 80°00'00\" E 50 feet;")
        XCTAssertEqual(parsed.calls.count, 1)
        XCTAssertEqual(parsed.issues.map(\.kind), [.bearingWithoutDistance])
    }

    func testIgnoresAliquotsAndOrdinaryWords() throws {
        let parsed = try DescriptionParser.parse("The S 1/2 of the NE 1/4 of Section 5, lying east of Mill Road, is excepted.")
        XCTAssertTrue(parsed.calls.isEmpty)
        XCTAssertTrue(parsed.issues.isEmpty)
    }

    func testCommencementCallsBeforePointOfBeginningAreTies() throws {
        let parsed = try DescriptionParser.parse(Fixtures.harrowCreek)
        XCTAssertEqual(parsed.calls.count, 6)
        XCTAssertEqual(parsed.calls.first?.role, .tie)
        XCTAssertEqual(parsed.calls.dropFirst().map(\.role), Array(repeating: .boundary, count: 5))
        XCTAssertTrue(parsed.issues.isEmpty)
    }

    func testBeginningAtFirstMeansNoTies() throws {
        let parsed = try DescriptionParser.parse(Fixtures.rectangle)
        XCTAssertEqual(parsed.calls.count, 4)
        XCTAssertTrue(parsed.calls.allSatisfy { $0.role == .boundary })
    }

    func testChordCallIsPlottedAndMarked() throws {
        let text = """
        Beginning at a pin; thence N 00°00'00" E 100 feet; thence along a curve to the right having a radius of 200.00 feet, \
        a chord bearing of S 45°00'00" E and a chord distance of 141.42 feet; thence S 90°00'00" W 100 feet to the point of beginning.
        """
        let parsed = try DescriptionParser.parse(text)
        XCTAssertEqual(parsed.calls.count, 3)
        XCTAssertEqual(parsed.calls[1].isChord, true)
        XCTAssertTrue(parsed.issues.isEmpty)
    }

    func testCurveWithoutChordIsReportedNotPlotted() throws {
        let text = """
        Beginning at a pin; thence N 00°00'00" E 100 feet; thence along a curve to the left having a radius of 200 feet \
        and an arc length of 150 feet to a point; thence S 90°00'00" W 100 feet to the point of beginning.
        """
        let parsed = try DescriptionParser.parse(text)
        XCTAssertEqual(parsed.calls.count, 2)
        XCTAssertEqual(parsed.issues.map(\.kind), [.curveNotPlotted])
    }

    func testOversizedInputThrows() {
        let huge = String(repeating: "x", count: DescriptionParser.maximumCharacters + 1)
        XCTAssertThrowsError(try DescriptionParser.parse(huge)) { error in
            XCTAssertEqual(error as? DescriptionParser.Failure, .tooLong)
        }
    }

    func testEmptyTextHasNoCalls() throws {
        let parsed = try DescriptionParser.parse("")
        XCTAssertTrue(parsed.calls.isEmpty && parsed.issues.isEmpty)
    }

    func testBearingFormattingRoundTrips() throws {
        let bearing = Bearing(north: false, degrees: 7, minutes: 3, seconds: 9.5, east: false)
        XCTAssertEqual(bearing.text, #"S 07°03'09.5" W"#)
        let reparsed = try XCTUnwrap(DescriptionParser.parse("thence \(bearing.text) 10 feet;").calls.first)
        XCTAssertEqual(reparsed.bearing, bearing)
    }
}

final class HostileInputTests: XCTestCase {
    /// Security review: a bearing prefix followed by a long run of spaces must stay linear.
    func testLongWhitespaceAfterBearingPrefixIsFast() throws {
        let text = "N 1" + String(repeating: " ", count: 400_000) + "x"
        let start = Date()
        let parsed = try DescriptionParser.parse(text)
        XCTAssertTrue(parsed.calls.isEmpty)
        XCTAssertLessThan(Date().timeIntervalSince(start), 2.0)
    }

    /// Security review: many calls followed by many "POB" marks must not be quadratic.
    func testManyCallsAndPointOfBeginningMarksAreFast() throws {
        let calls = String(repeating: "N 1 E 1 ft; ", count: 20_000)
        let marks = String(repeating: "POB ", count: 20_000)
        let start = Date()
        let parsed = try DescriptionParser.parse(calls + marks)
        XCTAssertEqual(parsed.calls.count, 20_000)
        XCTAssertLessThan(Date().timeIntervalSince(start), 5.0)
    }

    func testBearingsStillParseAcrossSpacingStyles() throws {
        let parsed = try DescriptionParser.parse("""
        thence N 45 30 15 E 10 feet; thence S45°W 10 feet; thence N. 10° 20' 30" W 10 feet; thence S 5-6-7 E 10 feet;
        """)
        XCTAssertEqual(parsed.calls.map(\.bearing), [
            Bearing(north: true, degrees: 45, minutes: 30, seconds: 15, east: true),
            Bearing(north: false, degrees: 45, minutes: 0, seconds: 0, east: false),
            Bearing(north: true, degrees: 10, minutes: 20, seconds: 30, east: false),
            Bearing(north: false, degrees: 5, minutes: 6, seconds: 7, east: true),
        ])
    }
}

/// Regressions from the AI code review (2026-12-10).
final class ReviewRegressionTests: XCTestCase {
    private let squareA = """
    Tract A: Beginning at a pin; thence N 00°00'00" E 100 feet; thence N 90°00'00" E 100 feet; \
    thence S 00°00'00" E 100 feet; thence S 90°00'00" W 100 feet to the POINT OF BEGINNING.
    """

    func testSecondTractIsReportedNotTurnedIntoCommencement() throws {
        let text = squareA + "\nTract B: " + squareA.replacingOccurrences(of: "Tract A: ", with: "")
        let check = try DescriptionCheck.run(text, threshold: 10_000)
        XCTAssertTrue(check.parsed.calls.allSatisfy { $0.role == .boundary })
        XCTAssertTrue(check.parsed.issues.contains { $0.kind == .multipleStarts })
        XCTAssertEqual(check.verdict, .incomplete)
    }

    func testMidCallMentionOfPointOfBeginningWithoutCommencementIsNotATie() throws {
        let text = """
        Beginning at a pin; thence N 00°00'00" E 100 feet; thence N 90°00'00" E 100 feet to a point 100 feet from the POB; \
        thence S 00°00'00" E 100 feet; thence S 90°00'00" W 100 feet.
        """
        let parsed = try DescriptionParser.parse(text)
        XCTAssertTrue(parsed.calls.allSatisfy { $0.role == .boundary })
    }

    func testUnreadThenceClauseBlocksTheVerdict() throws {
        let text = """
        Beginning at a pin; thence N 00°00'00" E 100 feet; thence N 90°00'00" E 100 feet; \
        thence S 00°00'00" E 100 feet; thence Southwesterly along the creek 100 feet to the point of beginning.
        """
        let check = try DescriptionCheck.run(text, threshold: 10_000)
        XCTAssertTrue(check.parsed.issues.contains { $0.kind == .unreadCourse })
        XCTAssertEqual(check.verdict, .incomplete)
    }

    func testDueCardinalBearingsAreRead() throws {
        let text = """
        Beginning at a pin; thence due North 100 feet; thence due East 100 feet; \
        thence due South 100 feet; thence due West 100 feet to the point of beginning.
        """
        let check = try DescriptionCheck.run(text, threshold: 10_000)
        XCTAssertEqual(check.parsed.calls.map(\.bearing.azimuthDegrees), [0, 90, 180, 270])
        XCTAssertEqual(check.verdict, .closes)
        XCTAssertEqual(check.closure?.areaSquareFeet ?? 0, 10_000, accuracy: 1e-6)
    }

    func testChordUsesTheChordDistanceNotTheArcLength() throws {
        let text = """
        Beginning at a pin; thence N 00°00'00" E 100 feet; thence along a curve to the right, chord bearing \
        S 45°00'00" E, arc length 157.08 feet, chord distance 141.42 feet; thence S 90°00'00" W 100 feet to the point of beginning.
        """
        let parsed = try DescriptionParser.parse(text)
        XCTAssertEqual(parsed.calls[1].isChord, true)
        XCTAssertEqual(parsed.calls[1].distance, 141.42, accuracy: 1e-9)
    }

    func testSelfCrossingFigureClosesButHasNoValidArea() throws {
        // A bow-tie: the two diagonals cross at (50, 50).
        let text = """
        Beginning at a pin; thence N 00°00'00" E 100 feet; thence S 45°00'00" E 141.42 feet; \
        thence N 00°00'00" E 100 feet; thence S 45°00'00" W 141.42 feet to the point of beginning.
        """
        let check = try DescriptionCheck.run(text, threshold: 10_000)
        XCTAssertEqual(check.verdict, .closes)
        XCTAssertEqual(check.figure, .crossesItself)
    }

    func testOutAndBackFigureHasNoArea() throws {
        let text = """
        Beginning at a pin; thence N 00°00'00" E 100 feet; thence S 00°00'00" E 50 feet; thence S 00°00'00" E 50 feet.
        """
        let check = try DescriptionCheck.run(text, threshold: 10_000)
        XCTAssertNotEqual(check.figure, .simple)
    }

    func testSimpleFigureIsSimple() throws {
        XCTAssertEqual(try DescriptionCheck.run(Fixtures.harrowCreek, threshold: 10_000).figure, .simple)
    }

    func testBearingTextNeverPrintsSixtySeconds() {
        XCTAssertEqual(Bearing(north: true, degrees: 10, minutes: 59, seconds: 59.96, east: true).text, #"N 11°00'00" E"#)
    }

    func testCheckRemembersItsSourceText() throws {
        let check = try DescriptionCheck.run(Fixtures.rectangle, threshold: 10_000)
        XCTAssertEqual(check.source, Fixtures.rectangle)
    }
}
