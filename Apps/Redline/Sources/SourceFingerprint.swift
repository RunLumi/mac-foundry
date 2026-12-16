import Foundation
import CryptoKit
import FoundryCore
import FoundryCompare

/// Why an export was refused. Nothing is saved in any of these cases.
enum ExportGuardError: LocalizedError, Equatable {
    /// The source is gone, unreadable, or no longer exists at its URL.
    case missing(name: String)
    /// The source's bytes differ from the ones that were compared, or it is now over the size limit.
    case changed(name: String)
    /// The rendered PDF does not open with at least one page.
    case unreadableOutput

    var errorDescription: String? {
        switch self {
        case .missing(let name):
            String(localized: "“\(name)” can no longer be read. Compare again before exporting.")
        case .changed(let name):
            String(localized: "“\(name)” changed after it was compared. Compare again before exporting.")
        case .unreadableOutput:
            String(localized: "The redline PDF could not be checked after rendering. Nothing was saved.")
        }
    }
}

/// Re-hashes a source file the same way `DocumentExtractor` does (SHA-256 over the file bytes,
/// lowercase hex), so an export can prove the files on disk are still the ones that were compared.
enum SourceFingerprint {
    /// Lowercase hex SHA-256 of the file's bytes. Refuses files over `limit` bytes.
    static func sha256(of url: URL, limit: Int) throws -> String {
        try digest(of: url, limit: limit, name: url.lastPathComponent)
    }

    /// Throws `.missing` when `url` is nil or unreadable, and `.changed` when its digest differs from
    /// `info.sha256` or it has grown past `limit`. Checks cancellation before hashing.
    static func verify(_ url: URL?, matches info: DocumentInfo, limit: Int) throws {
        guard let url else { throw ExportGuardError.missing(name: info.name) }
        let current = try digest(of: url, limit: limit, name: info.name)
        guard current == info.sha256 else { throw ExportGuardError.changed(name: info.name) }
    }

    private static func digest(of url: URL, limit: Int, name: String) throws -> String {
        try Task.checkCancellation()
        return try LocalFiles.withAccess(to: url) { file in
            if let size = try? file.resourceValues(forKeys: [.fileSizeKey]).fileSize, size > limit {
                throw ExportGuardError.changed(name: name)
            }
            guard let data = try? Data(contentsOf: file, options: .mappedIfSafe) else {
                throw ExportGuardError.missing(name: name)
            }
            guard data.count <= limit else { throw ExportGuardError.changed(name: name) }
            return SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        }
    }
}
