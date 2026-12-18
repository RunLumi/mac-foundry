import XCTest
@testable import PrintPreflight

final class ReportCriteriaTests: XCTestCase {
    /// 2026-12-18 15:40 UTC, built from components so the test does not depend on a raw timestamp.
    private func fixedDate() throws -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "UTC"))
        return try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 18, hour: 15, minute: 40)))
    }

    private func utc() throws -> TimeZone {
        try XCTUnwrap(TimeZone(identifier: "UTC"))
    }

    func testMmTextWholeNumbersHaveNoDecimals() {
        XCTAssertEqual(ReportCriteria.mmText(3), "3")
        XCTAssertEqual(ReportCriteria.mmText(3.0), "3")
        XCTAssertEqual(ReportCriteria.mmText(0), "0")
    }

    func testMmTextTrimsTrailingZeros() {
        XCTAssertEqual(ReportCriteria.mmText(2.5), "2.5")
        XCTAssertEqual(ReportCriteria.mmText(215.9), "215.9")
        XCTAssertEqual(ReportCriteria.mmText(0.25), "0.25")
        XCTAssertEqual(ReportCriteria.mmText(279.4), "279.4")
    }

    func testLineForAnySize() {
        XCTAssertEqual(ReportCriteria.line(bleed: 3, width: 0, height: 0),
                       "Minimum bleed: 3 mm · Target trim: any size")
    }

    func testLineForNamedPreset() {
        XCTAssertEqual(ReportCriteria.line(bleed: 3, width: 210, height: 297),
                       "Minimum bleed: 3 mm · Target trim: A4 (210 × 297 mm)")
        XCTAssertEqual(ReportCriteria.line(bleed: 3, width: 215.9, height: 279.4),
                       "Minimum bleed: 3 mm · Target trim: US Letter (215.9 × 279.4 mm)")
    }

    func testLineForCustomSize() {
        XCTAssertEqual(ReportCriteria.line(bleed: 3, width: 200, height: 300),
                       "Minimum bleed: 3 mm · Target trim: 200 × 300 mm")
        // Landscape A4 is not a named preset, so it prints as custom dimensions.
        XCTAssertEqual(ReportCriteria.line(bleed: 2.5, width: 297, height: 210),
                       "Minimum bleed: 2.5 mm · Target trim: 297 × 210 mm")
    }

    func testFileNameWithReferenceIsCleaned() throws {
        XCTAssertEqual(
            ReportCriteria.fileName(reference: "Spring Flyers / Q1: v2\n", date: try fixedDate(), timeZone: try utc()),
            "Preflight-Review-Spring-Flyers-Q1-v2-2026-12-18")
    }

    func testFileNameWithEmptyReferenceOmitsReferencePart() throws {
        XCTAssertEqual(
            ReportCriteria.fileName(reference: "   ", date: try fixedDate(), timeZone: try utc()),
            "Preflight-Review-2026-12-18")
    }

    func testFileNameWithOnlySymbolsOmitsReferencePart() throws {
        XCTAssertEqual(
            ReportCriteria.fileName(reference: "///", date: try fixedDate(), timeZone: try utc()),
            "Preflight-Review-2026-12-18")
    }

    func testFileNameCapsReferenceAtEightyCharacters() throws {
        let reference = String(repeating: "a", count: 200)
        XCTAssertEqual(
            ReportCriteria.fileName(reference: reference, date: try fixedDate(), timeZone: try utc()),
            "Preflight-Review-" + String(repeating: "a", count: 80) + "-2026-12-18")
    }

    func testFileNameTrimsHyphenLeftByCap() throws {
        // The 80th character would be the hyphen that replaced the space, so the cap must not leave it dangling.
        let reference = String(repeating: "a", count: 79) + " bbb"
        XCTAssertEqual(
            ReportCriteria.fileName(reference: reference, date: try fixedDate(), timeZone: try utc()),
            "Preflight-Review-" + String(repeating: "a", count: 79) + "-2026-12-18")
    }

    func testFileNameKeepsUnicodeLetters() throws {
        XCTAssertEqual(
            ReportCriteria.fileName(reference: "Café Ünïcode", date: try fixedDate(), timeZone: try utc()),
            "Preflight-Review-Café-Ünïcode-2026-12-18")
    }

    func testFileNameKeepsUnderscoresAndHyphens() throws {
        XCTAssertEqual(
            ReportCriteria.fileName(reference: "-job_07-", date: try fixedDate(), timeZone: try utc()),
            "Preflight-Review-job_07-2026-12-18")
    }

    func testFileNameUsesGivenTimeZone() throws {
        // 15:40 UTC is already 2026-12-19 in Tokyo.
        XCTAssertEqual(
            ReportCriteria.fileName(reference: "", date: try fixedDate(),
                                    timeZone: try XCTUnwrap(TimeZone(identifier: "Asia/Tokyo"))),
            "Preflight-Review-2026-12-19")
    }

    func testMadeLineFormat() throws {
        XCTAssertEqual(ReportCriteria.madeLine(try fixedDate(), timeZone: try utc()),
                       "Made: 2026-12-18 15:40")
    }

    func testMadeLineUsesGivenTimeZone() throws {
        // New York is UTC-5 in December.
        XCTAssertEqual(
            ReportCriteria.madeLine(try fixedDate(),
                                    timeZone: try XCTUnwrap(TimeZone(identifier: "America/New_York"))),
            "Made: 2026-12-18 10:40")
    }
}
