import XCTest
@testable import Traverse

/// Performance budgets (G09) and file resilience (G08) added in the hardening pass.
/// Budgets are generous upper bounds for CI machines; measured timings are printed as
/// `TRAVERSE TIMING` lines and recorded in RELEASE-EVIDENCE.md.
final class PerformanceBudgetTests: XCTestCase {
    /// A closed regular polygon with `sides` calls, written the way deeds write them.
    static func polygon(sides: Int, typo: Bool = false) -> String {
        var text = "SYNTHETIC. Beginning at a pin;"
        for index in 0..<sides {
            let azimuth = Double(index) * 360 / Double(sides) + 0.5
            var bearing = Bearing(azimuthDegrees: azimuth)
            if typo && index == sides / 2 { bearing.north.toggle() }
            text += " thence \(bearing.text) 125.00 feet to an iron rod;"
        }
        return text + " to the point of beginning."
    }

    private func time(_ label: String, budget: Double, _ work: () async throws -> Void) async rethrows {
        let start = ContinuousClock.now
        try await work()
        let seconds = Double((ContinuousClock.now - start).components.attoseconds) / 1e18
            + Double((ContinuousClock.now - start).components.seconds)
        print("TRAVERSE TIMING \(label): \(String(format: "%.4f", seconds)) s (budget \(budget) s)")
        XCTAssertLessThan(seconds, budget, label)
    }

    func testTypicalDescriptionIsInteractive() async throws {
        let text = Self.polygon(sides: 12, typo: true)
        try await time("12-call check + typo search", budget: 0.25) {
            let check = try DescriptionCheck.run(text, threshold: 10_000)
            XCTAssertEqual(check.verdict, .open)
            let suggestions = try await TypoSearch.suggestions(for: check)
            XCTAssertFalse(suggestions.isEmpty)
        }
    }

    func testHundredCallDescription() async throws {
        let text = Self.polygon(sides: 100, typo: true)
        try await time("100-call check + typo search", budget: 1.0) {
            let check = try DescriptionCheck.run(text, threshold: 10_000)
            XCTAssertEqual(check.parsed.calls.count, 100)
            _ = try await TypoSearch.suggestions(for: check)
        }
    }

    func testTwoThousandCallFigureCheck() async throws {
        let text = Self.polygon(sides: 2_000)
        try await time("2,000-call check incl. self-crossing test", budget: 10.0) {
            let check = try DescriptionCheck.run(text, threshold: 10_000)
            XCTAssertEqual(check.figure, .simple)
        }
    }

    func testReportForHundredCalls() async throws {
        let text = Self.polygon(sides: 100)
        let check = try DescriptionCheck.run(text, threshold: 10_000)
        try await time("100-call PDF report + read-back", budget: 3.0) {
            let data = try ClosureReport.pdfData(for: check, title: "Benchmark", source: text)
            XCTAssertTrue(try ClosureReport.verify(pdf: data, check: check))
        }
    }
}

final class FileResilienceTests: XCTestCase {
    private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("TraverseResilience-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        if let items = try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) {
            for item in items { try? FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: item.path) }
        }
        try? FileManager.default.removeItem(at: directory)
    }

    func testUnreadableFileFailsWithoutChangingIt() throws {
        let url = directory.appendingPathComponent("locked.txt")
        try Fixtures.rectangle.write(to: url, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o000], ofItemAtPath: url.path)
        XCTAssertThrowsError(try DescriptionImport.text(from: url)) { error in
            XCTAssertEqual(error as? DescriptionImport.Failure, .unreadable)
        }
        try FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: url.path)
        XCTAssertEqual(try String(contentsOf: url, encoding: .utf8), Fixtures.rectangle)
    }

    func testFolderIsRejected() {
        XCTAssertThrowsError(try DescriptionImport.text(from: directory)) { error in
            XCTAssertEqual(error as? DescriptionImport.Failure, .unreadable)
        }
    }

    func testEmptyFilesAreHandled() throws {
        let text = directory.appendingPathComponent("empty.txt")
        try Data().write(to: text)
        XCTAssertEqual(try DescriptionImport.text(from: text), "")
        let pdf = directory.appendingPathComponent("empty.pdf")
        try Data().write(to: pdf)
        XCTAssertThrowsError(try DescriptionImport.text(from: pdf)) { error in
            XCTAssertEqual(error as? DescriptionImport.Failure, .unreadable)
        }
    }

    func testLatin1TextIsReadNotRejected() throws {
        let url = directory.appendingPathComponent("legacy.txt")
        try XCTUnwrap("thence N 10°00'00\" E 100 feet;".data(using: .windowsCP1252)).write(to: url)
        let text = try DescriptionImport.text(from: url)
        XCTAssertEqual(try DescriptionParser.parse(text).calls.count, 1)
    }

    func testDocumentWithTruncatedJSONIsRefused() throws {
        let data = try TraverseDocument(text: Fixtures.rectangle).encoded()
        XCTAssertThrowsError(try TraverseDocument(data: data.prefix(data.count / 2)))
    }
}
