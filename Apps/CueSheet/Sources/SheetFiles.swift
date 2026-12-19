import Foundation
import UniformTypeIdentifiers

/// Reads a marker file on a background task. Nothing here touches the window or the store.
enum SheetFileReader {
    /// Checks the size before reading the file, so an oversized file is never loaded in full.
    nonisolated static func readText(at url: URL) throws -> String {
        let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
        guard size <= MarkerImporter.maxBytes else { throw MarkerImportError.tooLarge }
        let data = try Data(contentsOf: url)
        guard data.count <= MarkerImporter.maxBytes else { throw MarkerImportError.tooLarge }
        return decode(data)
    }

    /// UTF-8 with a leading byte-order mark removed, falling back to ISO Latin-1, which accepts any byte.
    nonisolated static func decode(_ data: Data) -> String {
        let bom: [UInt8] = [0xEF, 0xBB, 0xBF]
        let body = data.starts(with: bom) ? Data(data.dropFirst(bom.count)) : data
        return String(data: body, encoding: .utf8) ?? String(data: body, encoding: .isoLatin1) ?? ""
    }

    /// Reads a project file's bytes. The size is checked before the file is loaded.
    nonisolated static func readProjectData(at url: URL) throws -> Data {
        let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
        guard size <= CueSheetProjectCoder.maxBytes else { throw CueSheetProjectError.tooLarge }
        let data = try Data(contentsOf: url)
        guard data.count <= CueSheetProjectCoder.maxBytes else { throw CueSheetProjectError.tooLarge }
        return data
    }
}

/// Writes a project file atomically. Security-scoped access is held for the write, so a file chosen earlier can be saved again.
enum SheetProjectWriter {
    nonisolated static func write(_ data: Data, to url: URL) throws {
        let scoped = url.startAccessingSecurityScopedResource()
        defer {
            if scoped { url.stopAccessingSecurityScopedResource() }
        }
        try data.write(to: url, options: .atomic)
    }
}

enum SheetExportFormat: Sendable {
    case csv
    case pdf
}

/// A rendered export, ready for the save panel. Writing it changes nothing in the sheet.
struct SheetExport: Sendable {
    let data: Data
    let contentType: UTType
    let fileName: String
}

/// Writes an export to the location the user chose in the save panel.
enum SheetExportWriter {
    nonisolated static func write(_ export: SheetExport, to url: URL) throws {
        try export.data.write(to: url, options: .atomic)
    }
}

extension SheetStore {
    func exportFile(_ format: SheetExportFormat) -> SheetExport {
        switch format {
        case .csv:
            SheetExport(data: csvData(), contentType: .commaSeparatedText, fileName: suggestedName(ext: "csv"))
        case .pdf:
            SheetExport(data: pdfData(), contentType: .pdf, fileName: suggestedName(ext: "pdf"))
        }
    }
}
