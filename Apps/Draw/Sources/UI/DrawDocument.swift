import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    /// A Draw job file: JSON on disk, extension .drawjob.
    static let drawJob = UTType(exportedAs: "com.runlumi.draw.job", conformingTo: .json)
}

/// The job being edited. Every change goes through `apply`, which registers one undo step with the
/// window's undo manager, so ⌘Z restores the whole previous state.
final class DrawDocument: ReferenceFileDocument, @unchecked Sendable {
    typealias Snapshot = Job

    static let readableContentTypes: [UTType] = [.drawJob]
    static let writableContentTypes: [UTType] = [.drawJob]

    @Published private(set) var job: Job
    private var dragStart: Job?

    init(job: Job = Job()) {
        self.job = job
    }

    required init(configuration: ReadConfiguration) throws {
        if let size = configuration.file.fileAttributes[FileAttributeKey.size.rawValue] as? Int, size > JobFile.maxBytes {
            throw JobFile.Failure.tooLarge
        }
        guard let data = configuration.file.regularFileContents else { throw JobFile.Failure.unreadable }
        job = try JobFile.decode(data)
    }

    func snapshot(contentType: UTType) throws -> Job { job }

    func fileWrapper(snapshot: Job, configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: try JobFile.encode(snapshot))
    }

    /// Replaces the job with `new` as one undoable step.
    @MainActor func apply(_ new: Job, _ name: String, undoManager: UndoManager?) {
        dragStart = nil
        let old = job
        guard new != old else { return }
        job = new
        undoManager?.registerUndo(withTarget: self) { document in
            MainActor.assumeIsolated { document.apply(old, name, undoManager: undoManager) }
        }
        undoManager?.setActionName(name)
    }

    /// A drag changes the job many times; only the whole drag is one undo step.
    @MainActor func drag(_ new: Job) {
        if dragStart == nil { dragStart = job }
        job = new
    }

    @MainActor func endDrag(_ name: String, undoManager: UndoManager?) {
        guard let start = dragStart else { return }
        dragStart = nil
        let end = job
        guard start != end else { return }
        job = start
        apply(end, name, undoManager: undoManager)
    }
}

/// A PDF or CSV ready to be saved through the system save panel.
struct ExportFile: FileDocument {
    static let readableContentTypes: [UTType] = []
    static let writableContentTypes: [UTType] = [.pdf, .commaSeparatedText]
    var data: Data

    init(data: Data) { self.data = data }
    init(configuration: ReadConfiguration) throws { data = configuration.file.regularFileContents ?? Data() }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper { FileWrapper(regularFileWithContents: data) }
}
