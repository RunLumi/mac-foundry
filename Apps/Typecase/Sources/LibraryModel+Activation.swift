import FoundryCore
import Foundation
import FoundryFonts

/// What Typecase last asked CoreText to do for a project, and what CoreText answered per file.
struct ProjectActivation: Equatable {
    var requested: Bool
    var results: [FileActivationResult]
    /// Files left registered because another active project still uses them.
    var keptForOtherProjects: [String]
}

extension LibraryModel {
    /// Activates for the login session (other apps can use the fonts until deactivation or logout).
    func setActive(_ projectID: UUID, _ on: Bool) async {
        guard let project = project(projectID) else { return }
        let files = project.fileURLs(in: faces)
        guard !files.isEmpty else {
            status = "\(project.name) has no fonts to activate."
            return
        }
        if on {
            let results = await activator.activate(files)
            activation[projectID] = ProjectActivation(requested: true, results: results, keptForOtherProjects: [])
            if results.contains(where: \.outcome.succeeded) { activeProjects.insert(projectID) }
            status = summary(results, verb: "activated", project: project)
        } else {
            let shared = filesUsedByOtherActiveProjects(than: projectID)
            let release = files.filter { !shared.contains($0.path) }
            let kept = files.filter { shared.contains($0.path) }.map(\.lastPathComponent)
            let results = await activator.deactivate(release)
            activation[projectID] = ProjectActivation(requested: false, results: results, keptForOtherProjects: kept)
            // Stay "active" if CoreText refused to unregister a file, so it can be retried and the project
            // cannot be deleted while its fonts are still registered.
            if results.allSatisfy(\.outcome.succeeded) { activeProjects.remove(projectID) }
            status = summary(results, verb: "deactivated", project: project)
                + (kept.isEmpty ? "" : " \(kept.count == 1 ? "1 file stays" : "\(kept.count) files stay") active for other projects.")
        }
        verify(project)
    }

    private func filesUsedByOtherActiveProjects(than projectID: UUID) -> Set<String> {
        Set(library.projects
            .filter { $0.id != projectID && activeProjects.contains($0.id) }
            .flatMap { $0.fileURLs(in: faces).map(\.path) })
    }

    private func summary(_ results: [FileActivationResult], verb: String, project: FontProject) -> String {
        let ok = results.filter(\.outcome.succeeded).count
        let failed = results.count - ok
        return "\(project.name): \(ok) of \(counted(results.count, "file")) \(verb)" + (failed > 0 ? ", \(failed) failed." : ".")
    }

    /// Asks CoreText which file answers to each face's PostScript name right now.
    func verify(_ project: FontProject) {
        let wanted = Set(project.faceIDs)
        for face in faces where wanted.contains(face.id) {
            resolutions[face.id] = FontResolution.check(face)
        }
    }

    func verify(_ face: FontFace) {
        resolutions[face.id] = FontResolution.check(face)
    }

    /// Session registrations outlive the app. On launch, a project counts as active only when
    /// CoreText resolves at least one of its faces to the project's own file.
    func detectActiveProjects() {
        for project in library.projects {
            verify(project)
            let resolvesHere = project.faceIDs.contains { resolutions[$0] == .thisFile }
            if resolvesHere { activeProjects.insert(project.id) }
        }
    }
}

extension ActivationOutcome {
    var text: String {
        switch self {
        case .done: "Done"
        case .alreadyInState(let message): "No change: \(message)"
        case .failed(let code, let message): "Failed (\(code)): \(message)"
        case .unattributed(let message): "Unconfirmed: \(message)"
        }
    }
    var symbol: String {
        switch self {
        case .done: "checkmark.circle"
        case .alreadyInState: "equal.circle"
        case .failed: "xmark.octagon"
        case .unattributed: "questionmark.circle"
        }
    }
}

extension FaceResolution {
    var text: String {
        switch self {
        case .thisFile: "Active: apps get this file"
        case .otherFile(let path): "Another copy answers to this name: \(path)"
        case .unavailable: "Not active"
        }
    }
    var symbol: String {
        switch self {
        case .thisFile: "checkmark.circle.fill"
        case .otherFile: "exclamationmark.triangle"
        case .unavailable: "circle.dashed"
        }
    }
}
