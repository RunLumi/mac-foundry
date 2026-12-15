import Foundation
import AppKit
import CoreGraphics
import CoreText
import CryptoKit
import PDFKit
import FoundryCore
@testable import FoundryMerge

/// Synthetic fixtures for Form Merge. Every name, amount and label is invented; no real form is copied.
enum SyntheticForms {
    static let letter = CGRect(x: 0, y: 0, width: 612, height: 792)

    /// Widget rectangles, shared by the fixture and the pixel checks.
    static let memberBox = CGRect(x: 160, y: 560, width: 18, height: 18)
    /// The inside of the Member box, clear of any border the OS draws around the widget.
    static let tickArea = memberBox.insetBy(dx: 4, dy: 4)
    static let contactEmail = CGRect(x: 160, y: 470, width: 18, height: 18)
    static let contactPhone = CGRect(x: 260, y: 470, width: 18, height: 18)

    /// A two-page fillable form built with PDFKit: static labels drawn with Core Graphics, then widgets
    /// added, saved and reopened. Page 1: First Name, Last Name, Member (checkbox), Plan (combo),
    /// Contact (radio: Email/Phone), Office Use (read-only). Page 2: Amount (max 8).
    static func templateData() throws -> Data {
        // Widgets added to pages of a document opened straight from Core Graphics data lose their radio
        // on-states when saved; re-homing the pages in a fresh document keeps them (observed, macOS 27.2).
        guard let drawn = PDFDocument(data: try labelledPages()) else { throw FixtureError.cannotCreate }
        let base = PDFDocument()
        for index in 0..<drawn.pageCount {
            guard let page = drawn.page(at: index)?.copy() as? PDFPage else { throw FixtureError.cannotCreate }
            base.insert(page, at: index)
        }
        guard let first = base.page(at: 0), let second = base.page(at: 1) else { throw FixtureError.cannotCreate }
        first.addAnnotation(textField("First Name", CGRect(x: 160, y: 680, width: 220, height: 22)))
        first.addAnnotation(textField("Last Name", CGRect(x: 160, y: 640, width: 220, height: 22)))
        let office = textField("Office Use", CGRect(x: 160, y: 380, width: 220, height: 22))
        office.isReadOnly = true
        first.addAnnotation(office)
        let member = widget(.button, "Member", memberBox)
        member.widgetControlType = .checkBoxControl
        member.buttonWidgetStateString = "Yes"
        first.addAnnotation(member)
        let plan = widget(.choice, "Plan", CGRect(x: 160, y: 520, width: 160, height: 22))
        plan.choices = ["Basic", "Pro", "Team"]
        plan.isListChoice = false
        first.addAnnotation(plan)
        for (state, rect) in [("Email", contactEmail), ("Phone", contactPhone)] {
            let radio = widget(.button, "Contact", rect)
            radio.widgetControlType = .radioButtonControl
            radio.buttonWidgetStateString = state
            first.addAnnotation(radio)
        }
        let amount = textField("Amount", CGRect(x: 160, y: 680, width: 120, height: 22))
        amount.maximumLength = 8
        second.addAnnotation(amount)
        guard let data = base.dataRepresentation() else { throw FixtureError.cannotCreate }
        return data
    }

    static func widget(_ type: PDFAnnotationWidgetSubtype, _ name: String, _ rect: CGRect) -> PDFAnnotation {
        let annotation = PDFAnnotation(bounds: rect, forType: .widget, withProperties: nil)
        annotation.widgetFieldType = type
        annotation.fieldName = name
        return annotation
    }

    static func textField(_ name: String, _ rect: CGRect) -> PDFAnnotation {
        let field = widget(.text, name, rect)
        field.font = NSFont.systemFont(ofSize: 12)
        return field
    }

    static func labelledPages(count: Int = 2) throws -> Data {
        let data = NSMutableData()
        var box = letter
        guard let consumer = CGDataConsumer(data: data as CFMutableData),
              let context = CGContext(consumer: consumer, mediaBox: &box, nil) else { throw FixtureError.cannotCreate }
        let labels = [["SYNTHETIC MEMBER ENROLMENT (not a real form)", "First name", "Last name", "Member", "Plan", "Contact by"],
                      ["SYNTHETIC — page 2", "Amount"]]
        for index in 0..<count {
            context.beginPDFPage(nil)
            for (line, text) in labels[min(index, 1)].enumerated() {
                draw(text, at: CGPoint(x: 40, y: 740 - CGFloat(line) * 50), in: context)
            }
            context.endPDFPage()
        }
        context.closePDF()
        return data as Data
    }

    static func draw(_ text: String, at point: CGPoint, in context: CGContext) {
        let attributed = NSAttributedString(string: text, attributes: [.font: NSFont.systemFont(ofSize: 11)])
        context.textPosition = point
        CTLineDraw(CTLineCreateWithAttributedString(attributed), context)
    }

    static let headers = ["first_name", "LAST NAME", "Amount", "member", "Plan", "contact", "Notes"]

    static func table(_ rows: [[String]]) -> CSVTable { CSVTable(headers: headers, rows: rows) }

    static let people: [[String]] = [
        ["Ada", "Lovelace", "120.50", "yes", "Pro", "Email", "n/a"],
        ["Alan", "Turing", "99", "no", "basic", "phone", ""],
        ["Grace", "Hopper", "1000", "x", "Team", "", ""],
        ["Edsger", "Dijkstra", "7", "0", "", "Email", ""],
    ]

    static func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("formmerge-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    static func digest(_ url: URL) throws -> String { SHA256.hash(data: try Data(contentsOf: url)).description }

    static func pdfs(in folder: URL) throws -> [String] {
        try FileManager.default.contentsOfDirectory(atPath: folder.path).filter { $0.hasSuffix(".pdf") }.sorted()
    }

    /// Fraction of dark pixels in `rect` of page 1 as PDFKit renders it.
    static func darkness(_ doc: PDFDocument, page: Int = 0, in rect: CGRect) -> Double {
        guard let pdfPage = doc.page(at: page),
              let context = CGContext(data: nil, width: 612, height: 792, bitsPerComponent: 8, bytesPerRow: 612,
                                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0) else { return -1 }
        context.setFillColor(gray: 1, alpha: 1)
        context.fill(letter)
        pdfPage.draw(with: .mediaBox, to: context)
        guard let pixels = context.data?.assumingMemoryBound(to: UInt8.self) else { return -1 }
        var dark = 0, total = 0
        for y in Int(rect.minY)..<Int(rect.maxY) {
            for x in Int(rect.minX)..<Int(rect.maxX) {
                total += 1
                if pixels[(791 - y) * 612 + x] < 128 { dark += 1 }
            }
        }
        return total == 0 ? 0 : Double(dark) / Double(total)
    }
}

enum FixtureError: Error { case cannotCreate }

/// Hand-written PDF objects for spec-style AcroForms that PDFKit cannot author: a parent radio field
/// with kids, a checkbox whose on-state is not "Yes", choice export pairs and an XFA entry.
enum RawAcroForm {
    static func data(xfa: Bool = false, widgets: Bool = true, calculated: Bool = false) -> Data {
        let appearance = { (on: String) in "<< /N << /\(on) 10 0 R /Off 11 0 R >> >>" }
        let fields = widgets ? "[4 0 R 5 0 R 6 0 R 7 0 R]" : "[]"
        let extras = (xfa ? " /XFA 13 0 R" : "") + (calculated ? " /CO [4 0 R]" : "")
        let annots = widgets ? "/Annots [4 0 R 5 0 R 6 0 R 8 0 R 9 0 R]" : ""
        let lastNameActions = calculated ? " /AA << /C << /S /JavaScript /JS (1) >> >>" : ""
        let objects = [
            "<< /Type /Catalog /Pages 2 0 R /AcroForm << /Fields \(fields) /DA (/Helv 10 Tf 0 g) /DR << /Font << /Helv 12 0 R >> >>\(extras) >> >>",
            "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
            "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] \(annots) /Resources << >> >>",
            "<< /Type /Annot /Subtype /Widget /FT /Tx /T (Last Name) /Rect [50 700 250 720] /P 3 0 R /DA (/Helv 10 Tf 0 g) /MaxLen 6\(lastNameActions) >>",
            "<< /Type /Annot /Subtype /Widget /FT /Btn /T (Member) /Rect [50 650 70 670] /P 3 0 R /V /Off /AS /Off /AP \(appearance("Ja")) >>",
            "<< /Type /Annot /Subtype /Widget /FT /Ch /Ff 131072 /T (Plan) /Opt [(Basic) [(P) (Pro)]] /Rect [50 600 250 620] /P 3 0 R /DA (/Helv 10 Tf 0 g) >>",
            "<< /FT /Btn /Ff 49152 /T (Pay) /V /Off /Kids [8 0 R 9 0 R] >>",
            "<< /Type /Annot /Subtype /Widget /Parent 7 0 R /Rect [50 550 70 570] /P 3 0 R /AS /Off /AP \(appearance("Card")) >>",
            "<< /Type /Annot /Subtype /Widget /Parent 7 0 R /Rect [90 550 110 570] /P 3 0 R /AS /Off /AP \(appearance("Cash")) >>",
            "<< /Type /XObject /Subtype /Form /BBox [0 0 20 20] /Length 22 >>\nstream\n0 0 0 rg 4 4 12 12 re f\nendstream",
            "<< /Type /XObject /Subtype /Form /BBox [0 0 20 20] /Length 0 >>\nstream\n\nendstream",
            "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
            "<< /Length 7 >>\nstream\n<xdp/>\nendstream",
        ]
        return assemble(objects)
    }

    static func assemble(_ objects: [String]) -> Data {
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
}
