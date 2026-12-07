import Foundation
import CoreText

/// A named set of library faces, optionally for one client.
public struct FontProject: Codable, Sendable, Hashable, Identifiable {
    public let id: UUID
    public var name: String
    public var clientName: String?
    /// When set, only licences of this type can cover the project (e.g. web use needs a web licence).
    public var requiredUse: LicenceType?
    public var faceIDs: [String]
    public var notes: String

    public init(id: UUID = UUID(), name: String, clientName: String? = nil, requiredUse: LicenceType? = nil,
                faceIDs: [String] = [], notes: String = "") {
        self.id = id
        self.name = name
        self.clientName = clientName
        self.requiredUse = requiredUse
        self.faceIDs = faceIDs
        self.notes = notes
    }

    /// Returns a copy with the faces appended, skipping ones already present.
    public func adding(_ ids: [String]) -> FontProject {
        var copy = self
        var seen = Set(faceIDs)
        copy.faceIDs = faceIDs + ids.filter { seen.insert($0).inserted }
        return copy
    }

    public func removing(_ ids: Set<String>) -> FontProject {
        var copy = self
        copy.faceIDs = faceIDs.filter { !ids.contains($0) }
        return copy
    }

    /// Distinct font files backing this project's faces. Activation works per file: activating one
    /// face of a collection makes every face in that file available.
    public func fileURLs(in faces: [FontFace]) -> [URL] {
        let wanted = Set(faceIDs)
        var seen = Set<String>()
        return faces.filter { wanted.contains($0.id) && seen.insert($0.filePath).inserted }.map(\.fileURL)
    }
}

public enum ActivationScope: String, Codable, Sendable, CaseIterable {
    /// Only the calling process sees the fonts; they disappear when it quits.
    case process
    /// Other apps see the fonts until they are deactivated or the user logs out.
    case session

    var coreText: CTFontManagerScope { self == .process ? .process : .session }
}

public enum ActivationOutcome: Sendable, Hashable {
    case done
    /// CoreText said the file was already in the requested state (registered / not registered).
    case alreadyInState(String)
    case failed(code: Int, message: String)
    /// CoreText reported an error it did not attribute to a file; check with `FontResolution`.
    case unattributed(String)

    public var succeeded: Bool {
        switch self {
        case .done, .alreadyInState: true
        case .failed, .unattributed: false
        }
    }
}

public struct FileActivationResult: Sendable, Hashable, Identifiable {
    public var id: String { fileURL.path }
    public let fileURL: URL
    public let outcome: ActivationOutcome
}

/// Registers and unregisters font files with CoreText and reports a result per file.
public struct FontActivator: Sendable {
    public let scope: ActivationScope
    public init(scope: ActivationScope) { self.scope = scope }

    public func activate(_ urls: [URL]) async -> [FileActivationResult] { await run(urls, register: true) }
    public func deactivate(_ urls: [URL]) async -> [FileActivationResult] { await run(urls, register: false) }

    private func run(_ urls: [URL], register: Bool) async -> [FileActivationResult] {
        guard !urls.isEmpty else { return [] }
        let scope = scope.coreText
        let report = await withCheckedContinuation { (continuation: CheckedContinuation<ErrorCollector.Report, Never>) in
            let collector = ErrorCollector(continuation)
            let handler: (CFArray, Bool) -> Bool = { errors, done in
                collector.add(errors)
                if done { collector.finish() }
                return true
            }
            if register {
                CTFontManagerRegisterFontURLs(urls as CFArray, scope, true, handler)
            } else {
                CTFontManagerUnregisterFontURLs(urls as CFArray, scope, handler)
            }
        }
        return urls.map { url in
            let key = FilePaths.canonical(url)
            if let failure = report.byPath[key] { return FileActivationResult(fileURL: url, outcome: failure) }
            if let general = report.unattributed.first { return FileActivationResult(fileURL: url, outcome: .unattributed(general)) }
            return FileActivationResult(fileURL: url, outcome: .done)
        }
    }
}

/// Collects CFErrors from the CoreText registration handler (which may be called several times)
/// and resumes the continuation exactly once.
private final class ErrorCollector: @unchecked Sendable {
    struct Report: Sendable {
        var byPath: [String: ActivationOutcome] = [:]
        var unattributed: [String] = []
    }
    private let lock = NSLock()
    private var report = Report()
    private var continuation: CheckedContinuation<Report, Never>?

    init(_ continuation: CheckedContinuation<Report, Never>) { self.continuation = continuation }

    func add(_ errors: CFArray) {
        let list = (errors as? [CFError]) ?? []
        lock.withLock {
            for error in list { record(error) }
        }
    }

    private func record(_ error: CFError) {
        let code = CFErrorGetCode(error)
        let message = CFErrorCopyDescription(error) as String? ?? "CoreText error \(code)"
        let info = CFErrorCopyUserInfo(error) as? [String: Any] ?? [:]
        let urls = info[kCTFontManagerErrorFontURLsKey as String] as? [URL] ?? []
        let outcome: ActivationOutcome = switch code {
        case CTFontManagerError.alreadyRegistered.rawValue, CTFontManagerError.notRegistered.rawValue:
            .alreadyInState(message)
        default: .failed(code: code, message: message)
        }
        if urls.isEmpty { report.unattributed.append(message) }
        for url in urls { report.byPath[FilePaths.canonical(url)] = outcome }
    }

    func finish() {
        let pending: (CheckedContinuation<Report, Never>, Report)? = lock.withLock {
            guard let continuation else { return nil }
            self.continuation = nil
            return (continuation, report)
        }
        if let (continuation, report) = pending { continuation.resume(returning: report) }
    }
}

/// What a PostScript name actually resolves to right now, independent of what Typecase believes.
public enum FaceResolution: Sendable, Hashable {
    case thisFile
    case otherFile(String)
    case unavailable
}

public enum FontResolution {
    /// The file CoreText uses for this PostScript name, or nil if the name is not installed
    /// (CTFontCreateWithName substitutes a fallback font, which is detected and ignored).
    public static func resolvedPath(for postScriptName: String) -> String? {
        let font = CTFontCreateWithName(postScriptName as CFString, 12, nil)
        guard CTFontCopyPostScriptName(font) as String == postScriptName,
              let url = CTFontCopyAttribute(font, kCTFontURLAttribute) as? URL else { return nil }
        return url.path
    }

    public static func check(_ face: FontFace) -> FaceResolution {
        guard let path = resolvedPath(for: face.postScriptName) else { return .unavailable }
        return FilePaths.canonical(URL(fileURLWithPath: path)) == FilePaths.canonical(face.fileURL) ? .thisFile : .otherFile(path)
    }
}
