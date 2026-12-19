import SwiftUI

/// The words shown next to the switch. Kept in one place so the UI, the docs and the tests agree.
/// Translated in `Resources/<locale>.lproj/Localizable.strings` for every locale a Foundry app ships.
public enum TelemetryDisclosure {
    public static var title: String {
        String(localized: "telemetry.title", defaultValue: "Share anonymous usage statistics", bundle: .module)
    }

    public static var summary: String {
        String(
            localized: "telemetry.summary",
            defaultValue: "Sends anonymous usage statistics to our own server: app opens, session length, the app and macOS version, your language and a random install ID. Not linked to you and not used for tracking. Never your files, file names or text. On by default. Turning it off stops sending and erases anything not yet sent.",
            bundle: .module
        )
    }

    public static var detail: String {
        String(
            localized: "telemetry.detail",
            defaultValue: "The server keeps an approximate country taken from the network request, not your IP address.",
            bundle: .module
        )
    }

    /// Shown instead of a working switch when the build has no telemetry configuration.
    public static var unavailable: String {
        String(localized: "telemetry.unavailable", defaultValue: "This build does not send usage statistics.", bundle: .module)
    }

    /// A short name for a Settings tab that holds the switch.
    public static var tabTitle: String {
        String(localized: "telemetry.tab", defaultValue: "Privacy", bundle: .module)
    }
}

/// The on-by-default switch with a plain disclosure. In a build without telemetry configuration it shows the
/// switch off and disabled, with a note that this build sends nothing.
public struct TelemetryConsentToggle: View {
    private let controller: TelemetryController

    public init(controller: TelemetryController) {
        self.controller = controller
    }

    @MainActor
    static func binding(for controller: TelemetryController) -> Binding<Bool> {
        Binding(get: { controller.isEnabled }, set: { controller.setEnabled($0) })
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(TelemetryDisclosure.title, isOn: Self.binding(for: controller))
                .toggleStyle(.switch)
                .disabled(!controller.isAvailable)
            Text(TelemetryDisclosure.summary)
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Text(controller.isAvailable ? TelemetryDisclosure.detail : TelemetryDisclosure.unavailable)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .contain)
    }
}

/// A ready-made Settings pane for an app's `Settings` scene.
public struct TelemetryConsentSettings: View {
    private let controller: TelemetryController

    public init(controller: TelemetryController) {
        self.controller = controller
    }

    public var body: some View {
        Form {
            TelemetryConsentToggle(controller: controller)
        }
        .formStyle(.grouped)
        .frame(width: 460)
        .fixedSize(horizontal: false, vertical: true)
    }
}
