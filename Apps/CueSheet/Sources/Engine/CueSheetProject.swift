import Foundation
import UniformTypeIdentifiers

/// A saved cue sheet. `sourceText` keeps the marker text so a later frame-rate change can re-read it.
struct CueSheetProject: Sendable, Equatable, Codable {
    /// Version 2 added `Cue.partiesOverride`. Version 3 added `Cue.library`. Older files decode without them.
    static let currentVersion = 3

    var formatVersion: Int
    var sheet: CueSheet
    var sourceText: String?
}

enum CueSheetProjectError: LocalizedError, Equatable {
    case tooLarge
    case unreadable
    case newerVersion(Int)

    var errorDescription: String? {
        switch self {
        case .tooLarge:
            String(localized: "This project file is too large to open.")
        case .unreadable:
            String(localized: "This file is not a CueSheet project, or it is damaged.")
        case .newerVersion:
            String(localized: "This project was saved by a newer version of CueSheet. Update CueSheet to open it.")
        }
    }
}

/// Encodes and decodes `.cuesheet` project files. Decoding checks the version before reading the rest of the file.
enum CueSheetProjectCoder {
    nonisolated static let maxBytes = 16 * 1024 * 1024
    static let fileExtension = "cuesheet"

    private struct Header: Decodable {
        let formatVersion: Int
    }

    nonisolated static func encode(_ project: CueSheetProject) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(project)
        guard data.count <= maxBytes else { throw CueSheetProjectError.tooLarge }
        return data
    }

    nonisolated static func decode(_ data: Data) throws -> CueSheetProject {
        guard data.count <= maxBytes else { throw CueSheetProjectError.tooLarge }
        let header: Header
        do {
            header = try JSONDecoder().decode(Header.self, from: data)
        } catch {
            throw CueSheetProjectError.unreadable
        }
        guard header.formatVersion >= 1 else { throw CueSheetProjectError.unreadable }
        guard header.formatVersion <= CueSheetProject.currentVersion else {
            throw CueSheetProjectError.newerVersion(header.formatVersion)
        }
        let project: CueSheetProject
        do {
            project = try JSONDecoder().decode(CueSheetProject.self, from: data)
        } catch {
            throw CueSheetProjectError.unreadable
        }
        return CueSheetProject(formatVersion: CueSheetProject.currentVersion, sheet: project.sheet, sourceText: project.sourceText)
    }
}

extension UTType {
    /// Project files. Declared by extension only, so no Info.plist key is needed.
    static let cueSheetProject = UTType(filenameExtension: CueSheetProjectCoder.fileExtension, conformingTo: .json) ?? .json
}
