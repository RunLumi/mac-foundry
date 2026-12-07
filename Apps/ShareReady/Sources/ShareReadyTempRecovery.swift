import Darwin
import Foundation
import FoundryCore

struct ShareReadyTempMarker: Codable, Equatable, Sendable {
    let version: Int
    let jobID: UUID
    let processIdentifier: Int32
    let createdAt: Date
    let directoryDevice: UInt64
    let directoryInode: UInt64
}

/// Recovers only stale, marked ShareReady preview folders under the system temporary directory.
enum ShareReadyTempRecovery {
    static let retention: TimeInterval = 24 * 60 * 60
    static let markerName = ".share-ready-owner.json"
    private static let prefix = "ShareReady-"
    private static let maximumMarkerBytes = 1024

    static func makeJobDirectory(
        in temporaryDirectory: URL = FileManager.default.temporaryDirectory,
        id: UUID = UUID(),
        processIdentifier: Int32 = Int32(ProcessInfo.processInfo.processIdentifier),
        createdAt: Date = Date()
    ) throws -> URL {
        let parent = temporaryDirectory.resolvingSymlinksInPath().standardizedFileURL
        guard let parentInfo = fileStatus(parent), isOwnedDirectory(parentInfo) else {
            throw UtilityError.invalid("The system temporary folder is unavailable.")
        }

        let directory = parent.appendingPathComponent(prefix + id.uuidString, isDirectory: true)
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: false,
            attributes: [.posixPermissions: 0o700]
        )
        guard let directoryInfo = fileStatus(directory),
              isOwnedDirectory(directoryInfo),
              directoryInfo.st_mode & 0o777 == 0o700 else {
            _ = removeDirectory(directory)
            throw UtilityError.invalid("Could not establish a private preview folder.")
        }

        let markerURL = directory.appendingPathComponent(markerName, isDirectory: false)
        do {
            let marker = ShareReadyTempMarker(
                version: 1,
                jobID: id,
                processIdentifier: processIdentifier,
                createdAt: createdAt,
                directoryDevice: UInt64(directoryInfo.st_dev),
                directoryInode: UInt64(directoryInfo.st_ino)
            )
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

    static func jobID(from directoryName: String) -> UUID? {
        guard directoryName.hasPrefix(prefix) else { return nil }
        let suffix = String(directoryName.dropFirst(prefix.count))
        guard let id = UUID(uuidString: suffix), id.uuidString == suffix else { return nil }
        return id
    }

    static func allowedOutputNames(for id: UUID) -> Set<String> {
        Set((0..<4).map { "attempt-\($0).mp4" })
            .union([markerName])
    }

    static func readMarker(in directory: URL) -> ShareReadyTempMarker? {
        let descriptor = openDirectory(directory)
        guard descriptor >= 0 else { return nil }
        defer { _ = close(descriptor) }
        return readMarker(in: descriptor)
    }

    /// Removes only old, inactive job directories with a valid owner marker and known files.
    @discardableResult
    static func removeStale(
        in temporaryDirectory: URL = FileManager.default.temporaryDirectory,
        now: Date = Date(),
        isProcessActive: ((Int32) -> Bool)? = nil,
        beforeDelete: (String) -> Void = { _ in }
    ) -> Int {
        let parent = temporaryDirectory.resolvingSymlinksInPath().standardizedFileURL
        let parentDescriptor = openDirectory(parent)
        guard parentDescriptor >= 0 else { return 0 }
        defer { _ = close(parentDescriptor) }

        var parentInfo = stat()
        guard fstat(parentDescriptor, &parentInfo) == 0,
              isOwnedDirectory(parentInfo),
              let children = directoryEntries(in: parentDescriptor) else { return 0 }

        let processCheck = isProcessActive ?? processIsActive
        var removed = 0
        for name in children {
            guard let id = jobID(from: name),
                  removeStaleJob(
                    named: name,
                    id: id,
                    parentDescriptor: parentDescriptor,
                    now: now,
                    isProcessActive: processCheck,
                    beforeDelete: beforeDelete
                  ) else { continue }
            removed += 1
        }
        return removed
    }

    /// Removes the one live preview owned by this process, through directory descriptors.
    static func removeLease(directory: URL, fileURL: URL) -> Bool {
        removeActiveJob(directory: directory, requiredOutput: fileURL)
    }

    /// Removes a failed attempt through its opened job directory, never by deleting a path recursively.
    @discardableResult
    static func removeAttempt(
        directory: URL,
        fileURL: URL,
        in temporaryDirectory: URL = FileManager.default.temporaryDirectory,
        beforeDelete: (String) -> Void = { _ in }
    ) -> Bool {
        let parent = temporaryDirectory.resolvingSymlinksInPath().standardizedFileURL
        let standardizedDirectory = directory.standardizedFileURL
        let standardizedFile = fileURL.standardizedFileURL
        guard standardizedDirectory.deletingLastPathComponent().path == parent.path,
              let id = jobID(from: standardizedDirectory.lastPathComponent),
              standardizedFile.deletingLastPathComponent().path == standardizedDirectory.path,
              allowedOutputNames(for: id).contains(standardizedFile.lastPathComponent),
              standardizedFile.lastPathComponent != markerName else { return false }

        let parentDescriptor = openDirectory(parent)
        guard parentDescriptor >= 0 else { return false }
        defer { _ = close(parentDescriptor) }
        let name = standardizedDirectory.lastPathComponent
        let jobDescriptor = openDirectory(named: name, relativeTo: parentDescriptor)
        guard jobDescriptor >= 0 else { return false }
        defer { _ = close(jobDescriptor) }

        var directoryInfo = stat()
        guard fstat(jobDescriptor, &directoryInfo) == 0,
              isOwnedDirectory(directoryInfo),
              directoryInfo.st_mode & 0o777 == 0o700,
              directoryEntryMatches(name, parentDescriptor: parentDescriptor, openedInfo: directoryInfo),
              let entries = directoryEntries(in: jobDescriptor),
              entries.count <= 5,
              Set(entries).count == entries.count,
              entries.contains(markerName),
              entries.allSatisfy(allowedOutputNames(for: id).contains),
              let marker = readMarker(in: jobDescriptor),
              isActiveMarker(marker, for: id, directoryInfo: directoryInfo),
              let markerInfo = fileStatus(at: markerName, relativeTo: jobDescriptor),
              isOwnedRegularFile(markerInfo),
              markerInfo.st_mode & 0o777 == 0o600 else { return false }

        errno = 0
        guard let outputInfo = fileStatus(at: standardizedFile.lastPathComponent, relativeTo: jobDescriptor) else {
            let wasMissing = errno == ENOENT
            beforeDelete(name)
            guard wasMissing,
                  directoryEntryMatches(name, parentDescriptor: parentDescriptor, openedInfo: directoryInfo),
                  let currentMarker = readMarker(in: jobDescriptor),
                  currentMarker == marker,
                  isActiveMarker(currentMarker, for: id, directoryInfo: directoryInfo) else { return false }
            return true
        }
        guard isOwnedRegularFile(outputInfo) else { return false }
        beforeDelete(name)
        guard directoryEntryMatches(name, parentDescriptor: parentDescriptor, openedInfo: directoryInfo),
              let currentMarker = readMarker(in: jobDescriptor),
              currentMarker == marker,
              let currentOutputInfo = fileStatus(at: standardizedFile.lastPathComponent, relativeTo: jobDescriptor),
              currentOutputInfo.st_dev == outputInfo.st_dev,
              currentOutputInfo.st_ino == outputInfo.st_ino else { return false }
        return unlinkAt(standardizedFile.lastPathComponent, relativeTo: jobDescriptor)
    }

    /// Confirms that the next export attempt still targets the active, marked job directory.
    static func validateActiveJobDirectory(
        _ directory: URL,
        in temporaryDirectory: URL = FileManager.default.temporaryDirectory
    ) -> Bool {
        let parent = temporaryDirectory.resolvingSymlinksInPath().standardizedFileURL
        let standardizedDirectory = directory.standardizedFileURL
        guard standardizedDirectory.deletingLastPathComponent().path == parent.path,
              let id = jobID(from: standardizedDirectory.lastPathComponent) else { return false }

        let parentDescriptor = openDirectory(parent)
        guard parentDescriptor >= 0 else { return false }
        defer { _ = close(parentDescriptor) }
        let name = standardizedDirectory.lastPathComponent
        let jobDescriptor = openDirectory(named: name, relativeTo: parentDescriptor)
        guard jobDescriptor >= 0 else { return false }
        defer { _ = close(jobDescriptor) }

        var directoryInfo = stat()
        guard fstat(jobDescriptor, &directoryInfo) == 0,
              isOwnedDirectory(directoryInfo),
              directoryInfo.st_mode & 0o777 == 0o700,
              directoryEntryMatches(name, parentDescriptor: parentDescriptor, openedInfo: directoryInfo),
              let entries = directoryEntries(in: jobDescriptor),
              entries.count <= 5,
              Set(entries).count == entries.count,
              entries.contains(markerName),
              entries.allSatisfy(allowedOutputNames(for: id).contains),
              let marker = readMarker(in: jobDescriptor),
              isActiveMarker(marker, for: id, directoryInfo: directoryInfo),
              let markerInfo = fileStatus(at: markerName, relativeTo: jobDescriptor),
              isOwnedRegularFile(markerInfo),
              markerInfo.st_mode & 0o777 == 0o600 else { return false }
        for output in entries where output != markerName {
            guard let info = fileStatus(at: output, relativeTo: jobDescriptor), isOwnedRegularFile(info) else {
                return false
            }
        }
        return directoryEntryMatches(name, parentDescriptor: parentDescriptor, openedInfo: directoryInfo) &&
            directoryEntries(in: jobDescriptor)?.sorted() == entries.sorted() &&
            readMarker(in: jobDescriptor) == marker
    }

    /// Removes a current job after a failed compression or when its preview lease closes.
    /// A requested output limits lease removal to that one preview file.
    @discardableResult
    static func removeActiveJob(
        directory: URL,
        in temporaryDirectory: URL = FileManager.default.temporaryDirectory,
        requiredOutput: URL? = nil,
        beforeDelete: (String) -> Void = { _ in }
    ) -> Bool {
        let parent = temporaryDirectory.resolvingSymlinksInPath().standardizedFileURL
        let standardizedDirectory = directory.standardizedFileURL
        guard standardizedDirectory.deletingLastPathComponent().path == parent.path,
              let id = jobID(from: standardizedDirectory.lastPathComponent) else { return false }

        let requiredName: String?
        if let requiredOutput {
            let standardizedFile = requiredOutput.standardizedFileURL
            guard standardizedFile.deletingLastPathComponent().path == standardizedDirectory.path,
                  allowedOutputNames(for: id).contains(standardizedFile.lastPathComponent),
                  standardizedFile.lastPathComponent != markerName else { return false }
            requiredName = standardizedFile.lastPathComponent
        } else {
            requiredName = nil
        }

        let parentDescriptor = openDirectory(parent)
        guard parentDescriptor >= 0 else { return false }
        defer { _ = close(parentDescriptor) }
        let name = standardizedDirectory.lastPathComponent
        let jobDescriptor = openDirectory(named: name, relativeTo: parentDescriptor)
        guard jobDescriptor >= 0 else { return false }
        defer { _ = close(jobDescriptor) }

        var directoryInfo = stat()
        guard fstat(jobDescriptor, &directoryInfo) == 0,
              isOwnedDirectory(directoryInfo),
              directoryInfo.st_mode & 0o777 == 0o700,
              directoryEntryMatches(name, parentDescriptor: parentDescriptor, openedInfo: directoryInfo),
              let entries = directoryEntries(in: jobDescriptor),
              entries.count <= 5,
              Set(entries).count == entries.count,
              entries.contains(markerName),
              entries.allSatisfy(allowedOutputNames(for: id).contains),
              let marker = readMarker(in: jobDescriptor),
              isActiveMarker(marker, for: id, directoryInfo: directoryInfo),
              let markerInfo = fileStatus(at: markerName, relativeTo: jobDescriptor),
              isOwnedRegularFile(markerInfo),
              markerInfo.st_mode & 0o777 == 0o600 else { return false }

        let outputs = entries.filter { $0 != markerName }.sorted()
        if let requiredName, outputs != [requiredName] { return false }
        for output in outputs {
            guard let info = fileStatus(at: output, relativeTo: jobDescriptor), isOwnedRegularFile(info) else {
                return false
            }
        }

        beforeDelete(name)

        guard directoryEntryMatches(name, parentDescriptor: parentDescriptor, openedInfo: directoryInfo),
              let currentEntries = directoryEntries(in: jobDescriptor),
              currentEntries.sorted() == entries.sorted(),
              let currentMarker = readMarker(in: jobDescriptor),
              currentMarker == marker,
              isActiveMarker(currentMarker, for: id, directoryInfo: directoryInfo),
              fstat(jobDescriptor, &directoryInfo) == 0,
              isOwnedDirectory(directoryInfo),
              directoryInfo.st_mode & 0o777 == 0o700 else { return false }
        for output in outputs {
            guard let info = fileStatus(at: output, relativeTo: jobDescriptor), isOwnedRegularFile(info) else {
                return false
            }
        }
        guard let currentMarkerInfo = fileStatus(at: markerName, relativeTo: jobDescriptor),
              isOwnedRegularFile(currentMarkerInfo),
              currentMarkerInfo.st_mode & 0o777 == 0o600 else { return false }

        return removeContentsAndDirectory(
            name: name,
            parentDescriptor: parentDescriptor,
            jobDescriptor: jobDescriptor,
            openedInfo: directoryInfo,
            outputs: outputs
        )
    }

    private static func isActiveMarker(
        _ marker: ShareReadyTempMarker,
        for id: UUID,
        directoryInfo: stat
    ) -> Bool {
        marker.version == 1 &&
        marker.jobID == id &&
        marker.directoryDevice == UInt64(directoryInfo.st_dev) &&
        marker.directoryInode == UInt64(directoryInfo.st_ino) &&
        marker.processIdentifier == Int32(ProcessInfo.processInfo.processIdentifier) &&
        marker.createdAt <= Date()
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
              entries.count <= 5,
              Set(entries).count == entries.count,
              entries.contains(markerName),
              entries.allSatisfy(allowedOutputNames(for: id).contains),
              let marker = readMarker(in: jobDescriptor),
              isEligible(marker, for: id, directoryInfo: directoryInfo, at: now, isProcessActive: isProcessActive) else { return false }

        beforeDelete(name)

        guard directoryEntryMatches(name, parentDescriptor: parentDescriptor, openedInfo: directoryInfo),
              let currentEntries = directoryEntries(in: jobDescriptor),
              currentEntries.sorted() == entries.sorted(),
              let currentMarker = readMarker(in: jobDescriptor),
              currentMarker == marker,
              isEligible(currentMarker, for: id, directoryInfo: directoryInfo, at: now, isProcessActive: isProcessActive),
              fstat(jobDescriptor, &directoryInfo) == 0,
              isOwnedDirectory(directoryInfo),
              directoryInfo.st_mode & 0o777 == 0o700,
              age(of: directoryInfo, at: now) >= retention else { return false }

        let outputs = currentEntries.filter { $0 != markerName }.sorted()
        for output in outputs {
            guard let info = fileStatus(at: output, relativeTo: jobDescriptor), isOwnedRegularFile(info) else {
                return false
            }
        }
        guard let markerInfo = fileStatus(at: markerName, relativeTo: jobDescriptor),
              isOwnedRegularFile(markerInfo),
              markerInfo.st_mode & 0o777 == 0o600 else { return false }

        return removeContentsAndDirectory(
            name: name,
            parentDescriptor: parentDescriptor,
            jobDescriptor: jobDescriptor,
            openedInfo: directoryInfo,
            outputs: outputs
        )
    }

    private static func removeContentsAndDirectory(
        name: String,
        parentDescriptor: Int32,
        jobDescriptor: Int32,
        openedInfo: stat,
        outputs: [String]
    ) -> Bool {
        for output in outputs {
            guard unlinkAt(output, relativeTo: jobDescriptor) else { return false }
        }
        guard unlinkAt(markerName, relativeTo: jobDescriptor),
              directoryEntryMatches(name, parentDescriptor: parentDescriptor, openedInfo: openedInfo),
              removeDirectory(named: name, relativeTo: parentDescriptor) else { return false }
        return true
    }

    private static func isEligible(
        _ marker: ShareReadyTempMarker,
        for id: UUID,
        directoryInfo: stat,
        at now: Date,
        isProcessActive: (Int32) -> Bool
    ) -> Bool {
        marker.version == 1 &&
        marker.jobID == id &&
        marker.directoryDevice == UInt64(directoryInfo.st_dev) &&
        marker.directoryInode == UInt64(directoryInfo.st_ino) &&
        marker.processIdentifier > 0 &&
        now >= marker.createdAt &&
        now.timeIntervalSince(marker.createdAt) >= retention &&
        !isProcessActive(marker.processIdentifier)
    }

    private static func directoryEntryMatches(
        _ name: String,
        parentDescriptor: Int32,
        openedInfo: stat
    ) -> Bool {
        guard let namedInfo = fileStatus(at: name, relativeTo: parentDescriptor) else { return false }
        return isOwnedDirectory(namedInfo) &&
            namedInfo.st_dev == openedInfo.st_dev &&
            namedInfo.st_ino == openedInfo.st_ino
    }

    private static func age(of info: stat, at now: Date) -> TimeInterval {
        let modified = Date(
            timeIntervalSince1970:
                TimeInterval(info.st_mtimespec.tv_sec) + TimeInterval(info.st_mtimespec.tv_nsec) / 1_000_000_000
        )
        return now.timeIntervalSince(modified)
    }

    private static func fileStatus(_ url: URL) -> stat? {
        var info = stat()
        let result: Int32 = url.withUnsafeFileSystemRepresentation { path in
            guard let path else { return -1 }
            return lstat(path, &info)
        }
        return result == 0 ? info : nil
    }

    private static func fileStatus(at name: String, relativeTo descriptor: Int32) -> stat? {
        var info = stat()
        let result = name.withCString { fstatat(descriptor, $0, &info, AT_SYMLINK_NOFOLLOW) }
        return result == 0 ? info : nil
    }

    private static func openDirectory(_ url: URL) -> Int32 {
        url.withUnsafeFileSystemRepresentation { path in
            guard let path else { return -1 }
            return open(path, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
        }
    }

    private static func openDirectory(named name: String, relativeTo descriptor: Int32) -> Int32 {
        name.withCString { openat(descriptor, $0, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC) }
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

    private static func readMarker(in descriptor: Int32) -> ShareReadyTempMarker? {
        let markerDescriptor = markerName.withCString {
            openat(descriptor, $0, O_RDONLY | O_NOFOLLOW | O_CLOEXEC)
        }
        guard markerDescriptor >= 0 else { return nil }
        defer { _ = close(markerDescriptor) }

        var info = stat()
        guard fstat(markerDescriptor, &info) == 0,
              isOwnedRegularFile(info),
              info.st_mode & 0o777 == 0o600,
              info.st_size > 0,
              info.st_size <= maximumMarkerBytes else { return nil }

        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 512)
        while true {
            let count = buffer.withUnsafeMutableBytes { bytes -> Int in
                guard let base = bytes.baseAddress else { return -1 }
                return read(markerDescriptor, base, bytes.count)
            }
            if count == 0 { break }
            if count < 0 {
                if errno == EINTR { continue }
                return nil
            }
            guard data.count + count <= maximumMarkerBytes else { return nil }
            data.append(contentsOf: buffer.prefix(count))
        }
        return try? JSONDecoder().decode(ShareReadyTempMarker.self, from: data)
    }

    private static func isOwnedDirectory(_ info: stat) -> Bool {
        info.st_mode & S_IFMT == S_IFDIR && info.st_uid == getuid()
    }

    private static func isOwnedRegularFile(_ info: stat) -> Bool {
        info.st_mode & S_IFMT == S_IFREG && info.st_uid == getuid()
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

    private static func unlinkAt(_ name: String, relativeTo descriptor: Int32) -> Bool {
        name.withCString { unlinkat(descriptor, $0, 0) == 0 }
    }

    private static func removeDirectory(named name: String, relativeTo descriptor: Int32) -> Bool {
        name.withCString { unlinkat(descriptor, $0, AT_REMOVEDIR) == 0 }
    }

    private static func processIsActive(_ processIdentifier: Int32) -> Bool {
        guard processIdentifier > 0 else { return false }
        if kill(processIdentifier, 0) == 0 { return true }
        return errno == EPERM
    }
}
