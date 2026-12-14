import Foundation
import FoundryCore

/// Size and modification date of an input when it was read. Metadata only: no re-hash, so it costs microseconds.
struct InputFingerprint: Equatable, Sendable {
    let size: Int
    let modified: Date

    /// Nil when the file cannot be read.
    static func capture(_ url: URL) -> InputFingerprint? {
        LocalFiles.withAccess(to: url) { scoped -> InputFingerprint? in
            // NSURL caches resource values per instance; without this a deleted or rewritten file reads back as before.
            var probe = scoped
            probe.removeAllCachedResourceValues()
            guard let values = try? probe.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey]),
                  let size = values.fileSize,
                  let modified = values.contentModificationDate else { return nil }
            return InputFingerprint(size: size, modified: modified)
        }
    }

    /// Compares the file as it is now with the fingerprint recorded when it was read.
    static func compare(_ recorded: InputFingerprint, with url: URL) -> InputChange {
        guard let current = capture(url) else { return .missing }
        return current == recorded ? .unchanged : .changed
    }
}

enum InputChange: Equatable, Sendable {
    case unchanged, changed, missing
}
