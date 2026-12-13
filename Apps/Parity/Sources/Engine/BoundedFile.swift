import Foundation

/// Reads a regular file with a hard size limit. Never memory-maps (a file rewritten during the read
/// must not crash the app) and refuses FIFOs, devices and folders, which could block or never end.
enum BoundedFile {
    static func read<E: Error>(_ url: URL, limit: Int, unreadable: E, tooLarge: E) throws -> Data {
        let values = try? url.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
        guard values?.isRegularFile == true else { throw unreadable }
        if let size = values?.fileSize, size > limit { throw tooLarge }
        guard let handle = try? FileHandle(forReadingFrom: url) else { throw unreadable }
        defer { try? handle.close() }
        guard let data = try? handle.read(upToCount: limit + 1) else { return Data() }
        guard data.count <= limit else { throw tooLarge }
        return data
    }
}
