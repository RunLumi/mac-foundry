import Foundation
import CryptoKit
import Observation

struct LocalSpeechModel: Codable, Identifiable, Sendable, Equatable {
    let id: String
    let label: String
    let file: String
    let sha256: String
    let mb: Int
    let minGiB: Double
    let bundled: Bool
    let url: URL
    var maximumBytes: Int64 { Int64(mb) * 1_250_000 }
    func compatible(memory: UInt64) -> Bool { Double(memory) >= minGiB * 1_073_741_824 }
}

enum SpeechModelPolicy {
    static func recommended(memory: UInt64) -> String {
        memory >= 11 * 1_073_741_824 ? "small" : "base"
    }
    static func choose(_ id: String, models: [LocalSpeechModel], memory: UInt64, installed: (LocalSpeechModel) -> Bool) -> LocalSpeechModel? {
        let preferred = id == "auto" ? recommended(memory: memory) : id
        return models.first { $0.id == preferred && $0.compatible(memory: memory) && installed($0) }
            ?? models.first { $0.id == recommended(memory: memory) && installed($0) }
            ?? models.first { $0.id == "base" && installed($0) }
            ?? models.first { $0.id == "tiny" && installed($0) }
    }
}

enum LocalModelError: LocalizedError {
    case unavailable, integrity, storage, network, decode, inference
    var errorDescription: String? {
        switch self {
        case .unavailable: "Local model is unavailable. Reinstall the app or download the model."
        case .integrity: "Model verification failed. The previous model remains available."
        case .storage: "Not enough storage for this model."
        case .network: "Could not download model weights."
        case .decode: "Could not decode this audio segment."
        case .inference: "Local transcription failed. No audio was sent anywhere."
        }
    }
}

enum SpeechModelFiles {
    static func directory() throws -> URL {
        var url = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            .appendingPathComponent("VoiceLocal/Models-v1", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try url.setResourceValues(values)
        return url
    }
    static func catalog() throws -> [LocalSpeechModel] {
        guard let url = Bundle.main.url(forResource: "speech-models", withExtension: "json") else { throw LocalModelError.unavailable }
        return try JSONDecoder().decode([LocalSpeechModel].self, from: Data(contentsOf: url))
    }
    static func path(_ model: LocalSpeechModel) throws -> URL {
        if model.bundled {
            guard let url = Bundle.main.url(forResource: model.file, withExtension: nil) else { throw LocalModelError.unavailable }
            return url
        }
        return try directory().appendingPathComponent(model.file)
    }
    static func available(_ model: LocalSpeechModel) -> Bool {
        guard let url = try? path(model) else { return false }
        return FileManager.default.fileExists(atPath: url.path)
    }
    static func verify(_ url: URL, model: LocalSpeechModel) throws {
        let values = try url.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey, .isSymbolicLinkKey])
        guard values.isRegularFile == true, values.isSymbolicLink != true, let size = values.fileSize,
              size > 0, Int64(size) <= model.maximumBytes else { throw LocalModelError.integrity }
        let file = try FileHandle(forReadingFrom: url)
        defer { try? file.close() }
        var hash = SHA256()
        var count: Int64 = 0
        while let bytes = try file.read(upToCount: 1024 * 1024), !bytes.isEmpty {
            try Task.checkCancellation()
            count += Int64(bytes.count)
            guard count <= model.maximumBytes else { throw LocalModelError.integrity }
            hash.update(data: bytes)
        }
        guard count == Int64(size),
              hash.finalize().map({ String(format: "%02x", $0) }).joined() == model.sha256 else { throw LocalModelError.integrity }
    }
    static func download(_ model: LocalSpeechModel) async throws {
        guard !model.bundled, model.url.scheme == "https" else { throw LocalModelError.network }
        let dir = try directory(), target = try path(model)
        if (try? verify(target, model: model)) != nil { return }
        let capacity = try dir.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey]).volumeAvailableCapacityForImportantUsage ?? 0
        guard capacity > model.maximumBytes * 2 else { throw LocalModelError.storage }
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForResource = 1800
        config.httpCookieStorage = nil
        config.urlCache = nil
        let session = URLSession(configuration: config)
        defer { session.finishTasksAndInvalidate() }
        let (tmp, response) = try await session.download(from: model.url, delegate: ModelDownloadLimit(limit: model.maximumBytes))
        defer { try? FileManager.default.removeItem(at: tmp) }
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { throw LocalModelError.network }
        try Task.checkCancellation()
        try verify(tmp, model: model)
        let staged = dir.appendingPathComponent(UUID().uuidString + ".part")
        defer { try? FileManager.default.removeItem(at: staged) }
        try FileManager.default.copyItem(at: tmp, to: staged)
        try verify(staged, model: model)
        try Task.checkCancellation()
        if FileManager.default.fileExists(atPath: target.path) {
            _ = try FileManager.default.replaceItemAt(target, withItemAt: staged)
        } else { try FileManager.default.moveItem(at: staged, to: target) }
    }
}

private final class ModelDownloadLimit: NSObject, URLSessionDownloadDelegate, @unchecked Sendable {
    let limit: Int64
    init(limit: Int64) { self.limit = limit }
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {}
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        if totalBytesWritten > limit || totalBytesExpectedToWrite > limit { downloadTask.cancel() }
    }
}

@MainActor @Observable final class SpeechModelManager {
    let models: [LocalSpeechModel] = (try? SpeechModelFiles.catalog()) ?? []
    let memory = ProcessInfo.processInfo.physicalMemory
    var selection = UserDefaults.standard.string(forKey: "voice.speech.model") ?? "auto"
    var message = ""
    var downloading = false
    private var task: Task<Void, Never>?
    private(set) var revision = 0
    var current: LocalSpeechModel? {
        _ = revision
        return SpeechModelPolicy.choose(selection, models: models, memory: memory, installed: SpeechModelFiles.available)
    }
    func select(_ id: String) {
        selection = id
        UserDefaults.standard.set(id, forKey: "voice.speech.model")
    }
    func install(_ model: LocalSpeechModel) {
        guard !downloading, model.compatible(memory: memory), !model.bundled else { return }
        downloading = true
        message = "Downloading and verifying model weights…"
        task = Task { [weak self] in
            do {
                let worker = Task.detached(priority: .utility) { try await SpeechModelFiles.download(model) }
                try await withTaskCancellationHandler { try await worker.value } onCancel: { worker.cancel() }
                try Task.checkCancellation()
                self?.select(model.id)
                self?.message = "Model installed."
            } catch { self?.message = error.localizedDescription }
            self?.revision += 1
            self?.downloading = false
            self?.task = nil
        }
    }
    func cancel() { task?.cancel() }
    func remove(_ model: LocalSpeechModel) {
        guard !downloading, !model.bundled else { return }
        do {
            try FileManager.default.removeItem(at: SpeechModelFiles.path(model))
            if selection == model.id { select("auto") }
            revision += 1
            message = "Downloaded model removed."
        } catch { message = error.localizedDescription }
    }
}
