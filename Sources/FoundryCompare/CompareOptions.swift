import Foundation

/// Typed failures with messages a solo lawyer can act on. Messages name the file, never its contents.
public enum CompareError: Error, LocalizedError, Equatable, Sendable {
    case unsupportedType(name: String)
    case unreadable(name: String)
    case empty(name: String)
    case lockedPDF(name: String)
    case noTextLayer(name: String)
    case tooManyPages(name: String, limit: Int)
    case tooManyCharacters(name: String, limit: Int)
    case fileTooLarge(name: String, limitMB: Int)
    case notUTF8(name: String)
    case cannotRenderPDF

    public var errorDescription: String? {
        switch self {
        case .unsupportedType(let name):
            "“\(name)” is not a supported file. Redline reads PDF, Word (.docx, .doc), RTF and plain text (.txt, .md)."
        case .unreadable(let name):
            "“\(name)” could not be read. It may be damaged or not what its extension says. The file was not changed."
        case .empty(let name):
            "“\(name)” contains no text to compare."
        case .lockedPDF(let name):
            "“\(name)” is password-protected. Remove the password on a copy and choose that copy."
        case .noTextLayer(let name):
            "“\(name)” has no text layer. It looks like a scanned PDF and needs OCR before it can be compared."
        case .tooManyPages(let name, let limit):
            "“\(name)” has more than \(limit) pages, the limit for one comparison."
        case .tooManyCharacters(let name, let limit):
            "“\(name)” has more than \(limit) characters of text, the limit for one comparison."
        case .fileTooLarge(let name, let limitMB):
            "“\(name)” is larger than \(limitMB) MB, the limit for one comparison."
        case .notUTF8(let name):
            "“\(name)” is not UTF-8 text. Save it as UTF-8 and choose it again."
        case .cannotRenderPDF:
            "The redline PDF could not be created. Nothing was saved."
        }
    }
}

/// Input bounds that keep memory predictable. Inputs over a limit are rejected, never truncated.
public struct CompareLimits: Sendable, Equatable {
    public var maxPages: Int
    public var maxCharacters: Int
    public var maxFileBytes: Int

    public init(maxPages: Int = 2_000, maxCharacters: Int = 2_000_000, maxFileBytes: Int = 200 * 1_048_576) {
        self.maxPages = maxPages
        self.maxCharacters = maxCharacters
        self.maxFileBytes = maxFileBytes
    }
}

public struct NormalizationOptions: Sendable, Equatable {
    /// Treat curly and straight quotes and apostrophes as the same character.
    public var foldQuotes: Bool

    public init(foldQuotes: Bool = true) {
        self.foldQuotes = foldQuotes
    }
}

public struct CompareOptions: Sendable, Equatable {
    public var normalization: NormalizationOptions
    public var limits: CompareLimits
    /// Unchanged words kept on each side of a change for its context excerpt.
    public var contextWords: Int

    public init(normalization: NormalizationOptions = .init(), limits: CompareLimits = .init(), contextWords: Int = 8) {
        self.normalization = normalization
        self.limits = limits
        self.contextWords = max(0, contextWords)
    }
}
