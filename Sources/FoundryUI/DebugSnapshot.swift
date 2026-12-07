#if DEBUG
import AppKit

/// Debug-only visual evidence without Screen Recording permission: the app draws its own windows.
///
/// - `FOUNDRY_SNAPSHOT_DIR=<dir>`: after a delay, write `<window title>.png` for each visible window, then quit.
/// - `FOUNDRY_APPEARANCE=dark|light`: force the appearance.
/// - `FOUNDRY_WINDOW_SIZE=<width>x<height>`: resize windows before the snapshot.
///
/// `cacheDisplay` draws the view hierarchy, so system materials and the title bar may differ from
/// what is on screen. Treat the result as layout evidence, not a pixel-exact screenshot.
public enum DebugSnapshot {
    @MainActor public static func scheduleIfRequested(after delay: Duration = .seconds(3)) {
        let env = ProcessInfo.processInfo.environment
        if let appearance = env["FOUNDRY_APPEARANCE"] {
            NSApp.appearance = NSAppearance(named: appearance == "dark" ? .darkAqua : .aqua)
        }
        guard let dir = env["FOUNDRY_SNAPSHOT_DIR"] else { return }
        Task { @MainActor in
            resize(env["FOUNDRY_WINDOW_SIZE"])
            try? await Task.sleep(for: delay)
            let folder = URL(fileURLWithPath: dir, isDirectory: true)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            for window in NSApp.windows where window.isVisible { write(window, to: folder) }
            // terminate(nil) is refused while a sheet is open; a snapshot run must always end.
            exit(0)
        }
    }

    @MainActor private static func resize(_ spec: String?) {
        let parts = spec?.split(separator: "x").compactMap { Double($0) } ?? []
        guard parts.count == 2 else { return }
        for window in NSApp.windows where window.isVisible {
            window.setContentSize(NSSize(width: parts[0], height: parts[1]))
        }
    }

    @MainActor private static func write(_ window: NSWindow, to folder: URL) {
        guard let view = window.contentView,
              let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
        view.cacheDisplay(in: view.bounds, to: rep)
        let name = window.title.isEmpty ? "window-\(window.windowNumber)" : window.title
        let safe = name.replacingOccurrences(of: "/", with: "-").replacingOccurrences(of: ":", with: "-")
        try? rep.representation(using: .png, properties: [:])?.write(to: folder.appendingPathComponent(safe + ".png"))
    }
}
#endif
