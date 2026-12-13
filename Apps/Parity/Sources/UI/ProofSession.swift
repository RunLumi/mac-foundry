import Foundation
import Observation

/// Which findings the proof sheet shows.
enum FindingFilter: Hashable, Sendable {
    case all
    case kind(CheckKind)
    case dismissed
}

/// One proofing window: the files being checked, their findings and the translator's "Not an error" marks.
/// Source files are only read, never written. Marks live as long as the window.
@MainActor @Observable
final class ProofSession {
    struct Problem: Identifiable, Equatable {
        let id = UUID()
        var title: String
        var message: String
    }

    private(set) var sources: [URL] = []
    private(set) var result: ProofResult?
    private(set) var dismissed: Set<String> = []
    private(set) var glossary: Glossary?
    private(set) var glossaryURL: URL?
    private(set) var isChecking = false
    var selection: Finding.ID?
    /// Changing the filter drops a selection the new filter hides, so ⌘K never acts on an invisible finding.
    var filter: FindingFilter = .all {
        didSet {
            if let selection, !visibleFindings.contains(where: { $0.id == selection }) { self.selection = nil }
        }
    }
    var problem: Problem?

    @ObservationIgnored var undoManager: UndoManager?
    @ObservationIgnored private var work: Task<Void, Never>?
    @ObservationIgnored private var generation = 0
    @ObservationIgnored private var scoped: Set<URL> = []
    @ObservationIgnored let reader: XLIFFReader

    static let readableExtensions: Set<String> = ["xlf", "xliff", "sdlxliff", "mqxliff", "mxliff", "txlf", "xml"]

    init(reader: XLIFFReader = XLIFFReader()) {
        self.reader = reader
    }

    /// Called when the window closes: stops work and gives back file access.
    func close() {
        cancel()
        for url in scoped { url.stopAccessingSecurityScopedResource() }
        scoped = []
    }

    // MARK: Files

    var title: String {
        switch sources.count {
        case 0: "Parity"
        case 1: sources[0].lastPathComponent
        default: "\(sources[0].lastPathComponent) and \(sources.count - 1) more"
        }
    }

    /// Adds files and re-checks. A file with the same name as one already added replaces it.
    @discardableResult
    func add(_ urls: [URL]) -> Task<Void, Never>? {
        let accepted = urls.filter { Self.readableExtensions.contains($0.pathExtension.lowercased()) }
        let rejected = urls.count - accepted.count
        if rejected > 0 {
            problem = Problem(title: rejected == 1 ? "One file was not added" : "\(rejected) files were not added",
                              message: "Parity reads bilingual XLIFF files (.xlf, .xliff, .sdlxliff, .mqxliff). Export one from your CAT tool.")
        }
        guard !accepted.isEmpty else { return nil }
        var next = sources
        for url in accepted {
            access(url)
            if let index = next.firstIndex(where: { $0.lastPathComponent == url.lastPathComponent }) {
                if next[index] != url { release(next[index]) }
                next[index] = url
            } else {
                next.append(url)
            }
        }
        sources = next
        return recheck()
    }

    func remove(_ url: URL) {
        sources = sources.filter { $0 != url }
        release(url)
        if sources.isEmpty {
            cancel()
            result = nil
            selection = nil
        } else {
            recheck()
        }
    }

    func setGlossary(_ url: URL) {
        access(url)
        do {
            let loaded = try Glossary.read(url)
            if let old = glossaryURL, old != url { glossaryURL = nil; release(old) }
            glossary = loaded
            glossaryURL = url
            if !sources.isEmpty { recheck() }
        } catch {
            report(error, title: "The glossary could not be loaded")
        }
    }

    func clearGlossary() {
        let old = glossaryURL
        glossary = nil
        glossaryURL = nil
        if let old { release(old) }
        if !sources.isEmpty { recheck() }
    }

    private func access(_ url: URL) {
        if !scoped.contains(url), url.startAccessingSecurityScopedResource() { scoped.insert(url) }
    }

    private func release(_ url: URL) {
        guard url != glossaryURL || glossary == nil, !sources.contains(url) else { return }
        if scoped.remove(url) != nil { url.stopAccessingSecurityScopedResource() }
    }

    // MARK: Checking

    /// Reads every file again (after fixes in the CAT tool) and re-runs all checks off the main thread.
    /// The previous result stays on screen until the new one is ready. Marks carry over by finding id.
    @discardableResult
    func recheck() -> Task<Void, Never> {
        work?.cancel()
        generation += 1
        let current = generation
        let urls = sources, glossary = glossary, reader = reader
        urls.forEach(access)
        isChecking = true
        let task = Task.detached(priority: .userInitiated) { () -> Outcome in
            var files: [BilingualFile] = []
            var failures: [String] = []
            for url in urls {
                if Task.isCancelled { return .cancelled }
                do {
                    files.append(try reader.read(url))
                } catch XLIFFReadError.cancelled {
                    return .cancelled
                } catch {
                    let failure = error as? LocalizedError
                    failures.append([failure?.errorDescription, failure?.recoverySuggestion].compactMap { $0 }.joined(separator: " "))
                }
            }
            do {
                return .done(try ProofChecker.check(files, glossary: glossary), failures)
            } catch {
                return .cancelled
            }
        }
        let finish = Task { @MainActor [weak self] in
            let outcome = await withTaskCancellationHandler { await task.value } onCancel: { task.cancel() }
            guard let self, current == self.generation else { return }
            self.isChecking = false
            guard case .done(let result, let failures) = outcome else { return }
            self.result = result.files.isEmpty ? nil : result
            if let selection = self.selection, !result.findings.contains(where: { $0.id == selection }) { self.selection = nil }
            if !failures.isEmpty {
                self.problem = Problem(title: failures.count == 1 ? "A file could not be checked" : "\(failures.count) files could not be checked",
                                       message: failures.joined(separator: "\n\n"))
                let failedNames = Set(urls.map(\.lastPathComponent)).subtracting(result.files.map(\.name))
                let failed = self.sources.filter { failedNames.contains($0.lastPathComponent) }
                self.sources = self.sources.filter { !failedNames.contains($0.lastPathComponent) }
                failed.forEach(self.release)
            }
        }
        work = finish
        return finish
    }

    func cancel() {
        work?.cancel()
        generation += 1
        isChecking = false
    }

    private enum Outcome: Sendable {
        case done(ProofResult, [String])
        case cancelled
    }

    // MARK: Findings

    var findings: [Finding] { result?.findings ?? [] }

    var visibleFindings: [Finding] {
        switch filter {
        case .all: findings.filter { !dismissed.contains($0.id) }
        case .kind(let kind): findings.filter { $0.kind == kind && !dismissed.contains($0.id) }
        case .dismissed: findings.filter { dismissed.contains($0.id) }
        }
    }

    func openCount(_ kind: CheckKind) -> Int {
        findings.filter { $0.kind == kind && !dismissed.contains($0.id) }.count
    }

    var dismissedCount: Int { findings.filter { dismissed.contains($0.id) }.count }

    var report: QAReport? {
        result.map { QAReport(result: $0, dismissed: dismissed.intersection($0.findings.map(\.id)), date: .now) }
    }

    func file(named name: String) -> BilingualFile? { result?.files.first { $0.name == name } }

    func isDismissed(_ id: Finding.ID) -> Bool { dismissed.contains(id) }

    /// Marks a finding "Not an error", or restores it. Undoable. The selection moves to the next finding
    /// so the translator can keep going with the keyboard.
    func toggleDismissed(_ id: Finding.ID) {
        let visible = visibleFindings
        let nextSelection = visible.firstIndex { $0.id == id }.flatMap { index -> Finding.ID? in
            if index + 1 < visible.count { return visible[index + 1].id }
            return index > 0 ? visible[index - 1].id : nil
        }
        let value = !dismissed.contains(id)
        setDismissed(id, value, actionName: value ? "Mark Not an Error" : "Restore Finding")
        if !visibleFindings.contains(where: { $0.id == id }) { selection = nextSelection }
    }

    private func setDismissed(_ id: Finding.ID, _ value: Bool, actionName: String) {
        var next = dismissed
        if value { next.insert(id) } else { next.remove(id) }
        dismissed = next
        undoManager?.registerUndo(withTarget: self) { session in
            MainActor.assumeIsolated {
                session.setDismissed(id, !value, actionName: actionName)
                session.selection = id
            }
        }
        undoManager?.setActionName(actionName)
    }

    func selectNext() { move(by: 1) }
    func selectPrevious() { move(by: -1) }

    private func move(by step: Int) {
        let visible = visibleFindings
        guard !visible.isEmpty else { selection = nil; return }
        guard let current = selection, let index = visible.firstIndex(where: { $0.id == current }) else {
            selection = (step > 0 ? visible.first : visible.last)?.id
            return
        }
        selection = visible[min(max(index + step, 0), visible.count - 1)].id
    }

    var selectedFinding: Finding? { selection.flatMap { id in findings.first { $0.id == id } } }

    func report(_ error: Error, title: String) {
        let failure = error as? LocalizedError
        problem = Problem(title: title, message: [failure?.errorDescription ?? error.localizedDescription, failure?.recoverySuggestion]
            .compactMap { $0 }.joined(separator: " "))
    }
}
