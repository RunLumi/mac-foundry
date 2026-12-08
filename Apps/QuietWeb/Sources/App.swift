import SwiftUI
import SafariServices
import FoundryUI

@main struct QuietWebApp: App {
    var body: some Scene { WindowGroup { QuietDesk().frame(minWidth: 500, minHeight: 420).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "eye.slash", red: 0.255, green: 0.458, blue: 0.66)) }.defaultSize(width: 580, height: 470) }
}
struct QuietDesk: View {
    @State private var enabled: Bool?
    @State private var status = "Check Safari extension status."
    @State private var busy = false
    @State private var identifier = "com.runlumi.quietweb.blocker"
    private var youtube: Bool { identifier == "com.runlumi.quietweb.blocker" }
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            WorkspaceTitle("Make room for attention", subtitle: "Safari rule packs")
            Text("Enable either or both independent rule packs in Safari → Settings → Extensions.").foregroundStyle(.secondary)
            Picker("Rule pack", selection: $identifier) {
                Text("YouTube").tag("com.runlumi.quietweb.blocker")
                Text("Social shortcuts").tag("com.runlumi.quietweb.socialblocker")
            }.pickerStyle(.segmented).disabled(busy).onChange(of: identifier) { _, _ in enabled = nil; check() }
            GroupBox("Safari extension") {
                VStack(alignment: .leading, spacing: 10) {
                    Label(enabled == true ? "Enabled in Safari" : enabled == false ? "Not enabled" : "Status unknown",
                          systemImage: enabled == true ? "checkmark.circle" : "info.circle")
                        .font(.headline)
                    Text("Open Safari → Settings → Extensions, then enable QuietWeb Blocker or QuietWeb Social Focus. Return here to check its state.").fixedSize(horizontal: false, vertical: true)
                    HStack {
                        Button("Check status") { check() }.disabled(busy)
                        Button("Reload rules") { reload() }.disabled(busy)
                        if busy { ProgressView().controlSize(.small) }
                    }
                    Text(status).font(.callout).foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity, alignment: .leading).padding(8)
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("What the built-in rules target").font(.headline)
                if youtube {
                    Label("Home recommendations", systemImage: "rectangle.grid.2x2")
                    Label("Shorts shelves and navigation link", systemImage: "rectangle.portrait")
                    Label("Related-video panel", systemImage: "list.bullet")
                } else {
                    Label("Instagram Reels and Explore shortcuts", systemImage: "photo")
                    Label("X Explore and selected trends", systemImage: "bubble.left")
                    Label("Reddit Popular and All links", systemImage: "list.bullet")
                }
            }
            ProductNotice("Experimental selectors may stop matching after a site update. Search and video playback are not intentionally blocked. No browsing history is collected. Safari controls actual enforcement.")
            Spacer()
        }.foundryWorkspace().onAppear { check() }
    }
    private func check() {
        guard !busy else { return }; busy = true
        SFContentBlockerManager.getStateOfContentBlocker(withIdentifier: identifier) { state, error in
            let value = state?.isEnabled
            let message = error?.localizedDescription
            Task { @MainActor in
                enabled = value; busy = false
                status = message ?? "Safari reported the extension state. This does not verify that page selectors match."
            }
        }
    }
    private func reload() {
        guard !busy else { return }; busy = true
        SFContentBlockerManager.reloadContentBlocker(withIdentifier: identifier) { error in
            let message = error?.localizedDescription
            Task { @MainActor in
                busy = false
                status = message ?? "Safari accepted the reload request. Refresh the affected page to check the effect."
                if message != nil { enabled = nil }
            }
        }
    }
}
