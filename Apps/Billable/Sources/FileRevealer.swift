import AppKit

/// Shows or opens a file the app saved. Injected so tests can record calls instead of opening Finder.
@MainActor protocol FileRevealer {
    func reveal(_ url: URL)
    func open(_ url: URL)
}

/// The production revealer: Finder for "show", the default app for "open".
@MainActor struct WorkspaceRevealer: FileRevealer {
    func reveal(_ url: URL) {
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    func open(_ url: URL) {
        NSWorkspace.shared.open(url)
    }
}
