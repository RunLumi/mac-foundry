import Foundation
import CoreText
import CoreGraphics
import FoundryCore

/// Client handoff report: project, client, each font with its file and licence status, and the
/// licence records referenced. File and document names only; no local folder paths.
public struct CoverageReport: Sendable {
    public static let disclaimer = "Licence status reflects the records kept in Typecase. It is record-keeping, not legal advice: confirm each use against the foundry's EULA."
    public static let csvHeaders = ["Project", "Client", "Family", "Style", "PostScript name", "File",
                                    "Status", "Reason", "Licence references"]

    public let result: CoverageResult
    public let generated: Date

    public init(result: CoverageResult, generated: Date = Date()) {
        self.result = result
        self.generated = generated
    }

    public var clientLabel: String {
        let client = result.project.clientName?.trimmingCharacters(in: .whitespaces) ?? ""
        return client.isEmpty ? "In-house (no client)" : client
    }

    /// Licence records referenced by any line, in first-use order.
    public var licences: [LicenceRecord] {
        var seen = Set<UUID>()
        return result.lines.flatMap(\.verdict.licences).filter { seen.insert($0.id).inserted }
    }

    public var csvRows: [[String]] {
        let project = result.project.name
        var rows = result.lines.map { line in
            [project, clientLabel, line.face.familyName, line.face.styleName, line.face.postScriptName,
             line.face.fileName, line.status.label, line.verdict.reason,
             line.verdict.licences.map(\.reference).joined(separator: "; ")]
        }
        // A font the project references but the library no longer has is never silently left out.
        rows += result.missingFaceIDs.map { id in
            [project, clientLabel, "", "", "", id, CoverageStatus.unknown.label,
             "Missing from library: the font file was moved or removed. Licence status unknown.", ""]
        }
        rows.append(["Note", "", "", "", "", "", "", Self.disclaimer, ""])
        return rows
    }

    public func csv() -> String { CSVTable.encode(headers: Self.csvHeaders, rows: csvRows) }

    public func pdf() throws -> Data { try ReportTypesetter.pdf(from: attributedText()) }

    func attributedText() -> NSAttributedString {
        let text = NSMutableAttributedString()
        let style = ReportStyle()
        text.append(style.run("Font licence handoff\n", style.title))
        text.append(style.run("Project: \(result.project.name)\nClient: \(clientLabel)\n", style.heading))
        let use = result.project.requiredUse.map { "Intended use: \($0.label) · " } ?? ""
        let date = generated.formatted(date: .long, time: .shortened)
        text.append(style.run("\(use)Generated \(date)\n\(result.summary)\n", style.body))
        text.append(style.run(Self.disclaimer + "\n\n", style.note))
        text.append(style.run("Fonts\n", style.heading))
        for line in result.lines {
            text.append(style.run("[\(line.status.reportLabel)] ", style.status))
            text.append(style.run("\(line.face.fullName) — \(line.face.postScriptName)\n", style.bodyBold))
            let refs = line.verdict.licences.map(\.reference).joined(separator: "; ")
            let detail = "File: \(line.face.fileName)\n\(line.verdict.reason)" + (refs.isEmpty ? "" : "\nLicence: \(refs)")
            text.append(style.run(detail + "\n\n", style.indented))
        }
        if !result.missingFaceIDs.isEmpty {
            text.append(style.run("\(result.missingFaceIDs.count == 1 ? "1 project font is" : "\(result.missingFaceIDs.count) project fonts are") missing from the library and are not listed.\n\n", style.body))
        }
        appendLicences(to: text, style: style)
        return text
    }

    private func appendLicences(to text: NSMutableAttributedString, style: ReportStyle) {
        text.append(style.run("Licence references\n", style.heading))
        guard !licences.isEmpty else {
            text.append(style.run("No licence records apply to the fonts in this project.\n", style.body))
            return
        }
        for licence in licences {
            text.append(style.run(licence.reference + "\n", style.bodyBold))
            var facts = ["Families: " + licence.families.joined(separator: ", "), "Licensee: " + licence.licensee.label]
            if !licence.coveredClients.isEmpty { facts.append("Covered clients: " + licence.coveredClients.joined(separator: ", ")) }
            if case .studio = licence.licensee { facts.append("Client work: " + (licence.allowsClientWork ? "recorded as allowed" : "not recorded")) }
            if let seats = licence.seats { facts.append("Seats/users: \(seats)") }
            if let date = licence.purchaseDate { facts.append("Purchased: " + date.formatted(date: .abbreviated, time: .omitted)) }
            text.append(style.run(facts.joined(separator: "\n") + "\n\n", style.indented))
        }
    }
}

struct ReportStyle {
    typealias Attributes = [NSAttributedString.Key: Any]
    let title: Attributes, heading: Attributes, body: Attributes, bodyBold: Attributes
    let status: Attributes, indented: Attributes, note: Attributes

    init() {
        func font(_ size: CGFloat, bold: Bool = false, mono: Bool = false) -> CTFont {
            let type: CTFontUIFontType = mono ? .userFixedPitch : (bold ? .emphasizedSystem : .system)
            return CTFontCreateUIFontForLanguage(type, size, nil) ?? CTFontCreateWithName("Helvetica" as CFString, size, nil)
        }
        func paragraph(indent: CGFloat = 0, after: CGFloat = 2) -> CTParagraphStyle {
            var head = indent, spacing = after
            let size = MemoryLayout<CGFloat>.size
            return withUnsafePointer(to: &head) { headPtr in
                withUnsafePointer(to: &spacing) { spacingPtr in
                    let settings = [
                        CTParagraphStyleSetting(spec: .headIndent, valueSize: size, value: headPtr),
                        CTParagraphStyleSetting(spec: .firstLineHeadIndent, valueSize: size, value: headPtr),
                        CTParagraphStyleSetting(spec: .paragraphSpacing, valueSize: size, value: spacingPtr)
                    ]
                    return CTParagraphStyleCreate(settings, settings.count)
                }
            }
        }
        func attrs(_ font: CTFont, _ paragraph: CTParagraphStyle) -> Attributes {
            [.init(kCTFontAttributeName as String): font, .init(kCTParagraphStyleAttributeName as String): paragraph]
        }
        title = attrs(font(20, bold: true), paragraph(after: 8))
        heading = attrs(font(13, bold: true), paragraph(after: 4))
        body = attrs(font(10.5), paragraph())
        bodyBold = attrs(font(10.5, bold: true), paragraph())
        status = attrs(font(10, mono: true), paragraph())
        indented = attrs(font(9.5), paragraph(indent: 18))
        note = attrs(font(9.5), paragraph(after: 6))
    }

    func run(_ string: String, _ attributes: Attributes) -> NSAttributedString {
        NSAttributedString(string: string, attributes: attributes)
    }
}

enum ReportError: Error, LocalizedError {
    case contextUnavailable
    var errorDescription: String? { "Could not create the PDF report." }
}

/// Lays attributed text across as many US Letter pages as needed with CoreText.
enum ReportTypesetter {
    static let page = CGRect(x: 0, y: 0, width: 612, height: 792)
    static let margin: CGFloat = 54

    static func pdf(from text: NSAttributedString) throws -> Data {
        let data = NSMutableData()
        var box = page
        guard let consumer = CGDataConsumer(data: data as CFMutableData),
              let context = CGContext(consumer: consumer, mediaBox: &box, nil) else { throw ReportError.contextUnavailable }
        let setter = CTFramesetterCreateWithAttributedString(text as CFAttributedString)
        let frameRect = page.insetBy(dx: margin, dy: margin)
        var location = 0, pageNumber = 1
        repeat {
            context.beginPDFPage(nil)
            let frame = CTFramesetterCreateFrame(setter, CFRange(location: location, length: 0), CGPath(rect: frameRect, transform: nil), nil)
            CTFrameDraw(frame, context)
            drawFooter(pageNumber, in: context)
            context.endPDFPage()
            let visible = CTFrameGetVisibleStringRange(frame).length
            guard visible > 0 else { break }
            location += visible
            pageNumber += 1
        } while location < text.length
        context.closePDF()
        return data as Data
    }

    private static func drawFooter(_ number: Int, in context: CGContext) {
        let footer = NSAttributedString(string: "Typecase licence handoff · page \(number) · not legal advice",
                                        attributes: ReportStyle().note)
        context.textPosition = CGPoint(x: margin, y: margin / 2)
        CTLineDraw(CTLineCreateWithAttributedString(footer), context)
    }
}
