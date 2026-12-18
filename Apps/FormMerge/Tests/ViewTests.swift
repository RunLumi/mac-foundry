import AppKit
import PDFKit
import SwiftUI
import XCTest
import FoundryMerge
@testable import FormMerge

/// Hosts the real SwiftUI views in an off-screen window so their bodies run against real model states.
/// Rendering is checked by drawing the view and confirming it is not blank.
@MainActor
final class ViewTests: XCTestCase {
    // Set in setUp/tearDown, which are nonisolated in older XCTest SDKs; XCTest runs them serially with the test.
    nonisolated(unsafe) private var directory: URL!

    override func setUpWithError() throws { directory = try Fixtures.directory() }
    override func tearDownWithError() throws { try? FileManager.default.removeItem(at: directory) }

    private func render<V: View>(_ view: V, size: CGSize = CGSize(width: 520, height: 600)) -> NSBitmapImageRep? {
        let host = NSHostingView(rootView: view)
        host.frame = CGRect(origin: .zero, size: size)
        let window = NSWindow(contentRect: host.frame, styleMask: [.titled], backing: .buffered, defer: false)
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        RunLoop.current.run(until: Date().addingTimeInterval(0.15))
        host.layoutSubtreeIfNeeded()
        guard let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { return nil }
        host.cacheDisplay(in: host.bounds, to: rep)
        window.contentView = nil
        return rep
    }

    private func isBlank(_ rep: NSBitmapImageRep) -> Bool {
        guard let first = rep.colorAt(x: 0, y: 0) else { return true }
        for y in stride(from: 0, to: rep.pixelsHigh, by: 3) {
            for x in stride(from: 0, to: rep.pixelsWide, by: 3) where rep.colorAt(x: x, y: y) != first { return false }
        }
        return true
    }

    private func assertRenders<V: View>(_ view: V, _ message: String, file: StaticString = #filePath, line: UInt = #line) {
        guard let rep = render(view) else { return XCTFail("could not render \(message)", file: file, line: line) }
        XCTAssertFalse(isBlank(rep), "\(message) drew nothing", file: file, line: line)
    }

    func testEveryTrayRendersItsEmptyStateBeforeAnyInput() {
        let model = WorkspaceModel()
        for tab in InspectorTab.allCases {
            model.inspectorTab = tab
            assertRenders(Trays(model: model, exportingLog: .constant(false)), "empty \(tab.rawValue) tray")
        }
        assertRenders(ProofBench(model: model), "empty proof bench")
        assertRenders(Workspace(model: model), "empty workspace", file: #filePath)
    }

    func testTraysRenderALoadedJobWithProblems() async throws {
        let model = try await loadedModel(in: directory)
        model.setIncluded(false, row: 2)
        for tab in InspectorTab.allCases {
            model.inspectorTab = tab
            assertRenders(Trays(model: model, exportingLog: .constant(false)), "loaded \(tab.rawValue) tray")
        }
        XCTAssertEqual(model.report?.errorCount, 1)
    }

    func testProofBenchRendersEveryRowStateAndTemplateOnly() async throws {
        let templateOnly = WorkspaceModel()
        templateOnly.importChosen(try Fixtures.templateFile(in: directory), as: .template)
        await waitUntil("preview") { templateOnly.previewDocument != nil }
        assertRenders(ProofBench(model: templateOnly), "template-only proof bench")

        let model = try await loadedModel(in: directory)
        assertRenders(ProofBench(model: model), "ready row")
        model.showRow(3)
        await waitUntil("issues") { !model.previewIssues.isEmpty }
        assertRenders(ProofBench(model: model), "row with problems")
        model.setIncluded(false, row: 3)
        assertRenders(ProofBench(model: model), "excluded row")
        model.settings.flatten = true
        assertRenders(ProofBench(model: model), "flattened footer")
    }

    func testJobTicketRendersEveryBlockedReasonAndTheReadyState() async throws {
        assertRenders(JobTicket(model: WorkspaceModel()), "no template")
        let templateOnly = WorkspaceModel()
        templateOnly.importChosen(try Fixtures.templateFile(in: directory), as: .template)
        await waitUntil("template") { templateOnly.template != nil }
        assertRenders(JobTicket(model: templateOnly), "no csv")

        let model = try await loadedModel(in: directory)
        assertRenders(JobTicket(model: model), "problems in check")
        model.excludeRowsWithProblems()
        await waitUntil("clean") { model.report?.canMerge == true }
        assertRenders(JobTicket(model: model), "no folder")
        model.importChosen(directory, as: .folder)
        assertRenders(JobTicket(model: model), "ready")
        model.settings.output = .combinedPDF
        assertRenders(JobTicket(model: model), "combined output")
    }

    func testResultsTrayRendersProgressAndEverySummaryOutcome() async throws {
        let model = try await loadedModel(in: directory)
        model.excludeRowsWithProblems()
        await waitUntil("clean") { model.report?.canMerge == true }
        let output = try Fixtures.directory()
        defer { try? FileManager.default.removeItem(at: output) }
        model.importChosen(output, as: .folder)
        model.merge()
        assertRenders(ResultsTray(model: model, exportingLog: .constant(false)), "running")
        await waitUntil("summary") { model.summary != nil && !model.isRunning }
        assertRenders(ResultsTray(model: model, exportingLog: .constant(false)), "success summary")
    }

    func testMappingTrayExplainsFieldsThatCannotBeFilledAndAwaitsACSV() async throws {
        let model = WorkspaceModel()
        model.importChosen(try Fixtures.write(Fixtures.scriptedTemplateData(), named: "scripted.pdf", in: directory), as: .template)
        await waitUntil("template") { model.template != nil }
        let template = try XCTUnwrap(model.template)
        XCTAssertTrue(template.scripts.any)
        XCTAssertEqual(template.field(named: "Office Use")?.isFillable, false)
        assertRenders(MappingTray(model: model), "mapping tray without a CSV")
        assertRenders(JobTicket(model: model), "script warning")
        model.importChosen(try Fixtures.csvFile("Total,Office Use\n1,2\n", in: directory), as: .csv)
        await waitUntil("csv") { model.report != nil }
        assertRenders(MappingTray(model: model), "mapping tray with a CSV")
    }

    func testCheckTrayRendersPlanIssuesAndInformationalNotes() async throws {
        let model = try await loadedModel(csv: "first_name,Amount,member,Notes\nAda,1,yes,x\n", in: directory)
        XCTAssertEqual(model.report?.canMerge, true)
        assertRenders(CheckTray(model: model), "single passing row")
        model.assign(nil, to: "Amount")
        await waitUntil("unmapped Amount") { model.report?.unmappedFields.contains("Amount") == true }
        XCTAssertEqual(model.report?.unusedColumns.sorted(), ["Amount", "Notes"])
        assertRenders(CheckTray(model: model), "information section")
        model.settings.output = .combinedPDF
        model.settings.combinedFileName = ""
        await waitUntil("plan issues") { model.report?.planIssues.isEmpty == false }
        assertRenders(CheckTray(model: model), "plan issues")
    }

    func testWorkspaceHostsAFullJobWithoutBlankOutput() async throws {
        let model = try await loadedModel(in: directory)
        assertRenders(Workspace(model: model), "workspace")
    }

    func testDropHintDrawsItsOutlineAndWords() {
        assertRenders(DropHint(), "drop hint")
    }

    func testStatusLabelsRenderEveryKind() {
        for kind in [StatusLabel.Kind.ready, .warning, .problem, .neutral] {
            assertRenders(StatusLabel(text: "State", kind: kind), "\(kind) label", file: #filePath)
        }
    }

    func testProofViewShowsTheDocumentAndLabelsItForVoiceOver() throws {
        let document = try XCTUnwrap(PDFDocument(data: try Fixtures.templateData(pages: 2)))
        let host = NSHostingView(rootView: ProofView(document: document, label: "Preview of row 1 filled into the template"))
        host.frame = CGRect(x: 0, y: 0, width: 400, height: 500)
        host.layoutSubtreeIfNeeded()
        let view = try XCTUnwrap(host.firstDescendant(of: PDFView.self))
        XCTAssertTrue(view.document === document)
        XCTAssertEqual(view.accessibilityLabel(), "Preview of row 1 filled into the template")
        XCTAssertEqual(view.displayMode, .singlePageContinuous)
        XCTAssertTrue(view.autoScales)

        host.rootView = ProofView(document: document, label: "Blank template preview")
        host.layoutSubtreeIfNeeded()
        XCTAssertEqual(view.accessibilityLabel(), "Blank template preview")
        XCTAssertTrue(view.document === document)

        // Swapping documents keeps the reader on the same page index.
        let other = try XCTUnwrap(PDFDocument(data: try Fixtures.templateData(pages: 2)))
        view.go(to: try XCTUnwrap(document.page(at: 1)))
        host.rootView = ProofView(document: other, label: "Next")
        host.layoutSubtreeIfNeeded()
        XCTAssertTrue(view.document === other)
        XCTAssertEqual(other.index(for: try XCTUnwrap(view.currentPage)), 1)

        host.rootView = ProofView(document: nil, label: "Empty")
        host.layoutSubtreeIfNeeded()
        XCTAssertNil(view.document)
    }

    func testInkAccentDiffersBetweenLightAndDarkAppearances() throws {
        let color = NSColor(Ink.accent)
        func resolved(_ name: NSAppearance.Name) -> NSColor {
            var result = NSColor.clear
            try? XCTUnwrap(NSAppearance(named: name)).performAsCurrentDrawingAppearance {
                result = color.usingColorSpace(.sRGB) ?? .clear
            }
            return result
        }
        let light = resolved(.aqua), dark = resolved(.darkAqua)
        XCTAssertNotEqual(light, dark)
        XCTAssertLessThan(light.brightnessComponent, dark.brightnessComponent, "the dark-mode ink is lighter")
    }

    func testMergeCommandsAndAppSceneBuild() {
        let model = WorkspaceModel()
        _ = MergeCommands(model: model).body
        _ = FormMergeApp().body
    }
}

private extension NSView {
    func firstDescendant<T: NSView>(of type: T.Type) -> T? {
        if let match = self as? T { return match }
        for child in subviews { if let match = child.firstDescendant(of: type) { return match } }
        return nil
    }
}
