import AppKit
import Foundation
import Observation
import FoundryCore
import FoundryDocuments
import FoundryUI

/// State and rules of the experimental visual masking lab. The export is image-only and unverified:
/// it can only be requested after every page was viewed and the reviewer confirmed the masks.
@MainActor @Observable final class MaskLabModel {
    var pageCount = 0
    var index = 0
    var image: NSImage?
    var masks: [Int: [MaskRegion]] = [:]
    var exporting = false
    var output: ExportDocument?
    var busy = false
    var reviewed = false
    var error: String?
    var visited: Set<Int> = []
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private let engine = RasterMaskEngine()

    var currentMasks: [MaskRegion] { masks[index] ?? [] }
    var canGoBack: Bool { !(busy || index <= 0) }
    var canGoForward: Bool { !(busy || index + 1 >= pageCount) }
    var pageLabel: String {
        pageCount == 0 ? String(localized: "No document") : String(localized: "Page \(index + 1) of \(pageCount)")
    }
    var maskSummary: String {
        String(localized: "\(LocalizedCount.masks(currentMasks.count)) on page • \(visited.count)/\(pageCount) pages viewed")
    }
    var canEditMasks: Bool { !(busy || currentMasks.isEmpty) }
    var canConfirmReview: Bool { !(busy || pageCount == 0 || visited.count != pageCount) }
    var canExport: Bool { !(busy || !reviewed || visited.count != pageCount || masks.values.allSatisfy(\.isEmpty)) }

    /// Clamps a drag between two points to the displayed image bounds.
    static func clipped(_ a: CGPoint, _ b: CGPoint, _ w: CGFloat, _ h: CGFloat) -> CGRect {
        let x0 = max(0, min(w, min(a.x, b.x))), x1 = max(0, min(w, max(a.x, b.x)))
        let y0 = max(0, min(h, min(a.y, b.y))), y1 = max(0, min(h, max(a.y, b.y)))
        return CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0)
    }

    /// Turns a finished drag into a normalized mask. Tiny or invalid drags are ignored.
    func addMask(from start: CGPoint, to end: CGPoint, width: CGFloat, height: CGFloat) {
        guard !busy, width > 0, height > 0 else { return }
        let rect = Self.clipped(start, end, width, height)
        guard rect.width >= 3, rect.height >= 3 else { return }
        let region = MaskRegion(x: rect.minX / width, y: rect.minY / height, width: rect.width / width, height: rect.height / height)
        guard region.valid else { return }
        masks[index, default: []].append(region); reviewed = false
    }

    /// Live rectangle while dragging; nil while a job runs.
    func dragPreview(from start: CGPoint, to end: CGPoint, width: CGFloat, height: CGFloat) -> CGRect? {
        busy ? nil : Self.clipped(start, end, width, height)
    }

    var errorShown: Bool {
        get { error != nil }
        set { if !newValue { error = nil } }
    }

    func importFinished(_ result: Result<URL, Error>) {
        do { load(try result.get()) } catch { self.error = error.localizedDescription }
    }

    /// Save panel outcome: the output is dropped either way; a failed save is reported.
    func exportFinished(_ result: Result<URL, Error>) {
        if case .failure(let failure) = result { error = failure.localizedDescription }
        output = nil
    }

    func undoLastMask() {
        if var current = masks[index], !current.isEmpty { current.removeLast(); masks[index] = current; reviewed = false }
    }

    func clearPageMasks() { masks[index] = []; reviewed = false }

    func cancel() { task?.cancel() }

    func load(_ url: URL) {
        guard !busy else { return }
        image = nil; pageCount = 0; masks = [:]; visited = []; index = 0; reviewed = false; busy = true
        task = Task {
            defer { busy = false }
            do {
                let count = try await engine.open(url)
                let data = try await engine.preview(page: 0)
                try Task.checkCancellation()
                guard let preview = NSImage(data: data) else { throw ReportError.cannotCreate }
                image = preview; pageCount = count; visited.insert(0)
            } catch is CancellationError {} catch { self.error = error.localizedDescription }
        }
    }

    func show(_ next: Int) {
        guard !busy, (0..<pageCount).contains(next) else { return }
        busy = true
        task = Task {
            defer { busy = false }
            do {
                let data = try await engine.preview(page: next)
                try Task.checkCancellation()
                guard let preview = NSImage(data: data) else { throw ReportError.cannotCreate }
                index = next; image = preview; visited.insert(next)
            } catch is CancellationError {} catch { self.error = error.localizedDescription }
        }
    }

    func export() {
        busy = true
        let selected = masks
        task = Task {
            defer { busy = false }
            do {
                let data = try await engine.export(masks: selected)
                try Task.checkCancellation()
                output = ExportDocument(data: data); exporting = true
            } catch is CancellationError {} catch { self.error = error.localizedDescription }
        }
    }
}
