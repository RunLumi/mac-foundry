import XCTest
import SwiftUI
import PDFKit
import CoreGraphics
import FoundryDocuments
import FoundryUI
@testable import PrintPreflight

@MainActor
final class PreflightModelTests: XCTestCase {
    private var temp: URL!

    override func setUpWithError() throws {
        temp = FileManager.default.temporaryDirectory.appendingPathComponent("PreflightModelTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: temp, withIntermediateDirectories: true)
    }
    override func tearDownWithError() throws { try? FileManager.default.removeItem(at: temp) }

    private struct Boom: LocalizedError { var errorDescription: String? { "Boom happened." } }

    private func finding(_ level: PreflightFinding.Level, _ message: String = "m") -> PreflightFinding {
        PreflightFinding(level: level, file: "a.pdf", page: 1, message: message)
    }

    /// One-page synthetic PDF, 200 x 300 pt media box, with the given trim and bleed boxes.
    private func writePDF(named name: String, trim: CGRect, bleed: CGRect) throws -> URL {
        let url = temp.appendingPathComponent(name)
        var media = CGRect(x: 0, y: 0, width: 200, height: 300)
        let context = try XCTUnwrap(CGContext(url as CFURL, mediaBox: &media, nil))
        var trimBox = trim, bleedBox = bleed
        context.beginPDFPage([
            kCGPDFContextTrimBox: NSData(bytes: &trimBox, length: MemoryLayout<CGRect>.size),
            kCGPDFContextBleedBox: NSData(bytes: &bleedBox, length: MemoryLayout<CGRect>.size)
        ] as CFDictionary)
        context.endPDFPage()
        context.closePDF()
        return url
    }

    func testStartsEmptyWithDefaultSpecification() {
        let model = PreflightModel()
        XCTAssertTrue(model.files.isEmpty)
        XCTAssertTrue(model.findings.isEmpty)
        XCTAssertEqual(model.bleed, 3.0)
        XCTAssertEqual(model.targetWidth, 0)
        XCTAssertEqual(model.targetHeight, 0)
        XCTAssertFalse(model.busy)
        XCTAssertNil(model.error)
        XCTAssertNil(model.report)
    }

    func testInspectPassesSpecificationAndPublishesFindings() async {
        let seen = LockedBox<[Double]>([])
        let model = PreflightModel(inspector: { urls, bleed, w, h in
            seen.set([bleed, w, h, Double(urls.count)])
            return [PreflightFinding(level: .warning, file: "a.pdf", page: 2, message: "x")]
        })
        model.files = [temp]
        model.bleed = 5; model.targetWidth = 210; model.targetHeight = 297
        model.inspect()
        XCTAssertTrue(model.busy)
        XCTAssertTrue(model.findings.isEmpty)
        await model.work?.value
        XCTAssertFalse(model.busy)
        XCTAssertEqual(seen.get(), [5, 210, 297, 1])
        XCTAssertEqual(model.findings.count, 1)
        XCTAssertEqual(model.checkedCriteria, "Minimum bleed: 5.0 mm; target trim: 210.0 × 297.0 mm (0 × 0 = any)")
    }

    func testInspectFailureShowsErrorAndLeavesNoStaleFindings() async {
        let model = PreflightModel(inspector: { _, _, _, _ in throw Boom() })
        model.findings = [finding(.warning)]
        model.inspect()
        await model.work?.value
        XCTAssertEqual(model.error, "Boom happened.")
        XCTAssertTrue(model.findings.isEmpty)
        XCTAssertFalse(model.busy)
    }

    func testCancelStopsInspectionWithoutErrorOrFindings() async {
        let model = PreflightModel(inspector: { _, _, _, _ in
            try await Task.sleep(for: .seconds(60))
            return [PreflightFinding(level: .warning, file: "late.pdf", page: nil, message: "must not appear")]
        })
        model.inspect()
        XCTAssertTrue(model.busy)
        model.cancel()
        await model.work?.value
        XCTAssertNil(model.error)
        XCTAssertTrue(model.findings.isEmpty)
        XCTAssertFalse(model.busy)
    }

    func testCancelWithoutRunningInspectionIsHarmless() {
        let model = PreflightModel(inspector: { _, _, _, _ in [] })
        model.cancel()
        XCTAssertFalse(model.busy)
    }

    func testChangingSpecificationClearsResultsOnlyWhenIdle() async {
        let model = PreflightModel(inspector: { _, _, _, _ in [PreflightFinding(level: .info, file: "a", page: nil, message: "m")] })
        model.inspect()
        await model.work?.value
        XCTAssertEqual(model.findings.count, 1)
        model.inputChanged()
        XCTAssertTrue(model.findings.isEmpty)

        let slow = PreflightModel(inspector: { _, _, _, _ in try await Task.sleep(for: .seconds(60)); return [] })
        slow.inspect()
        slow.findings = [finding(.review)]
        slow.inputChanged()
        XCTAssertEqual(slow.findings.count, 1, "an input edit during a run must not discard the live results")
        slow.cancel()
        await slow.work?.value
    }

    func testFileSelectionClearsResultsAndFailureSurfacesTheError() {
        let model = PreflightModel(inspector: { _, _, _, _ in [] })
        model.findings = [finding(.warning)]
        model.filesChosen(.success([temp]))
        XCTAssertEqual(model.files, [temp])
        XCTAssertTrue(model.findings.isEmpty)

        model.findings = [finding(.warning)]
        model.filesChosen(.failure(Boom()))
        XCTAssertEqual(model.error, "Boom happened.")
        XCTAssertEqual(model.files, [temp], "a failed pick keeps the previous selection")
        XCTAssertEqual(model.findings.count, 1)
    }

    func testExportFailureSurfacesErrorAndSuccessDoesNot() {
        let model = PreflightModel(inspector: { _, _, _, _ in [] })
        model.exportFinished(.success(temp))
        XCTAssertNil(model.error)
        model.exportFinished(.failure(Boom()))
        XCTAssertEqual(model.error, "Boom happened.")
    }

    func testVisibleFindingsAndWarningCount() {
        let model = PreflightModel(inspector: { _, _, _, _ in [] })
        model.findings = [finding(.info), finding(.warning), finding(.review), finding(.warning)]
        XCTAssertEqual(model.visibleFindings.count, 4)
        XCTAssertEqual(model.warningCount, 2)
        model.warningsOnly = true
        XCTAssertEqual(model.visibleFindings.map(\.level), [.warning, .review, .warning])
        XCTAssertEqual(model.warningCount, 2)
    }

    func testFindingRowTextAndWarningFlag() {
        let withPage = PreflightFinding(level: .warning, file: "Job/a.pdf", page: 3, message: "m")
        XCTAssertEqual(withPage.levelLabel, "WARNING")
        XCTAssertEqual(withPage.rowTitle, "Job/a.pdf • Page 3")
        XCTAssertTrue(withPage.isWarning)
        let withoutPage = PreflightFinding(level: .review, file: "b.pdf", page: nil, message: "m")
        XCTAssertEqual(withoutPage.levelLabel, "REVIEW")
        XCTAssertEqual(withoutPage.rowTitle, "b.pdf")
        XCTAssertFalse(withoutPage.isWarning)
        XCTAssertEqual(PreflightFinding(level: .info, file: "c", page: nil, message: "").levelLabel, "INFO")
    }

    func testFindingRowRendersForWarningAndInformationalFindings() {
        for level in [PreflightFinding.Level.warning, .info] {
            let host = NSHostingView(rootView: FindingRow(finding: finding(level, "Row text")))
            host.layoutSubtreeIfNeeded()
            XCTAssertGreaterThan(host.fittingSize.width, 80)
        }
    }

    func testMakeReportBuildsAPDFWithTheJobAndFindings() throws {
        let model = PreflightModel(inspector: { _, _, _, _ in [] })
        model.client = "Job 42"
        model.checkedCriteria = "Minimum bleed: 3.0 mm"
        model.findings = [finding(.warning, "Bleed short")]
        XCTAssertTrue(model.makeReport())
        let document = try XCTUnwrap(model.report)
        let text = try XCTUnwrap(PDFDocument(data: document.data)?.string)
        XCTAssertTrue(text.contains("Job: Job 42"))
        XCTAssertTrue(text.contains("Bleed short"))
        XCTAssertTrue(text.contains("NOT print certification"))
        XCTAssertNil(model.error)
    }

    // MARK: Real engine on synthetic PDFs

    func testDefaultEngineRejectsOutOfRangeBleed() async {
        let model = PreflightModel()
        model.files = [temp]
        model.bleed = 31
        model.inspect()
        await model.work?.value
        XCTAssertEqual(model.error, "Invalid or unsupported input.")
        XCTAssertTrue(model.findings.isEmpty)
    }

    func testDefaultEngineRejectsHalfSpecifiedTrimTarget() async {
        let model = PreflightModel()
        model.files = [temp]
        model.targetWidth = 210
        model.inspect()
        await model.work?.value
        XCTAssertEqual(model.error, "Invalid or unsupported input.")
    }

    func testDefaultEngineReportsAFolderWithNoPDFs() async {
        let model = PreflightModel()
        model.files = [temp]
        model.inspect()
        await model.work?.value
        XCTAssertNil(model.error)
        XCTAssertEqual(model.findings.map(\.level), [.review])
        XCTAssertEqual(model.findings.first?.message, "No regular PDF files found.")
    }

    func testDefaultEngineWarnsWhenBleedIsShortOfTheRequirement() async throws {
        let trim = CGRect(x: 20, y: 20, width: 160, height: 260)
        _ = try writePDF(named: "tight.pdf", trim: trim, bleed: trim)
        let model = PreflightModel()
        model.files = [temp]
        model.bleed = 3
        model.inspect()
        await model.work?.value
        let warnings = model.findings.filter { $0.level == .warning }.map(\.message)
        XCTAssertTrue(warnings.contains { $0.contains("Effective bleed box does not extend by 3.0 mm") }, "\(warnings)")
        XCTAssertGreaterThanOrEqual(model.warningCount, 1)
        XCTAssertTrue(model.findings.contains { $0.message.hasPrefix("NOT CHECKED") })
    }

    func testDefaultEngineAcceptsSufficientBleedAndFlagsWrongTrimSize() async throws {
        let trim = CGRect(x: 20, y: 20, width: 160, height: 260)
        _ = try writePDF(named: "ok.pdf", trim: trim, bleed: trim.insetBy(dx: -10, dy: -10))
        let model = PreflightModel()
        model.files = [temp]
        model.bleed = 3
        model.inspect()
        await model.work?.value
        XCTAssertFalse(model.findings.contains { $0.message.contains("Effective bleed box") }, "10 pt bleed satisfies 3 mm (8.5 pt)")

        model.targetWidth = 210; model.targetHeight = 297
        model.inspect()
        await model.work?.value
        XCTAssertTrue(model.findings.contains { $0.level == .warning && $0.message.contains("differs from target") })
    }
}

private final class LockedBox<Value: Sendable>: @unchecked Sendable {
    private let lock = NSLock()
    private var value: Value
    init(_ value: Value) { self.value = value }
    func set(_ new: Value) { lock.withLock { value = new } }
    func get() -> Value { lock.withLock { value } }
}
