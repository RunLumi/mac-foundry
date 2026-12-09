#if DEBUG
import Foundation

/// Debug-only end-to-end check of activation without clicking, for a signed sandboxed Debug build.
///
/// `FOUNDRY_DEMO_ACTIVATE=1`: once the scan started by `FOUNDRY_DEMO_INPUT` finishes (or at launch,
/// for a library restored from bookmarks), put every face in a new project, activate it for the
/// session, print each file's outcome and the library's source warnings to stderr, deactivate, quit.
enum DebugActivationCheck {
    @MainActor static func runIfRequested(_ model: LibraryModel) async {
        guard ProcessInfo.processInfo.environment["FOUNDRY_DEMO_ACTIVATE"] == "1" else { return }
        try? await Task.sleep(for: .seconds(1))
        while model.scanning { try? await Task.sleep(for: .milliseconds(200)) }
        report("sources: \(model.library.sources.map(\.path)) warnings: \(model.sourceWarnings)")
        guard !model.faces.isEmpty else { report("RESULT no faces in the library"); exit(1) }
        let project = model.newProject(named: "Activation check")
        model.add(model.faces.map(\.id), to: project.id)
        await model.setActive(project.id, true)
        let results = model.activation[project.id]?.results ?? []
        results.forEach { report("activate \($0)") }
        report("status: \(model.status)")
        let ok = !results.isEmpty && results.allSatisfy(\.outcome.succeeded)
        await model.setActive(project.id, false)
        report("status: \(model.status)")
        model.deleteProject(project.id)
        model.save()
        report(ok ? "RESULT activation ok" : "RESULT activation failed")
        exit(ok ? 0 : 1)
    }

    private static func report(_ line: String) {
        FileHandle.standardError.write(Data(("[activation-check] " + line + "\n").utf8))
    }
}
#endif
