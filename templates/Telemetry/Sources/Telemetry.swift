import SwiftUI
import TelemetryKit

/// Opt-in usage telemetry for __NAME__. Read docs/TELEMETRY.md before changing anything here.
///
/// Nothing is sent until the user turns on "Share usage statistics" in Settings, and a build without
/// Telemetry.local.xcconfig has no endpoint or key, so it sends nothing at all.
///
/// Declare every event this app may send below. Anything not listed is dropped before it is queued.
/// Never name an event or enumerate a value after user content: file names, titles, paths, text and
/// identifiers do not belong here.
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
}

extension View {
    /// Applies the saved consent once the first window appears. Safe to call more than once.
    func startsTelemetry() -> some View {
        onAppear { TelemetryRuntime.controller.start() }
    }
}
