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
    public func inspect(_ urls: [URL], minimumBleedMM: Double, targetWidthMM: Double = 0, targetHeightMM: Double = 0) throws -> [PreflightFinding] {
        guard minimumBleedMM.isFinite, (0...30).contains(minimumBleedMM),
              targetWidthMM.isFinite, targetHeightMM.isFinite,
              (0...2000).contains(targetWidthMM), (0...2000).contains(targetHeightMM),
              (targetWidthMM == 0) == (targetHeightMM == 0) else { throw ReportError.invalidInput }
        var findings: [PreflightFinding] = []
        var processed = Set<String>()
        for root in urls {
            try LocalFiles.withAccess(to: root) { root in
                let batch = try BatchFiles.pdfs(in: root)
                if batch.isEmpty {
                    findings.append(.init(level: .review, file: root.lastPathComponent, page: nil, message: "No regular PDF files found."))
                }
                for url in batch {
                    guard processed.insert(url.standardizedFileURL.path).inserted else { continue }
                    guard processed.count <= 1000 else { throw BatchFileError.tooMany }
                    let label = root == url ? url.lastPathComponent : root.lastPathComponent + "/" + String(url.path.dropFirst(root.path.count)).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
                    findings.append(contentsOf: try inspectFile(url, name: label, minimumBleedMM: minimumBleedMM, targetWidthMM: targetWidthMM, targetHeightMM: targetHeightMM))
                }
            }
        }
        return findings
    }
    /// A page box exactly as written in the page dictionary (not inherited), normalised; nil if absent
    /// or malformed.
    static func writtenBox(_ key: String, in page: CGPDFPage) -> CGRect? {
        guard let dictionary = page.dictionary else { return nil }
        var array: CGPDFArrayRef?
        guard CGPDFDictionaryGetArray(dictionary, key, &array), let array, CGPDFArrayGetCount(array) == 4 else { return nil }
        var values: [CGFloat] = []
        for index in 0..<4 {
            var number: CGPDFReal = 0
            guard CGPDFArrayGetNumber(array, index, &number) else { return nil }
            values.append(number)
        }
        return CGRect(x: values[0], y: values[1], width: values[2] - values[0], height: values[3] - values[1]).standardized
    }

    private func inspectFile(_ url: URL, name: String, minimumBleedMM: Double, targetWidthMM: Double, targetHeightMM: Double) throws -> [PreflightFinding] {
            try Task.checkCancellation()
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
                    // getBoxRect clamps or falls back differently across macOS versions (macOS 15 can return
                    // a valid-looking fallback for a box wholly outside the media box), so the boxes as
                    // written in the file are checked too.
                    let written = ["TrimBox", "BleedBox"].compactMap { Self.writtenBox($0, in: ref) }
                    if trim.isEmpty || !media.contains(trim) || !media.contains(bleed)
                        || written.contains(where: { $0.isEmpty || !media.contains($0) }) {
                        output.append(item(.warning, index + 1, "Invalid effective page-box geometry."))
                    }
                    if !BleedCheck.meets(trim: trim, bleed: bleed, requiredPoints: minimumBleedMM * 72 / 25.4) {
                        output.append(item(.warning, index + 1, "Effective bleed box does not extend by \(minimumBleedMM) mm on all sides."))
                    }
                    if let dictionary = ref.dictionary {
                        var array: CGPDFArrayRef?
                        if !CGPDFDictionaryGetArray(dictionary, "TrimBox", &array) {
                            output.append(item(.review, index + 1, "TrimBox not explicit on page; effective fallback used."))
                        }
                        if !CGPDFDictionaryGetArray(dictionary, "BleedBox", &array) {
                            output.append(item(.review, index + 1, "BleedBox not explicit on page; effective fallback used."))
                        }
                    }
                    let widthMM = trim.width * 25.4 / 72, heightMM = trim.height * 25.4 / 72
                    if targetWidthMM > 0 && (abs(widthMM - targetWidthMM) > 0.25 || abs(heightMM - targetHeightMM) > 0.25) {
                        output.append(item(.warning, index + 1, String(format: "Trim %.2f × %.2f mm differs from target (±0.25 mm).", widthMM, heightMM)))
                    }
                    if index == 0 {
                        output.append(item(.info, 1, String(format: "Effective trim %.1f × %.1f mm.", trim.width * 25.4 / 72, trim.height * 25.4 / 72)))
                    }
                }
                output.append(item(.review, nil, "NOT CHECKED: actual artwork bleed, RGB/CMYK, ink coverage, spot colors, fonts, image DPI, overprint, PDF/X."))
                return output
            }
            return result
    }
}
