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
