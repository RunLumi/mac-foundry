import SwiftUI

/// Parity tokens. One accent, proofreader's blue, for selection and the language rail. Status colours are
/// semantic and always come with a symbol and words.
enum ParityStyle {
    static let accent = Color("Proof")
    /// Fill for prominent buttons: darker than the accent in dark mode, so white labels keep contrast.
    static let buttonFill = Color("ProofButton")
    static let sidebarMinWidth: CGFloat = 220
    static let sheetMinWidth: CGFloat = 460
    static let rowSpacing: CGFloat = 6
    static let languageColumn: CGFloat = 24

    static func tint(_ severity: Severity) -> Color {
        switch severity {
        case .error: .red
        case .check: .orange
        case .style: .secondary
        }
    }

    static func symbol(_ severity: Severity) -> String {
        switch severity {
        case .error: "xmark.octagon.fill"
        case .check: "exclamationmark.triangle.fill"
        case .style: "textformat.size"
        }
    }

    static func symbol(_ level: Verdict.Level) -> String {
        switch level {
        case .blocked: "xmark.octagon.fill"
        case .review: "exclamationmark.triangle.fill"
        case .clean: "checkmark.seal.fill"
        }
    }

    static func tint(_ level: Verdict.Level) -> Color {
        switch level {
        case .blocked: .red
        case .review: .orange
        case .clean: .green
        }
    }

    /// Short language label for the rail: "en-US" → "EN".
    static func languageLabel(_ code: String, fallback: String) -> String {
        let base = code.split(whereSeparator: { $0 == "-" || $0 == "_" }).first.map(String.init) ?? ""
        return base.isEmpty ? fallback : base.uppercased()
    }

    /// Segment text with tags dimmed and the given marks highlighted in the severity colour.
    static func marked(_ text: String, marks: [String], tint: Color) -> AttributedString {
        var out = AttributedString(text)
        // Tags (⟨1⟩) read as quiet placeholders, not words.
        var searchStart = out.startIndex
        while let open = out[searchStart...].characters.firstIndex(of: "⟨"),
              let close = out[open...].characters.firstIndex(of: "⟩") {
            let range = open..<out.index(afterCharacter: close)
            out[range].foregroundColor = .secondary
            out[range].font = .body.monospaced()
            searchStart = range.upperBound
        }
        var taken: [Range<AttributedString.Index>] = []
        for mark in marks where !mark.isEmpty {
            var start = out.startIndex
            while let range = out[start...].range(of: mark) {
                start = range.upperBound
                if taken.contains(where: { $0.overlaps(range) }) { continue }
                out[range].backgroundColor = tint.opacity(0.22)
                out[range].underlineStyle = .single
                taken.append(range)
                break
            }
        }
        return out
    }
}
