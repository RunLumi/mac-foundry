import SwiftUI
import TelemetryKit

/// First-party usage telemetry for PrintPreflight. Read docs/TELEMETRY.md before changing anything here.
///
/// On by default in a build that carries an endpoint and key (owner decision 2026-12-19,
/// strategy/decisions/0004). The user turns it off in Settings > "Share anonymous usage statistics".
/// A build without Telemetry.local.xcconfig has no endpoint or key, so it stores and sends nothing.
///
/// Lifecycle events (first open, session start and end, active day) are always allowed. Declare any other
/// event below; anything not listed is dropped before it is queued. Never name an event or enumerate a
/// value after user content: file names, titles, paths, text and identifiers do not belong here.
@MainActor
enum TelemetryRuntime {
    static let policy = TelemetryPolicy(
        events: [
            // "export_done",
        ],
        // A string property is sent only if its exact value is listed for that key, for example
        // ["feature": ["pdf_export", "csv_import"]].
        stringValues: [:]
    )

    static let controller = TelemetryController.live(policy: policy)

    /// Call once from the App's `init()`. Applies the saved choice; safe to call more than once.
    static func start() {
        controller.start()
    }
}

/// The Settings pane with the "Share anonymous usage statistics" switch.
struct TelemetrySettingsPane: View {
    var body: some View {
        TelemetryConsentSettings(controller: TelemetryRuntime.controller)
    }
}
