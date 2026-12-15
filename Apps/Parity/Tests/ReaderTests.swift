import XCTest
@testable import Parity

final class ReaderTests: XCTestCase {
    func testReadsXLIFF12UnitsAndSkipsLockedUnits() throws {
        let file = try Fixtures.read("brochure.en-de.xlf")
        XCTAssertEqual(file.version, "1.2")
        XCTAssertEqual(file.sourceLanguage, "en-US")
        XCTAssertEqual(file.targetLanguage, "de-DE")
        XCTAssertEqual(file.segments.count, 13)
        XCTAssertEqual(file.skippedUnits, 1)
        XCTAssertFalse(file.segments.contains { $0.unitID == "12" })
        XCTAssertEqual(file.segments.map(\.index), Array(1...13))
    }

    func testInlineTagsBecomeTagsAndNativeCodeIsNotText() throws {
        let file = try Fixtures.read("brochure.en-de.xlf")
        let click = try XCTUnwrap(file.segments.first { $0.unitID == "3" })
        XCTAssertEqual(click.source.tags, [InlineTag(kind: "g", id: "1")])
        XCTAssertEqual(click.source.plain, "Click Save to continue.")
        XCTAssertEqual(click.source.display, "Click ⟨1⟩Save to continue.")
        let press = try XCTUnwrap(file.segments.first { $0.unitID == "14" })
        XCTAssertFalse(press.source.plain.contains("br"), "ph content is native code, not translatable text")
        XCTAssertEqual(press.source.tags, [InlineTag(kind: "ph", id: "4")])
    }

    func testEmptyAndMissingTargetsAreDistinguished() throws {
        let file = try Fixtures.read("brochure.en-de.xlf")
        let empty = try XCTUnwrap(file.segments.first { $0.unitID == "5" })
        XCTAssertNotNil(empty.target)
        XCTAssertTrue(empty.target!.isBlank)
        let missing = try Fixtures.segments([("Hello", nil)])
        XCTAssertNil(missing[0].target)
    }

    func testReadsXLIFF2SegmentsAndLanguages() throws {
        let file = try Fixtures.read("manual.en-fr.xlf")
        XCTAssertEqual(file.version, "2.0")
        XCTAssertEqual(file.sourceLanguage, "en-US")
        XCTAssertEqual(file.targetLanguage, "fr-FR")
        XCTAssertEqual(file.segments.map(\.label), ["u1/s1", "u1/s2", "u2/s3"])
        XCTAssertEqual(file.skippedUnits, 1)
        let tags = file.segments[2]
        XCTAssertEqual(tags.source.tags, [InlineTag(kind: "pc", id: "1"), InlineTag(kind: "ph", id: "2")])
        XCTAssertEqual(tags.target?.plain, "Ouvrez Réglages et appuyez sur .")
    }

    func testReadsSegSourceMarkSegmentation() throws {
        let file = try Fixtures.read("handbook.en-es.sdlxliff")
        XCTAssertEqual(file.segments.map(\.label), ["a1/1", "a1/2"])
        XCTAssertEqual(file.segments[1].source.plain, "Returns take 14 days.")
        XCTAssertEqual(file.segments[1].target?.plain, "Las devoluciones tardan 41 días.")
    }

    func testNestedMarkInsideSegmentMarkStaysInTheSegment() throws {
        let xml = """
        <xliff version="1.2"><file source-language="en" target-language="de"><body><trans-unit id="1">
        <source>A b</source><seg-source><mrk mtype="seg" mid="1">A <mrk mtype="term">b</mrk> c</mrk></seg-source>
        <target><mrk mtype="seg" mid="1">A <mrk mtype="term">b</mrk> c</mrk></target></trans-unit></body></file></xliff>
        """
        let file = try XLIFFReader().parse(Data(xml.utf8), name: "n.xlf")
        XCTAssertEqual(file.segments.count, 1)
        XCTAssertEqual(file.segments[0].source.plain, "A b c")
        XCTAssertEqual(file.segments[0].target?.plain, "A b c")
    }

    func testMalformedFileReportsLine() {
        XCTAssertThrowsError(try Fixtures.read("truncated.xlf")) { error in
            guard case XLIFFReadError.malformed(let name, let line, _) = error else { return XCTFail("\(error)") }
            XCTAssertEqual(name, "truncated.xlf")
            XCTAssertGreaterThan(line, 0)
            XCTAssertNotNil((error as? LocalizedError)?.recoverySuggestion)
        }
    }

    func testNonXLIFFIsRejected() {
        XCTAssertThrowsError(try Fixtures.read("not-xliff.xml")) { XCTAssertEqual($0 as? XLIFFReadError, .notXLIFF("not-xliff.xml")) }
        XCTAssertThrowsError(try XLIFFReader().parse(Data("not xml".utf8), name: "a.xlf")) {
            XCTAssertEqual($0 as? XLIFFReadError, .notXLIFF("a.xlf"))
        }
    }

    func testUnsupportedVersionAndNoSegments() {
        let v3 = Data(#"<xliff version="3.0"><file/></xliff>"#.utf8)
        XCTAssertThrowsError(try XLIFFReader().parse(v3, name: "v.xlf")) {
            XCTAssertEqual($0 as? XLIFFReadError, .unsupportedVersion("v.xlf", "3.0"))
        }
        let none = Data(#"<xliff version="1.2"><file source-language="en" target-language="de"><body/></file></xliff>"#.utf8)
        XCTAssertThrowsError(try XLIFFReader().parse(none, name: "e.xlf")) { XCTAssertEqual($0 as? XLIFFReadError, .noSegments("e.xlf")) }
    }

    func testMissingFileIsUnreadable() {
        XCTAssertThrowsError(try XLIFFReader().read(Fixtures.url("does-not-exist.xlf"))) {
            XCTAssertEqual($0 as? XLIFFReadError, .unreadable("does-not-exist.xlf"))
        }
    }

    func testSizeSegmentAndCharacterLimitsAreEnforced() throws {
        var small = XLIFFReader()
        small.maxBytes = 100
        XCTAssertThrowsError(try small.read(Fixtures.url("brochure.en-de.xlf"))) {
            guard case XLIFFReadError.tooLarge = $0 else { return XCTFail("\($0)") }
        }
        var few = XLIFFReader()
        few.maxSegments = 2
        XCTAssertThrowsError(try few.parse(Fixtures.xliff12([("a b", "c d"), ("e f", "g h"), ("i j", "k l")]), name: "m.xlf")) {
            XCTAssertEqual($0 as? XLIFFReadError, .tooManySegments("m.xlf", limit: 2))
        }
        var short = XLIFFReader()
        short.maxCharacters = 10
        XCTAssertThrowsError(try short.parse(Fixtures.xliff12([("a much longer sentence", "x")]), name: "c.xlf")) {
            guard case XLIFFReadError.tooLarge = $0 else { return XCTFail("\($0)") }
        }
    }

    func testCancellationStopsALargeFile() {
        let pairs = (0..<3_000).map { ("Line \($0) of text", Optional("Zeile \($0)")) }
        let data = Fixtures.xliff12(pairs)
        XCTAssertThrowsError(try XLIFFReader().parse(data, name: "big.xlf", isCancelled: { true })) {
            XCTAssertEqual($0 as? XLIFFReadError, .cancelled)
        }
    }

    func testLargeFileStaysBoundedAndFast() throws {
        let pairs = (0..<20_000).map { ("Order \($0) units of item \($0 * 7).", Optional("Bestellen Sie \($0) Einheiten von Artikel \($0 * 7).")) }
        let data = Fixtures.xliff12(pairs)
        let start = Date()
        let file = try XLIFFReader().parse(data, name: "big.xlf")
        let result = try ProofChecker.check([file])
        XCTAssertEqual(file.segments.count, 20_000)
        XCTAssertTrue(result.findings.isEmpty)
        XCTAssertLessThan(Date().timeIntervalSince(start), 20, "20,000 segments should read and check in seconds")
    }

    func testExternalEntitiesAreNotResolved() throws {
        let xml = """
        <?xml version="1.0"?><!DOCTYPE xliff [<!ENTITY ext SYSTEM "file:///etc/hosts">]>
        <xliff version="1.2"><file source-language="en" target-language="de"><body>
        <trans-unit id="1"><source>Hi &ext;</source><target>Hallo</target></trans-unit></body></file></xliff>
        """
        if let file = try? XLIFFReader().parse(Data(xml.utf8), name: "x.xlf") {
            XCTAssertFalse(file.segments[0].source.plain.contains("localhost"))
        }
    }

    func testCDATAIsText() throws {
        let xml = #"<xliff version="1.2"><file source-language="en" target-language="de"><body><trans-unit id="1"><source><![CDATA[A & B]]></source><target>A &amp; B</target></trans-unit></body></file></xliff>"#
        let file = try XLIFFReader().parse(Data(xml.utf8), name: "c.xlf")
        XCTAssertEqual(file.segments[0].source.plain, "A & B")
        XCTAssertEqual(file.segments[0].target?.plain, "A & B")
    }

    func testErrorMessagesNameTheFile() {
        let errors: [XLIFFReadError] = [.unreadable("a"), .tooLarge("a", limitMB: 1), .notXLIFF("a"), .unsupportedVersion("a", "3"),
                                         .malformed("a", line: 2, reason: "x"), .tooManySegments("a", limit: 2), .noSegments("a")]
        for error in errors {
            XCTAssertTrue(error.errorDescription!.contains("“a”"), "\(error)")
            XCTAssertNotNil(error.recoverySuggestion)
        }
        XCTAssertNotNil(XLIFFReadError.cancelled.errorDescription)
        XCTAssertNil(XLIFFReadError.cancelled.recoverySuggestion)
    }
}

/// Regressions from the 2026-12-13 code and security reviews.
final class ReviewRegressionTests: XCTestCase {
    func testAltTransMatchesLockedGroupsAndCommentsAreNotChecked() throws {
        let file = try Fixtures.read("catalog.en-it.mqxliff")
        XCTAssertEqual(file.segments.map(\.unitID), ["1", "2", "4"])
        XCTAssertEqual(file.skippedUnits, 1)
        let first = file.segments[0]
        XCTAssertEqual(first.source.plain, "Delivery in 3 days.", "alt-trans source must not be merged")
        XCTAssertTrue(first.target?.isBlank ?? false, "alt-trans target must not fill the real target")
        XCTAssertEqual(file.segments[1].source.tags, [], "a comment mark is not a tag")
        XCTAssertEqual(file.segments[1].source.plain, "Two wheels included.")
        let result = try ProofChecker.check([file])
        XCTAssertEqual(result.findings.map(\.kind), [.untranslated])
    }

    func testTargetWithoutSegmentMarksIsComparedAsOneUnit() throws {
        let unit = try XCTUnwrap(Fixtures.read("catalog.en-it.mqxliff").segments.last)
        XCTAssertEqual(unit.label, "4")
        XCTAssertEqual(unit.source.plain, "Pick a size. Then pick a colour.")
        XCTAssertEqual(unit.target?.plain, "Scegli una taglia. Poi scegli un colore.")
    }

    func testRepeatedUnitIDsGetDistinctFindingIDs() throws {
        let xml = """
        <xliff version="1.2"><file source-language="en" target-language="de"><body>
        <trans-unit id="1"><source>Hello there</source><target></target></trans-unit></body></file>
        <file source-language="en" target-language="de"><body>
        <trans-unit id="1"><source>Good night</source><target></target></trans-unit></body></file></xliff>
        """
        let result = try ProofChecker.check([XLIFFReader().parse(Data(xml.utf8), name: "dup.xlf")])
        XCTAssertEqual(result.findings.count, 2)
        XCTAssertEqual(Set(result.findings.map(\.id)).count, 2)
    }

    func testEntityDeclarationsAndLongAttributesAreRefused() {
        let lol = """
        <?xml version="1.0"?><!DOCTYPE x [<!ENTITY a "aaaaaaaaaa"><!ENTITY b "&a;&a;&a;&a;&a;&a;&a;&a;&a;&a;">]>
        <xliff version="1.2"><file><body><trans-unit id="1"><source>&b;</source></trans-unit></body></file></xliff>
        """
        XCTAssertThrowsError(try XLIFFReader().parse(Data(lol.utf8), name: "lol.xlf")) {
            guard case XLIFFReadError.malformed = $0 else { return XCTFail("\($0)") }
        }
        let long = #"<xliff version="1.2"><file><body><trans-unit id="\#(String(repeating: "9", count: 300))"><source>a b</source></trans-unit></body></file></xliff>"#
        XCTAssertThrowsError(try XLIFFReader().parse(Data(long.utf8), name: "long.xlf")) {
            guard case XLIFFReadError.malformed = $0 else { return XCTFail("\($0)") }
        }
    }

    func testElementCapAndNonRegularFiles() throws {
        var reader = XLIFFReader()
        reader.maxElements = 10
        XCTAssertThrowsError(try reader.parse(Fixtures.xliff12((0..<10).map { _ in ("a b", Optional("c d")) }), name: "e.xlf")) {
            guard case XLIFFReadError.tooLarge = $0 else { return XCTFail("\($0)") }
        }
        XCTAssertThrowsError(try XLIFFReader().read(Fixtures.folder)) {
            XCTAssertEqual($0 as? XLIFFReadError, .unreadable("Fixtures"))
        }
    }

    func testHostileLongRunsStayFast() throws {
        let letters = String(repeating: "a", count: 400_000)
        let digits = String(repeating: "1", count: 200_000)
        let start = Date()
        XCTAssertTrue(TextTokens.links(in: letters).isEmpty)
        XCTAssertEqual(TextTokens.numbers(in: digits).count, 1)
        let many = String(repeating: "x@y ", count: 50_000)
        XCTAssertTrue(TextTokens.links(in: many).isEmpty)
        XCTAssertLessThan(Date().timeIntervalSince(start), 5)
    }

    func testManySmallTextChunksMergeInLinearTime() {
        let pieces = Array(repeating: Piece.text("a&"), count: 300_000)
        let start = Date()
        let text = SegmentText(pieces)
        XCTAssertEqual(text.pieces.count, 1)
        XCTAssertEqual(text.plain.count, 600_000)
        XCTAssertLessThan(Date().timeIntervalSince(start), 5)
    }

    func testLargeInconsistencyGroupIsLinear() throws {
        let pairs = (0..<20_000).map { ("Battery life", Optional("Variante \($0)")) }
        let file = try XLIFFReader().parse(Fixtures.xliff12(pairs), name: "g.xlf")
        let start = Date()
        let findings = ProofChecker.consistency(file.segments)
        XCTAssertEqual(findings.count, 20_000)
        XCTAssertLessThan(Date().timeIntervalSince(start), 10)
    }

    func testLargeGlossaryAgainstManySegmentsIsFast() throws {
        let entries = (0..<20_000).map { Glossary.Entry(source: "term\($0)", target: "Begriff\($0)") }
        let glossary = Glossary(name: "big.csv", entries: entries)
        let pairs = (0..<5_000).map { ("Use term\($0 % 50) here", Optional("Hier Begriff\($0 % 50) nutzen")) }
        let file = try XLIFFReader().parse(Fixtures.xliff12(pairs), name: "t.xlf")
        let start = Date()
        let result = try ProofChecker.check([file], glossary: glossary)
        XCTAssertTrue(result.findings.allSatisfy { $0.kind != .glossary })
        XCTAssertLessThan(Date().timeIntervalSince(start), 10)
    }
}
