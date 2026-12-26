import Foundation
import Observation
import FoundryCore
import FoundryFonts

/// The single source of truth for the library window. Font files and licence documents stay where
/// the user keeps them; only references and metadata are saved to Application Support.
@MainActor @Observable final class LibraryModel {
    var library = FontLibrary()
    private(set) var index = FontSearchIndex(faces: [])
    var scanProgress: JobProgress?
    private(set) var scanning = false
    var status = ""
    var error: String?
    var sourceWarnings: [String] = []
    /// Last per-file CoreText results for each project, plus notes about files kept active.
    var activation: [UUID: ProjectActivation] = [:]
    var activeProjects: Set<UUID> = []
    var resolutions: [String: FaceResolution] = [:]
    var importRequested = false
    var newProjectRequested = false
    /// Mirrors the fonts selected in the current view so the Library menu can act on them.
    var selectedFaceIDs: Set<String> = []

    @ObservationIgnored private var scanTask: Task<Void, Never>?
    @ObservationIgnored private var accessed: [URL] = []
    @ObservationIgnored var activator = FontActivator(scope: .session)
    @ObservationIgnored private let bookmarks: any BookmarkCoding = SecurityScopedBookmarks()
    @ObservationIgnored private let storeURL: URL?
    /// Set when the saved library could not be read; saving is then refused so it is never overwritten.
    private(set) var storeProblem: String?

    init() {
        var support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
        #if DEBUG
        // Demo/snapshot runs use a throwaway store instead of the real library.
        if let dir = ProcessInfo.processInfo.environment["FOUNDRY_STORE_DIR"] { support = URL(fileURLWithPath: dir) }
        #endif
        storeURL = support?.appendingPathComponent("Typecase", isDirectory: true).appendingPathComponent("library.json")
        load()
    }

    var faces: [FontFace] { library.faces }

    func face(_ id: String) -> FontFace? { library.faces.first { $0.id == id } }

    // MARK: Persistence

    private func load() {
        guard let storeURL else { error = "Application Support is unavailable; the library cannot be saved."; return }
        do { library = try LibraryStore.load(from: storeURL) } catch {
            storeProblem = error.localizedDescription
            self.error = "Could not open the saved library: \(error.localizedDescription) "
                + "Typecase will not save changes this session, so the file on disk stays as it is."
            return
        }
        var sources: [LibrarySource] = []
        for resolution in SourceAccess.resolve(library.sources, using: bookmarks) {
            sources.append(resolution.source)
            if let url = resolution.url, url.startAccessingSecurityScopedResource() { accessed.append(url) }
            if case .unavailable(let message) = resolution.state { sourceWarnings.append(message) }
        }
        library.sources = sources
        index = FontSearchIndex(faces: library.faces)
        detectActiveProjects()
    }

    func save() {
        guard let storeURL, storeProblem == nil else { return }
        do { try LibraryStore.save(library, to: storeURL) } catch {
            self.error = "Could not save the library: \(error.localizedDescription)"
        }
    }

    func stopAccess() {
        accessed.forEach { $0.stopAccessingSecurityScopedResource() }
        accessed = []
    }

    // MARK: Sources and scanning

    func addSources(_ urls: [URL]) {
        var roots: [URL] = []
        for url in urls {
            if url.startAccessingSecurityScopedResource() { accessed.append(url) }
            roots.append(url)
            guard !library.sources.contains(where: { $0.path == url.path }) else { continue }
            do {
                library.sources.append(LibrarySource(path: url.path, bookmark: try bookmarks.makeBookmark(for: url)))
            } catch {
                sourceWarnings.append("Typecase cannot keep access to \(url.lastPathComponent) after quitting: \(error.localizedDescription)")
            }
        }
        save()
        scan(roots)
    }

    func rescanAll() {
        let roots = SourceAccess.resolve(library.sources, using: bookmarks).compactMap(\.url)
        scan(roots)
    }

    func scan(_ roots: [URL]) {
        guard !scanning, !roots.isEmpty else { return }
        scanning = true
        scanProgress = JobProgress(completed: 0, total: 0)
        status = "Scanning locally…"
        let scanner = FontScanner()
        scanTask = Task { [weak self] in
            let report = await scanner.scan(roots) { progress in
                Task { @MainActor in self?.scanProgress = progress }
            }
            self?.finishScan(report, roots: roots)
        }
    }

    func cancelScan() {
        scanTask?.cancel()
        if scanning { status = "Cancelling… files already scanned will be kept." }
    }

    private func finishScan(_ report: ScanReport, roots: [URL]) {
        library = library.merging(report, roots: roots)
        index = FontSearchIndex(faces: library.faces)
        status = report.summary
        scanning = false
        scanProgress = nil
        scanTask = nil
        save()
    }

    func removeSource(_ source: LibrarySource) {
        let prefix = source.path.hasSuffix("/") ? source.path : source.path + "/"
        library.sources.removeAll { $0.id == source.id }
        library.faces.removeAll { $0.filePath == source.path || $0.filePath.hasPrefix(prefix) }
        library.issues.removeAll { $0.filePath == source.path || $0.filePath.hasPrefix(prefix) }
        index = FontSearchIndex(faces: library.faces)
        status = "Removed \(source.path) from the library. The font files were not touched."
        save()
    }

    // MARK: Projects

    @discardableResult
    func newProject(named name: String = "Untitled project") -> FontProject {
        let project = FontProject(name: name)
        library.projects.append(project)
        save()
        return project
    }

    func project(_ id: UUID) -> FontProject? { library.projects.first { $0.id == id } }

    func update(_ project: FontProject) {
        guard let position = library.projects.firstIndex(where: { $0.id == project.id }) else { return }
        library.projects[position] = project
        save()
    }

    func add(_ faceIDs: [String], to projectID: UUID) {
        guard let project = project(projectID) else { return }
        let known = Set(library.faces.map(\.id))
        let valid = faceIDs.filter(known.contains)
        let requested = Set(valid)
        let existing = Set(project.faceIDs)
        let newCount = requested.subtracting(existing).count
        let alreadyCount = requested.intersection(existing).count
        update(project.adding(valid))
        status = TypecaseText.addStatus(added: newCount, alreadyThere: alreadyCount, project: project.name)
    }

    func deleteProject(_ id: UUID) {
        guard !activeProjects.contains(id) else {
            error = "Deactivate this project before deleting it, so its fonts are not left registered."
            return
        }
        library.projects.removeAll { $0.id == id }
        activation[id] = nil
        save()
    }

    // MARK: Licences

    func upsert(_ licence: LicenceRecord) {
        if let position = library.licences.firstIndex(where: { $0.id == licence.id }) {
            library.licences[position] = licence
        } else {
            library.licences.append(licence)
        }
        save()
    }

    func deleteLicence(_ id: UUID) {
        library.licences.removeAll { $0.id == id }
        save()
    }

    func coverage(for project: FontProject) -> CoverageResult {
        CoverageCheck.evaluate(project: project, faces: library.faces, licences: library.licences)
    }
}
