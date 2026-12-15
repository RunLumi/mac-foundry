import Foundation
import AppKit
import CoreText

/// System fonts and colours for the redline PDF. Built per render: Core Foundation values are not shared.
struct RedlineStyle {
    static let markKey = NSAttributedString.Key("FoundryRedlineMark")
    static let deletedMark = 1
    static let insertedMark = 2

    let body: CTFont
    let bodyItalic: CTFont
    let small: CTFont
    let mono: CTFont
    let label: CTFont
    let title: CTFont
    let ink = CGColor(srgbRed: 0.08, green: 0.08, blue: 0.09, alpha: 1)
    let muted = CGColor(srgbRed: 0.36, green: 0.36, blue: 0.38, alpha: 1)
    let deleted = CGColor(srgbRed: 0.72, green: 0.05, blue: 0.05, alpha: 1)
    let inserted = CGColor(srgbRed: 0.04, green: 0.24, blue: 0.72, alpha: 1)

    init() {
        let system = NSFont.systemFont(ofSize: 10.5)
        let serif = system.fontDescriptor.withDesign(.serif).flatMap { NSFont(descriptor: $0, size: 10.5) } ?? system
        body = serif as CTFont
        bodyItalic = CTFontCreateCopyWithSymbolicTraits(body, 0, nil, .traitItalic, .traitItalic) ?? body
        small = NSFont.systemFont(ofSize: 8.5) as CTFont
        mono = NSFont.monospacedSystemFont(ofSize: 7.5, weight: .regular) as CTFont
        label = NSFont.systemFont(ofSize: 9.5, weight: .semibold) as CTFont
        title = NSFont.systemFont(ofSize: 18, weight: .bold) as CTFont
    }

    func attributes(_ font: CTFont, _ color: CGColor, indent: CGFloat = 0, after: CGFloat = 4,
                    mark: Int? = nil) -> [NSAttributedString.Key: Any] {
        var attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): font,
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): color,
            NSAttributedString.Key(kCTParagraphStyleAttributeName as String): Self.paragraph(indent: indent, after: after)
        ]
        if let mark { attributes[Self.markKey] = mark }
        return attributes
    }

    static func paragraph(indent: CGFloat, after: CGFloat) -> CTParagraphStyle {
        var values: [CGFloat] = [indent, after]
        return values.withUnsafeMutableBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return CTParagraphStyleCreate(nil, 0) }
            let size = MemoryLayout<CGFloat>.size
            let settings = [
                CTParagraphStyleSetting(spec: .headIndent, valueSize: size, value: base),
                CTParagraphStyleSetting(spec: .paragraphSpacing, valueSize: size, value: base + 1)
            ]
            return CTParagraphStyleCreate(settings, settings.count)
        }
    }
}

/// Builds the attributed text flows of the redline PDF.
enum RedlineContent {
    static func cover(_ result: CompareResult, date: Date, style: RedlineStyle) -> NSMutableAttributedString {
        let text = NSMutableAttributedString()
        func add(_ string: String, _ attributes: [NSAttributedString.Key: Any]) {
            text.append(NSAttributedString(string: string, attributes: attributes))
        }
        add("Redline comparison\n", style.attributes(style.title, style.ink, after: 10))
        for (role, info) in [("Original", result.original), ("Revised", result.revised)] {
            add("\(role): \(info.name)\n", style.attributes(style.label, style.ink, after: 1))
            add("SHA-256 \(info.sha256)\n", style.attributes(style.mono, style.muted, indent: 12, after: 1))
            add(describe(info) + "\n", style.attributes(style.small, style.muted, after: 7))
        }
        add("Compared: \(date.formatted(date: .long, time: .shortened)), on this Mac\n",
            style.attributes(style.small, style.ink, after: 7))
        add(result.summary.countsLabel + "\n", style.attributes(style.label, style.ink, after: 1))
        add("Words: \(result.summary.wordsAdded) added, \(result.summary.wordsRemoved) removed\n",
            style.attributes(style.small, style.ink, after: 7))
        if result.isIdentical {
            add("No differences were found in the compared text.\n", style.attributes(style.label, style.ink, after: 7))
        }
        legend(into: text, style: style)
        add(notice + "\n\n", style.attributes(style.small, style.muted, after: 14))
        return text
    }

    static let notice = "Text comparison only. Formatting, tables, images and tracked changes inside the files are "
        + "not compared. Review before relying on it."

    static func describe(_ info: DocumentInfo) -> String {
        var parts = [info.format.displayName]
        if let pages = info.pageCount { parts.append(pages == 1 ? "1 page" : "\(pages) pages") }
        parts.append("\(info.paragraphCount) paragraphs")
        parts.append("\(info.wordCount) words")
        return parts.joined(separator: " · ")
    }

    static func legend(into text: NSMutableAttributedString, style: RedlineStyle) {
        let plain = style.attributes(style.small, style.ink, after: 2)
        let rows: [(String, [NSAttributedString.Key: Any], String)] = [
            ("deleted", style.attributes(style.body, style.deleted, after: 2, mark: RedlineStyle.deletedMark),
             "  Deleted text: red, struck through"),
            ("inserted", style.attributes(style.body, style.inserted, after: 2, mark: RedlineStyle.insertedMark),
             "  Inserted text: blue, double underlined"),
            ("[3]", style.attributes(style.small, style.muted, after: 2), "  Change number, listed at the end"),
            ("Moved from original ¶4", style.attributes(style.bodyItalic, style.muted, after: 2),
             "  Paragraph moved without edits")
        ]
        text.append(NSAttributedString(string: "Legend\n", attributes: style.attributes(style.label, style.ink, after: 2)))
        for (sample, attributes, meaning) in rows {
            text.append(NSAttributedString(string: sample, attributes: attributes))
            text.append(NSAttributedString(string: meaning + "\n", attributes: plain))
        }
    }

    static func body(_ result: CompareResult, into text: NSMutableAttributedString, style: RedlineStyle) throws {
        for (index, paragraph) in result.paragraphs.enumerated() {
            if index % 200 == 0 { try Task.checkCancellation() }
            for segment in paragraph.segments {
                text.append(NSAttributedString(string: segment.text, attributes: attributes(segment.kind, style)))
            }
            text.append(NSAttributedString(string: "\n", attributes: style.attributes(style.body, style.ink, after: 6)))
        }
    }

    static func attributes(_ kind: SegmentKind, _ style: RedlineStyle) -> [NSAttributedString.Key: Any] {
        switch kind {
        case .unchanged: style.attributes(style.body, style.ink, after: 6)
        case .moved: style.attributes(style.body, style.ink, after: 6)
        case .deleted: style.attributes(style.body, style.deleted, after: 6, mark: RedlineStyle.deletedMark)
        case .inserted: style.attributes(style.body, style.inserted, after: 6, mark: RedlineStyle.insertedMark)
        case .marker: style.attributes(style.small, style.muted, after: 6)
        case .note: style.attributes(style.bodyItalic, style.muted, after: 6)
        }
    }

    static func changeList(_ result: CompareResult, style: RedlineStyle) throws -> NSMutableAttributedString {
        let text = NSMutableAttributedString()
        let heading = result.isIdentical ? "Change list: no changes" : "Change list (\(result.changes.count))"
        text.append(NSAttributedString(string: heading + "\n", attributes: style.attributes(style.title, style.ink, after: 10)))
        for (index, change) in result.changes.enumerated() {
            if index % 200 == 0 { try Task.checkCancellation() }
            let title = "\(change.id). \(change.kind.label) · \(change.locationLabel)\n"
            text.append(NSAttributedString(string: title, attributes: style.attributes(style.label, style.ink, after: 2)))
            for (label, value) in excerpts(change) {
                text.append(NSAttributedString(string: "\(label): \(clip(value))\n",
                                               attributes: style.attributes(style.small, style.ink, indent: 14, after: 2)))
            }
            text.append(NSAttributedString(string: "\n", attributes: style.attributes(style.small, style.ink, after: 2)))
        }
        return text
    }

    static func excerpts(_ change: Change) -> [(String, String)] {
        var rows: [(String, String)] = []
        if !change.deletedText.isEmpty { rows.append(("Deleted", change.deletedText)) }
        if !change.insertedText.isEmpty { rows.append(("Inserted", change.insertedText)) }
        if !change.movedText.isEmpty { rows.append(("Moved", change.movedText)) }
        if !change.contextBefore.isEmpty || !change.contextAfter.isEmpty {
            rows.append(("Context", "…\(change.contextBefore) ‸ \(change.contextAfter)…"))
        }
        return rows
    }

    static func clip(_ text: String, limit: Int = 280) -> String {
        text.count <= limit ? text : String(text.prefix(limit)) + "…"
    }
}
