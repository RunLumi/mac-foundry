import SwiftUI
import FoundryUI

@main struct ClipFlowApp: App {
    @StateObject private var history = ClipHistory()

    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        WindowGroup("ClipFlow", id: "history") {
            ClipDesk(history: history)
                .frame(minWidth: 640, minHeight: 420).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "paperclip", red: 0.197, green: 0.483, blue: 0.5))
        }
        .defaultSize(width: 820, height: 550)
        .commands { ClipCommands(history: history) }

        MenuBarExtra {
            ClipMenuBarView(history: history)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "clipboard")
                if history.isCapturing {
                    Image(systemName: "record.circle.fill")
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("ClipFlow clipboard history")
            .accessibilityValue(history.isCapturing ? String(localized: "Capture on") : String(localized: "Capture off"))
        }
        .menuBarExtraStyle(.window)

        Settings {
            TelemetrySettingsPane()
        }
    }
}
