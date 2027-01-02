import Testing
import Foundation
@testable import FoundryCore

@Test func csvTableParsesQuotesNewlinesAndPadding() throws {
    let table = try CSVTable.parse("\u{FEFF}Name,Note,Amount\r\n\"Doe, Jane\",\"Line 1\nLine \"\"2\"\"\",12.50\r\nSolo\r\n\r\n")
    #expect(table.headers == ["Name", "Note", "Amount"])
    #expect(table.rows == [["Doe, Jane", "Line 1\nLine \"2\"", "12.50"], ["Solo", "", ""]])
}

@Test func csvTableDetectsSemicolonAndTab() throws {
    #expect(try CSVTable.parse("a;b\n1;2").rows == [["1", "2"]])
    #expect(try CSVTable.parse("a\tb\n1\t2").rows == [["1", "2"]])
    #expect(try CSVTable.parse("\"x,y\";b\n1;2").headers == ["x,y", "b"])
}

@Test func csvTableColumnLookupIgnoresCaseAndPunctuation() throws {
    let table = try CSVTable.parse("First Name,start_time\nA,B")
    #expect(table.column("first-name") == 0)
    #expect(table.column("Start Time") == 1)
    #expect(table.column("missing") == nil)
}

@Test func csvTableRejectsMalformedInput() {
    #expect(throws: CSVError.empty) { try CSVTable.parse("") }
    #expect(throws: CSVError.malformedQuote(line: 2)) { try CSVTable.parse("a\n\"open") }
    #expect(throws: CSVError.malformedQuote(line: 2)) { try CSVTable.parse("a\n\"x\"y") }
    #expect(throws: CSVError.extraFields(row: 2)) { try CSVTable.parse("a,b\n1,2,3") }
}

@Test func csvTableRoundTripsThroughEncode() throws {
    let rows = [["Doe, Jane", "say \"hi\"", "two\nlines"], ["plain", "", "x"]]
    let text = CSVTable.encode(headers: ["a", "b", "c"], rows: rows)
    #expect(try CSVTable.parse(text) == CSVTable(headers: ["a", "b", "c"], rows: rows))
}

@Test func csvEncodeNeutralizesFormulasButNotNumbers() throws {
    let text = CSVTable.encode(headers: ["a", "b", "c", "d"], rows: [["=HYPERLINK(\"x\")", "-342.75", "@cmd", "+1 call"]])
    let row = try #require(try CSVTable.parse(text).rows.first)
    #expect(row == ["'=HYPERLINK(\"x\")", "-342.75", "'@cmd", "'+1 call"])
    #expect(try CSVTable.parse(CSVTable.encode(headers: ["a"], rows: [["=1"]], neutralizeFormulas: false)).rows == [["=1"]])
}

@Test func csvEncodeNeutralizesWhitespacePrefixedAndNonDecimalTriggers() throws {
    let tricky = [
        " =HYPERLINK(\"x\")",
        "\t=1+1",
        "\n=1+1",
        "\r=1+1",
        "\r\n=1+1",
        "  \n+cmd|' /C calc'!A0",
        "+inf",
        "-inf",
        "+infinity",
        "-nan",
        "+0x1p4",
        "-0x10",
        "+",
        "-",
        "+.",
        "-."
    ]
    let encoded = CSVTable.encode(headers: tricky.indices.map { "c\($0)" }, rows: [tricky])
    let parsed = try #require(try CSVTable.parse(encoded).rows.first)
    #expect(parsed == tricky.map { "'" + $0 })

    let safe = ["+12.5", "   -342.75", ".5", "-.25", "two\nlines", "   ", ""]
    let safeEncoded = CSVTable.encode(headers: safe.indices.map { "n\($0)" }, rows: [safe])
    #expect(try CSVTable.parse(safeEncoded).rows.first == safe)
}

@Test func csvTableDetectsDelimiterAfterLeadingBlankLinesAndCountsQuotedCR() throws {
    let table = try CSVTable.parse("\r\n\nName;Amount\nAda;42")
    #expect(table.headers == ["Name", "Amount"])
    #expect(table.rows == [["Ada", "42"]])
    #expect(throws: CSVError.malformedQuote(line: 3)) {
        try CSVTable.parse("a\n\"line1\rline2")
    }
}
