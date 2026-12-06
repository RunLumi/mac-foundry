import Foundation

public enum BatchFileError: Error, LocalizedError {
    case tooMany, unreadableFolder, oversized
    public var errorDescription: String? {
        switch self {
        case .tooMany: "Select a smaller batch (maximum 1,000 PDFs)."
        case .unreadableFolder: "Could not fully enumerate the selected folder."
        case .oversized: "The selected file exceeds the allowed size."
        }
    }
}

public enum BatchFiles {
    /// Must be called while the selected root's security scope is active.
    /// Does not follow symlinks or enter package contents.
    public static func pdfs(in root: URL, maximum: Int = 1000) throws -> [URL] {
        let keys: Set<URLResourceKey> = [.isDirectoryKey, .isRegularFileKey, .isSymbolicLinkKey]
        let rootInfo = try root.resourceValues(forKeys: keys)
        guard rootInfo.isSymbolicLink != true else { return [] }
        if rootInfo.isDirectory != true {
            return rootInfo.isRegularFile == true && root.pathExtension.lowercased() == "pdf" ? [root] : []
        }
        // The handler is invoked synchronously by enumeration.
        var failed = false
        guard let iterator = FileManager.default.enumerator(at: root, includingPropertiesForKeys: Array(keys),
            options: [.skipsHiddenFiles, .skipsPackageDescendants],
            errorHandler: { _, _ in failed = true; return false }) else { throw BatchFileError.unreadableFolder }
        var urls: [URL] = []
        for case let url as URL in iterator {
            try Task.checkCancellation()
            let info = try url.resourceValues(forKeys: keys)
            if info.isSymbolicLink == true { iterator.skipDescendants(); continue }
            if info.isRegularFile == true && url.pathExtension.lowercased() == "pdf" {
                urls.append(url)
                if urls.count > maximum { throw BatchFileError.tooMany }
            }
        }
        guard !failed else { throw BatchFileError.unreadableFolder }
        return urls.sorted { $0.path.localizedStandardCompare($1.path) == .orderedAscending }
    }
    public static func readBounded(_ url: URL, maximum: Int) throws -> Data {
        try LocalFiles.withAccess(to: url) { file in
            let handle = try FileHandle(forReadingFrom: file)
            defer { try? handle.close() }
            let data = try handle.read(upToCount: maximum + 1) ?? Data()
            guard data.count <= maximum else { throw BatchFileError.oversized }
            return data
        }
    }
}
