import Foundation

public enum LicenceType: String, Codable, Sendable, CaseIterable, Identifiable {
    case desktop, web, app, ePub, broadcast, other
    public var id: String { rawValue }
    public var label: String {
        switch self {
        case .desktop: "Desktop"
        case .web: "Web"
        case .app: "App"
        case .ePub: "ePub"
        case .broadcast: "Broadcast"
        case .other: "Other"
        }
    }
}

/// Who the licence was issued to.
public enum Licensee: Codable, Sendable, Hashable {
    case studio
    case client(String)

    public var label: String {
        switch self {
        case .studio: "Studio"
        case .client(let name): "Client: \(name)"
        }
    }
}

/// A record of a font licence the user holds. Typecase keeps only a reference (path and bookmark)
/// to the EULA or receipt; it never copies licence documents into its library.
public struct LicenceRecord: Codable, Sendable, Hashable, Identifiable {
    public let id: UUID
    public var vendor: String
    public var families: [String]
    public var type: LicenceType
    public var seats: Int?
    public var licensee: Licensee
    public var coveredClients: [String]
    /// For studio licences: the user records that the EULA permits work delivered for clients.
    public var allowsClientWork: Bool
    public var purchaseDate: Date?
    public var orderReference: String
    public var documentPath: String?
    public var documentBookmark: Data?
    public var notes: String

    public init(id: UUID = UUID(), vendor: String, families: [String], type: LicenceType = .desktop,
                seats: Int? = nil, licensee: Licensee = .studio, coveredClients: [String] = [],
                allowsClientWork: Bool = false, purchaseDate: Date? = nil, orderReference: String = "",
                documentPath: String? = nil, documentBookmark: Data? = nil, notes: String = "") {
        self.id = id
        self.vendor = vendor
        self.families = families
        self.type = type
        self.seats = seats
        self.licensee = licensee
        self.coveredClients = coveredClients
        self.allowsClientWork = allowsClientWork
        self.purchaseDate = purchaseDate
        self.orderReference = orderReference
        self.documentPath = documentPath
        self.documentBookmark = documentBookmark
        self.notes = notes
    }

    public func covers(family: String) -> Bool {
        let key = Names.key(family)
        return families.contains { Names.key($0) == key }
    }

    /// Short reference for reports: vendor, type, order number and document file name.
    public var reference: String {
        var parts = [vendor.isEmpty ? "Unnamed vendor" : vendor, type.label]
        if !orderReference.isEmpty { parts.append("order \(orderReference)") }
        if let documentPath { parts.append((documentPath as NSString).lastPathComponent) }
        return parts.joined(separator: " · ")
    }
}

/// Case-, accent- and whitespace-insensitive comparison for family and client names.
public enum Names {
    public static func key(_ value: String) -> String {
        value.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    public static func same(_ a: String?, _ b: String?) -> Bool {
        guard let a, let b else { return false }
        return key(a) == key(b)
    }

    /// Splits a comma- or newline-separated list typed by the user.
    public static func list(_ text: String) -> [String] {
        text.split(whereSeparator: { $0 == "," || $0 == "\n" })
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
}
