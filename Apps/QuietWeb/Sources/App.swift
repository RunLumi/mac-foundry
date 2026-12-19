import SwiftUI
import FoundryUI

@main struct QuietWebApp: App {
    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        WindowGroup("QuietWeb for Mac") {
            QuietDesk()
                .frame(minWidth: 520, minHeight: 480)
                .foundryDebugHooks()
                .foundryIdentity(FoundryIdentity(symbol: "eye.slash", red: 0.255, green: 0.458, blue: 0.66))
        }
        .defaultSize(width: 600, height: 600)
        .commands { CommandMenu("Rule Pack") { RulePackMenu() } }
        Settings {
            TelemetrySettingsPane()
        }
    }
}

struct QuietDesk: View {
    @State private var model = QuietDeskModel()
    @Environment(\.scenePhase) private var scenePhase

    private var actions: RulePackActions {
        let model = model
        return RulePackActions(
            state: model.commandState,
            select: { model.select($0) },
            check: { model.check() },
            reload: { model.reload() },
            openSettings: { model.openSettings() })
    }

    private var packBinding: Binding<RulePack> {
        let model = model
        return Binding(get: { model.pack }, set: { model.select($0) })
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
                .disabled(!model.commandState.canChoosePack)
                .accessibilityLabel(String(localized: "Rule pack"))

                VStack(alignment: .leading, spacing: 2) {
                    Text("Packs in Safari")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    ForEach(RulePack.allCases) { entry in
                        Label {
                            Text(verbatim: model.board.accessibilityLine(for: entry))
                        } icon: {
                            Image(systemName: model.board.report(for: entry).systemImage)
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(model.board.accessibilityLine(for: entry))
                    }
                }

                GroupBox(String(localized: "Safari extension")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Label {
                            Text(model.report.title).font(.headline)
                        } icon: {
                            Image(systemName: model.report.systemImage)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(String(format: String(localized: "Safari extension status: %@"), model.report.title))

                        Text(model.pack.instructions)
                            .fixedSize(horizontal: false, vertical: true)

                        HStack {
                            Button { model.openSettings() } label: {
                                Label("Open in Safari Settings", systemImage: "safari")
                            }
                            .disabled(!model.commandState.canCheck)
                            Button("Check status") { model.check() }
                                .disabled(!model.commandState.canCheck)
                            Button("Reload rules") { model.reload() }
                                .disabled(!model.commandState.canReload)
                            if model.busy { ProgressView().controlSize(.small) }
                        }

                        Text(verbatim: model.status)
                            .font(.callout)
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                            .accessibilityLabel(String(format: String(localized: "Status message: %@"), model.status))

                        if let line = PackStatusBoard.checkedLine(model.board.lastChecked(model.pack)) {
                            Text(verbatim: line)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("What the built-in rules target").font(.headline)
                    ForEach(model.pack.targets) { target in
                        Label(target.title, systemImage: target.systemImage)
                    }
                }

                ProductNotice(String(localized: "Experimental selectors may stop matching after a site update. Search and video playback are not intentionally blocked. No browsing history is collected. Safari controls actual enforcement."))
            }
            .foundryWorkspace()
        }
        .focusedSceneValue(\.rulePackActions, actions)
        .onAppear { model.refreshAll() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { model.returnedToApp() }
        }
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
