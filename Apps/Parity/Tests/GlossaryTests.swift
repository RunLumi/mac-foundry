import XCTest
@testable import Parity

final class GlossaryTests: XCTestCase {
    func testReadsCSVWithHeaderAndQuotes() throws {
        let glossary = try Glossary.read(Fixtures.url("terms.en-de.csv"))
        XCTAssertEqual(glossary.name, "terms.en-de.csv")
        XCTAssertEqual(glossary.entries, [.init(source: "battery", target: "Akku"), .init(source: "E-Bike", target: "E-Bike")])
    }

    func testReadsTSVSkipsBlankAndDuplicateRows() throws {
        let glossary = try Glossary.parse(Data("charger\tLadegerät\n\nonly-one\nCharger\tNetzteil\nframe\tRahmen\n".utf8), name: "t.tsv")
        XCTAssertEqual(glossary.entries.map(\.source), ["charger", "frame"])
    }

    func testQuotedFieldsWithCommasAndEscapedQuotes() {
        XCTAssertEqual(Glossary.split(#""a, b","say ""hi""",c"#), ["a, b", #"say "hi""#, "c"])
        XCTAssertEqual(Glossary.split(#""unterminated"#), ["unterminated"])
    }

    func testErrors() throws {
        XCTAssertThrowsError(try Glossary.parse(Data("source,target\n".utf8), name: "e.csv")) {
            XCTAssertEqual($0 as? Glossary.ReadError, .empty("e.csv"))
        }
        XCTAssertThrowsError(try Glossary.parse(Data(count: Glossary.maxBytes + 1), name: "big.csv")) {
            XCTAssertEqual($0 as? Glossary.ReadError, .tooLarge("big.csv"))
        }
        XCTAssertThrowsError(try Glossary.read(Fixtures.url("missing.csv"))) {
            XCTAssertEqual($0 as? Glossary.ReadError, .unreadable("missing.csv"))
        }
        XCTAssertThrowsError(try Glossary.parse(Data([0xFF, 0xD8, 0xFF]), name: "bin.csv"))
        XCTAssertThrowsError(try Glossary.read(Fixtures.url("brochure.en-de.xlf"))) {
            XCTAssertEqual($0 as? Glossary.ReadError, .unsupported("brochure.en-de.xlf"))
        }
        for error in [Glossary.ReadError.unreadable("a"), .unsupported("a"), .tooLarge("a"), .empty("a")] {
            XCTAssertNotNil(error.errorDescription)
            XCTAssertNotNil(error.recoverySuggestion)
        }
    }

    func testEntryCapIsEnforced() throws {
        let rows = (0..<(Glossary.maxEntries + 10)).map { "term\($0),Begriff\($0)" }.joined(separator: "\n")
        XCTAssertEqual(try Glossary.parse(Data(rows.utf8), name: "many.csv").entries.count, Glossary.maxEntries)
    }

    func testTargetMatchIgnoresCaseAndAccents() {
        let glossary = Glossary(name: "g", entries: [.init(source: "settings", target: "Réglages")])
        XCTAssertTrue(glossary.violations(source: "Open Settings", target: "Ouvrez les reglages").isEmpty)
        XCTAssertEqual(glossary.violations(source: "Open Settings", target: "Ouvrez les paramètres").count, 1)
    }

    func testSemicolonCSVByteOrderMarkAndUTF16() throws {
        let semicolon = try Glossary.parse(Data("\u{FEFF}source;target\nbattery;Akku\n".utf8), name: "de.csv")
        XCTAssertEqual(semicolon.entries, [.init(source: "battery", target: "Akku")])
        var utf16 = Data([0xFF, 0xFE])
        utf16.append("pedal,Pedal\n".data(using: .utf16LittleEndian)!)
        XCTAssertEqual(try Glossary.parse(utf16, name: "u16.csv").entries.map(\.source), ["pedal"])
        XCTAssertThrowsError(try Glossary.parse(Data([0x62, 0xE9, 0x2C, 0x41, 0x0A]), name: "latin1.csv"), "not UTF-8 and no BOM")
    }

    func testSymbolTermsMatchAsWholeTerms() {
        let glossary = Glossary(name: "g", entries: [.init(source: "C++", target: "C++"), .init(source: ".NET", target: ".NET")])
        XCTAssertEqual(glossary.violations(source: "Written in C++ today", target: "Heute in C geschrieben").map(\.source), ["C++"])
        XCTAssertEqual(glossary.violations(source: "Uses .NET 8", target: "Nutzt das Framework 8").map(\.source), [".NET"])
        XCTAssertTrue(glossary.violations(source: "ABC++ is different", target: "anders").isEmpty)
        var copy = glossary
        copy.entries = [.init(source: "frame", target: "Rahmen")]
        XCTAssertEqual(copy.violations(source: "The frame", target: "Der Bügel").count, 1, "index follows edited entries")
        XCTAssertNotEqual(copy, glossary)
    }
}
