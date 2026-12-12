import XCTest
@testable import Traverse

final class ClosureTests: XCTestCase {
    func testRectangleClosesExactly() throws {
        let check = try DescriptionCheck.run(Fixtures.rectangle, threshold: 10_000)
        let closure = try XCTUnwrap(check.closure)
        XCTAssertEqual(closure.errorFeet, 0, accuracy: 1e-6)
        XCTAssertNil(closure.precision, "an exact closure has no finite precision ratio")
        XCTAssertEqual(closure.areaSquareFeet, 30_000, accuracy: 1e-6)
        XCTAssertEqual(closure.perimeterFeet, 700, accuracy: 1e-9)
        XCTAssertEqual(check.verdict, .closes)
    }

    func testHarrowCreekClosesWithinToleranceAndAreaMatches() throws {
        let check = try DescriptionCheck.run(Fixtures.harrowCreek, threshold: 10_000)
        let closure = try XCTUnwrap(check.closure)
        XCTAssertLessThan(closure.errorFeet, 0.05)
        XCTAssertGreaterThan(closure.precision ?? .infinity, 10_000)
        XCTAssertEqual(closure.areaSquareFeet, 162_413.8, accuracy: 15)
        XCTAssertEqual(closure.acres, 3.7285, accuracy: 0.001)
        XCTAssertEqual(check.verdict, .closes)
        // Tie call is plotted separately and excluded from closure and area.
        XCTAssertEqual(closure.tiePoints.count, 2)
        XCTAssertEqual(closure.points.count, 6)
    }

    func testTypoMakesItOpenAndClosingCallIsReported() throws {
        let check = try DescriptionCheck.run(Fixtures.harrowCreekTypo, threshold: 10_000)
        let closure = try XCTUnwrap(check.closure)
        XCTAssertEqual(check.verdict, .open)
        // N vs S on a 307.77 ft call at 29°58' moves the end 2 × 307.77 × cos(29°58') ≈ 533.4 ft.
        XCTAssertEqual(closure.errorFeet, 533.4, accuracy: 0.5)
        let closing = try XCTUnwrap(closure.closingBearing)
        XCTAssertFalse(closing.north, "the end lies north of the POB, so the closing call runs south")
    }

    func testIssuesMakeVerdictIncompleteNeverCloses() throws {
        let text = Fixtures.rectangle + " thence N 10°00'00\" E along the fence;"
        let check = try DescriptionCheck.run(text, threshold: 10_000)
        XCTAssertEqual(check.verdict, .incomplete)
    }

    func testFewerThanThreeBoundaryCallsIsIncomplete() throws {
        let check = try DescriptionCheck.run("Beginning at a pin; thence N 10°00'00\" E 100 feet; thence S 10°00'00\" W 100 feet;", threshold: 10_000)
        XCTAssertEqual(check.verdict, .incomplete)
    }

    func testEmptyVerdict() throws {
        XCTAssertEqual(try DescriptionCheck.run("   \n", threshold: 10_000).verdict, .empty)
        XCTAssertEqual(try DescriptionCheck.run("A parcel of land in Mill Valley.", threshold: 10_000).verdict, .empty)
    }

    func testThresholdDecidesVerdict() throws {
        // A 1.00 ft error over a 700 ft perimeter: 1:700.
        let text = """
        Beginning at a pin; thence N 00°00'00" E 151.00 feet; thence N 90°00'00" E 200.00 feet; \
        thence S 00°00'00" E 150.00 feet; thence S 90°00'00" W 200.00 feet to the point of beginning.
        """
        let loose = try DescriptionCheck.run(text, threshold: 500)
        let strict = try DescriptionCheck.run(text, threshold: 10_000)
        XCTAssertEqual(loose.verdict, .closes)
        XCTAssertEqual(strict.verdict, .open)
        XCTAssertEqual(strict.closure?.precision ?? 0, 701, accuracy: 1)
    }

    func testAzimuthsForAllQuadrants() {
        XCTAssertEqual(Bearing(north: true, degrees: 30, minutes: 0, seconds: 0, east: true).azimuthDegrees, 30, accuracy: 1e-12)
        XCTAssertEqual(Bearing(north: false, degrees: 30, minutes: 0, seconds: 0, east: true).azimuthDegrees, 150, accuracy: 1e-12)
        XCTAssertEqual(Bearing(north: false, degrees: 30, minutes: 0, seconds: 0, east: false).azimuthDegrees, 210, accuracy: 1e-12)
        XCTAssertEqual(Bearing(north: true, degrees: 30, minutes: 0, seconds: 0, east: false).azimuthDegrees, 330, accuracy: 1e-12)
        XCTAssertEqual(Bearing(azimuthDegrees: 210.5).text, #"S 30°30'00" W"#)
    }
}
