import Foundation
import CoreGraphics
import CoreText

/// Text style for the invoice PDF. System fonts only (SF via CoreText UI font types).
struct InkStyle {
    enum Weight { case regular, bold }
    let size: CGFloat
    let weight: Weight
    let gray: CGFloat
    let alignment: CTTextAlignment
    /// Tabular (fixed-width) digits so figures line up in columns.
    let tabular: Bool

    init(_ size: CGFloat, _ weight: Weight = .regular, gray: CGFloat = 0, align: CTTextAlignment = .left,
         tabular: Bool = false) {
        self.size = size
        self.weight = weight
        self.gray = gray
        self.alignment = align
        self.tabular = tabular
    }

    var font: CTFont {
        let type: CTFontUIFontType = weight == .bold ? .emphasizedSystem : .system
        let base = CTFontCreateUIFontForLanguage(type, size, nil) ?? CTFontCreateWithName("Helvetica" as CFString, size, nil)
        guard tabular else { return base }
        let feature = [kCTFontOpenTypeFeatureTag: "tnum", kCTFontOpenTypeFeatureValue: 1] as [CFString: Any]
        let descriptor = CTFontDescriptorCreateWithAttributes([kCTFontFeatureSettingsAttribute: [feature]] as CFDictionary)
        return CTFontCreateCopyWithAttributes(base, size, nil, descriptor)
    }

    func with(align: CTTextAlignment) -> InkStyle {
        InkStyle(size, weight, gray: gray, align: align, tabular: tabular)
    }
}

/// CoreText drawing in top-down page coordinates (y measured from the top edge).
struct PDFInk {
    let context: CGContext
    let pageHeight: CGFloat

    static func attributed(_ text: String, _ style: InkStyle) -> CFAttributedString {
        var alignment = style.alignment
        let paragraph = withUnsafeBytes(of: &alignment) { pointer -> CTParagraphStyle in
            guard let base = pointer.baseAddress else { return CTParagraphStyleCreate(nil, 0) }
            var setting = CTParagraphStyleSetting(spec: .alignment, valueSize: MemoryLayout<CTTextAlignment>.size,
                                                  value: base)
            return CTParagraphStyleCreate(&setting, 1)
        }
        let attributes = [
            kCTFontAttributeName: style.font,
            kCTForegroundColorAttributeName: CGColor(gray: style.gray, alpha: 1),
            kCTParagraphStyleAttributeName: paragraph
        ] as CFDictionary
        return CFAttributedStringCreate(nil, text as CFString, attributes) ?? CFAttributedStringCreate(nil, "" as CFString, nil)
    }

    /// Height of `text` wrapped to `width`.
    static func height(_ text: String, _ style: InkStyle, width: CGFloat) -> CGFloat {
        guard !text.isEmpty else { return 0 }
        let setter = CTFramesetterCreateWithAttributedString(attributed(text, style))
        let size = CTFramesetterSuggestFrameSizeWithConstraints(setter, CFRange(location: 0, length: 0), nil,
                                                                CGSize(width: width, height: .greatestFiniteMagnitude), nil)
        return ceil(size.height)
    }

    /// Draws wrapped text with its top edge at `top`. Returns the height used.
    @discardableResult
    func text(_ text: String, _ style: InkStyle, x: CGFloat, top: CGFloat, width: CGFloat) -> CGFloat {
        let height = Self.height(text, style, width: width)
        guard height > 0 else { return 0 }
        let rect = CGRect(x: x, y: pageHeight - top - height - 1, width: width, height: height + 1)
        let setter = CTFramesetterCreateWithAttributedString(Self.attributed(text, style))
        let frame = CTFramesetterCreateFrame(setter, CFRange(location: 0, length: 0), CGPath(rect: rect, transform: nil), nil)
        context.textMatrix = .identity
        CTFrameDraw(frame, context)
        return height
    }

    /// A horizontal hairline at `y` (top-down).
    func rule(x: CGFloat, y: CGFloat, width: CGFloat, gray: CGFloat = 0.8, weight: CGFloat = 0.5) {
        context.setStrokeColor(CGColor(gray: gray, alpha: 1))
        context.setLineWidth(weight)
        context.move(to: CGPoint(x: x, y: pageHeight - y))
        context.addLine(to: CGPoint(x: x + width, y: pageHeight - y))
        context.strokePath()
    }
}
