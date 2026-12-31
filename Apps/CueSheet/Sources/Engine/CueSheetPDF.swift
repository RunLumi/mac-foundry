import CoreGraphics
import CoreText
import Foundation

/// One item in the PDF flow. Heights are fixed, so pagination is deterministic and cells never wrap.
enum PDFBlock: Equatable, Sendable {
    case title(String)
    case meta(String)
    case sectionLabel(String)
    case credit(String)
    case spacer
    case tableHeader
    case row([String])
    case message(String)

    var height: CGFloat {
        switch self {
        case .title: 26
        case .meta, .sectionLabel: 16
        case .credit: 12
        case .spacer: 10
        case .tableHeader, .message: 18
        case .row: 15
        }
    }
}

/// Places blocks onto pages. The table header is repeated at the top of every page that holds rows.
struct PDFPaginator: Sendable {
    private(set) var pages: [[PDFBlock]] = [[]]
    private var used: CGFloat = 0
    private var headerOnPage = false
    private let capacity: CGFloat

    init(capacity: CGFloat) {
        self.capacity = capacity
    }

    mutating func place(_ block: PDFBlock) {
        startPageIfNeeded(for: block.height)
        append(block)
    }

    mutating func placeRow(_ cells: [String]) {
        let row = PDFBlock.row(cells)
        let headerHeight = headerOnPage ? 0 : PDFBlock.tableHeader.height
        startPageIfNeeded(for: headerHeight + row.height)
        if !headerOnPage {
            append(.tableHeader)
            headerOnPage = true
        }
        append(row)
    }

    private mutating func startPageIfNeeded(for needed: CGFloat) {
        guard used > 0, used + needed > capacity else { return }
        pages.append([])
        used = 0
        headerOnPage = false
    }

    private mutating func append(_ block: PDFBlock) {
        pages[pages.count - 1].append(block)
        used += block.height
    }
}

/// Renders a cue sheet as a US Letter landscape PDF with CoreGraphics and CoreText.
enum CueSheetPDF {
    static let pageSize = CGSize(width: 792, height: 612)
    static let margin: CGFloat = 36
    static let footerHeight: CGFloat = 16
    /// Ten columns in the same order as the CSV, totalling the 720 pt content width. The last one is the library.
    static let columnWidths: [CGFloat] = [46, 126, 36, 66, 66, 44, 40, 122, 94, 80]

    static var contentWidth: CGFloat { pageSize.width - 2 * margin }
    static var contentHeight: CGFloat { pageSize.height - 2 * margin - footerHeight }

    static func data(for sheet: CueSheet) -> Data {
        let pages = layoutPages(for: sheet)
        let output = NSMutableData()
        guard let consumer = CGDataConsumer(data: output as CFMutableData) else { return Data() }
        var mediaBox = CGRect(origin: .zero, size: pageSize)
        guard let context = CGContext(consumer: consumer, mediaBox: &mediaBox, nil) else { return Data() }
        let fonts = Fonts.make()
        for (index, blocks) in pages.enumerated() {
            context.beginPDFPage(nil)
            draw(blocks, in: context, fonts: fonts)
            drawFooter(page: index + 1, of: pages.count, in: context, fonts: fonts)
            context.endPDFPage()
        }
        context.closePDF()
        return output as Data
    }

    /// The blocks on each page, before drawing. Deterministic for a given sheet.
    static func layoutPages(for sheet: CueSheet) -> [[PDFBlock]] {
        var paginator = PDFPaginator(capacity: contentHeight)
        let production = sheet.production.trimmedText
        paginator.place(.title(production.isEmpty ? String(localized: "Cue Sheet") : production))
        paginator.place(.meta(metaLine(for: sheet)))
        paginator.place(.sectionLabel(String(localized: "Credits")))
        if sheet.parties.isEmpty {
            paginator.place(.message(String(localized: "No credits listed.")))
        }
        for party in sheet.parties {
            paginator.place(.credit(creditLine(for: party)))
        }
        paginator.place(.spacer)
        if sheet.cues.isEmpty {
            paginator.place(.message(String(localized: "No cues")))
        }
        for cue in sheet.cues {
            paginator.placeRow(CueSheetCSV.fields(for: cue, in: sheet))
        }
        return paginator.pages
    }

    private static func metaLine(for sheet: CueSheet) -> String {
        var parts: [String] = []
        let episode = sheet.episode.trimmedText
        if !episode.isEmpty { parts.append(episode) }
        parts.append(sheet.rate.displayName)
        parts.append(String(localized: "Total music \(Timecode.minutesAndSeconds(sheet.totalMusicSeconds))"))
        return parts.joined(separator: "  ·  ")
    }

    private static func creditLine(for party: Party) -> String {
        let name = party.name.trimmedText.isEmpty ? String(localized: "Unnamed") : party.name.trimmedText
        let society = party.society.trimmedText
        let suffix = society.isEmpty ? "" : "  ·  \(society)"
        return "\(party.role.rawValue): \(name)\(suffix)  \(party.percentText)%"
    }

    // MARK: - Drawing

    private static func draw(_ blocks: [PDFBlock], in context: CGContext, fonts: Fonts) {
        var top = margin
        for block in blocks {
            drawBlock(block, top: top, in: context, fonts: fonts)
            top += block.height
        }
    }

    private static func drawBlock(_ block: PDFBlock, top: CGFloat, in context: CGContext, fonts: Fonts) {
        switch block {
        case .title(let text):
            drawText(text, x: margin, top: top, width: contentWidth, font: fonts.title, in: context)
        case .meta(let text), .credit(let text), .message(let text):
            drawText(text, x: margin, top: top, width: contentWidth, font: fonts.regular, in: context)
        case .sectionLabel(let text):
            drawText(text, x: margin, top: top, width: contentWidth, font: fonts.bold, in: context)
        case .spacer:
            break
        case .tableHeader:
            drawRow(CueSheetCSV.header, top: top, font: fonts.bold, in: context)
        case .row(let cells):
            drawRow(cells, top: top, font: fonts.regular, in: context)
        }
    }

    private static func drawRow(_ cells: [String], top: CGFloat, font: CTFont, in context: CGContext) {
        var x = margin
        for (index, width) in columnWidths.enumerated() {
            let text = index < cells.count ? cells[index] : ""
            drawText(text, x: x + 4, top: top, width: width - 8, font: font, in: context)
            x += width
        }
    }

    private static func drawFooter(page: Int, of total: Int, in context: CGContext, fonts: Fonts) {
        let label = String(localized: "Page \(page) of \(total)")
        drawText(label, x: margin, top: margin + contentHeight + 8, width: 200, font: fonts.regular, in: context)
    }

    /// Draws one line at `top` (measured from the top of the page), truncated with an ellipsis to `width`.
    private static func drawText(_ text: String, x: CGFloat, top: CGFloat, width: CGFloat, font: CTFont, in context: CGContext) {
        let flat = String(text.map { $0.isNewline ? Character(" ") : $0 })
        guard width > 0, !flat.isEmpty else { return }
        let key = NSAttributedString.Key(rawValue: kCTFontAttributeName as String)
        let attributes: [NSAttributedString.Key: Any] = [key: font]
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: flat, attributes: attributes))
        let token = CTLineCreateWithAttributedString(NSAttributedString(string: "…", attributes: attributes))
        let fitted = CTLineCreateTruncatedLine(line, Double(width), .end, token) ?? line
        context.textPosition = CGPoint(x: x, y: pageSize.height - top - CTFontGetAscent(font))
        CTLineDraw(fitted, context)
    }

    // MARK: - Fonts

    private struct Fonts {
        let title: CTFont
        let regular: CTFont
        let bold: CTFont

        static func make() -> Fonts {
            Fonts(title: font(size: 18, bold: true), regular: font(size: 9, bold: false), bold: font(size: 9, bold: true))
        }

        private static func font(size: CGFloat, bold: Bool) -> CTFont {
            let base = CTFontCreateUIFontForLanguage(.system, size, nil)
                ?? CTFontCreateWithName("Helvetica" as CFString, size, nil)
            guard bold else { return base }
            return CTFontCreateCopyWithSymbolicTraits(base, size, nil, .traitBold, .traitBold) ?? base
        }
    }
}
