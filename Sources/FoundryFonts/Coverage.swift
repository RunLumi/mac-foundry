import FoundryCore
import Foundation

public enum CoverageStatus: String, Codable, Sendable, CaseIterable, Identifiable {
    case covered, notCovered, unknown
    public var id: String { rawValue }
    public var label: String {
        switch self {
        case .covered: "Covered"
        case .notCovered: "Not covered"
        case .unknown: "Unknown"
        }
    }
    /// Plain-text marker for reports that must not rely on colour.
    public var reportLabel: String { label.uppercased() }
}

/// The licence position of one family for one context (client and intended use).
public struct CoverageVerdict: Sendable, Hashable {
    public let status: CoverageStatus
    public let licences: [LicenceRecord]
    public let reason: String
}

public struct CoverageLine: Sendable, Hashable, Identifiable {
    public var id: String { face.id }
    public let face: FontFace
    public let verdict: CoverageVerdict
    public var status: CoverageStatus { verdict.status }
}

public struct CoverageResult: Sendable, Hashable {
    public let project: FontProject
    public let lines: [CoverageLine]
    /// Face IDs referenced by the project that are no longer in the library.
    public let missingFaceIDs: [String]

    public func count(_ status: CoverageStatus) -> Int { lines.filter { $0.status == status }.count }

    public var summary: String {
        let parts = CoverageStatus.allCases.map { "\(count($0)) \($0.label.lowercased())" }
        let missing = missingFaceIDs.isEmpty ? "" : " · \(missingFaceIDs.count) missing from library"
        return "\(counted(lines.count, "font")): " + parts.joined(separator: " · ") + missing
    }
}

/// Matches project fonts to licence records. Record-keeping only: it reflects what the user
/// entered, not a legal reading of any EULA.
public enum CoverageCheck {
    /// - covered: a licence for the family whose licensee or covered clients include the client, or a
    ///   studio licence (for in-house work, or marked as allowing client work);
    /// - notCovered: licence records exist for the family but none fits this client/use;
    /// - unknown: no licence record names the family.
    public static func verdict(family: String, client: String?, use: LicenceType?, licences: [LicenceRecord]) -> CoverageVerdict {
        let forFamily = licences.filter { $0.covers(family: family) }
        guard !forFamily.isEmpty else {
            return CoverageVerdict(status: .unknown, licences: [], reason: "No licence record names this family.")
        }
        let usable = forFamily.filter { use == nil || $0.type == use }
        guard !usable.isEmpty else {
            let types = Set(forFamily.map(\.type.label)).sorted().joined(separator: ", ")
            return CoverageVerdict(status: .notCovered, licences: forFamily,
                                   reason: "Recorded licences are \(types); none is a \(use?.label ?? "") licence.")
        }
        let matches = usable.compactMap { licence in matchReason(licence, client: client).map { (licence, $0) } }
        guard let first = matches.first else {
            let who = client.map { "client \($0)" } ?? "in-house work"
            return CoverageVerdict(status: .notCovered, licences: usable,
                                   reason: "\(counted(usable.count, "licence record")) for this family; none covers \(who).")
        }
        return CoverageVerdict(status: .covered, licences: matches.map(\.0), reason: first.1)
    }

    static func matchReason(_ licence: LicenceRecord, client: String?) -> String? {
        let trimmed = client?.trimmingCharacters(in: .whitespaces)
        guard let client = trimmed, !client.isEmpty else {
            if case .studio = licence.licensee { return "Studio licence; in-house project." }
            return nil
        }
        switch licence.licensee {
        case .client(let name) where Names.same(name, client):
            return "Licensed to \(name)."
        case .studio where licence.allowsClientWork:
            return "Studio licence recorded as allowing client work."
        default:
            break
        }
        if licence.coveredClients.contains(where: { Names.same($0, client) }) {
            return "Licence lists \(client) as a covered client."
        }
        return nil
    }

    public static func evaluate(project: FontProject, faces: [FontFace], licences: [LicenceRecord]) -> CoverageResult {
        let byID = Dictionary(faces.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var cache: [String: CoverageVerdict] = [:]
        let byFamily = licencesByFamily(licences)
        var lines: [CoverageLine] = [], missing: [String] = []
        for id in project.faceIDs {
            guard let face = byID[id] else { missing.append(id); continue }
            let key = Names.key(face.familyName)
            let verdict = cache[key] ?? verdict(family: face.familyName, client: project.clientName,
                                                use: project.requiredUse, licences: byFamily[key] ?? [])
            cache[key] = verdict
            lines.append(CoverageLine(face: face, verdict: verdict))
        }
        return CoverageResult(project: project, lines: lines, missingFaceIDs: missing)
    }

    /// Status for every face in one context, computed once per family; used by library filters.
    public static func statusMap(faces: [FontFace], client: String?, use: LicenceType?,
                                 licences: [LicenceRecord]) -> [String: CoverageStatus] {
        var perFamily: [String: CoverageStatus] = [:]
        let byFamily = licencesByFamily(licences)
        var map: [String: CoverageStatus] = [:]
        map.reserveCapacity(faces.count)
        for face in faces {
            let key = Names.key(face.familyName)
            let status = perFamily[key] ?? verdict(family: face.familyName, client: client, use: use, licences: byFamily[key] ?? []).status
            perFamily[key] = status
            map[face.id] = status
        }
        return map
    }

    /// Licences indexed by normalized family name, so large libraries fold each name once.
    static func licencesByFamily(_ licences: [LicenceRecord]) -> [String: [LicenceRecord]] {
        var index: [String: [LicenceRecord]] = [:]
        for licence in licences {
            for family in Set(licence.families.map(Names.key)) { index[family, default: []].append(licence) }
        }
        return index
    }
}
