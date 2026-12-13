import XCTest
@testable import Parity

final class CheckTests: XCTestCase {
    private func kinds(_ pairs: [(String, String?)], glossary: Glossary? = nil) throws -> [CheckKind] {
        try Fixtures.findings(pairs, glossary: glossary).map(\.kind)
    }

    func testCleanSegmentHasNoFindings() throws {
        XCTAssertEqual(try kinds([("Order 1,250 units.", "Bestellen Sie 1.250 Einheiten.")]), [])
    }

    func testNumbersMatchAcrossNotations() throws {
        XCTAssertEqual(try kinds([("Maximum 10,000 N.", "Maximum 10 000 N."), ("Version 2.5 now.", "Version 2,5 jetzt."),
                                  ("Pay 1,234.56 today.", "Zahlen Sie heute 1.234,56."), ("Pay 9 today.", "Payez ٩ aujourd'hui.")]), [])
    }

    func testNumberMismatchNamesTheNumbers() throws {
        let finding = try XCTUnwrap(Fixtures.findings([("Order 1,250 units by 30 June.", "Bestellen Sie 1.205 Einheiten bis 30. Juni.")]).first)
        XCTAssertEqual(finding.kind, .numbers)
        XCTAssertEqual(finding.severity, .error)
        XCTAssertEqual(finding.sourceMarks, ["1,250"])
        XCTAssertEqual(finding.targetMarks, ["1.205"])
        XCTAssertEqual(finding.detail, "1,250 is in the source but not the target; 1.205 is only in the target.")
    }

    func testRepeatedNumbersAreCounted() throws {
        XCTAssertEqual(try kinds([("Use 2 or 2 more.", "Nutzen Sie 2 oder mehr.")]), [.numbers])
    }

    func testThousandsGroupsDoNotMergeSeparateNumbers() {
        XCTAssertEqual(TextTokens.numbers(in: "3 4").map(\.digits), ["3", "4"])
        XCTAssertEqual(TextTokens.numbers(in: "10 000 m").map(\.digits), ["10000"])
        XCTAssertEqual(TextTokens.numbers(in: "Seite 4.").map(\.digits), ["4"])
    }

    func testMissingAndExtraTags() throws {
        let missing = try XCTUnwrap(Fixtures.findings([(#"Click <g id="1">Save</g>."#, "Klicken Sie auf Speichern.")]).first)
        XCTAssertEqual(missing.kind, .tags)
        XCTAssertEqual(missing.sourceMarks, ["⟨1⟩"])
        XCTAssertEqual(try kinds([("Save now.", #"Jetzt <x id="9"/>speichern."#)]), [.tags])
        XCTAssertEqual(try kinds([(#"<x id="1"/>Open <x id="2"/>file"#, #"<x id="2"/>Datei <x id="1"/>öffnen"#)]), [], "tag order may change")
    }

    func testUntranslatedEmptyAndMissing() throws {
        let findings = try Fixtures.findings([("Hello there", ""), ("Good morning", nil), ("Fine", "  ")])
        XCTAssertEqual(findings.map(\.kind), [.untranslated, .untranslated, .untranslated])
        XCTAssertEqual(findings[1].detail, "No translation.")
        XCTAssertEqual(findings[0].detail, "The translation is empty.")
    }

    func testBlankSourceIsIgnored() throws {
        XCTAssertEqual(try kinds([(" ", nil)]), [])
    }

    func testLinksAndEmailsMustBeCopied() throws {
        let finding = try XCTUnwrap(Fixtures.findings([("Write to help@north.example.", "Schreiben Sie an hilfe@north.example.")]).first)
        XCTAssertEqual(finding.kind, .links)
        XCTAssertEqual(finding.sourceMarks, ["help@north.example"])
        XCTAssertEqual(try kinds([("See https://north.example/a?b=1.", "Siehe https://north.example/a?b=1.")]), [])
    }

    func testSameAsSourceNeedsLetters() throws {
        XCTAssertEqual(try kinds([("Northwind E-Bike", "Northwind E-Bike")]), [.sameAsSource])
        XCTAssertEqual(try kinds([("4.2", "4.2")]), [])
    }

    func testEndPunctuationClassesAcrossScripts() throws {
        XCTAssertEqual(try kinds([("Do you need help?", "Brauchen Sie Hilfe.")]), [.endPunctuation])
        XCTAssertEqual(try kinds([("Do you need help?", "助けが必要ですか？")]), [])
        XCTAssertEqual(try kinds([("Ready.", "準備完了。")]), [])
        XCTAssertEqual(TextTokens.ending(of: "Wait..."), .ellipsis)
        XCTAssertEqual(TextTokens.ending(of: "Go!"), .exclamation)
        XCTAssertEqual(TextTokens.ending(of: "Note:"), .colon)
        XCTAssertEqual(TextTokens.ending(of: "“Done.”"), .stop)
        XCTAssertEqual(TextTokens.ending(of: ""), .none)
    }

    func testSpacing() throws {
        let doubled = try XCTUnwrap(Fixtures.findings([("Free shipping.", "Kostenloser  Versand.")]).first)
        XCTAssertEqual(doubled.kind, .spacing)
        XCTAssertEqual(doubled.detail, "The target has a double space.")
        XCTAssertEqual(try kinds([(" Lead text", "Text vorne")]), [.spacing])
        XCTAssertEqual(try kinds([("Trail text ", "Text hinten")]), [.spacing])
    }

    func testInconsistencyBothWays() throws {
        let findings = try Fixtures.findings([("Battery life", "Akkulaufzeit"), ("Battery life", "Batterielaufzeit"),
                                              ("Start trip", "Fahrt starten"), ("Begin trip", "Fahrt starten")])
        XCTAssertEqual(findings.filter { $0.kind == .inconsistentTarget }.map(\.segment.label), ["1", "2"])
        XCTAssertEqual(findings.filter { $0.kind == .inconsistentSource }.map(\.segment.label), ["3", "4"])
        XCTAssertEqual(findings.first { $0.kind == .inconsistentTarget }?.detail, "Same source, translated differently in segment 2.")
    }

    func testInconsistencyAcrossFilesAndIgnoresUntranslated() throws {
        let a = try XLIFFReader().parse(Fixtures.xliff12([("Battery life", "Akkulaufzeit"), ("Range", "")]), name: "a.xlf")
        let b = try XLIFFReader().parse(Fixtures.xliff12([("Battery life", "Batterielaufzeit"), ("Range", "Reichweite")]), name: "b.xlf")
        let result = try ProofChecker.check([a, b])
        let inconsistent = result.findings.filter { $0.kind == .inconsistentTarget }
        XCTAssertEqual(inconsistent.map(\.segment.fileName), ["a.xlf", "b.xlf"])
        XCTAssertEqual(inconsistent[0].detail, "Same source, translated differently in b.xlf 1.")
        XCTAssertEqual(result.files.map(\.name), ["a.xlf", "b.xlf"])
    }

    func testLongInconsistencyGroupIsSummarised() throws {
        let pairs = (0..<6).map { ("Battery life", Optional("Variante \($0)")) }
        let detail = try XCTUnwrap(Fixtures.findings(pairs).first { $0.kind == .inconsistentTarget }?.detail)
        XCTAssertTrue(detail.hasSuffix("and 2 more."), detail)
    }

    func testGlossaryWholeWordSourceAndCompoundTarget() throws {
        let glossary = Glossary(name: "g.csv", entries: [.init(source: "battery", target: "Akku")])
        XCTAssertEqual(try kinds([("Charge the battery.", "Laden Sie die Batterie.")], glossary: glossary), [.glossary])
        XCTAssertEqual(try kinds([("Battery life", "Akkulaufzeit")], glossary: glossary), [])
        XCTAssertEqual(try kinds([("Batterys are fine.", "Batterien sind gut.")], glossary: glossary), [], "whole words only in the source")
    }

    func testFindingOrderAndStableIDs() throws {
        let first = try ProofChecker.check([Fixtures.read("brochure.en-de.xlf")])
        let second = try ProofChecker.check([Fixtures.read("brochure.en-de.xlf")])
        XCTAssertEqual(first.findings.map(\.id), second.findings.map(\.id))
        XCTAssertEqual(first.findings.map(\.segment.index), first.findings.map(\.segment.index).sorted())
        XCTAssertEqual(Set(first.findings.map(\.id)).count, first.findings.count, "ids are unique")
    }

    func testCheckingIsCancellable() throws {
        let file = try XLIFFReader().parse(Fixtures.xliff12((0..<1_000).map { ("Line \($0)", Optional("Zeile \($0)")) }), name: "c.xlf")
        XCTAssertThrowsError(try ProofChecker.check([file], isCancelled: { true })) { XCTAssertTrue($0 is CancellationError) }
    }

    func testEveryKindHasWordsAndASymbol() {
        for kind in CheckKind.allCases {
            XCTAssertFalse(kind.title.isEmpty)
            XCTAssertFalse(kind.symbol.isEmpty)
        }
        XCTAssertEqual(Severity.allCases.map(\.title), ["Errors", "Check", "Style"])
        XCTAssertTrue(Severity.error < Severity.style)
        XCTAssertEqual(ProofChecker.list(["a", "b", "c"]), "a, b and c")
        XCTAssertEqual(ProofChecker.list([]), "")
    }
}
