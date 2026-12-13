import Foundation
import FoundryCore

/// Decides what a drop or a file-picker selection means for the workbench.
enum DropRoute: Equatable, Sendable {
    case inspect(URL)
    case add([URL], refused: [String])
    case nothing

    /// One regular ZIP file inspects it; anything else adds the regular files and names what was refused.
    static func route(_ urls: [URL]) -> DropRoute {
        if urls.count == 1, let url = urls.first, url.pathExtension.lowercased() == "zip", isPlainFile(url) {
            return .inspect(url)
        }
        var add: [URL] = [], refused: [String] = []
        for url in urls {
            if isPlainFile(url) { add.append(url) } else { refused.append(url.lastPathComponent) }
        }
        if add.isEmpty && refused.isEmpty { return .nothing }
        return .add(add, refused: refused)
    }

    /// False for folders, symbolic links, missing paths and anything unreadable.
    private static func isPlainFile(_ url: URL) -> Bool {
        (try? LocalFiles.withAccess(to: url) { target -> Bool in
            let info = try target.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
            return info.isRegularFile == true && info.isSymbolicLink != true
        }) ?? false
    }
}

/// The selection before Create, checked with the same rules `StoredZIP.make(files:)` applies.
struct ArchivePlan: Sendable {
    enum Issue: Equatable, Sendable { case unsupportedName, duplicateName, notRegularFile, unreadable }

    struct Row: Identifiable, Sendable, Equatable {
        let id: URL
        var url: URL { id }
        let name: String
        /// Byte size of a regular file, nil for folders, links and unreadable items.
        let bytes: Int?
        let issue: Issue?
    }

    let rows: [Row]
    /// Sum of the known file sizes.
    let totalBytes: Int

    init(files: [URL]) {
        var rows: [Row] = []
        var keys = Set<String>()
        for url in files {
            let name = url.lastPathComponent
            let key = StoredZIP.filenameKey(for: name)
            // Like the writer, a key counts for every row that comes after its first use.
            let duplicate = key.map { !keys.insert($0).inserted } ?? false
            let state = Self.fileState(url)
            let issue = state.issue ?? (key == nil ? .unsupportedName : (duplicate ? .duplicateName : nil))
            rows.append(Row(id: url, name: name, bytes: state.bytes, issue: issue))
        }
        self.rows = rows
        self.totalBytes = rows.reduce(0) { $0 + ($1.bytes ?? 0) }
    }

    /// The first reason the list cannot be turned into a ZIP, or nil when Create will succeed.
    var blockingReason: String? {
        if rows.isEmpty { return String(localized: "Add files to create a ZIP.") }
        if rows.count > StoredZIP.maximumFileCount {
            return String(localized: "Choose at most \(StoredZIP.maximumFileCount) files.")
        }
        let problems = rows.filter { $0.issue != nil }.count
        if problems == 1 { return String(localized: "1 file can't go in a ZIP. Remove it to continue.") }
        if problems > 1 { return String(localized: "\(problems) files can't go in a ZIP. Remove them to continue.") }
        if totalBytes > StoredZIP.maximumBytes {
            return String(localized: "The files add up to more than 64 MB. Remove some to continue.")
        }
        return nil
    }

    var isReady: Bool { blockingReason == nil }

    static func describe(_ issue: Issue) -> String {
        switch issue {
        case .unsupportedName:
            return String(localized: "Name can't be used in a ZIP (hidden, or contains : / or control characters)")
        case .duplicateName: return String(localized: "Same name as another file in the list")
        case .notRegularFile: return String(localized: "Folders and links can't be added")
        case .unreadable: return String(localized: "Can't read this file")
        }
    }

    private static func fileState(_ url: URL) -> (bytes: Int?, issue: Issue?) {
        do {
            return try LocalFiles.withAccess(to: url) { target -> (bytes: Int?, issue: Issue?) in
                let info = try target.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey])
                guard info.isRegularFile == true, info.isSymbolicLink != true else { return (nil, .notRegularFile) }
                return (info.fileSize, nil)
            }
        } catch {
            return (nil, .unreadable)
        }
    }
}
