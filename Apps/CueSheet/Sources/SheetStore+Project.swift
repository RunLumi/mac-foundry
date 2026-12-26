import Foundation

extension SheetStore {
    // MARK: - Derived state

    var hasUnsavedChanges: Bool { sheet != savedSheet }

    /// Save is offered once the sheet has something to save: at least one cue or one credited party.
    var canSave: Bool { !sheet.cues.isEmpty || !sheet.parties.isEmpty }

    /// True when importing markers would discard cues changed since the last save or open.
    /// Credits and header edits survive an import, so they alone never ask.
    var importWouldDiscardEdits: Bool { !sheet.cues.isEmpty && sheet.cues != savedSheet.cues }

    /// The saved file's name without its extension, or "Untitled Cue Sheet" before the first save or open.
    var documentTitle: String {
        guard let projectURL else { return String(localized: "Untitled Cue Sheet") }
        return projectURL.deletingPathExtension().lastPathComponent
    }

    // MARK: - Saving

    func projectData() throws -> Data {
        try CueSheetProjectCoder.encode(
            CueSheetProject(formatVersion: CueSheetProject.currentVersion, sheet: sheet, sourceText: sourceText)
        )
    }

    func reportSaveFailure() {
        errorMessage = String(localized: "CueSheet could not save the project. Choose another location and try again.")
    }

    /// Writes the sheet to the open project's file without asking. A sheet with no unsaved changes is not written again.
    /// Returns `.needsLocation` when the sheet has never been saved or opened, so the caller can ask where to save.
    func saveToExistingProject() -> QuitSaveOutcome {
        guard hasUnsavedChanges else { return .saved }
        guard let url = projectURL else { return .needsLocation }
        do {
            try SheetProjectWriter.write(try projectData(), to: url)
            markSaved(to: url)
            return .saved
        } catch {
            reportSaveFailure()
            return .failed
        }
    }

    // MARK: - Opening

    /// Reads and decodes a project file off the main actor, then replaces the sheet unless the open was cancelled.
    /// On failure the current sheet stays as it was.
    func openProjectFile(at url: URL) async {
        let scoped = url.startAccessingSecurityScopedResource()
        defer {
            if scoped { url.stopAccessingSecurityScopedResource() }
        }
        do {
            let project = try await Task.detached(priority: .userInitiated) { () throws -> CueSheetProject in
                let data = try SheetFileReader.readProjectData(at: url)
                return try CueSheetProjectCoder.decode(data)
            }.value
            guard !Task.isCancelled else { return }
            openProject(project, from: url)
            recentProjects?.note(url)
        } catch let error as CueSheetProjectError {
            forgetIfMissing(url)
            errorMessage = error.localizedDescription
        } catch {
            forgetIfMissing(url)
            errorMessage = String(localized: "CueSheet could not open this project.")
        }
    }

    /// Removes a file from Open Recent when it failed to open because it no longer exists. Other failures keep it listed.
    private func forgetIfMissing(_ url: URL) {
        guard !FileManager.default.fileExists(atPath: url.path) else { return }
        recentProjects?.remove(url)
    }
}
