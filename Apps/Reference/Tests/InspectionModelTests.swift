import CoreGraphics
import CoreText
import XCTest
@testable import Reference

private struct Boom: LocalizedError { var errorDescription: String? { "boom" } }

@MainActor
final class InspectionModelTests: XCTestCase {
    // Set in setUp/tearDown, which are nonisolated in older XCTest SDKs; XCTest runs them serially with the test.
    nonisolated(unsafe) private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("reference-tests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }
    override func tearDownWithError() throws { try? FileManager.default.removeItem(at: directory) }

    /// Writes a one-page PDF, optionally with large black text that Vision can read.
    private func makePDF(named name: String = "doc.pdf", text: String? = nil, pages: Int = 1) throws -> URL {
        let url = directory.appendingPathComponent(name)
        var box = CGRect(x: 0, y: 0, width: 612, height: 792)
        let context = try XCTUnwrap(CGContext(url as CFURL, mediaBox: &box, nil))
        for _ in 0..<pages {
            context.beginPDFPage(nil)
            if let text {
                let font = CTFontCreateWithName("Helvetica-Bold" as CFString, 72, nil)
                let attributed = NSAttributedString(string: text, attributes: [
                    .font: font, kCTForegroundColorFromContextAttributeName as NSAttributedString.Key: true])
                context.textPosition = CGPoint(x: 60, y: 400)
                CTLineDraw(CTLineCreateWithAttributedString(attributed), context)
            }
            context.endPDFPage()
        }
        context.closePDF()
        return url
    }

    private func settle(_ model: InspectionModel) async { await model.work?.value }

    func testInitialStateIsIdle() {
        let model = InspectionModel { _ in PDFInspectionOutcome(pageCount: 0, lines: []) }
        XCTAssertFalse(model.busy)
        XCTAssertNil(model.pageCount)
        XCTAssertTrue(model.lines.isEmpty)
        XCTAssertNil(model.error)
        XCTAssertNil(model.work)
        XCTAssertEqual(model.recognizedText, "No text recognized.")
    }

    func testSuccessPublishesPageCountAndLines() async {
        let model = InspectionModel { _ in PDFInspectionOutcome(pageCount: 3, lines: ["alpha", "beta"]) }
        model.inspect(URL(fileURLWithPath: "/dev/null"))
        XCTAssertTrue(model.busy, "busy is set synchronously so the UI shows progress")
        await settle(model)
        XCTAssertFalse(model.busy)
        XCTAssertEqual(model.pageCount, 3)
        XCTAssertEqual(model.lines, ["alpha", "beta"])
        XCTAssertEqual(model.recognizedText, "alpha\nbeta")
        XCTAssertNil(model.error)
    }

    func testEmptyRecognitionShowsPlaceholderText() async {
        let model = InspectionModel { _ in PDFInspectionOutcome(pageCount: 1, lines: []) }
        model.inspect(URL(fileURLWithPath: "/dev/null"))
        await settle(model)
        XCTAssertEqual(model.pageCount, 1)
        XCTAssertEqual(model.recognizedText, "No text recognized.")
    }

    func testFailureSurfacesLocalizedErrorAndClearsResult() async {
        let model = InspectionModel { _ in throw Boom() }
        model.inspect(URL(fileURLWithPath: "/dev/null"))
        await settle(model)
        XCTAssertFalse(model.busy)
        XCTAssertEqual(model.error, "boom")
        XCTAssertNil(model.pageCount)
        XCTAssertTrue(model.lines.isEmpty)
    }

    func testNewInspectionDiscardsPreviousResult() async {
        let model = InspectionModel { _ in PDFInspectionOutcome(pageCount: 2, lines: ["old"]) }
        model.inspect(URL(fileURLWithPath: "/dev/null"))
        await settle(model)
        model.inspect(URL(fileURLWithPath: "/dev/null"))
        XCTAssertNil(model.pageCount, "stale page count must not show while busy")
        XCTAssertTrue(model.lines.isEmpty)
        await settle(model)
        XCTAssertEqual(model.pageCount, 2)
    }

    func testCancellationDuringWorkPublishesNothingAndNoError() async {
        let model = InspectionModel { _ in
            try await Task.sleep(for: .seconds(60))
            return PDFInspectionOutcome(pageCount: 1, lines: ["late"])
        }
        model.inspect(URL(fileURLWithPath: "/dev/null"))
        model.cancel()
        await settle(model)
        XCTAssertFalse(model.busy)
        XCTAssertNil(model.pageCount)
        XCTAssertTrue(model.lines.isEmpty)
        XCTAssertNil(model.error)
    }

    func testCancelledJobThatStillSucceedsDoesNotPublish() async {
        let model = InspectionModel { _ in
            while !Task.isCancelled { await Task.yield() }
            return PDFInspectionOutcome(pageCount: 9, lines: ["stale"])
        }
        model.inspect(URL(fileURLWithPath: "/dev/null"))
        model.cancel()
        await settle(model)
        XCTAssertNil(model.pageCount)
        XCTAssertNil(model.error)
    }

    func testFailureAfterCancellationIsNotReported() async {
        let model = InspectionModel { _ in
            while !Task.isCancelled { await Task.yield() }
            throw Boom()
        }
        model.inspect(URL(fileURLWithPath: "/dev/null"))
        model.cancel()
        await settle(model)
        XCTAssertNil(model.error, "an error caused by cancelling is not a user-facing failure")
    }

    func testCancelWithoutWorkIsHarmless() {
        let model = InspectionModel { _ in PDFInspectionOutcome(pageCount: 0, lines: []) }
        model.cancel()
        XCTAssertFalse(model.busy)
    }

    func testHandleSuccessStartsInspection() async {
        let model = InspectionModel { _ in PDFInspectionOutcome(pageCount: 4, lines: []) }
        model.handle(.success(URL(fileURLWithPath: "/dev/null")))
        XCTAssertTrue(model.busy)
        await settle(model)
        XCTAssertEqual(model.pageCount, 4)
    }

    func testHandleFailureReportsPickerError() {
        let model = InspectionModel { _ in PDFInspectionOutcome(pageCount: 4, lines: []) }
        model.handle(.failure(Boom()))
        XCTAssertEqual(model.error, "boom")
        XCTAssertFalse(model.busy)
        XCTAssertNil(model.work)
    }

    // MARK: Real engine on synthetic PDFs

    func testDefaultInspectorReadsPageCountOfRealPDF() async throws {
        let url = try makePDF(pages: 3)
        let model = InspectionModel()
        model.inspect(url)
        await settle(model)
        XCTAssertNil(model.error)
        XCTAssertEqual(model.pageCount, 3)
        XCTAssertEqual(model.recognizedText, "No text recognized.", "a blank page has no text")
    }

    func testDefaultInspectorRecognizesTextOnFirstPage() async throws {
        let url = try makePDF(text: "HELLO WORLD")
        let outcome = try await InspectionModel.inspectWithEngine(url)
        XCTAssertEqual(outcome.pageCount, 1)
        XCTAssertTrue(outcome.lines.joined(separator: " ").uppercased().contains("HELLO"),
                      "OCR returned \(outcome.lines)")
    }

    func testDefaultInspectorRejectsNonPDF() async throws {
        let url = directory.appendingPathComponent("fake.pdf")
        try Data("not a pdf".utf8).write(to: url)
        let model = InspectionModel()
        model.inspect(url)
        await settle(model)
        XCTAssertEqual(model.error, "The file could not be opened as a PDF.")
        XCTAssertNil(model.pageCount)
    }

    func testDefaultInspectorRejectsMissingFile() async {
        let model = InspectionModel()
        model.inspect(directory.appendingPathComponent("missing.pdf"))
        await settle(model)
        XCTAssertNotNil(model.error)
        XCTAssertNil(model.pageCount)
    }

    func testOutcomeEquality() {
        XCTAssertEqual(PDFInspectionOutcome(pageCount: 1, lines: ["a"]), PDFInspectionOutcome(pageCount: 1, lines: ["a"]))
        XCTAssertNotEqual(PDFInspectionOutcome(pageCount: 1, lines: ["a"]), PDFInspectionOutcome(pageCount: 2, lines: ["a"]))
    }
}

import AppKit
import SwiftUI

@MainActor
final class WorkspaceRenderTests: XCTestCase {
    func testWorkspaceRendersPlaceholderAndSceneBuilds() {
        let host = NSHostingView(rootView: Workspace().frame(width: 700, height: 460))
        host.frame = NSRect(x: 0, y: 0, width: 700, height: 460)
        host.layoutSubtreeIfNeeded()
        XCTAssertGreaterThan(host.fittingSize.width, 0)
        _ = ReferenceApp().body
    }
}
