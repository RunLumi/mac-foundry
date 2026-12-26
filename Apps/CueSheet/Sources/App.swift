import SwiftUI

@main struct CueSheetApp: App {
    @State private var store = SheetStore(recentProjects: RecentProjectsStore())
    @NSApplicationDelegateAdaptor(CueSheetAppDelegate.self) private var appDelegate

    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        Window("CueSheet", id: "main") {
            ContentView(store: store)
                .onAppear { appDelegate.store = store }
        }
        .defaultSize(width: 1180, height: 760)
        .commands { CueSheetCommands() }

        Settings {
            TelemetrySettingsPane()
        }
    }
}
