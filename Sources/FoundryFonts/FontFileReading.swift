import Foundation
import CoreText
import CryptoKit

/// Finds font files below user-chosen folders or files. Hidden files and package contents are skipped.
public enum FontFileFinder {
    public static let extensions: Set<String> = ["otf", "ttf", "ttc", "otc", "dfont"]

    public struct Listing: Sendable, Equatable {
        public let files: [URL]
        public let issues: [ScanIssue]
    }

    public static func isFontFile(_ url: URL) -> Bool {
        extensions.contains(url.pathExtension.lowercased())
    }

    public static func find(in roots: [URL]) -> Listing {
        var seen = Set<String>(), files: [URL] = [], issues: [ScanIssue] = []
        func add(_ url: URL) {
            let key = FilePaths.canonical(url)
            if seen.insert(key).inserted { files.append(URL(fileURLWithPath: key)) }
        }
        for root in roots {
            var isDirectory: ObjCBool = false
            guard FileManager.default.fileExists(atPath: root.path, isDirectory: &isDirectory) else {
                issues.append(ScanIssue(filePath: root.path, reason: "This location no longer exists or access has expired."))
                continue
            }
            if !isDirectory.boolValue {
                if isFontFile(root) { add(root) } else {
                    issues.append(ScanIssue(filePath: root.path, reason: "Not a supported font file (.otf, .ttf, .ttc, .otc, .dfont)."))
                }
                continue
            }
            let walk = walkFolder(root)
            walk.files.forEach(add)
            issues += walk.issues
        }
        files.sort { $0.path.localizedStandardCompare($1.path) == .orderedAscending }
        return Listing(files: files, issues: issues)
    }

    private final class IssueBox { var issues: [ScanIssue] = [] }

    private static func walkFolder(_ root: URL) -> Listing {
        let box = IssueBox()
        let keys: [URLResourceKey] = [.isRegularFileKey]
        guard let walker = FileManager.default.enumerator(
            at: root, includingPropertiesForKeys: keys,
            options: [.skipsHiddenFiles, .skipsPackageDescendants],
            errorHandler: { url, error in
                box.issues.append(ScanIssue(filePath: url.path, reason: "Could not list: \(error.localizedDescription)"))
                return true
            }) else {
            return Listing(files: [], issues: [ScanIssue(filePath: root.path, reason: "Could not open this folder.")])
        }
        var files: [URL] = []
        for case let url as URL in walker where isFontFile(url) {
            if (try? url.resourceValues(forKeys: Set(keys)).isRegularFile) == true { files.append(url) }
        }
        return Listing(files: files, issues: box.issues)
    }
}

/// Streaming SHA-256 so memory stays bounded regardless of font file size.
public enum FileDigest {
    public static let chunkSize = 1 << 20

    public static func sha256(of url: URL) throws -> String {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        var hasher = SHA256()
        while true {
            try Task.checkCancellation()
            let chunk = try autoreleasepool { try handle.read(upToCount: chunkSize) }
            guard let chunk, !chunk.isEmpty else { break }
            hasher.update(data: chunk)
        }
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }
}

/// Reads per-face metadata with CoreText without registering or activating anything.
public enum FontMetadataReader {
    public static func descriptors(for url: URL) -> [CTFontDescriptor] {
        (CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor]) ?? []
    }

    /// Faces in the file, or an empty array when CoreText cannot read it.
    public static func faces(at url: URL, fileSize: Int64, sha256: String) -> [FontFace] {
        descriptors(for: url).enumerated().map { index, descriptor in
            face(from: descriptor, path: url.path, index: index, fileSize: fileSize, sha256: sha256)
        }
    }

    static func face(from descriptor: CTFontDescriptor, path: String, index: Int,
                     fileSize: Int64, sha256: String) -> FontFace {
        func text(_ key: CFString) -> String? {
            (CTFontDescriptorCopyAttribute(descriptor, key) as? String).flatMap { $0.isEmpty ? nil : $0 }
        }
        let traits = CTFontDescriptorCopyAttribute(descriptor, kCTFontTraitsAttribute) as? [String: Any] ?? [:]
        let symbolic = (traits[kCTFontSymbolicTrait as String] as? NSNumber)?.uint32Value ?? 0
        let postScript = text(kCTFontNameAttribute) ?? "unnamed-\(index)"
        let family = text(kCTFontFamilyNameAttribute) ?? postScript
        let style = text(kCTFontStyleNameAttribute) ?? "Regular"
        return FontFace(
            filePath: path, faceIndex: index, familyName: family, styleName: style,
            fullName: text(kCTFontDisplayNameAttribute) ?? "\(family) \(style)",
            postScriptName: postScript,
            weight: (traits[kCTFontWeightTrait as String] as? NSNumber)?.doubleValue ?? 0,
            width: (traits[kCTFontWidthTrait as String] as? NSNumber)?.doubleValue ?? 0,
            isItalic: symbolic & CTFontSymbolicTraits.traitItalic.rawValue != 0,
            isMonospaced: symbolic & CTFontSymbolicTraits.traitMonoSpace.rawValue != 0,
            fileSize: fileSize, sha256: sha256)
    }

    /// A CTFont for one face, created straight from the file. Nothing is registered globally,
    /// so this is safe for specimens of inactive fonts.
    public static func font(for face: FontFace, size: CGFloat) -> CTFont? {
        let all = descriptors(for: face.fileURL)
        guard all.indices.contains(face.faceIndex) else { return nil }
        return CTFontCreateWithFontDescriptor(all[face.faceIndex], size, nil)
    }
}
