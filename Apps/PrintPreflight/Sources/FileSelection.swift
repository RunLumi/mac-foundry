import Foundation

enum FileSelection {
    struct Result: Equatable, Sendable {
        let files: [URL]
        let refusedNames: [String]
    }

    static let maximum = 1000

    static func adding(_ incoming: [URL], to existing: [URL], isDirectory: (URL) -> Bool, isPackage: (URL) -> Bool) -> Result {
        var files = existing
        var seen = Set(existing.map { $0.standardizedFileURL.path })
        var refused: [String] = []
        for url in incoming {
            guard url.isFileURL else { refused.append(url.absoluteString); continue }
            let directory = isDirectory(url)
            let accepted = !isPackage(url) && (directory || url.pathExtension.lowercased() == "pdf")
            guard accepted else { refused.append(url.lastPathComponent); continue }
            guard seen.insert(url.standardizedFileURL.path).inserted else { continue }
            guard files.count < maximum else { refused.append(url.lastPathComponent); continue }
            files.append(url)
        }
        return Result(files: files, refusedNames: refused)
    }

    static func liveAdding(_ incoming: [URL], to existing: [URL]) -> Result {
        adding(incoming, to: existing,
               isDirectory: { (try? $0.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory ?? false },
               isPackage: { (try? $0.resourceValues(forKeys: [.isPackageKey]))?.isPackage ?? false })
    }

    static func refusalMessage(_ names: [String]) -> String? {
        guard !names.isEmpty else { return nil }
        var list = names.prefix(3).joined(separator: ", ")
        if names.count > 3 { list += ", " + String(localized: "+\(names.count - 3) more") }
        return String(localized: "Not added: \(list). Drop PDFs or folders.")
    }
}
