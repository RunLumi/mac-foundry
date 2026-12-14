import SwiftUI

/// The words shown next to the toggle. Kept in one place so the UI, the docs and the tests agree.
public enum TelemetryDisclosure {
    public static let title = "Share usage statistics"
    public static let summary = "Sends the app version, macOS version, language, a random install ID and which features you use, so the developer can see what to improve. Never your files, file names or text. Off unless you turn it on. Turning it off erases anything not yet sent."
    public static let detail = "The service keeps an approximate country taken from the network request, not your IP address."
}

/// An opt-in switch with a plain disclosure. Renders nothing when the build has no telemetry configuration.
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
        if controller.isAvailable {
            VStack(alignment: .leading, spacing: 6) {
                Toggle(TelemetryDisclosure.title, isOn: Self.binding(for: controller))
                    .toggleStyle(.switch)
                Text(TelemetryDisclosure.summary)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(TelemetryDisclosure.detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .contain)
        }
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
