import AppKit
import CryptoKit
import PDFKit

/// Exports: a PDF closure report (plat, numbers, calls, limits) and a CSV of the calls.
/// Exports are new files; the description itself is never changed by exporting.
enum ClosureReport {
    enum Failure: Error, LocalizedError {
        case unreadableOutput
        var errorDescription: String? { "The exported report could not be read back, so it was not saved." }
    }

    private static let page = CGRect(x: 0, y: 0, width: 612, height: 792) // US Letter
    private static let margin: CGFloat = 54

    static func verdictLine(_ check: DescriptionCheck) -> String {
        switch check.verdict {
        case .empty: return "No calls found"
        case .incomplete: return "Incomplete: closure not checked"
        case .open: return "Does not close within \(Format.threshold(check.threshold))"
        case .closes: return "Closes within \(Format.threshold(check.threshold))"
        }
    }

    static func fingerprint(_ source: String) -> String {
        SHA256.hash(data: Data(source.utf8)).map { String(format: "%02x", $0) }.joined().prefix(16).description
    }

    // MARK: PDF

    static func pdfData(for check: DescriptionCheck, title: String, source: String, date: Date = Date()) throws -> Data {
        let data = NSMutableData()
        var box = page
        guard let consumer = CGDataConsumer(data: data as CFMutableData),
              let context = CGContext(consumer: consumer, mediaBox: &box, nil) else { throw Failure.unreadableOutput }
        let writer = PageWriter(context: context, page: page, margin: margin)
        writer.begin()
        writer.line(title.isEmpty ? "Untitled description" : title, font: .systemFont(ofSize: 20, weight: .semibold))
        writer.line("Closure report · \(date.formatted(date: .long, time: .shortened)) · description fingerprint \(fingerprint(source))",
                    font: .systemFont(ofSize: 9), color: .darkGray)
        writer.gap(10)
        writer.line(verdictLine(check), font: .systemFont(ofSize: 15, weight: .semibold))
        if check.verdict == .incomplete {
            writer.line("Closure was not checked: the description has passages that could not be read, or fewer than three boundary calls. The calls that were found are listed below.",
                        color: .darkGray)
        }
        if let closure = check.closure, check.verdict == .open || check.verdict == .closes {
            writer.line("Closure error \(Format.feet(closure.errorFeet)) · precision \(Format.ratio(closure.precision)) · perimeter \(Format.feet(closure.perimeterFeet))")
            if let closing = closure.closingBearing {
                writer.line("Course from the last point to the point of beginning: \(closing.text) \(Format.feet(closure.errorFeet))")
            }
            if check.areaIsMeaningful {
                writer.line("Area \(Format.acres(closure.acres)) · \(Format.squareFeet(closure.areaSquareFeet)) · \(String(format: "%.1f", closure.squareMeters)) m²"
                            + (check.verdict == .closes ? "" : " (figure closed by the gap)"))
            }
            if let note = check.figure.note { writer.line(note, color: .darkGray) }
            if check.hasChords { writer.line("Curves are plotted as chords: the area excludes arc segments.", color: .darkGray) }
            writer.gap(8)
            writer.plat(closure)
        }
        writer.gap(10)
        writer.line("Calls", font: .systemFont(ofSize: 12, weight: .semibold))
        writer.line(tableRow("Call", "Bearing", "Distance", "Northing", "Easting"), font: .monospacedSystemFont(ofSize: 9, weight: .semibold))
        for row in rows(check) {
            writer.line(tableRow(row.label, row.call.bearing.text + (row.call.isChord ? " chord" : ""), Format.distance(row.call),
                                 String(format: "%.2f", row.point.northing), String(format: "%.2f", row.point.easting)),
                        font: .monospacedSystemFont(ofSize: 9, weight: .regular))
        }
        if !check.parsed.issues.isEmpty {
            writer.gap(8)
            writer.line("Needs attention", font: .systemFont(ofSize: 12, weight: .semibold))
            let ns = source as NSString
            for issue in check.parsed.issues where issue.range.upperBound <= ns.length {
                writer.line("“\(ns.substring(with: issue.range))”: \(issue.message)")
            }
        }
        writer.gap(10)
        writer.line("Not checked", font: .systemFont(ofSize: 12, weight: .semibold))
        writer.line("Traverse checks the arithmetic of the calls as written. It does not check the calls against monuments, the ground, adjoining descriptions, record title, curve arc segments or the legal sufficiency of the description. A qualified examiner or surveyor must review the description before it is relied on.",
                    color: .darkGray)
        writer.end()
        context.closePDF()
        return data as Data
    }

    /// Re-opens an exported PDF with PDFKit and confirms it carries this check's verdict and numbers.
    static func verify(pdf data: Data, check: DescriptionCheck) throws -> Bool {
        guard let document = PDFDocument(data: data), document.pageCount > 0, let text = document.string else {
            throw Failure.unreadableOutput
        }
        let flat = text.replacingOccurrences(of: "\n", with: " ")
        guard flat.contains(verdictLine(check)) else { return false }
        if let closure = check.closure, check.verdict == .open || check.verdict == .closes {
            var needles = [Format.ratio(closure.precision), Format.feet(closure.errorFeet)]
            if check.areaIsMeaningful { needles.append(Format.acres(closure.acres)) }
            for needle in needles where !flat.contains(needle) {
                return false
            }
        }
        let calls = rows(check)
        return calls.allSatisfy { flat.contains($0.call.bearing.text) }
    }

    private static func tableRow(_ a: String, _ b: String, _ c: String, _ d: String, _ e: String) -> String {
        a.padding(toLength: 6, withPad: " ", startingAt: 0) + b.padding(toLength: 22, withPad: " ", startingAt: 0)
            + c.padding(toLength: 16, withPad: " ", startingAt: 0) + d.padding(toLength: 13, withPad: " ", startingAt: 0) + e
    }

    struct Row { var label: String; var role: Call.Role; var call: Call; var point: PlanePoint }

    /// Calls in order with the point each one ends at. Ties are labelled T1…, boundary calls 1….
    static func rows(_ check: DescriptionCheck) -> [Row] {
        guard let closure = check.closure else { return [] }
        var result: [Row] = []
        for (index, call) in check.parsed.tieCalls.enumerated() where index + 1 < closure.tiePoints.count {
            result.append(Row(label: "T\(index + 1)", role: .tie, call: call, point: closure.tiePoints[index + 1]))
        }
        for (index, call) in check.parsed.boundaryCalls.enumerated() where index + 1 < closure.points.count {
            result.append(Row(label: "\(index + 1)", role: .boundary, call: call, point: closure.points[index + 1]))
        }
        return result
    }

    // MARK: CSV

    static func csv(for check: DescriptionCheck) -> String {
        var lines = ["call,role,bearing,distance,unit,distance_ft,northing_ft,easting_ft"]
        for row in rows(check) {
            lines.append([row.label, row.role.rawValue, row.call.bearing.text, row.call.distanceText, row.call.unit.rawValue,
                          String(format: "%.4f", row.call.feet), String(format: "%.4f", row.point.northing),
                          String(format: "%.4f", row.point.easting)].map(csvField).joined(separator: ","))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    /// Quotes when needed and defuses spreadsheet formulas.
    static func csvField(_ value: String) -> String {
        var field = value
        var quote = field.contains(where: { $0 == "," || $0 == "\"" || $0 == "\n" || $0 == "\r" })
        if let first = field.first, "=+-@\t\r".contains(first), Double(field) == nil {
            field = "'" + field
            quote = true
        }
        guard quote else { return field }
        return "\"" + field.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}

/// Minimal paginating text writer for the report.
private final class PageWriter {
    let context: CGContext
    let page: CGRect
    let margin: CGFloat
    private var y: CGFloat = 0

    init(context: CGContext, page: CGRect, margin: CGFloat) {
        self.context = context
        self.page = page
        self.margin = margin
    }

    private var width: CGFloat { page.width - 2 * margin }

    func begin() {
        context.beginPDFPage(nil)
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        y = page.height - margin
    }

    func end() {
        NSGraphicsContext.current = nil
        context.endPDFPage()
    }

    private func ensure(_ height: CGFloat) {
        if y - height < margin {
            end()
            begin()
        }
    }

    func gap(_ points: CGFloat) { y -= points }

    func line(_ text: String, font: NSFont = .systemFont(ofSize: 10.5), color: NSColor = .black) {
        let attributed = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: color])
        let bounds = attributed.boundingRect(with: CGSize(width: width, height: 10_000), options: [.usesLineFragmentOrigin])
        let height = ceil(bounds.height) + 3
        ensure(height)
        attributed.draw(with: CGRect(x: margin, y: y - height, width: width, height: height), options: [.usesLineFragmentOrigin])
        y -= height
    }

    func plat(_ closure: Closure) {
        let height: CGFloat = 260
        ensure(height)
        let frame = CGRect(x: margin, y: y - height, width: width, height: height)
        PlatGeometry.draw(closure, in: frame, context: context, selected: nil)
        y -= height
    }
}
