import AppKit
import CoreGraphics
import PDFKit
import XCTest
import FoundryCore
import FoundryMerge
@testable import FormMerge

/// Synthetic inputs built in temp directories. Every name and value is invented.
enum Fixtures {
    static func templateData(pages: Int = 1) throws -> Data {
        let document = PDFDocument()
        for index in 0..<pages { document.insert(PDFPage(), at: index) }
        guard let page = document.page(at: 0) else { throw FixtureError.cannotCreate }
        page.setBounds(CGRect(x: 0, y: 0, width: 612, height: 792), for: .mediaBox)
        let first = widget(.text, "First Name", CGRect(x: 100, y: 680, width: 200, height: 22))
        page.addAnnotation(first)
        let amount = widget(.text, "Amount", CGRect(x: 100, y: 640, width: 100, height: 22))
        amount.maximumLength = 5
        page.addAnnotation(amount)
        let member = widget(.button, "Member", CGRect(x: 100, y: 600, width: 18, height: 18))
        member.widgetControlType = .checkBoxControl
        member.buttonWidgetStateString = "Yes"
        page.addAnnotation(member)
        guard let data = document.dataRepresentation() else { throw FixtureError.cannotCreate }
        return data
    }

    /// Hand-written AcroForm: one fillable field with a calculation script, one read-only field.
    static func scriptedTemplateData() -> Data {
        let objects = [
            "<< /Type /Catalog /Pages 2 0 R /AcroForm << /Fields [4 0 R 5 0 R] /CO [4 0 R] /DA (/Helv 10 Tf 0 g) /DR << /Font << /Helv 6 0 R >> >> >> >>",
            "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
            "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Annots [4 0 R 5 0 R] /Resources << >> >>",
            "<< /Type /Annot /Subtype /Widget /FT /Tx /T (Total) /Rect [50 700 250 720] /P 3 0 R /DA (/Helv 10 Tf 0 g) /AA << /C << /S /JavaScript /JS (1) >> >> >>",
            "<< /Type /Annot /Subtype /Widget /FT /Tx /Ff 1 /T (Office Use) /Rect [50 650 250 670] /P 3 0 R /DA (/Helv 10 Tf 0 g) >>",
            "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
        ]
        var out = "%PDF-1.7\n"
        var offsets: [Int] = []
        for (index, object) in objects.enumerated() {
            offsets.append(out.utf8.count)
            out += "\(index + 1) 0 obj\n\(object)\nendobj\n"
        }
        let xref = out.utf8.count
        out += "xref\n0 \(objects.count + 1)\n0000000000 65535 f \n"
        for offset in offsets { out += String(format: "%010d 00000 n \n", offset) }
        out += "trailer\n<< /Size \(objects.count + 1) /Root 1 0 R >>\nstartxref\n\(xref)\n%%EOF\n"
        return Data(out.utf8)
    }

    static func widget(_ type: PDFAnnotationWidgetSubtype, _ name: String, _ rect: CGRect) -> PDFAnnotation {
        let annotation = PDFAnnotation(bounds: rect, forType: .widget, withProperties: nil)
        annotation.widgetFieldType = type
        annotation.fieldName = name
        if type == .text { annotation.font = NSFont.systemFont(ofSize: 12) }
        return annotation
    }

    static let csv = "first_name,Amount,member\nAda,120,yes\nAlan,99,no\nGrace,12345678,yes\n"

    static func directory() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("formmerge-tests-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    @discardableResult
    static func write(_ data: Data, named name: String, in directory: URL) throws -> URL {
        let url = directory.appendingPathComponent(name)
        try data.write(to: url)
        return url
    }

    static func csvFile(_ text: String = csv, in directory: URL, named name: String = "people.csv") throws -> URL {
        try write(Data(text.utf8), named: name, in: directory)
    }

    static func templateFile(in directory: URL, named name: String = "form.pdf") throws -> URL {
        try write(try templateData(), named: name, in: directory)
    }
}

enum FixtureError: Error { case cannotCreate }

/// Polls on the main actor until `condition` holds, failing the test after `timeout` seconds.
@MainActor
func waitUntil(_ message: String = "condition", timeout: TimeInterval = 30, file: StaticString = #filePath, line: UInt = #line,
               _ condition: () -> Bool) async {
    let deadline = Date().addingTimeInterval(timeout)
    while !condition() {
        if Date() > deadline { XCTFail("Timed out waiting for \(message)", file: file, line: line); return }
        try? await Task.sleep(for: .milliseconds(10))
    }
}

/// A model loaded with the fixture template and CSV, mapped automatically.
@MainActor
func loadedModel(csv: String = Fixtures.csv, in directory: URL) async throws -> WorkspaceModel {
    let model = WorkspaceModel()
    model.importChosen(try Fixtures.templateFile(in: directory), as: .template)
    await waitUntil("template") { model.template != nil && !model.isLoading }
    model.importChosen(try Fixtures.csvFile(csv, in: directory), as: .csv)
    await waitUntil("csv, report and preview") {
        model.table != nil && !model.isLoading && model.report != nil && model.previewDocument != nil
    }
    return model
}
