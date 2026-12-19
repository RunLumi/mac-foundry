import Foundation
import Testing
@testable import TelemetryKit

@Suite("Client tracking and queue")
struct ClientTrackingTests {
    private func enabled(
        limits: TelemetryLimits = TelemetryLimits(),
        storage: MemoryStorage = MemoryStorage()
    ) async -> ClientHarness {
        let h = ClientHarness(limits: limits, storage: storage)
        await h.client.setEnabled(true)
        return h
    }

    @Test("an allowlisted event is queued with its clean properties")
    func tracksAllowlisted() async throws {
        let h = await enabled()
        await h.client.foreground()
        await h.client.track("feature_used", properties: ["feature": "export", "duration_ms": 40])
        let event = try #require(await h.client.queuedEvents().last)
        #expect(event.name == "feature_used")
        #expect(event.props == ["feature": "export", "duration_ms": 40])
        #expect(event.sessionID == (await h.client.queuedEvents()[1]).sessionID)
        #expect(event.occurredAt == Int64(h.clock.now.timeIntervalSince1970 * 1000))
    }

    @Test("events and values outside the policy never reach the queue")
    func dropsEverythingElse() async throws {
        let h = await enabled()
        await h.client.track("opened_file", properties: [:])
        await h.client.track("session_start", properties: [:])
        await h.client.track("purchase_completed", properties: [:])
        await h.client.track("feature_used", properties: ["feature": "Board Minutes Q3.pdf", "path": "/Users/me/Documents"])
        let events = await h.client.queuedEvents()
        #expect(events.map(\.name) == ["first_open", "feature_used"])
        #expect(events[1].props.isEmpty)
    }

    @Test("the queue holds at most 500 events, oldest dropped first, and reports the loss")
    func eventCap() async throws {
        let h = await enabled()
        for index in 0..<520 { await h.client.track("export_done", properties: ["duration_ms": .int(index)]) }
        let events = await h.client.queuedEvents()
        #expect(events.count == 500)
        #expect(events.first?.props["duration_ms"] == 20) // 521 queued; first_open and exports 0...19 dropped
        #expect(await h.client.pendingLosses == 21)
        await h.client.flush()
        let sent = try await batches(of: h.transport)
        #expect(sent.count == 1)
        #expect(sent[0].events.count == 25)
        let remaining = await h.client.queuedEvents()
        let loss = try #require(remaining.last { $0.name == "telemetry_queue_loss" })
        #expect(loss.props == ["dropped_count": 22]) // 21, plus one more evicted to make room for the loss event itself
        #expect(await h.client.pendingLosses == 0)
    }

    @Test("the queue is also bounded by serialized size")
    func byteCap() async throws {
        var limits = TelemetryLimits()
        limits.maxQueueBytes = 1500
        let h = await enabled(limits: limits)
        for _ in 0..<30 { await h.client.track("export_done", properties: ["feature": "export", "duration_ms": 1]) }
        let events = await h.client.queuedEvents()
        let encoded = try TelemetryClient.encoder.encode(events)
        #expect(encoded.count <= 1500)
        #expect(events.count < 31)
        #expect(await h.client.pendingLosses == 31 - events.count)
        #expect(events.last?.name == "export_done")
    }

    @Test("events older than the retention window are pruned and never sent")
    func prunesOldEvents() async throws {
        let h = await enabled()
        await h.client.track("export_done", properties: [:])
        h.clock.advance(7 * 86_400)
        await h.client.track("feature_used", properties: [:])
        let events = await h.client.queuedEvents()
        #expect(events.map(\.name) == ["feature_used"])
        #expect(await h.client.pendingLosses == 2)
    }

    @Test("saved state survives a relaunch and is pruned on load")
    func persistedQueueIsPrunedOnLoad() async throws {
        let storage = MemoryStorage()
        let clock = TestClock(), ids = IDSource()
        let first = ClientHarness(storage: storage, clock: clock, ids: ids)
        await first.client.setEnabled(true)
        await first.client.track("export_done", properties: [:])
        clock.advance(8 * 86_400)
        let second = ClientHarness(storage: storage, clock: clock, ids: ids)
        await second.client.setEnabled(true)
        #expect(await second.client.queuedEvents().isEmpty)
    }

    @Test("a storage failure is reported, not thrown, and the in-memory queue still works")
    func storageFailure() async throws {
        let storage = MemoryStorage()
        storage.failSaves(true)
        let h = ClientHarness(storage: storage)
        await h.client.setEnabled(true)
        await h.client.track("export_done", properties: [:])
        #expect(h.issues.all.contains(.storageWriteFailed))
        #expect(await h.client.queuedEvents().count == 2)
    }

    @Test("tracking schedules a delayed, jittered flush and never flushes inline")
    func schedulesFlush() async throws {
        let h = ClientHarness(autoFlush: true)
        await h.client.setEnabled(true)
        #expect(await h.client.scheduledDelay == 3)
        #expect(await h.transport.bodies.isEmpty)
    }

    @Test("with autoFlush on, the timer eventually sends")
    func timerSends() async throws {
        let h = ClientHarness(sleep: { _ in }, autoFlush: true)
        await h.client.setEnabled(true)
        let transport = h.transport
        #expect(await waitUntil { await transport.bodies.count == 1 })
        #expect(await waitUntil { await h.client.queuedEvents().isEmpty })
    }
}
