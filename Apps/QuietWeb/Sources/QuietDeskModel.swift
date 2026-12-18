import Foundation
import Observation
import SafariServices

/// The three Safari calls QuietWeb makes. Safari calls the completions on a background queue.
protocol SafariClient: Sendable {
    func state(of identifier: String, completion: @escaping @Sendable (Bool?, Error?) -> Void)
    func reload(_ identifier: String, completion: @escaping @Sendable (Error?) -> Void)
    func openSettings(for identifier: String, completion: @escaping @Sendable (Error?) -> Void)
}

/// The real Safari. Its completions are nonisolated @Sendable closures: if they were inferred as main-actor
/// isolated, Swift 6 would trap at run time when Safari calls them on its own queue.
struct SystemSafariClient: SafariClient {
    func state(of identifier: String, completion: @escaping @Sendable (Bool?, Error?) -> Void) {
        SFContentBlockerManager.getStateOfContentBlocker(withIdentifier: identifier) { state, error in
            completion(state?.isEnabled, error)
        }
    }

    func reload(_ identifier: String, completion: @escaping @Sendable (Error?) -> Void) {
        SFContentBlockerManager.reloadContentBlocker(withIdentifier: identifier, completionHandler: completion)
    }

    func openSettings(for identifier: String, completion: @escaping @Sendable (Error?) -> Void) {
        SFSafariApplication.showPreferencesForExtension(withIdentifier: identifier, completionHandler: completion)
    }
}

/// The rule-pack console's state: the selected pack, Safari's answers and the one request that is showing.
@MainActor @Observable final class QuietDeskModel {
    private(set) var enabled: Bool?
    private(set) var status = String(localized: "Check Safari extension status.")
    private(set) var busy = false
    private(set) var pack: RulePack = .youtube
    /// Last Safari-reported state of both packs, shown beside the picker.
    private(set) var board = PackStatusBoard()
    /// Counts Safari requests so a late answer or the timeout only applies to the request still showing.
    private var request = 0

    @ObservationIgnored private let safari: any SafariClient
    @ObservationIgnored private let timeout: Duration
    @ObservationIgnored private let now: @Sendable () -> Date

    init(safari: any SafariClient = SystemSafariClient(),
         timeout: Duration = SafariStatusMessage.answerTimeout,
         now: @escaping @Sendable () -> Date = { Date() }) {
        self.safari = safari
        self.timeout = timeout
        self.now = now
    }

    var report: ExtensionReport { ExtensionReport(isEnabled: enabled) }

    var commandState: RulePackCommandState {
        RulePackCommandState.make(busy: busy, selected: pack)
    }

    /// Checks the selected pack and quietly asks about the others for the summary.
    func refreshAll() {
        check()
        for other in RulePack.allCases where other != pack {
            peek(other)
        }
    }

    /// Called when the window becomes active again, typically after turning a pack on in Safari.
    func returnedToApp() {
        guard RecheckPolicy.shouldRecheck(busy: busy, lastChecked: board.lastChecked(pack), now: now()) else { return }
        refreshAll()
    }

    func select(_ next: RulePack) {
        guard commandState.canSelect(next) else { return }
        pack = next
        enabled = nil
        check()
    }

    func check() {
        guard commandState.canCheck else { return }
        let token = begin()
        let asked = now()
        let checked = pack
        safari.state(of: checked.identifier) { [weak self] value, error in
            let message = error.map(SafariStatusMessage.text)
            Task { @MainActor in
                guard let self else { return }
                self.board = self.board.updating(checked, with: ExtensionReport(isEnabled: value), at: asked)
                guard self.finish(token, status: message ?? String(localized: "Safari reported the extension state. This does not verify that page selectors match.")) else { return }
                self.enabled = value
            }
        }
    }

    /// Asks Safari for another pack's state for the summary only. It leaves the controls, status and request alone.
    func peek(_ other: RulePack) {
        let asked = now()
        safari.state(of: other.identifier) { [weak self] value, _ in
            Task { @MainActor in
                guard let self else { return }
                self.board = self.board.updating(other, with: ExtensionReport(isEnabled: value), at: asked)
            }
        }
    }

    func reload() {
        guard commandState.canReload else { return }
        let token = begin()
        safari.reload(pack.identifier) { [weak self] error in
            let message = error.map(SafariStatusMessage.text)
            Task { @MainActor in
                guard let self,
                      self.finish(token, status: message ?? String(localized: "Safari accepted the reload request. Refresh the affected page to check the effect.")),
                      message != nil
                else { return }
                self.enabled = nil
            }
        }
    }

    func openSettings() {
        guard commandState.canCheck else { return }
        let token = begin()
        let name = pack.extensionName
        safari.openSettings(for: pack.identifier) { [weak self] error in
            let message = SafariSettingsOpener.message(for: error, extensionName: name)
            Task { @MainActor in
                _ = self?.finish(token, status: message)
            }
        }
    }

    /// Shows an answer only if it belongs to the request still showing. Returns whether it was shown.
    private func finish(_ token: Int, status message: String) -> Bool {
        guard request == token else { return false }
        busy = false
        status = message
        return true
    }

    /// Marks a Safari request as running and stops waiting if Safari never answers, so the controls never stay disabled.
    private func begin() -> Int {
        busy = true
        request += 1
        let token = request
        let wait = timeout
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: wait)
            guard let self, self.busy, self.request == token else { return }
            self.request += 1
            self.busy = false
            self.enabled = nil
            self.status = SafariStatusMessage.noAnswer
        }
        return token
    }
}
