import Foundation

/// Plain-language result of asking Safari to open an extension's settings pane.
enum SafariSettingsOpener {
    static func message(for error: Error?, extensionName: String) -> String {
        if error == nil {
            return String(localized: "Safari opened its settings. Turn the rule pack on, then return here.")
        }
        return String(
            format: String(localized: "Safari could not open the settings for %@. Open Safari → Settings → Extensions and turn it on there."),
            extensionName)
    }
}
