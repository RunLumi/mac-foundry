import Foundation
import PDFKit
import CoreGraphics
import FoundryCore

public struct PreflightFinding: Sendable, Identifiable {
    public enum Level: String, Sendable { case warning, review, info }
    public let id = UUID()
    public let level: Level
    public let file: String
    public let page: Int?
    public let message: String
    public init(level: Level, file: String, page: Int?, message: String) {
        self.level = level; self.file = file; self.page = page; self.message = message
    }
    public var line: String { "\(level.rawValue.uppercased()) | \(file)\(page.map { " p.\($0)" } ?? "") | \(message)" }
}

public enum BleedCheck {
    public static func meets(trim: CGRect, bleed: CGRect, requiredPoints: CGFloat) -> Bool {
        guard requiredPoints.isFinite, requiredPoints >= 0, !trim.isEmpty, !bleed.isEmpty else { return false }
        return bleed.contains(trim.insetBy(dx: -requiredPoints, dy: -requiredPoints))
    }
}

public actor PreflightEngine {
    public init() {}
    public func inspect(_ urls: [URL], minimumBleedMM: Double) throws -> [PreflightFinding] {
        guard minimumBleedMM.isFinite, (0...30).contains(minimumBleedMM) else { throw ReportError.invalidInput }
        var findings: [PreflightFinding] = []
        for url in urls {
            try Task.checkCancellation()
            let name = url.lastPathComponent
            func item(_ level: PreflightFinding.Level, _ page: Int?, _ text: String) -> PreflightFinding {
                .init(level: level, file: name, page: page, message: text)
            }
            let result = try LocalFiles.withAccess(to: url) { file -> [PreflightFinding] in
                guard let doc = PDFDocument(url: file), !doc.isLocked, doc.pageCount > 0 else {
                    return [item(.warning, nil, "Unreadable, empty or locked PDF.")]
                }
                var output = [item(.info, nil, "\(doc.pageCount) pages; geometric checks only.")]
                for index in 0..<doc.pageCount {
                    try Task.checkCancellation()
                    guard let ref = doc.page(at: index)?.pageRef else {
                        output.append(item(.warning, index + 1, "Page unavailable.")); continue
                    }
                    let trim = ref.getBoxRect(.trimBox), bleed = ref.getBoxRect(.bleedBox), media = ref.getBoxRect(.mediaBox)
                    if trim.isEmpty || !media.contains(trim) || !media.contains(bleed) {
                        output.append(item(.warning, index + 1, "Invalid effective page-box geometry."))
                    }
                    if !BleedCheck.meets(trim: trim, bleed: bleed, requiredPoints: minimumBleedMM * 72 / 25.4) {
                        output.append(item(.warning, index + 1, "Effective bleed box does not extend by \(minimumBleedMM) mm on all sides."))
                    }
                    if index == 0 {
                        output.append(item(.info, 1, String(format: "Effective trim %.1f × %.1f mm.", trim.width * 25.4 / 72, trim.height * 25.4 / 72)))
                    }
                }
                output.append(item(.review, nil, "NOT CHECKED: actual artwork bleed, RGB/CMYK, ink coverage, spot colors, fonts, image DPI, overprint, PDF/X."))
                return output
            }
            findings.append(contentsOf: result)
        }
        return findings
    }
}
