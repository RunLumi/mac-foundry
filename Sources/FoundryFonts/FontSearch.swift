import Foundation

public struct FontFilter: Sendable, Equatable {
    public var query: String
    public var family: String?
    public var style: String?
    public var projectID: UUID?
    public var status: CoverageStatus?

    public init(query: String = "", family: String? = nil, style: String? = nil,
                projectID: UUID? = nil, status: CoverageStatus? = nil) {
        self.query = query
        self.family = family
        self.style = style
        self.projectID = projectID
        self.status = status
    }

    public var isEmpty: Bool { self == FontFilter() }
}

/// Precomputed, folded search text per face so filtering 10k+ faces stays interactive.
public struct FontSearchIndex: Sendable {
    struct Entry: Sendable {
        let face: FontFace
        let haystack: String
        let familyKey: String
        let styleKey: String
    }
    private let entries: [Entry]

    public init(faces: [FontFace]) {
        entries = faces.map { face in
            let text = [face.familyName, face.styleName, face.fullName, face.postScriptName, face.fileName].joined(separator: " ")
            return Entry(face: face, haystack: Self.fold(text), familyKey: Names.key(face.familyName), styleKey: Names.key(face.styleName))
        }
    }

    public var count: Int { entries.count }
    public var families: [String] { Self.distinct(entries.map(\.face.familyName)) }
    public var styles: [String] { Self.distinct(entries.map(\.face.styleName)) }

    static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
    }

    static func distinct(_ values: [String]) -> [String] {
        Array(Set(values)).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    /// Every whitespace-separated query token must appear in family, style, full name, PostScript
    /// name or file name. `statuses` maps face IDs to licence status for the chosen context.
    public func search(_ filter: FontFilter, projects: [FontProject] = [],
                       statuses: [String: CoverageStatus] = [:]) -> [FontFace] {
        let tokens = Self.fold(filter.query).split(whereSeparator: \.isWhitespace).map(String.init)
        let family = filter.family.map(Names.key), style = filter.style.map(Names.key)
        let members: Set<String>? = filter.projectID.flatMap { id in
            projects.first { $0.id == id }.map { Set($0.faceIDs) }
        }
        if filter.projectID != nil, members == nil { return [] }
        return entries.lazy.filter { entry in
            if let family, entry.familyKey != family { return false }
            if let style, entry.styleKey != style { return false }
            if let members, !members.contains(entry.face.id) { return false }
            if let status = filter.status, (statuses[entry.face.id] ?? .unknown) != status { return false }
            return tokens.allSatisfy { entry.haystack.contains($0) }
        }.map(\.face)
    }
}
