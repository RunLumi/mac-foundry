import SwiftUI
import FoundryUI

@main struct QuietWebApp: App {
    var body: some Scene { WindowGroup { QuietDesk().frame(minWidth: 500, minHeight: 420).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "eye.slash", red: 0.255, green: 0.458, blue: 0.66)) }.defaultSize(width: 580, height: 470) }
}
struct QuietDesk: View {
    @State private var model = ExtensionStatusModel()
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            WorkspaceTitle("Make room for attention", subtitle: "Safari rule packs")
            Text("Enable either or both independent rule packs in Safari → Settings → Extensions.").foregroundStyle(.secondary)
            Picker("Rule pack", selection: $model.identifier) {
                Text("YouTube").tag("com.runlumi.quietweb.blocker")
                Text("Social shortcuts").tag("com.runlumi.quietweb.socialblocker")
            }.pickerStyle(.segmented).disabled(model.busy).onChange(of: model.identifier) { _, _ in model.packChanged() }
            GroupBox("Safari extension") {
                VStack(alignment: .leading, spacing: 10) {
                    Label(model.enabled == true ? "Enabled in Safari" : model.enabled == false ? "Not enabled" : "Status unknown",
                          systemImage: model.enabled == true ? "checkmark.circle" : "info.circle")
                        .font(.headline)
                    Text("Open Safari → Settings → Extensions, then enable QuietWeb Blocker or QuietWeb Social Focus. Return here to check its state.").fixedSize(horizontal: false, vertical: true)
                    HStack {
                        Button("Check status") { model.check() }.disabled(model.busy)
                        Button("Reload rules") { model.reload() }.disabled(model.busy)
                        if model.busy { ProgressView().controlSize(.small) }
                    }
                    Text(model.status).font(.callout).foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity, alignment: .leading).padding(8)
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("What the built-in rules target").font(.headline)
                ForEach(model.targets, id: \.title) { target in
                    Label(target.title, systemImage: target.symbol)
                }
            }
            ProductNotice("Experimental selectors may stop matching after a site update. Search and video playback are not intentionally blocked. No browsing history is collected. Safari controls actual enforcement.")
            Spacer()
        }.foundryWorkspace().onAppear { model.check() }
    }
}
