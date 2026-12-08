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
            // Draw windows as active (coloured traffic lights, accent selection), as a user sees them.
            NSApp.activate(ignoringOtherApps: true)
            NSApp.windows.first { $0.isVisible && $0.canBecomeKey }?.makeKeyAndOrderFront(nil)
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
        let name = window.title.isEmpty ? "window-\(window.windowNumber)" : window.title
        let safe = name.replacingOccurrences(of: "/", with: "-").replacingOccurrences(of: ":", with: "-")
        let rep: NSBitmapImageRep
        if let image = windowServerImage(window) {
            rep = NSBitmapImageRep(cgImage: image)
        } else {
            guard let view = window.contentView,
                  let cached = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
            view.cacheDisplay(in: view.bounds, to: cached)
            rep = cached
        }
        try? rep.representation(using: .png, properties: [:])?.write(to: folder.appendingPathComponent(safe + ".png"))
    }

    /// The window exactly as the window server composited it (sidebars, PDF pages, shadow), at
    /// backing resolution. An app may capture its own windows without Screen Recording permission.
    /// The API is unavailable to Swift in the current SDK, so it is looked up at run time; nil if gone.
    @MainActor private static func windowServerImage(_ window: NSWindow) -> CGImage? {
        typealias Capture = @convention(c) (CGRect, UInt32, UInt32, UInt32) -> Unmanaged<CGImage>?
        guard let handle = dlopen("/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics", RTLD_NOW),
              let symbol = dlsym(handle, "CGWindowListCreateImage") else { return nil }
        let capture = unsafeBitCast(symbol, to: Capture.self)
        let includingWindow: UInt32 = 1 << 3, bestResolution: UInt32 = 1 << 3
        return capture(.null, includingWindow, UInt32(window.windowNumber), bestResolution)?.takeRetainedValue()
    }
}
#endif
