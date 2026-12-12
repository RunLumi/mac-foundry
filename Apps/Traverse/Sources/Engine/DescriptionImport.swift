import AppKit
import PDFKit
import UniformTypeIdentifiers

/// Reads the text of a description from a file the person chose. Read-only: the source file is
/// never written, moved or locked open. Size is checked before reading.
enum DescriptionImport {
    enum Failure: Error, Equatable, LocalizedError {
        case unreadable, tooLarge, unsupportedType, noTextLayer, tooLong, locked

        var errorDescription: String? {
            switch self {
            case .unreadable: "The file could not be read. It may be missing, damaged or not what its name says."
            case .tooLarge: "The file is too large (limit 20 MB, or 5 MB for Word and RTF). Copy the legal description into a smaller file or paste it."
            case .unsupportedType: "Traverse reads plain text, RTF, Word (.docx) and PDF files with a text layer."
            case .noTextLayer: "This PDF has no text layer (it is probably a scan). Traverse does not read scans; type or paste the description."
            case .tooLong: "The text is too long to be a legal description. Paste just the description."
            case .locked: "This PDF is password-protected. Open it in Preview, copy the description and paste it here."
            }
        }
    }

    static let maximumBytes = 20 * 1024 * 1024
    /// Word and RTF files are expanded in memory by the system importer, so their limit is lower.
    static let maximumStyledBytes = 5 * 1024 * 1024
    static let readableTypes: [UTType] = [.plainText, .rtf, .pdf, UTType("org.openxmlformats.wordprocessingml.document") ?? .data]

    static func text(from url: URL) throws -> String {
        let values = try? url.resourceValues(forKeys: [.fileSizeKey, .contentTypeKey, .isRegularFileKey])
        guard let values, values.isRegularFile == true else { throw Failure.unreadable }
        if let size = values.fileSize, size > maximumBytes { throw Failure.tooLarge }
        let type = values.contentType ?? UTType(filenameExtension: url.pathExtension) ?? .data

        let text: String
        if type.conforms(to: .pdf) {
            guard let document = PDFDocument(url: url) else { throw Failure.unreadable }
            guard !document.isLocked else { throw Failure.locked }
            // Page by page, stopping as soon as the text could not be a legal description.
            var pages: [String] = []
            var length = 0
            for index in 0..<document.pageCount {
                let page = document.page(at: index)?.string ?? ""
                length += (page as NSString).length + 1
                guard length <= DescriptionParser.maximumCharacters else { throw Failure.tooLong }
                pages.append(page)
            }
            text = pages.joined(separator: "\n")
            guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw Failure.noTextLayer }
        } else if type.conforms(to: .rtf) || type.identifier == "org.openxmlformats.wordprocessingml.document" {
            if let size = values.fileSize, size > maximumStyledBytes { throw Failure.tooLarge }
            let documentType: NSAttributedString.DocumentType = type.conforms(to: .rtf) ? .rtf : .officeOpenXML
            guard let data = try? Data(contentsOf: url),
                  let attributed = try? NSAttributedString(data: data, options: [.documentType: documentType],
                                                           documentAttributes: nil) else { throw Failure.unreadable }
            text = attributed.string
        } else if type.conforms(to: .text) {
            guard let data = try? Data(contentsOf: url) else { throw Failure.unreadable }
            guard let decoded = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .windowsCP1252) else {
                throw Failure.unreadable
            }
            text = decoded
        } else {
            throw Failure.unsupportedType
        }
        guard (text as NSString).length <= DescriptionParser.maximumCharacters else { throw Failure.tooLong }
        return text
    }
}
