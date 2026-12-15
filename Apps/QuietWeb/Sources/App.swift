import SwiftUI
import SafariServices
import FoundryUI

@main struct QuietWebApp: App {
    var body: some Scene {
        WindowGroup("QuietWeb for Mac") {
            QuietDesk()
                .frame(minWidth: 520, minHeight: 480)
                .foundryDebugHooks()
                .foundryIdentity(FoundryIdentity(symbol: "eye.slash", red: 0.255, green: 0.458, blue: 0.66))
        }
        .defaultSize(width: 600, height: 600)
        .commands { CommandMenu("Rule Pack") { RulePackMenu() } }
    }
}

struct QuietDesk: View {
    @State private var enabled: Bool?
    @State private var status = String(localized: "Check Safari extension status.")
    @State private var busy = false
    /// Counts Safari requests so a late answer or the timeout only applies to the request still showing.
    @State private var request = 0
    @State private var pack: RulePack = .youtube

    private var report: ExtensionReport { ExtensionReport(isEnabled: enabled) }

    private var commandState: RulePackCommandState {
        RulePackCommandState.make(busy: busy, selected: pack)
    }

    private var actions: RulePackActions {
        RulePackActions(
            state: commandState,
            select: { select($0) },
            check: { check() },
            reload: { reload() })
    }

    private var packBinding: Binding<RulePack> {
        Binding(get: { pack }, set: { select($0) })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: FoundrySpace.section) {
                WorkspaceTitle(String(localized: "Make room for attention"),
                               subtitle: String(localized: "Two independent Safari rule packs"))
                Picker("Rule pack", selection: packBinding) {
                    ForEach(RulePack.allCases) { pack in
                        Text(pack.title).tag(pack)
                    }
                }
                .pickerStyle(.segmented)
                .disabled(!commandState.canChoosePack)
                .accessibilityLabel(String(localized: "Rule pack"))

                GroupBox(String(localized: "Safari extension")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Label {
                            Text(report.title).font(.headline)
                        } icon: {
                            Image(systemName: report.systemImage)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(String(format: String(localized: "Safari extension status: %@"), report.title))

                        Text(pack.instructions)
                            .fixedSize(horizontal: false, vertical: true)

                        HStack {
                            Button("Check status") { check() }
                                .disabled(!commandState.canCheck)
                            Button("Reload rules") { reload() }
                                .disabled(!commandState.canReload)
                            if busy { ProgressView().controlSize(.small) }
                        }

                        Text(verbatim: status)
                            .font(.callout)
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                            .accessibilityLabel(String(format: String(localized: "Status message: %@"), status))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("What the built-in rules target").font(.headline)
                    ForEach(pack.targets) { target in
                        Label(target.title, systemImage: target.systemImage)
                    }
                }

                ProductNotice(String(localized: "Experimental selectors may stop matching after a site update. Search and video playback are not intentionally blocked. No browsing history is collected. Safari controls actual enforcement."))
            }
            .foundryWorkspace()
        }
        .focusedSceneValue(\.rulePackActions, actions)
        .onAppear { check() }
    }

    private func select(_ next: RulePack) {
        guard commandState.canSelect(next) else { return }
        pack = next
        enabled = nil
        check()
    }

    // Safari calls these completions on a background queue. Without @Sendable, Swift 6 infers main-actor
    // isolation from the view and traps at run time when built with SDKs that do not annotate them (Xcode 16).
    private func check() {
        guard commandState.canCheck else { return }
        let token = begin()
        let identifier = pack.identifier
        SFContentBlockerManager.getStateOfContentBlocker(withIdentifier: identifier) { @Sendable state, error in
            let value = state?.isEnabled
            let message = error.map(SafariStatusMessage.text)
            Task { @MainActor in
                guard request == token else { return }
                enabled = value
                busy = false
                status = message ?? String(localized: "Safari reported the extension state. This does not verify that page selectors match.")
            }
        }
    }

    private func reload() {
        guard commandState.canReload else { return }
        let token = begin()
        let identifier = pack.identifier
        SFContentBlockerManager.reloadContentBlocker(withIdentifier: identifier) { @Sendable error in
            let message = error.map(SafariStatusMessage.text)
            Task { @MainActor in
                guard request == token else { return }
                busy = false
                status = message ?? String(localized: "Safari accepted the reload request. Refresh the affected page to check the effect.")
                if message != nil { enabled = nil }
            }
        }
    }

    /// Marks a Safari request as running and stops waiting if Safari never answers, so the controls never stay disabled.
    private func begin() -> Int {
        busy = true
        request += 1
        let token = request
        Task { @MainActor in
            try? await Task.sleep(for: SafariStatusMessage.answerTimeout)
            guard busy, request == token else { return }
            request += 1
            busy = false
            enabled = nil
            status = SafariStatusMessage.noAnswer
        }
        return token
    }
}

/// Plain-language Safari errors: what happened and what to do next, not "SFErrorDomain error 1".
enum SafariStatusMessage {
    /// How long to wait for Safari before giving the controls back.
    static let answerTimeout: Duration = .seconds(15)
    static var noAnswer: String {
        String(localized: "Safari did not answer in time. Open Safari → Settings → Extensions, check that the rule pack is on, then choose Check status again.")
    }

    static func text(_ error: Error) -> String {
        // SFErrorDomain codes: 1 no extension found, 2 no attachment found, 3 loading interrupted.
        let ns = error as NSError
        switch ns.domain == "SFErrorDomain" ? ns.code : 0 {
        case 1:
            return String(localized: "Safari has not registered this rule pack yet. Open Safari → Settings → Extensions, turn it on, then choose Check status.")
        case 2:
            return String(localized: "Safari could not read this rule pack's rules. Reinstall QuietWeb, then choose Reload rules.")
        case 3:
            return String(localized: "Safari stopped loading the rules before they finished. Choose Reload rules to try again.")
        default:
            return String(
                format: String(localized: "Safari did not report the rule pack's state (%@). Check Safari → Settings → Extensions."),
                error.localizedDescription)
        }
    }
}
