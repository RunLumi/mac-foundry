import XCTest
@testable import Draw

final class MoneyTests: XCTestCase {
    func testFormatsGroupedAndAccountingNegatives() {
        XCTAssertEqual(Money.format(0), "$0.00")
        XCTAssertEqual(Money.format(5), "$0.05")
        XCTAssertEqual(Money.format(123_456_789), "$1,234,567.89")
        XCTAssertEqual(Money.format(-150_000), "($1,500.00)")
        XCTAssertEqual(Money.plain(-150_005), "-1500.05")
        XCTAssertEqual(Money.cell(-99), "(0.99)")
        XCTAssertEqual(Money.spoken(-12_345), "minus 123 dollars 45 cents")
    }

    func testParsesCommonSpreadsheetForms() {
        XCTAssertEqual(Money.parse("$1,234.50"), 123_450)
        XCTAssertEqual(Money.parse("1234"), 123_400)
        XCTAssertEqual(Money.parse(" (500) "), -50_000)
        XCTAssertEqual(Money.parse("-500.5"), -50_050)
        XCTAssertEqual(Money.parse("−12"), -1_200)
        XCTAssertEqual(Money.parse(".5"), 50)
        XCTAssertEqual(Money.parse("+7"), 700)
        XCTAssertEqual(Money.parse("1,000,000"), 100_000_000)
    }

    func testRejectsMalformedAmounts() {
        for bad in ["", "  ", "abc", "1.234", "1,23,4", "1..2", "$", "--5", "(−5)", "12%", "1e5", "9,999,999,999,999", "1,2345", ".", "٣"] {
            XCTAssertNil(Money.parse(bad), bad)
        }
        XCTAssertEqual(Money.parse("9,999,999,999.99"), Money.limit)
        XCTAssertNil(Money.parse("10,000,000,000.00"))
    }

    func testPercentParsingAndText() {
        XCTAssertEqual(Money.parsePercentBP("45%"), 4500)
        XCTAssertEqual(Money.parsePercentBP("12.5 %"), 1250)
        XCTAssertEqual(Money.parsePercentBP("100%"), 10_000)
        XCTAssertEqual(Money.parsePercentBP("-5%"), -500)
        XCTAssertEqual(Money.parsePercentBP("0.25%"), 25)
        XCTAssertNil(Money.parsePercentBP("45"))
        XCTAssertNil(Money.parsePercentBP("1.234%"))
        XCTAssertNil(Money.parsePercentBP("%"))
        XCTAssertNil(Money.parsePercentBP("999999%"))
        XCTAssertEqual(Money.percentText(4500), "45%")
        XCTAssertEqual(Money.percentText(1250), "12.5%")
        XCTAssertEqual(Money.percentText(1205), "12.05%")
        XCTAssertEqual(Money.percentText(-500), "-5%")
    }

    func testShareRoundsHalfAwayFromZero() {
        XCTAssertEqual(Money.share(of: 10_000, bp: 1000), 1_000)
        XCTAssertEqual(Money.share(of: 5, bp: 1000), 1)       // 0.5 → 1
        XCTAssertEqual(Money.share(of: 4, bp: 1000), 0)       // 0.4 → 0
        XCTAssertEqual(Money.share(of: -5, bp: 1000), -1)
        XCTAssertEqual(Money.share(of: Money.limit, bp: 10_000), Money.limit)
        XCTAssertEqual(Money.share(of: Cents.max, bp: 10_000), Money.limit, "overflow is clamped, not trapped")
        XCTAssertEqual(Money.share(of: Cents.min, bp: 10_000), -Money.limit)
    }

    func testBasisPoints() {
        XCTAssertEqual(Money.basisPoints(of: 450, in: 1000), 4500)
        XCTAssertEqual(Money.basisPoints(of: 1, in: 3), 3333)
        XCTAssertEqual(Money.basisPoints(of: 2, in: 3), 6667)
        XCTAssertNil(Money.basisPoints(of: 100, in: 0))
        XCTAssertNil(Money.basisPoints(of: Cents.max, in: 1))
    }

    func testCellValue() {
        XCTAssertEqual(CellValue.parse(""), .empty)
        XCTAssertEqual(CellValue.parse("  "), .empty)
        XCTAssertEqual(CellValue.parse("60%"), .percentBP(6000))
        XCTAssertEqual(CellValue.parse("$1,200"), .amount(120_000))
        XCTAssertNil(CellValue.parse("sixty"))
        XCTAssertNil(CellValue.parse("6o%"))
    }
}
