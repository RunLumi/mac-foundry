import AppKit
import Foundation

/// Turns NSApplication notifications into session events. It only listens while telemetry is enabled.
///
/// Activation starts a session, deactivation or termination ends it, and a slow timer reports a UTC
/// date change under a session that stays open. Every call into the client runs in a detached task, so
/// the app's main thread never waits on telemetry. A hard kill can still lose `session_end`; the client
/// recovers it on the next launch.
@MainActor
final class TelemetryLifecycle {
    private let client: TelemetryClient
    private let center: NotificationCenter
    private let heartbeatInterval: TimeInterval
    private var observers: [any NSObjectProtocol] = []
    private var heartbeatTask: Task<Void, Never>?

    init(client: TelemetryClient, center: NotificationCenter = .default, heartbeatInterval: TimeInterval = 60) {
        self.client = client
        self.center = center
        self.heartbeatInterval = heartbeatInterval
    }

    var isRunning: Bool { !observers.isEmpty }

    func start(isApplicationActive: Bool) {
        if observers.isEmpty {
            observe(NSApplication.didBecomeActiveNotification) { $0.didBecomeActive() }
            observe(NSApplication.didResignActiveNotification) { $0.didResignActive() }
            observe(NSApplication.willTerminateNotification) { $0.didResignActive() }
        }
        if isApplicationActive { didBecomeActive() }
    }

    func stop() {
        for token in observers { center.removeObserver(token) }
        observers = []
        heartbeatTask?.cancel()
        heartbeatTask = nil
    }

    private func observe(_ name: Notification.Name, _ handler: @escaping @MainActor (TelemetryLifecycle) -> Void) {
        let token = center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                if let self { handler(self) }
            }
        }
        observers.append(token)
    }

    private func didBecomeActive() {
        let client = client
        Task(priority: .utility) { await client.foreground() }
        guard heartbeatTask == nil else { return }
        let interval = heartbeatInterval
        heartbeatTask = Task(priority: .utility) {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(interval))
                if Task.isCancelled { break }
                await client.heartbeat()
            }
        }
    }

    private func didResignActive() {
        heartbeatTask?.cancel()
        heartbeatTask = nil
        let client = client
        Task(priority: .utility) { await client.background() }
    }
}
