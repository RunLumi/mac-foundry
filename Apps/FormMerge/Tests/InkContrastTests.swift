import XCTest
@testable import FormMerge

/// Contrast of the row slug text on its ink, and the VoiceOver summary the slug speaks.
@MainActor
final class InkContrastTests: XCTestCase {
    // Set in setUp/tearDown, which are nonisolated in older XCTest SDKs; XCTest runs them serially with the test.
    nonisolated(unsafe) private var directory: URL!

    override func setUpWithError() throws { directory = try Fixtures.directory() }
    override func tearDownWithError() throws { try? FileManager.default.removeItem(at: directory) }

    func testContrastRatioMatchesWCAGReferenceValues() {
        let white: Ink.RGB = (1, 1, 1), black: Ink.RGB = (0, 0, 0)
        XCTAssertEqual(Ink.contrastRatio(white, black), 21, accuracy: 0.01)
        XCTAssertEqual(Ink.contrastRatio(white, white), 1, accuracy: 0.0001)
        XCTAssertEqual(Ink.contrastRatio(Ink.lightAccentRGB, Ink.lightAccentRGB), 1, accuracy: 0.0001)
        XCTAssertEqual(Ink.contrastRatio(black, white), Ink.contrastRatio(white, black), accuracy: 0.0001)
    }

    func testSlugTextMeetsAAContrastInLightMode() {
        XCTAssertGreaterThanOrEqual(Ink.contrastRatio(Ink.lightOnAccentRGB, Ink.lightAccentRGB), 4.5)
    }

    func testSlugTextMeetsAAContrastInDarkMode() {
        XCTAssertGreaterThanOrEqual(Ink.contrastRatio(Ink.darkOnAccentRGB, Ink.darkAccentRGB), 4.5)
    }

    func testBlankTemplateSlugSaysSo() {
        XCTAssertEqual(WorkspaceModel().slugSummary, "Blank template")
    }

    func testSlugSummaryNamesTheRowAndCount() async throws {
        let model = try await loadedModel(in: directory)
        XCTAssertTrue(model.slugSummary.hasPrefix("Row 1 of "), model.slugSummary)
        XCTAssertTrue(model.slugSummary.contains("of 3"), model.slugSummary)
    }

    func testExcludedRowSlugEndsWithExcluded() async throws {
        let model = try await loadedModel(in: directory)
        model.setIncluded(false, row: 1)
        XCTAssertTrue(model.slugSummary.hasSuffix(", excluded"), model.slugSummary)
    }

    func testRowWithProblemsSlugReportsThem() async throws {
        let model = try await loadedModel(in: directory)
        model.showRow(3)
        await waitUntil("issues") { !model.previewIssues.isEmpty }
        XCTAssertTrue(model.slugSummary.contains("problem"), model.slugSummary)
        XCTAssertTrue(model.slugSummary.hasSuffix("shown blank"), model.slugSummary)
    }

    func testReadyRowSlugEndsWithReady() async throws {
        let model = try await loadedModel(in: directory)
        XCTAssertTrue(model.slugSummary.hasSuffix(", ready"), model.slugSummary)
    }
}
