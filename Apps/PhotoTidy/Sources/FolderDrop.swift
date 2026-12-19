import Foundation

/// Routes a drag-and-drop payload to a scan. Pure rules first; `liveRoute` reads the file system.
enum FolderDrop {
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
            return .refused(String(localized: "Drop one folder of images."))
        }
        guard urls.count == 1 else {
            return .refused(String(localized: "Drop one folder at a time."))
        }
        guard first.isFileURL, isDirectory(first) else {
            return .refused(String(localized: "PhotoTidy scans folders. Drop the folder that holds the images."))
        }
        guard !isPackage(first) else {
            return .refused(String(localized: "PhotoTidy does not look inside packages or the Photos library. Drop an ordinary folder."))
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
            }
        )
    }
}
