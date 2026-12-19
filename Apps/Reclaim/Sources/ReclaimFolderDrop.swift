import Foundation

/// Routes a drag-and-drop payload to a folder scan. Pure rules first; `liveRoute` reads the file system.
enum ReclaimFolderDrop {
    enum Outcome: Equatable, Sendable {
        case folder(URL)
        case refused(String)
    }

    static func route(
        _ urls: [URL],
        isDirectory: (URL) -> Bool,
        isPackage: (URL) -> Bool
    ) -> Outcome {
        guard let first = urls.first else {
            return .refused(String(localized: "Drop one folder to scan."))
        }
        guard urls.count == 1 else {
            return .refused(String(localized: "Drop one folder at a time."))
        }
        guard first.isFileURL, isDirectory(first) else {
            return .refused(String(localized: "Reclaim scans folders. Drop the folder you want to inspect."))
        }
        guard !isPackage(first) else {
            return .refused(String(localized: "Reclaim does not look inside packages. Drop an ordinary folder."))
        }
        return .folder(first)
    }

    static func liveRoute(_ urls: [URL]) -> Outcome {
        route(
            urls,
            isDirectory: { url in
                (try? url.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true
            },
            isPackage: { url in
                (try? url.resourceValues(forKeys: [.isPackageKey]))?.isPackage == true
            })
    }
}
