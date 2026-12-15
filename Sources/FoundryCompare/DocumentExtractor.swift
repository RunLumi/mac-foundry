import Foundation
import AppKit
import PDFKit
import CryptoKit
import FoundryCore

/// Reads PDF, Word, RTF and plain-text files into normalised paragraphs. Read-only: the source
/// file is opened, hashed and released; nothing is written next to it.
public enum DocumentExtractor {
    public static func extract(from url: URL, options: CompareOptions = .init()) throws -> ExtractedDocument {
        let name = url.lastPathComponent
        guard let format = SourceFormat.detect(pathExtension: url.pathExtension) else {
            throw CompareError.unsupportedType(name: name)
        }
        let data = try LocalFiles.withAccess(to: url) { file in
            try read(file, name: name, limit: options.limits.maxFileBytes)
        }
        return try extract(data: data, name: name, format: format, options: options)
    }

    public static func extract(data: Data, name: String, format: SourceFormat,
                               options: CompareOptions = .init()) throws -> ExtractedDocument {
        guard !data.isEmpty else { throw CompareError.empty(name: name) }
        guard data.count <= options.limits.maxFileBytes else {
            throw CompareError.fileTooLarge(name: name, limitMB: options.limits.maxFileBytes / 1_048_576)
        }
        try Task.checkCancellation()
        let hash = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        var pageCount: Int?
        let paragraphs: [SourceParagraph]
        switch format {
        case .pdf:
            (paragraphs, pageCount) = try pdfParagraphs(data, name: name, options: options)
        case .docx, .doc, .rtf:
            let text = try attributedText(data, format: format, name: name, limit: options.limits.maxCharacters)
            paragraphs = TextParagraphs.lines(TextNormalizer.normalize(text, options: options.normalization))
        case .plainText:
            let text = try utf8Text(data, name: name, limit: options.limits.maxCharacters)
            paragraphs = TextParagraphs.plainText(TextNormalizer.normalize(text, options: options.normalization))
        }
        let characters = paragraphs.reduce(0) { $0 + $1.text.utf16.count }
        guard characters <= options.limits.maxCharacters else {
            throw CompareError.tooManyCharacters(name: name, limit: options.limits.maxCharacters)
        }
        guard !paragraphs.isEmpty else {
            throw format == .pdf ? CompareError.noTextLayer(name: name) : CompareError.empty(name: name)
        }
        return ExtractedDocument(name: name, format: format, sha256: hash, pageCount: pageCount, paragraphs: paragraphs)
    }

    static func read(_ url: URL, name: String, limit: Int) throws -> Data {
        let values = try? url.resourceValues(forKeys: [.fileSizeKey, .isDirectoryKey])
        if values?.isDirectory == true { throw CompareError.unsupportedType(name: name) }
        if let size = values?.fileSize, size > limit {
            throw CompareError.fileTooLarge(name: name, limitMB: limit / 1_048_576)
        }
        do {
            return try Data(contentsOf: url, options: .mappedIfSafe)
        } catch {
            throw CompareError.unreadable(name: name)
        }
    }

    static func utf8Text(_ data: Data, name: String, limit: Int) throws -> String {
        // UTF-8 uses at most 4 bytes per character; reject early rather than decode a huge file.
        guard data.count <= limit * 4 else { throw CompareError.tooManyCharacters(name: name, limit: limit) }
        guard let text = String(data: data, encoding: .utf8) else { throw CompareError.notUTF8(name: name) }
        return text
    }

    static func attributedText(_ data: Data, format: SourceFormat, name: String, limit: Int) throws -> String {
        let type: NSAttributedString.DocumentType = switch format {
        case .docx: .officeOpenXML
        case .doc: .docFormat
        default: .rtf
        }
        let string: String
        do {
            string = try NSAttributedString(data: data, options: [.documentType: type], documentAttributes: nil).string
        } catch {
            throw CompareError.unreadable(name: name)
        }
        guard string.utf16.count <= limit * 2 else { throw CompareError.tooManyCharacters(name: name, limit: limit) }
        return string
    }

    static func pdfParagraphs(_ data: Data, name: String, options: CompareOptions) throws -> ([SourceParagraph], Int) {
        guard let document = PDFDocument(data: data) else { throw CompareError.unreadable(name: name) }
        guard !document.isLocked else { throw CompareError.lockedPDF(name: name) }
        guard document.pageCount > 0 else { throw CompareError.empty(name: name) }
        guard document.pageCount <= options.limits.maxPages else {
            throw CompareError.tooManyPages(name: name, limit: options.limits.maxPages)
        }
        var paragraphs: [SourceParagraph] = []
        var characters = 0
        for index in 0..<document.pageCount {
            try Task.checkCancellation()
            let raw = document.page(at: index)?.string ?? ""
            characters += raw.utf16.count
            guard characters <= options.limits.maxCharacters * 2 else {
                throw CompareError.tooManyCharacters(name: name, limit: options.limits.maxCharacters)
            }
            let lines = TextNormalizer.normalize(raw, options: options.normalization)
                .split(separator: "\n", omittingEmptySubsequences: false)
            PDFParagraphs.append(PDFParagraphs.paragraphs(lines: lines, page: index + 1), to: &paragraphs)
        }
        return (paragraphs, document.pageCount)
    }
}
