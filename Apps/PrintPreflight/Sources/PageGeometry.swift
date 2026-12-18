import Foundation
import CoreGraphics
import PDFKit
import FoundryCore
import FoundryDocuments

struct EdgeBleed: Equatable, Sendable {
    /// Millimetres. Negative when the bleed sits inside the trim on that edge.
    let left, right, top, bottom: Double

    func millimetres(at edge: PageEdge) -> Double {
        switch edge {
        case .left: return left
        case .right: return right
        case .top: return top
        case .bottom: return bottom
        }
    }
}

enum PageEdge: String, CaseIterable, Sendable {
    case left, right, top, bottom

    var title: String {
        switch self {
        case .left: return String(localized: "Left")
        case .right: return String(localized: "Right")
        case .top: return String(localized: "Top")
        case .bottom: return String(localized: "Bottom")
        }
    }
}

struct PageGeometry: Equatable, Sendable {
    let page: Int            // 1-based
    let media: CGRect        // PDF points, as returned by CGPDFPage.getBoxRect
    let bleed: CGRect
    let trim: CGRect
    let trimExplicit: Bool   // TrimBox written in the page dictionary
    let bleedExplicit: Bool

    var trimSizeMM: (width: Double, height: Double) {
        (Self.millimetres(trim.width), Self.millimetres(trim.height))
    }

    var edges: EdgeBleed {
        EdgeBleed(
            left: Self.millimetres(trim.minX - bleed.minX),
            right: Self.millimetres(bleed.maxX - trim.maxX),
            top: Self.millimetres(bleed.maxY - trim.maxY),
            bottom: Self.millimetres(trim.minY - bleed.minY)
        )
    }

    /// Edges whose bleed is shorter than `requiredMM`, in order left, right, top, bottom.
    /// Compared in PDF points with no tolerance, like the engine's `BleedCheck.meets`, so a page the
    /// engine warns about always has at least one short edge here. Empty boxes count as short everywhere.
    func shortEdges(requiredMM: Double) -> [PageEdge] {
        guard !trim.isEmpty, !bleed.isEmpty else { return PageEdge.allCases }
        let required = CGFloat(requiredMM) * 72 / 25.4
        let points: [PageEdge: CGFloat] = [
            .left: trim.minX - bleed.minX,
            .right: bleed.maxX - trim.maxX,
            .top: bleed.maxY - trim.maxY,
            .bottom: trim.minY - bleed.minY,
        ]
        return PageEdge.allCases.filter { (points[$0] ?? 0) < required }
    }

    static func read(url: URL, page: Int) throws -> PageGeometry {
        try LocalFiles.withAccess(to: url) { file -> PageGeometry in
            guard let document = PDFDocument(url: file), !document.isLocked, document.pageCount > 0 else {
                throw ReportError.invalidInput
            }
            guard (1...document.pageCount).contains(page) else {
                throw ReportError.invalidInput
            }
            try Task.checkCancellation()
            guard let ref = document.page(at: page - 1)?.pageRef else {
                throw ReportError.invalidInput
            }
            return PageGeometry(
                page: page,
                media: ref.getBoxRect(.mediaBox),
                bleed: ref.getBoxRect(.bleedBox),
                trim: ref.getBoxRect(.trimBox),
                trimExplicit: isWritten("TrimBox", in: ref),
                bleedExplicit: isWritten("BleedBox", in: ref)
            )
        }
    }

    private static func millimetres(_ points: CGFloat) -> Double {
        Double(points) * 25.4 / 72
    }

    private static func isWritten(_ key: String, in page: CGPDFPage) -> Bool {
        guard let dictionary = page.dictionary else { return false }
        var array: CGPDFArrayRef?
        return CGPDFDictionaryGetArray(dictionary, key, &array)
    }
}

enum GeometryText {
    /// One decimal place in the current locale. Values that round to zero never show a minus sign.
    static func mm(_ value: Double) -> String {
        let shown = abs(value) < 0.05 ? 0 : value
        return shown.formatted(.number.precision(.fractionLength(1)))
    }

    /// A short edge is rounded down to hundredths, so a value just under the requirement never
    /// reads as the requirement itself (2.9999 mm shows "2.99", not "3.0").
    static func mm(_ value: Double, short: Bool) -> String {
        guard short else { return mm(value) }
        let floored = (value * 100).rounded(.down) / 100
        return floored.formatted(.number.precision(.fractionLength(1...2)))
    }

    static func edgesLine(_ edges: EdgeBleed, short: [PageEdge]) -> String {
        PageEdge.allCases.map { edge -> String in
            let isShort = short.contains(edge)
            let value = mm(edges.millimetres(at: edge), short: isShort)
            if isShort {
                return String(localized: "\(edge.title) \(value) mm (short)")
            }
            return String(localized: "\(edge.title) \(value) mm")
        }
        .joined(separator: " · ")
    }

    static func sentence(_ geometry: PageGeometry, requiredMM: Double) -> String {
        let width = mm(geometry.trimSizeMM.width)
        let height = mm(geometry.trimSizeMM.height)
        let edgeText = edgesLine(geometry.edges, short: geometry.shortEdges(requiredMM: requiredMM))
        let required = mm(requiredMM)
        return String(localized: "Page \(geometry.page). Trim \(width) × \(height) mm.")
            + " " + String(localized: "Bleed: \(edgeText).")
            + " " + String(localized: "Required \(required) mm.")
    }
}
