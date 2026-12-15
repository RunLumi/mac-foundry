import Foundation
import Darwin
import FoundryCore

private struct CutFastTempMarker: Codable {
    let version: Int
    let jobID: UUID
    let processIdentifier: Int32
    let createdAt: Date
}

enum CutFastTempRecovery {
    static let retention: TimeInterval = 24 * 60 * 60
    static let markerName = ".cutfast-owner.json"
    private static let prefix = "CutFast-"

    static func makeJobDirectory(
        in temporaryDirectory: URL,
        id: UUID = UUID(),
        processIdentifier: Int32 = Int32(ProcessInfo.processInfo.processIdentifier),
        createdAt: Date = Date()
    ) throws -> URL {
        let parent = temporaryDirectory.resolvingSymlinksInPath().standardizedFileURL
        guard let parentInfo = fileStatus(parent), isOwnedDirectory(parentInfo) else {
            throw UtilityError.invalid(String(localized: "The system temporary folder is unavailable."))
        }

        let directory = parent.appendingPathComponent(prefix + id.uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: false,
            attributes: [.posixPermissions: 0o700]
        )

        let markerURL = directory.appendingPathComponent(markerName, isDirectory: false)
        do {
            let marker = CutFastTempMarker(version: 1, jobID: id, processIdentifier: processIdentifier, createdAt: createdAt)
            let data = try JSONEncoder().encode(marker)
            try data.write(to: markerURL, options: .withoutOverwriting)
            try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: markerURL.path)
            return directory
        } catch {
            _ = unlinkPath(markerURL)
            _ = removeDirectory(directory)
            throw error
        }
    }

    @discardableResult
    static func removeStale(
        in temporaryDirectory: URL = FileManager.default.temporaryDirectory,
        now: Date = Date(),
        isProcessActive: (Int32) -> Bool = processIsActive,
        beforeDelete: (String) -> Void = { _ in }
    ) -> Int {
        let parent = temporaryDirectory.resolvingSymlinksInPath().standardizedFileURL
        let parentDescriptor = openDirectory(parent)
        guard parentDescriptor >= 0 else { return 0 }
        defer { _ = close(parentDescriptor) }

        var parentInfo = stat()
        guard fstat(parentDescriptor, &parentInfo) == 0, isOwnedDirectory(parentInfo),
              let children = directoryEntries(in: parentDescriptor) else { return 0 }

        var removed = 0
        for name in children {
            guard let id = jobID(from: name),
                  removeStaleJob(
                    named: name,
                    id: id,
                    parentDescriptor: parentDescriptor,
                    now: now,
                    isProcessActive: isProcessActive,
                    beforeDelete: beforeDelete
                  ) else { continue }
            removed += 1
        }
        return removed
    }

    private static func removeStaleJob(
        named name: String,
        id: UUID,
        parentDescriptor: Int32,
        now: Date,
        isProcessActive: (Int32) -> Bool,
        beforeDelete: (String) -> Void
    ) -> Bool {
        let jobDescriptor = openDirectory(named: name, relativeTo: parentDescriptor)
        guard jobDescriptor >= 0 else { return false }
        defer { _ = close(jobDescriptor) }

        var directoryInfo = stat()
        guard fstat(jobDescriptor, &directoryInfo) == 0,
              isOwnedDirectory(directoryInfo),
              directoryInfo.st_mode & 0o777 == 0o700,
              age(of: directoryInfo, at: now) >= retention,
              let entries = directoryEntries(in: jobDescriptor),
              entries.count <= 3,
              Set(entries).count == entries.count,
              entries.contains(markerName),
              entries.allSatisfy(allowedOutputNames(for: id).contains),
              let marker = readMarker(in: jobDescriptor),
              isEligible(marker, for: id, at: now, isProcessActive: isProcessActive) else { return false }

        // This seam lets tests swap the path after validation. All following access stays relative
        // to the already-open directory descriptor, then verifies the name still points there.
        beforeDelete(name)

        guard directoryEntryMatches(name, parentDescriptor: parentDescriptor, openedInfo: directoryInfo),
              let currentEntries = directoryEntries(in: jobDescriptor),
              currentEntries.sorted() == entries.sorted(),
              let currentMarker = readMarker(in: jobDescriptor),
              isEligible(currentMarker, for: id, at: now, isProcessActive: isProcessActive),
              currentMarker.jobID == marker.jobID,
              currentMarker.processIdentifier == marker.processIdentifier,
              currentMarker.createdAt == marker.createdAt,
              fstat(jobDescriptor, &directoryInfo) == 0,
              isOwnedDirectory(directoryInfo),
              directoryInfo.st_mode & 0o777 == 0o700,
              age(of: directoryInfo, at: now) >= retention else { return false }

        let outputs = currentEntries.filter { $0 != markerName }.sorted()
        for output in outputs {
            guard let info = fileStatus(at: output, relativeTo: jobDescriptor), isOwnedRegularFile(info) else { return false }
        }
        guard let markerInfo = fileStatus(at: markerName, relativeTo: jobDescriptor),
              isOwnedRegularFile(markerInfo) else { return false }

        for output in outputs {
            guard unlinkAt(output, relativeTo: jobDescriptor) else { return false }
        }
        guard unlinkAt(markerName, relativeTo: jobDescriptor),
              directoryEntryMatches(name, parentDescriptor: parentDescriptor, openedInfo: directoryInfo),
              removeDirectory(named: name, relativeTo: parentDescriptor) else { return false }
        return true
    }

    private static func isEligible(
        _ marker: CutFastTempMarker,
        for id: UUID,
        at now: Date,
        isProcessActive: (Int32) -> Bool
    ) -> Bool {
        marker.version == 1 && marker.jobID == id && marker.processIdentifier > 0 &&
            now.timeIntervalSince(marker.createdAt) >= retention && now >= marker.createdAt &&
            !isProcessActive(marker.processIdentifier)
    }

    private static func directoryEntryMatches(_ name: String, parentDescriptor: Int32, openedInfo: stat) -> Bool {
        guard let namedInfo = fileStatus(at: name, relativeTo: parentDescriptor) else { return false }
        return isOwnedDirectory(namedInfo) && namedInfo.st_dev == openedInfo.st_dev && namedInfo.st_ino == openedInfo.st_ino
    }

    private static func jobID(from name: String) -> UUID? {
        guard name.hasPrefix(prefix) else { return nil }
        let suffix = String(name.dropFirst(prefix.count))
        guard let id = UUID(uuidString: suffix), id.uuidString == suffix else { return nil }
        return id
    }

    private static func allowedOutputNames(for id: UUID) -> Set<String> {
        [markerName, "trim-\(id.uuidString).mov", "trim-\(id.uuidString).mp4"]
    }

    private static func age(of info: stat, at now: Date) -> TimeInterval {
        let modified = Date(timeIntervalSince1970:
            TimeInterval(info.st_mtimespec.tv_sec) + TimeInterval(info.st_mtimespec.tv_nsec) / 1_000_000_000)
        return now.timeIntervalSince(modified)
    }

    private static func fileStatus(_ url: URL) -> stat? {
        var info = stat()
        let result: Int32 = url.withUnsafeFileSystemRepresentation { path -> Int32 in
            guard let path else { return -1 }
            return lstat(path, &info)
        }
        return result == 0 ? info : nil
    }

    private static func fileStatus(at name: String, relativeTo directoryDescriptor: Int32) -> stat? {
        var info = stat()
        let result = name.withCString { fstatat(directoryDescriptor, $0, &info, AT_SYMLINK_NOFOLLOW) }
        return result == 0 ? info : nil
    }

    private static func openDirectory(_ url: URL) -> Int32 {
        url.withUnsafeFileSystemRepresentation { path in
            guard let path else { return -1 }
            return open(path, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
        }
    }

    private static func openDirectory(named name: String, relativeTo parentDescriptor: Int32) -> Int32 {
        name.withCString { openat(parentDescriptor, $0, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC) }
    }

    private static func directoryEntries(in descriptor: Int32) -> [String]? {
        let reader = openat(descriptor, ".", O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
        guard reader >= 0 else { return nil }
        guard let stream = fdopendir(reader) else {
            _ = close(reader)
            return nil
        }
        defer { _ = closedir(stream) }

        var names: [String] = []
        errno = 0
        while let entry = readdir(stream) {
            let name = withUnsafePointer(to: &entry.pointee.d_name) { pointer in
                pointer.withMemoryRebound(to: CChar.self, capacity: Int(NAME_MAX) + 1) { String(cString: $0) }
            }
            if name != "." && name != ".." { names.append(name) }
            errno = 0
        }
        return errno == 0 ? names : nil
    }

    private static func isOwnedDirectory(_ info: stat) -> Bool {
        info.st_mode & S_IFMT == S_IFDIR && info.st_uid == getuid()
    }

    private static func isOwnedRegularFile(_ info: stat) -> Bool {
        info.st_mode & S_IFMT == S_IFREG && info.st_uid == getuid()
    }

    private static func readMarker(in directoryDescriptor: Int32) -> CutFastTempMarker? {
        let descriptor = markerName.withCString {
            openat(directoryDescriptor, $0, O_RDONLY | O_NOFOLLOW | O_CLOEXEC)
        }
        guard descriptor >= 0 else { return nil }
        defer { _ = close(descriptor) }

        var info = stat()
        guard fstat(descriptor, &info) == 0, isOwnedRegularFile(info), info.st_size > 0, info.st_size <= 1024 else { return nil }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 512)
        while true {
            let count = buffer.withUnsafeMutableBytes { bytes -> Int in
                guard let base = bytes.baseAddress else { return -1 }
                return read(descriptor, base, bytes.count)
            }
            if count == 0 { break }
            if count < 0 {
                if errno == EINTR { continue }
                return nil
            }
            guard data.count + count <= 1024 else { return nil }
            data.append(contentsOf: buffer.prefix(count))
        }
        return try? JSONDecoder().decode(CutFastTempMarker.self, from: data)
    }


    private static func unlinkAt(_ name: String, relativeTo directoryDescriptor: Int32) -> Bool {
        name.withCString { unlinkat(directoryDescriptor, $0, 0) == 0 }
    }

    private static func unlinkPath(_ url: URL) -> Bool {
        url.withUnsafeFileSystemRepresentation { path in
            guard let path else { return false }
            return unlink(path) == 0
        }
    }

    private static func removeDirectory(_ url: URL) -> Bool {
        url.withUnsafeFileSystemRepresentation { path in
            guard let path else { return false }
            return rmdir(path) == 0
        }
    }

    private static func removeDirectory(named name: String, relativeTo parentDescriptor: Int32) -> Bool {
        name.withCString { unlinkat(parentDescriptor, $0, AT_REMOVEDIR) == 0 }
    }

    private static func processIsActive(_ processIdentifier: Int32) -> Bool {
        guard processIdentifier > 0 else { return false }
        if kill(processIdentifier, 0) == 0 { return true }
        return errno == EPERM
    }
}
