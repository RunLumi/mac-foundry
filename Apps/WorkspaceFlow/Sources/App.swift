import SwiftUI
import AppKit
import ApplicationServices
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

private struct TargetApp: Sendable, Codable {
    let pid: pid_t
    let bundle: String
    let name: String
}
private struct WindowFrame: Identifiable, Sendable, Codable {
    var id: String { String(app.pid) + ":" + app.bundle + ":" + title }
    let app: TargetApp
    let title: String
    let position: CGPoint
    let size: CGSize
}
enum WorkspaceFrameVisibility {
    static func intersectsAnyVisibleDisplay(_ frame: CGRect, displayFrames: [CGRect]) -> Bool {
        guard isUsable(frame) else { return false }
        return displayFrames.contains { isUsable($0) && frame.intersects($0) }
    }

    private static func isUsable(_ rect: CGRect) -> Bool {
        rect.origin.x.isFinite && rect.origin.y.isFinite &&
        rect.width.isFinite && rect.height.isFinite && rect.width > 0 && rect.height > 0 &&
        rect.minX.isFinite && rect.minY.isFinite && rect.maxX.isFinite && rect.maxY.isFinite
    }
}
private struct LayoutSnapshot: Sendable, Codable {
    var schema = 1
    let windows: [WindowFrame]
    let scope: String
    let displays: [String]
    func validate() throws {
        guard schema == 1, windows.count <= 60, displays.count <= 16, scope.count <= 512,
              displays.allSatisfy({ $0.count <= 512 }),
              Set(windows.map(\.id)).count == windows.count,
              windows.allSatisfy({ window in
                  !window.title.isEmpty && window.title.count <= 2048 && !window.app.bundle.isEmpty &&
                  window.app.bundle.count <= 256 && window.app.name.count <= 256 &&
                  window.position.x.isFinite && window.position.y.isFinite &&
                  abs(window.position.x) < 100_000 && abs(window.position.y) < 100_000 &&
                  window.size.width.isFinite && window.size.height.isFinite &&
                  window.size.width > 0 && window.size.height > 0 &&
                  window.size.width < 100_000 && window.size.height < 100_000
              }) else { throw UtilityError.invalid("Unsupported or malformed layout snapshot.") }
    }
}
private struct RestoreReport: Identifiable, Sendable {
    let id = UUID()
    let label: String
    let outcome: String
}
private enum WindowAccess {
    static func attribute(_ element: AXUIElement, _ key: String) -> CFTypeRef? {
        var value: CFTypeRef?
        return AXUIElementCopyAttributeValue(element, key as CFString, &value) == .success ? value : nil
    }
    static func list(_ app: TargetApp) -> [AXUIElement] {
        let element = AXUIElementCreateApplication(app.pid)
        AXUIElementSetMessagingTimeout(element, 0.3)
        return attribute(element, kAXWindowsAttribute) as? [AXUIElement] ?? []
    }
    static func title(_ window: AXUIElement) -> String? {
        guard let title = attribute(window, kAXTitleAttribute) as? String, !title.isEmpty else { return nil }
        return title
    }
    static func frame(_ window: AXUIElement) -> (CGPoint, CGSize)? {
        guard let p = attribute(window, kAXPositionAttribute), CFGetTypeID(p) == AXValueGetTypeID(),
              let s = attribute(window, kAXSizeAttribute), CFGetTypeID(s) == AXValueGetTypeID() else { return nil }
        var position = CGPoint.zero, size = CGSize.zero
        guard AXValueGetValue(p as! AXValue, .cgPoint, &position),
              AXValueGetValue(s as! AXValue, .cgSize, &size),
              position.x.isFinite, position.y.isFinite, size.width.isFinite, size.height.isFinite,
              size.width > 0, size.height > 0 else { return nil }
        return (position, size)
    }
    static func eligible(_ window: AXUIElement) -> Bool {
        (attribute(window, kAXMinimizedAttribute) as? Bool) == false &&
        (attribute(window, "AXFullScreen") as? Bool) != true &&
        (attribute(window, kAXSubroleAttribute) as? String) == (kAXStandardWindowSubrole as String)
    }
    static func capture(apps: [TargetApp], displays: [String]) throws -> LayoutSnapshot {
        guard AXIsProcessTrusted() else { throw UtilityError.invalid("Accessibility permission is not granted.") }
        var frames: [WindowFrame] = []
        let limited = Array(apps.prefix(20))
        for app in limited {
            try Task.checkCancellation()
            let all = list(app)
            let titles = all.compactMap { title($0) }
            for window in all.prefix(60) {
                try Task.checkCancellation()
                guard frames.count < 60 else { break }
                guard eligible(window), let name = title(window),
                      titles.filter({ $0 == name }).count == 1,
                      let (p, s) = frame(window) else { continue }
                frames.append(WindowFrame(app: app, title: name, position: p, size: s))
            }
            if frames.count >= 60 { break }
        }
        return LayoutSnapshot(windows: frames, scope: "Eligible windows only · up to 20 of \(apps.count) apps, 60 windows. Unavailable or ambiguous windows are omitted.", displays: displays)
    }
    static func restore(_ snapshot: LayoutSnapshot, running: [TargetApp], allowRestart: Bool,
                        visibleDisplayFrames: [CGRect]) throws -> [RestoreReport] {
        try snapshot.validate()
        // Preflight every imported rectangle before asking Accessibility to inspect or move windows.
        let visibleFrames = snapshot.windows.map { saved in
            WorkspaceFrameVisibility.intersectsAnyVisibleDisplay(
                CGRect(origin: saved.position, size: saved.size), displayFrames: visibleDisplayFrames)
        }
        guard AXIsProcessTrusted() else { throw UtilityError.invalid("Accessibility permission was revoked.") }
        var reports: [RestoreReport] = []
        for (saved, intersectsDisplay) in zip(snapshot.windows, visibleFrames) {
            let label = "\(saved.app.name) — \(saved.title)"
            guard intersectsDisplay else {
                reports.append(RestoreReport(label: label, outcome: "Skipped: saved frame is outside every visible display"))
                continue
            }
            if Task.isCancelled { reports.append(RestoreReport(label: label, outcome: "Skipped: cancellation requested")); continue }
            let candidates = running.filter { $0.bundle == saved.app.bundle && (allowRestart || $0.pid == saved.app.pid) }
            guard candidates.count == 1, let target = candidates.first else {
                reports.append(RestoreReport(label: label, outcome: "Skipped: app not running or multiple matching processes")); continue
            }
            let matches = list(target).filter { title($0) == saved.title }
            guard matches.count == 1, let window = matches.first, eligible(window) else {
                reports.append(RestoreReport(label: label, outcome: "Skipped: window unavailable or ambiguous")); continue
            }
            var p = saved.position, s = saved.size
            guard let point = AXValueCreate(.cgPoint, &p), let size = AXValueCreate(.cgSize, &s) else {
                reports.append(RestoreReport(label: label, outcome: "Skipped: invalid geometry")); continue
            }
            var canMove = DarwinBoolean(false), canResize = DarwinBoolean(false)
            guard AXUIElementIsAttributeSettable(window, kAXPositionAttribute as CFString, &canMove) == .success, canMove.boolValue,
                  AXUIElementIsAttributeSettable(window, kAXSizeAttribute as CFString, &canResize) == .success, canResize.boolValue else {
                reports.append(RestoreReport(label: label, outcome: "Skipped: app does not allow move and resize")); continue
            }
            let resized = AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, size)
            let moved = AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, point)
            let observed = frame(window)
            let exact = observed.map { abs($0.0.x - p.x) <= 2 && abs($0.0.y - p.y) <= 2 &&
                abs($0.1.width - s.width) <= 2 && abs($0.1.height - s.height) <= 2 } ?? false
            let result = resized == .success && moved == .success && exact
                ? "Restored within 2 points at readback" : "Partial or unverified: app may have constrained geometry"
            reports.append(RestoreReport(label: label, outcome: result))
        }
        return reports
    }
}
@main struct WorkspaceFlowApp: App {
    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        WindowGroup("WorkspaceFlow") {
            LayoutDesk()
                .frame(minWidth: 720, minHeight: 500)
                .foundryDebugHooks()
                .foundryIdentity(FoundryIdentity(symbol: "macwindow.on.rectangle", red: 0.299, green: 0.457, blue: 0.63))
        }
        .defaultSize(width: 940, height: 630)
        .commands { LayoutCommands() }
        Settings {
            TelemetrySettingsPane()
        }
    }
}
struct LayoutDesk: View {
    @State private var capture = UtilityJob<LayoutSnapshot>()
    @State private var restore = UtilityJob<[RestoreReport]>()
    @State private var permission = AXIsProcessTrusted()
    @State private var confirmation = false
    @State private var imported: LayoutSnapshot?
    private var current: LayoutSnapshot? { imported ?? capture.result }
    private var running: [TargetApp] {
        NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular && $0.processIdentifier != ProcessInfo.processInfo.processIdentifier }
            .compactMap { app in
                guard let bundle = app.bundleIdentifier else { return nil }
                return TargetApp(pid: app.processIdentifier, bundle: bundle, name: app.localizedName ?? bundle)
            }
    }
    private var displays: [String] {
        NSScreen.screens.map { NSStringFromRect($0.frame) + "|" + NSStringFromRect($0.visibleFrame) }.sorted()
    }
    private var commandState: LayoutCommandState {
        let busy = capture.busy || restore.busy
        return LayoutCommandState.make(
            permission: permission,
            hasSnapshot: current?.windows.isEmpty == false,
            busy: busy,
            hasImported: imported != nil)
    }
    private var actions: LayoutActions {
        LayoutActions(
            state: commandState,
            checkPermission: { permission = AXIsProcessTrusted() },
            requestAccessibility: { requestAccessibility() },
            capture: { captureWindows() },
            restore: { confirmation = true },
            openLayout: { openLayout() },
            saveLayout: { saveLayout() },
            clear: { clearLayout() })
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                WorkspaceTitle(String(localized: "Workspace snapshot"))
                Spacer()
                Button("Check permission") { actions.checkPermission() }
                    .disabled(!commandState.canCheckPermission)
                if !permission {
                    Button("Request Accessibility") { actions.requestAccessibility() }
                        .disabled(!commandState.canRequestAccessibility)
                }
                Button("Capture windows", systemImage: "rectangle.on.rectangle") { actions.capture() }
                    .disabled(!commandState.canCapture)
                Button("Restore snapshot") { actions.restore() }.buttonStyle(.borderedProminent)
                    .disabled(!commandState.canRestore)
            }
            ProductNotice(String(localized: "Direct-distribution preview. Accessibility required. Window titles can be sensitive: exported JSON includes titles, app identifiers and geometry. Import never moves windows until explicitly restored."))
            HStack {
                Button("Open layout…", systemImage: "folder") { actions.openLayout() }
                    .disabled(!commandState.canOpen)
                Button("Save layout…", systemImage: "square.and.arrow.up") { actions.saveLayout() }
                    .disabled(!commandState.canSave)
                Button("Clear") { actions.clear() }.disabled(!commandState.canClear)
                Spacer()
                if imported != nil { Text("Imported layout").foregroundStyle(.foundrySecondary) }
            }
            if let snapshot = current {
                Text(snapshot.scope).foregroundStyle(.foundrySecondary)
                Table(snapshot.windows) {
                    TableColumn("Application") { w in Text(w.app.name) }
                    TableColumn("Window") { w in Text(w.title).lineLimit(1) }
                    TableColumn("Position") { w in Text("\(Int(w.position.x)), \(Int(w.position.y))").monospacedDigit() }
                    TableColumn("Size") { w in Text("\(Int(w.size.width)) × \(Int(w.size.height))").monospacedDigit() }
                }
            } else { WorkspaceEmptyState(String(localized: "Capture a layout"), systemImage: "rectangle.3.group", detail: String(localized: "After granting Accessibility permission, capture eligible windows on your current displays.")) }
            if let reports = restore.result {
                Text("Restore outcomes").font(.headline)
                List(reports) { report in
                    VStack(alignment: .leading) { Text(report.label); Text(report.outcome).font(.caption).foregroundStyle(.foundrySecondary) }
                }.frame(minHeight: 100, maxHeight: 170)
            }
            UtilityJobStatus(capture)
            UtilityJobStatus(restore)
        }
        .foundryWorkspace()
        .focusedSceneValue(\.layoutActions, actions)
        .confirmationDialog(String(localized: "Move and resize eligible windows?"), isPresented: $confirmation) {
            Button("Restore matching windows") {
                guard let snapshot = current else { return }
                let screens = NSScreen.screens
                let currentDisplays = screens.map { NSStringFromRect($0.frame) + "|" + NSStringFromRect($0.visibleFrame) }.sorted()
                guard snapshot.displays == currentDisplays else {
                    restore.error = String(localized: "Display arrangement changed. Capture a new snapshot."); return
                }
                let apps = running, restart = imported != nil
                let visibleFrames = screens.map(\.visibleFrame)
                restore.run(String(localized: "Restoring eligible windows…"), publishesExternalChanges: true) {
                    try WindowAccess.restore(snapshot, running: apps, allowRestart: restart,
                                             visibleDisplayFrames: visibleFrames)
                }
            }
        } message: {
            Text(String(localized: "Only uniquely matching windows on the same display arrangement are moved. An imported layout can match a restarted app by bundle ID and title. Cancellation can leave some windows moved."))
        }
        .onDisappear { capture.cancel(); restore.cancel() }
    }

    private func requestAccessibility() {
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
        permission = AXIsProcessTrusted()
    }

    private func captureWindows() {
        let apps = running, screens = displays
        restore.reset()
        imported = nil
        capture.run(String(localized: "Reading accessible window frames…")) {
            try WindowAccess.capture(apps: apps, displays: screens)
        }
    }

    private func openLayout() {
        guard let url = UtilityPicker.files([.json]).first else { return }
        do {
            let bytes = try BatchFiles.readBounded(url, maximum: 512 * 1024)
            let snapshot = try JSONDecoder().decode(LayoutSnapshot.self, from: bytes)
            try snapshot.validate()
            imported = snapshot
            capture.reset()
            restore.reset()
        } catch { capture.error = error.localizedDescription }
    }

    private func saveLayout() {
        guard let snapshot = current, let url = UtilityPicker.destination("WorkspaceFlow.json", type: .json) else { return }
        do {
            try snapshot.validate()
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            try LocalFiles.exportNew(try encoder.encode(snapshot), to: url)
        } catch { capture.error = error.localizedDescription }
    }

    private func clearLayout() {
        imported = nil
        capture.reset()
        restore.reset()
    }
}
