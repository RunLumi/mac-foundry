import SwiftUI
import SafariServices
import FoundryUI

@main struct QuietWebApp: App {
    var body: some Scene { WindowGroup { QuietDesk().frame(minWidth: 520, minHeight: 480).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "eye.slash", red: 0.255, green: 0.458, blue: 0.66)) }.defaultSize(width: 600, height: 600) }
}
struct QuietDesk: View {
    @State private var enabled: Bool?
    @State private var status = "Check Safari extension status."
    @State private var busy = false
    /// Counts Safari requests so a late answer or the timeout only applies to the request still showing.
    @State private var request = 0
    @State private var identifier = "com.runlumi.quietweb.blocker"
    private var youtube: Bool { identifier == "com.runlumi.quietweb.blocker" }
    var body: some View {
        ScrollView {
        VStack(alignment: .leading, spacing: FoundrySpace.section) {
            WorkspaceTitle("Make room for attention", subtitle: "Two independent Safari rule packs")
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
                    Text(status).font(.callout)
                        .fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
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
        }.foundryWorkspace()
        }.onAppear { check() }
    }
    // Safari calls these completions on a background queue. Without @Sendable, Swift 6 infers main-actor
    // isolation from the view and traps at run time when built with SDKs that do not annotate them (Xcode 16).
    private func check() {
        guard !busy else { return }
        let token = begin()
        SFContentBlockerManager.getStateOfContentBlocker(withIdentifier: identifier) { @Sendable state, error in
            let value = state?.isEnabled
            let message = error.map(SafariStatusMessage.text)
            Task { @MainActor in
                guard request == token else { return }
                enabled = value; busy = false
                status = message ?? "Safari reported the extension state. This does not verify that page selectors match."
            }
        }
    }
    private func reload() {
        guard !busy else { return }
        let token = begin()
        SFContentBlockerManager.reloadContentBlocker(withIdentifier: identifier) { @Sendable error in
            let message = error.map(SafariStatusMessage.text)
            Task { @MainActor in
                guard request == token else { return }
                busy = false
                status = message ?? "Safari accepted the reload request. Refresh the affected page to check the effect."
                if message != nil { enabled = nil }
            }
        }
    }
    /// Marks a Safari request as running and stops waiting if Safari never answers, so the controls never stay disabled.
    private func begin() -> Int {
        busy = true; request += 1
        let token = request
        Task { @MainActor in
            try? await Task.sleep(for: SafariStatusMessage.answerTimeout)
            guard busy, request == token else { return }
            request += 1; busy = false; enabled = nil
            status = SafariStatusMessage.noAnswer
        }
        return token
    }
}

/// Plain-language Safari errors: what happened and what to do next, not "SFErrorDomain error 1".
enum SafariStatusMessage {
    /// How long to wait for Safari before giving the controls back.
    static let answerTimeout: Duration = .seconds(15)
    static let noAnswer = "Safari did not answer in time. Open Safari → Settings → Extensions, check that the rule pack is on, then choose Check status again."
    static func text(_ error: Error) -> String {
        // SFErrorDomain codes: 1 no extension found, 2 no attachment found, 3 loading interrupted.
        let ns = error as NSError
        switch ns.domain == "SFErrorDomain" ? ns.code : 0 {
        case 1:
            return "Safari has not registered this rule pack yet. Open Safari → Settings → Extensions, turn it on, then choose Check status."
        case 2:
            return "Safari could not read this rule pack's rules. Reinstall QuietWeb, then choose Reload rules."
        case 3:
            return "Safari stopped loading the rules before they finished. Choose Reload rules to try again."
        default:
            return "Safari did not report the rule pack's state (\(error.localizedDescription)). Check Safari → Settings → Extensions."
        }
    }
}
