import Foundation
import AppKit
import CoreText
import CoreGraphics
import CryptoKit
@testable import FoundryCompare

/// A fictitious services agreement. Every party, place and figure is invented.
enum SyntheticContract {
    static let original: [String] = [
        "MASTER SERVICES AGREEMENT",
        "This Agreement is made between Northwind Cartography Ltd (the \"Supplier\") and Example Harbour Co. (the \"Client\").",
        "1. Services. The Supplier shall provide the survey services described in Schedule A.",
        "2. Fees. The Client shall pay each invoice within thirty (30) days of receipt.",
        "3. Term. This Agreement starts on the Effective Date and continues for twelve (12) months.",
        "4. Confidentiality. Each party shall keep the other party's confidential information secret and use it only for this Agreement.",
        "5. Liability. Neither party is liable to the other for indirect or consequential loss.",
        "6. Termination. Either party may terminate this Agreement on ninety (90) days' written notice.",
        "7. Governing law. This Agreement is governed by the laws of the Fictional Republic of Examplia."
    ]

    /// One replacement (¶4), one deletion (¶6), one inserted clause and clause 7 moved above clause 6.
    static let revised: [String] = [
        original[0], original[1], original[2],
        "2. Fees. The Client shall pay each invoice within forty-five (45) days of receipt.",
        original[4],
        "4. Confidentiality. Each party shall keep the other party's confidential information secret.",
        original[6],
        "5A. Insurance. The Supplier shall maintain professional indemnity insurance throughout the Term.",
        original[8],
        original[7]
    ]

    static func document(_ paragraphs: [String], name: String = "contract.txt",
                         options: CompareOptions = .init()) throws -> ExtractedDocument {
        try DocumentExtractor.extract(data: Data(paragraphs.joined(separator: "\n").utf8), name: name,
                                      format: .plainText, options: options)
    }

    static func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("redline-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    static func digest(_ url: URL) throws -> String {
        SHA256.hash(data: try Data(contentsOf: url)).map { String(format: "%02x", $0) }.joined()
    }
}

/// Long synthetic contracts for performance and pagination tests.
enum LongContract {
    static let vocabulary = ("supplier client agreement shall provide services within days notice party "
        + "parties confidential information term fees invoice payment schedule written consent reasonable "
        + "obligations warranty liability indemnity insurance survey deliverables acceptance records audit "
        + "subcontractor personnel premises equipment materials report charts data licence rights title "
        + "the of and to in for any all each such under this that with by as on or be from").split(separator: " ")

    /// About `words` words in clauses of roughly 48 words, each starting with a unique clause number.
    static func paragraphs(words: Int, seed: UInt64 = 7) -> [String] {
        var state = seed
        func next() -> Int {
            state = state &* 6364136223846793005 &+ 1442695040888963407
            return Int(truncatingIfNeeded: state >> 33)
        }
        return (1...max(1, words / 50)).map { clause in
            let body = (0..<48).map { _ in String(vocabulary[next() % vocabulary.count]) }.joined(separator: " ")
            return "\(clause / 10 + 1).\(clause % 10 + 1) Clause \(clause). \(body)."
        }
    }

    /// Replaces the fourth word of every `stride`-th paragraph, `count` times.
    static func edited(_ paragraphs: [String], count: Int, stride: Int) -> [String] {
        var result = paragraphs
        for edit in 0..<count {
            let index = edit * stride
            guard result.indices.contains(index) else { break }
            var words = result[index].split(separator: " ").map(String.init)
            words[4] = "amended\(edit)"
            result[index] = words.joined(separator: " ")
        }
        return result
    }
}

/// Writes fixture files the way real tools would produce them.
enum FixtureFiles {
    /// A text PDF laid out with Core Text on small pages so the contract spans several pages.
    /// Each page carries a centred "- n -" folio that extraction should ignore.
    static func pdf(_ paragraphs: [String], to url: URL, page: CGSize = CGSize(width: 320, height: 300)) throws {
        let font = NSFont.systemFont(ofSize: 11) as CTFont
        let attributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key(kCTFontAttributeName as String): font]
        let text = NSAttributedString(string: paragraphs.joined(separator: "\n"), attributes: attributes)
        let framesetter = CTFramesetterCreateWithAttributedString(text as CFAttributedString)
        let body = CGRect(x: 24, y: 40, width: page.width - 48, height: page.height - 64)
        let data = NSMutableData()
        var box = CGRect(origin: .zero, size: page)
        guard let consumer = CGDataConsumer(data: data as CFMutableData),
              let context = CGContext(consumer: consumer, mediaBox: &box, nil) else { throw CompareError.cannotRenderPDF }
        var start = 0, number = 1
        while start < text.length {
            context.beginPDFPage(nil)
            context.textMatrix = .identity
            let frame = CTFramesetterCreateFrame(framesetter, CFRange(location: start, length: 0),
                                                 CGPath(rect: body, transform: nil), nil)
            CTFrameDraw(frame, context)
            let folio = CTLineCreateWithAttributedString(NSAttributedString(string: "- \(number) -", attributes: attributes))
            context.textPosition = CGPoint(x: page.width / 2 - 10, y: 16)
            CTLineDraw(folio, context)
            context.endPDFPage()
            start += max(1, CTFrameGetVisibleStringRange(frame).length)
            number += 1
        }
        context.closePDF()
        try (data as Data).write(to: url)
    }

    /// A PDF with only graphics, like a scan without OCR. With a password, the PDF is encrypted.
    static func imageOnlyPDF(to url: URL, password: String? = nil) throws {
        let data = NSMutableData()
        var box = CGRect(x: 0, y: 0, width: 300, height: 300)
        var info: [CFString: Any] = [:]
        if let password { info[kCGPDFContextUserPassword] = password; info[kCGPDFContextOwnerPassword] = password }
        guard let consumer = CGDataConsumer(data: data as CFMutableData),
              let context = CGContext(consumer: consumer, mediaBox: &box, info as CFDictionary) else {
            throw CompareError.cannotRenderPDF
        }
        context.beginPDFPage(nil)
        context.setFillColor(gray: 0.6, alpha: 1)
        context.fill(CGRect(x: 40, y: 40, width: 220, height: 220))
        if password != nil {
            let line = CTLineCreateWithAttributedString(NSAttributedString(string: "Secret draft"))
            context.textPosition = CGPoint(x: 50, y: 270)
            CTLineDraw(line, context)
        }
        context.endPDFPage()
        context.closePDF()
        try (data as Data).write(to: url)
    }

    static func docx(_ paragraphs: [String], to url: URL) throws {
        let text = NSAttributedString(string: paragraphs.joined(separator: "\n"),
                                      attributes: [.font: NSFont.systemFont(ofSize: 12)])
        let data = try text.data(from: NSRange(location: 0, length: text.length),
                                 documentAttributes: [.documentType: NSAttributedString.DocumentType.officeOpenXML])
        try data.write(to: url)
    }

    static func text(_ paragraphs: [String], to url: URL) throws {
        try Data(paragraphs.joined(separator: "\n").utf8).write(to: url)
    }
}
