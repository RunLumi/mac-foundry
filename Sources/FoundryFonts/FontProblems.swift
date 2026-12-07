import Foundation
import CoreText

/// Faces sharing one PostScript name. Applications pick fonts by PostScript name, so two
/// different files with the same name are a conflict; byte-identical copies are plain duplicates.
public struct DuplicateGroup: Sendable, Hashable, Identifiable {
    public enum Kind: String, Sendable, Hashable { case duplicate, conflict }
    public var id: String { postScriptName }
    public let postScriptName: String
    public let faces: [FontFace]
    public let kind: Kind
    public var distinctFiles: Int { Set(faces.map(\.sha256)).count }
}

/// A library face whose PostScript name is already provided by a font installed elsewhere.
public struct InstalledClash: Sendable, Hashable, Identifiable {
    public var id: String { face.id }
    public let face: FontFace
    public let installedPath: String
    public var isSystemFont: Bool { installedPath.hasPrefix("/System/") }
}

/// A cheap, heuristic family completeness note (not a definitive check of what a foundry ships).
public struct FamilyGap: Sendable, Hashable, Identifiable {
    public var id: String { family + "|" + note }
    public let family: String
    public let note: String
}

/// Looks up which installed file currently answers to a PostScript name.
public struct InstalledFontLookup: Sendable {
    public let installedPath: @Sendable (String) -> String?
    public init(installedPath: @escaping @Sendable (String) -> String?) { self.installedPath = installedPath }

    /// Queries CoreText. Only names in the available-names list are round-tripped through
    /// CTFontCreateWithName, because that call silently falls back to another font for unknown names.
    public static func coreText() -> InstalledFontLookup {
        let available = Set((CTFontManagerCopyAvailablePostScriptNames() as? [String]) ?? [])
        return InstalledFontLookup { name in
            guard available.contains(name) else { return nil }
            return FontResolution.resolvedPath(for: name)
        }
    }
}

public enum FontProblems {
    public static func duplicates(in faces: [FontFace]) -> [DuplicateGroup] {
        Dictionary(grouping: faces, by: \.postScriptName)
            .filter { $0.value.count > 1 }
            .map { name, group in
                let kind: DuplicateGroup.Kind = Set(group.map(\.sha256)).count > 1 ? .conflict : .duplicate
                return DuplicateGroup(postScriptName: name, faces: group.sorted { $0.filePath < $1.filePath }, kind: kind)
            }
            .sorted { ($0.kind == .conflict ? 0 : 1, $0.postScriptName) < ($1.kind == .conflict ? 0 : 1, $1.postScriptName) }
    }

    /// Faces whose PostScript name resolves to a different installed file. A face that resolves to
    /// its own file (because Typecase activated it) is not a clash.
    public static func installedClashes(in faces: [FontFace], lookup: InstalledFontLookup = .coreText()) -> [InstalledClash] {
        var cache: [String: String?] = [:]
        var clashes: [InstalledClash] = []
        for face in faces {
            let installed: String?
            if let cached = cache[face.postScriptName] { installed = cached } else {
                installed = lookup.installedPath(face.postScriptName)
                cache[face.postScriptName] = installed
            }
            guard let installed, FilePaths.canonical(URL(fileURLWithPath: installed)) != FilePaths.canonical(face.fileURL) else { continue }
            clashes.append(InstalledClash(face: face, installedPath: installed))
        }
        return clashes
    }

    /// Families without an upright regular-weight face, and upright weights without an italic when
    /// the family has italics. Heuristic: based on CoreText weight traits, not the foundry's catalogue.
    public static func familyGaps(in faces: [FontFace]) -> [FamilyGap] {
        Dictionary(grouping: faces, by: \.familyName).flatMap { family, members -> [FamilyGap] in
            var gaps: [FamilyGap] = []
            let upright = members.filter { !$0.isItalic }, italic = members.filter(\.isItalic)
            if !upright.contains(where: { abs($0.weight) < 0.05 }) {
                gaps.append(FamilyGap(family: family, note: "No upright regular-weight style"))
            }
            if !italic.isEmpty {
                let missing = upright.filter { u in !italic.contains { abs($0.weight - u.weight) < 0.05 && abs($0.width - u.width) < 0.05 } }
                let styles = Set(missing.map(\.styleName)).sorted()
                if !styles.isEmpty { gaps.append(FamilyGap(family: family, note: "No italic for: " + styles.joined(separator: ", "))) }
            }
            return gaps
        }.sorted { ($0.family, $0.note) < ($1.family, $1.note) }
    }
}
