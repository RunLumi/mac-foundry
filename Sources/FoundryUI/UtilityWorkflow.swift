import SwiftUI
import AppKit
import Observation
import UniformTypeIdentifiers
import FoundryCore

/// Shared behavior, not a shared product shell. A cancelled job cannot publish a stale result.
@MainActor @Observable public final class UtilityJob<Value: Sendable> {
    public private(set) var result: Value?
    public private(set) var busy = false
    public private(set) var status = ""
    public var error: String?
    private var task: Task<Void, Never>?
    public init() {}
    public func run(_ phase: String, publishesExternalChanges: Bool = false, operation: @escaping @Sendable () async throws -> Value) {
        guard !busy else { return }
        result = nil; error = nil; status = phase; busy = true
        task = Task {
            let worker = Task.detached(priority: .userInitiated) { try await operation() }
            defer { busy = false; task = nil }
            do {
                let value = try await withTaskCancellationHandler {
                    try await worker.value
                } onCancel: { worker.cancel() }
                if !publishesExternalChanges { try Task.checkCancellation() }
                result = value
                status = Task.isCancelled && publishesExternalChanges
                    ? "Cancellation requested; some or all changes completed. Review the result."
                    : "Finished. Review the result."
            } catch {
                if Task.isCancelled || error is CancellationError {
                    status = publishesExternalChanges
                        ? "Cancelled. Check the destination or affected windows for completed changes."
                        : "Cancelled. No result published."
                }
                else { self.error = error.localizedDescription; status = "Could not complete this job." }
            }
        }
    }
    public func cancel() { task?.cancel(); if busy { status = "Cancellation requested…" } }
    public func reset() { guard !busy else { return }; result = nil; error = nil; status = "" }
    /// True while running, or while a finished, cancelled or failed status is still on screen.
    public var hasActivity: Bool { busy || !status.isEmpty || error != nil }
}

public struct UtilityJobStatus<Value: Sendable>: View {
    public let job: UtilityJob<Value>
    public init(_ job: UtilityJob<Value>) { self.job = job }
    /// Takes no space while the job is idle, so an unused status line never leaves a gap in the layout.
    public var body: some View {
        if job.hasActivity {
            VStack(alignment: .leading, spacing: FoundrySpace.related) {
                HStack(spacing: FoundrySpace.related) {
                    if job.busy {
                        ProgressView().controlSize(.small)
                    } else if job.error == nil {
                        Image(systemName: "checkmark.circle").foregroundStyle(.foundrySecondary)
                            .accessibilityHidden(true)
                    }
                    Text(job.status).font(.callout).foregroundStyle(.foundrySecondary)
                    Spacer(minLength: FoundrySpace.related)
                    if job.busy { Button("Cancel") { job.cancel() }.keyboardShortcut(".", modifiers: .command) }
                }
                if let message = job.error {
                    // Status colour on the symbol only; the words stay primary (DESIGN.md §5).
                    Label {
                        Text(message).foregroundStyle(.primary).textSelection(.enabled)
                    } icon: {
                        Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                    }
                }
            }
            .padding(.top, FoundrySpace.tight)
            .accessibilityElement(children: .contain)
        }
    }
}
/// A minimal pasteboard seam for safe, testable plain-text replacement.
@MainActor public protocol PasteboardTextWriting: AnyObject {
    var changeCount: Int { get }
    var plainText: String? { get }
    func prepareForStringWrite() -> Int
    @discardableResult func setPlainText(_ text: String) -> Bool
}

@MainActor public enum PasteboardTextCopy {
    /// Replaces plain text. On a failed write, restore prior plain text only when
    /// this operation still owns the pasteboard; never overwrite a concurrent owner.
    @discardableResult
    public static func replaceText(_ text: String, on pasteboard: any PasteboardTextWriting) -> Bool {
        let previousText = pasteboard.plainText
        let preparedChangeCount = pasteboard.prepareForStringWrite()
        guard pasteboard.setPlainText(text) else {
            if pasteboard.changeCount == preparedChangeCount, let previousText {
                _ = pasteboard.setPlainText(previousText)
            }
            return false
        }
        return pasteboard.plainText == text
    }
}

@MainActor final class SystemPasteboardTextWriter: PasteboardTextWriting {
    private let board: NSPasteboard
    init(board: NSPasteboard) { self.board = board }
    var changeCount: Int { board.changeCount }
    var plainText: String? { board.string(forType: .string) }
    func prepareForStringWrite() -> Int { board.declareTypes([.string], owner: nil) }
    func setPlainText(_ text: String) -> Bool { board.setString(text, forType: .string) }
}

@MainActor public enum UtilityPicker {
    public static func files(_ types: [UTType] = [], multiple: Bool = false) -> [URL] {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = false; panel.canChooseFiles = true
        panel.allowsMultipleSelection = multiple; panel.allowedContentTypes = types
        return panel.runModal() == .OK ? panel.urls : []
    }
    public static func folder() -> URL? {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false; panel.canChooseDirectories = true
        return panel.runModal() == .OK ? panel.url : nil
    }
    public static func destination(_ filename: String, type: UTType) -> URL? {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = filename; panel.allowedContentTypes = [type]; panel.canCreateDirectories = true
        return panel.runModal() == .OK ? panel.url : nil
    }
    public static func reveal(_ url: URL) { NSWorkspace.shared.activateFileViewerSelecting([url]) }
    @discardableResult public static func copy(_ text: String) -> Bool {
        copy(text, to: SystemPasteboardTextWriter(board: .general))
    }

    @discardableResult public static func copy(_ text: String, to pasteboard: any PasteboardTextWriting) -> Bool {
        PasteboardTextCopy.replaceText(text, on: pasteboard)
    }
}
