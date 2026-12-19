import SwiftUI

@main struct CueSheetApp: App {
    @State private var store = SheetStore()

    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        Window("CueSheet", id: "main") {
            ContentView(store: store)
        }
        .defaultSize(width: 1180, height: 760)
        .commands { CueSheetCommands() }

        Settings {
            TelemetrySettingsPane()
        }
    }
}
