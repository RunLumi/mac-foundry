/// Product-specific implementations must run locally; no implicit cloud fallback.
public protocol LocalTextModel: Sendable {
    func generate(prompt: String) async throws -> String
}

public enum LocalModelError: Error, Sendable {
    case unavailable
}

public struct UnavailableLocalModel: LocalTextModel {
    public init() {}
    public func generate(prompt: String) async throws -> String {
        throw LocalModelError.unavailable
    }
}
