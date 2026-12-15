import Foundation
@testable import FoundryFonts

/// Copies a few macOS system fonts into a temporary folder. No font files are committed.
enum Fixtures {
    static let supplemental = URL(fileURLWithPath: "/System/Library/Fonts/Supplemental")
    /// Single-face TrueType file (PostScript name AndaleMono).
    static let ttf = supplemental.appendingPathComponent("Andale Mono.ttf")
    /// TrueType collection with two faces (Baghdad and a hidden companion face).
    static let ttc = supplemental.appendingPathComponent("Baghdad.ttc")

    static func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("typecase-tests-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    @discardableResult
    static func copy(_ source: URL, to folder: URL, as name: String? = nil) throws -> URL {
        let target = folder.appendingPathComponent(name ?? source.lastPathComponent)
        try FileManager.default.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
        try FileManager.default.copyItem(at: source, to: target)
        return target
    }

    static func randomBytes(_ count: Int) -> Data {
        var generator = SystemRandomNumberGenerator()
        return Data((0..<count).map { _ in UInt8.random(in: .min ... .max, using: &generator) })
    }

    static func remove(_ url: URL) { try? FileManager.default.removeItem(at: url) }

    /// Synthetic metadata record; no file behind it.
    static func face(_ family: String, _ style: String = "Regular", ps: String? = nil, path: String? = nil,
                     sha: String = "aa", weight: Double = 0, italic: Bool = false) -> FontFace {
        let postScript = ps ?? (family + "-" + style).replacingOccurrences(of: " ", with: "")
        return FontFace(filePath: path ?? "/fonts/\(postScript).otf", faceIndex: 0, familyName: family,
                        styleName: style, fullName: "\(family) \(style)", postScriptName: postScript,
                        weight: weight, isItalic: italic, fileSize: 1000, sha256: sha)
    }

    static let fixedDate = Date(timeIntervalSince1970: 1_765_000_000)
}
