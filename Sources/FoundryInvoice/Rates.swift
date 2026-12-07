import Foundation

/// Where a line's hourly rate came from.
public enum RateSource: String, Sendable, Codable, Hashable {
    case csv, project, client, standard

    public var label: String {
        switch self {
        case .csv: "CSV rate"
        case .project: "Project rate"
        case .client: "Client rate"
        case .standard: "Default rate"
        }
    }
}

/// A client rate (project nil) or a project rate for one client.
public struct RateOverride: Sendable, Hashable, Codable, Identifiable {
    public var id: UUID
    public var client: String
    public var project: String?
    public var rate: Decimal

    public init(id: UUID = UUID(), client: String, project: String? = nil, rate: Decimal) {
        self.id = id
        self.client = client
        self.project = project
        self.rate = rate
    }
}

/// Hourly rates. Most specific wins: project rate → client rate → default rate.
/// A CSV rate column beats all three only when `useCSVRates` is on (see `resolve`).
public struct RateCard: Sendable, Hashable, Codable {
    public var defaultRate: Decimal
    public var overrides: [RateOverride]

    public init(defaultRate: Decimal = 0, overrides: [RateOverride] = []) {
        self.defaultRate = defaultRate
        self.overrides = overrides
    }

    static func key(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    public func rate(client: String, project: String) -> (rate: Decimal, source: RateSource) {
        let clientKey = Self.key(client), projectKey = Self.key(project)
        if let match = overrides.first(where: {
            Self.key($0.client) == clientKey && $0.project.map(Self.key) == projectKey && !projectKey.isEmpty
        }) {
            return (match.rate, .project)
        }
        if let match = overrides.first(where: { Self.key($0.client) == clientKey && ($0.project ?? "").isEmpty }) {
            return (match.rate, .client)
        }
        return (defaultRate, .standard)
    }

    /// The rate used for one entry.
    public func resolve(_ entry: TimeEntry, useCSVRates: Bool) -> (rate: Decimal, source: RateSource) {
        if useCSVRates, let csv = entry.csvRate { return (csv, .csv) }
        return rate(client: entry.client, project: entry.project)
    }

    /// Rejects negative or absurd rates before they reach an invoice.
    public func validate() throws {
        let all = [defaultRate] + overrides.map(\.rate)
        if let bad = all.first(where: { $0 < 0 }) { throw InvoiceError.invalidRate("\(bad) is negative") }
        if let bad = all.first(where: { $0 > 1_000_000 }) { throw InvoiceError.invalidRate("\(bad) is above 1,000,000 per hour") }
    }
}
