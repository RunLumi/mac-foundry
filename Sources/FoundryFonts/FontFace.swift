import FoundryCore
import Foundation

/// One face of a font file. A `.ttc`/`.otc` collection yields one face per entry, indexed in the
/// order CoreText returns its descriptors. Font files are only read, never modified.
public struct FontFace: Codable, Sendable, Hashable, Identifiable {
    public let id: String
    public let filePath: String
    public let faceIndex: Int
    public let familyName: String
    public let styleName: String
    public let fullName: String
    public let postScriptName: String
    /// CoreText normalized weight, -1 (thin) … 0 (regular) … 1 (black).
    public let weight: Double
    /// CoreText normalized width, -1 (condensed) … 0 (normal) … 1 (expanded).
    public let width: Double
    public let isItalic: Bool
    public let isMonospaced: Bool
    public let fileSize: Int64
    /// Lowercase hex SHA-256 of the whole file (shared by every face in a collection).
    public let sha256: String

    public init(filePath: String, faceIndex: Int, familyName: String, styleName: String, fullName: String,
                postScriptName: String, weight: Double = 0, width: Double = 0, isItalic: Bool = false,
                isMonospaced: Bool = false, fileSize: Int64 = 0, sha256: String = "") {
        self.id = Self.makeID(path: filePath, faceIndex: faceIndex)
        self.filePath = filePath
        self.faceIndex = faceIndex
        self.familyName = familyName
        self.styleName = styleName
        self.fullName = fullName
        self.postScriptName = postScriptName
        self.weight = weight
        self.width = width
        self.isItalic = isItalic
        self.isMonospaced = isMonospaced
        self.fileSize = fileSize
        self.sha256 = sha256
    }

    public static func makeID(path: String, faceIndex: Int) -> String { "\(path)#\(faceIndex)" }

    public var fileURL: URL { URL(fileURLWithPath: filePath) }
    public var fileName: String { (filePath as NSString).lastPathComponent }
    public var fileExtension: String { (filePath as NSString).pathExtension.lowercased() }
}

/// A file that could not be read as a font, with a plain-language reason.
public struct ScanIssue: Codable, Sendable, Hashable, Identifiable {
    public var id: String { filePath }
    public let filePath: String
    public let reason: String
    public init(filePath: String, reason: String) {
        self.filePath = filePath
        self.reason = reason
    }
    public var fileName: String { (filePath as NSString).lastPathComponent }
}

/// Result of one scan. When `cancelled` is true, `faces` holds only the files finished before
/// cancellation; `filesFound - filesScanned` files were not examined.
public struct ScanReport: Sendable, Equatable {
    public let faces: [FontFace]
    public let issues: [ScanIssue]
    public let filesFound: Int
    public let filesScanned: Int
    public let cancelled: Bool

    public var filesNotScanned: Int { filesFound - filesScanned }

    public var summary: String {
        var parts = ["\(filesScanned) of \(counted(filesFound, "font file")) scanned", counted(faces.count, "face")]
        if !issues.isEmpty { parts.append("\(issues.count) unreadable") }
        if cancelled { parts.append("cancelled, \(filesNotScanned) not scanned") }
        return parts.joined(separator: " · ")
    }
}

/// Canonical path used to compare file URLs (resolves /tmp vs /private/tmp style aliases).
enum FilePaths {
    static func canonical(_ url: URL) -> String {
        url.standardizedFileURL.resolvingSymlinksInPath().path
    }
}
