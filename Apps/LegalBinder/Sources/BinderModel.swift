import AppKit
import Foundation
import FoundryCore
import Observation
import FoundryDocuments
import FoundryUI

/// One source PDF in the case, in binder order. Holds the picker/drop access grant until removed.
struct Exhibit: Identifiable, Equatable {
    let id = UUID()
    let url: URL
    let granted: Bool
    var scan: ExhibitScan?
    var name: String { url.deletingPathExtension().lastPathComponent }

    /// Navigator subtitle: scan state, page count and Bates span once a range is planned.
    func detail(range: ExhibitRange?, prefix: String) -> String {
        guard let scan else { return String(localized: "Not scanned") }
        let pages = LocalizedCount.pages(scan.pages)
        guard let range else { return pages }
        return "\(pages) · \(range.batesRange(prefix: prefix))"
    }
    static func == (a: Exhibit, b: Exhibit) -> Bool { a.id == b.id && a.scan?.id == b.scan?.id }
}

/// A page-linked review item. A regex hit is not a determination; no hit is not assurance.
struct Finding: Identifiable, Equatable {
    /// `rawValue` is a stable identifier used in ids and tests; `title` is what people read.
    enum Kind: String {
        case possibleIdentifier = "Possible identifier", noText = "No text layer"

        var title: String {
            switch self {
            case .possibleIdentifier: return String(localized: "Possible identifier")
            case .noText: return String(localized: "No text layer")
            }
        }
    }
    let exhibitID: UUID
    let page: Int
    let kind: Kind
    var id: String { "\(exhibitID)-\(page)-\(kind.rawValue)" }
}

@MainActor @Observable final class BinderModel {
    var exhibits: [Exhibit] = []
    var selection: UUID?
    var focusedPage = 0
    var prefix = "EX-"
    var start = 1
    var options = BinderOptions()
    var reviewed: Set<String> = []
    var acknowledged = false
    var busy = false
    var error: String?
    var output: ExportDocument?
    var exporting = false
    /// Read-back status of the last saved binder. Cleared when the inputs change, since it no longer describes the binder.
    var lastExport: ExportRecord?
    /// The window's undo manager, set by the view. Reorders and removes register here.
    @ObservationIgnored weak var undoManager: UndoManager?
    private var work: Task<Void, Never>?
    private var inputGeneration: UInt64 = 0
    private let engine = ExhibitEngine()
    /// Removed exhibits whose access grant is held so undo can restore them. Bounded; oldest released first.
    private var retiredGrants: [Exhibit] = []
    private let retiredGrantLimit = 50

    var scanned: Bool { !exhibits.isEmpty && exhibits.allSatisfy { $0.scan != nil } }
    var totalPages: Int { exhibits.reduce(0) { $0 + ($1.scan?.pages ?? 0) } }
    var selected: Exhibit? { exhibits.first { $0.id == selection } }

    var ranges: [ExhibitRange] {
        guard scanned else { return [] }
        return ExhibitRange.plan(names: exhibits.map(\.name), pageCounts: exhibits.map { $0.scan?.pages ?? 0 },
                                 start: start, style: options.labelStyle)
    }

    var findings: [Finding] {
        exhibits.flatMap { exhibit -> [Finding] in
            guard let scan = exhibit.scan else { return [] }
            return scan.possibleSensitivePages.map { Finding(exhibitID: exhibit.id, page: $0, kind: .possibleIdentifier) }
                + scan.noTextPages.map { Finding(exhibitID: exhibit.id, page: $0, kind: .noText) }
        }
    }
    var openFindings: Int { findings.filter { !reviewed.contains($0.id) }.count }
    var prefixValid: Bool { prefix.range(of: #"^[A-Za-z0-9_-]{1,24}$"#, options: .regularExpression) != nil }
    var canBuild: Bool { scanned && openFindings == 0 && acknowledged && prefixValid && (1...999_499).contains(start) && !busy }

    /// Review ledger header. A missing flag is never presented as assurance.
    var ledgerStatus: String {
        if exhibits.isEmpty { return String(localized: "Add exhibits to begin.") }
        if !scanned { return String(localized: "Not scanned. Scan text (⌘R) to list possible identifiers and text-less pages.") }
        if findings.isEmpty { return String(localized: "No flags found. That is not assurance: review every page yourself.") }
        return String(localized: "\(openFindings) of \(LocalizedCount.items(findings.count)) still to review · ⌘] next")
    }

    /// First to last planned Bates number, or nil before a scan.
    var batesSpan: String? {
        guard scanned, let first = ranges.first, let last = ranges.last else { return nil }
        return BatesNumber.format(prefix: prefix, number: first.firstNumber) + " – "
            + BatesNumber.format(prefix: prefix, number: last.lastNumber)
    }

    /// Export plan summary: exhibit/page totals and the Bates span, or a prompt to scan first.
    var planSummary: String {
        guard let span = batesSpan else { return String(localized: "Scan to plan Bates numbers.") }
        let totals = String(localized: "\(LocalizedCount.exhibits(exhibits.count)) · \(LocalizedCount.pages(totalPages))")
        return totals + "\n" + span
    }

    /// Bates number of the page on screen, or nil unless the binder is scanned and the selected exhibit is planned.
    var currentBates: String? {
        guard scanned, let index = exhibits.firstIndex(where: { $0.id == selection }),
              let number = BatesLookup.number(exhibitIndex: index, page: focusedPage, in: ranges) else { return nil }
        return BatesNumber.format(prefix: prefix, number: number)
    }

    /// Go to Bates Number (⌘L). Selects the exhibit and page that hold the number and returns nil, or returns the
    /// message to show when the input cannot be used.
    func goToBates(_ text: String) -> String? {
        guard let span = batesSpan else { return String(localized: "Scan first to plan Bates numbers.") }
        let typed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let number = BatesLookup.parse(typed, prefix: prefix) else {
            return String(localized: "Enter a Bates number such as \(BatesNumber.format(prefix: prefix, number: start)).")
        }
        guard let location = BatesLookup.locate(number, in: ranges) else {
            return String(localized: "\(typed) is outside this binder (\(span)).")
        }
        // Selection first: focusedPage is then set for the exhibit the canvas is about to show.
        selection = exhibits[location.exhibitIndex].id
        focusedPage = location.page
        return nil
    }

    /// Findings in one exhibit that are not yet reviewed. The navigator shows this on each row.
    func openFindings(for exhibitID: UUID) -> Int {
        findings.filter { $0.exhibitID == exhibitID && !reviewed.contains($0.id) }.count
    }

    /// Whether the error alert is showing; dismissing it clears the message.
    var errorShown: Bool {
        get { error != nil }
        set { if !newValue { error = nil } }
    }

    /// File picker outcome: add the chosen PDFs or surface the failure.
    func importFinished(_ result: Result<[URL], Error>) {
        do { add(try result.get()) } catch { self.error = error.localizedDescription }
    }

    /// Save panel outcome. A saved file is read back and compared with the built bytes; a failed save is reported.
    /// The built output is discarded either way.
    func exportFinished(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            if let built = output?.data {
                // The save panel URL may be security scoped; access is held only for the read.
                let granted = url.startAccessingSecurityScopedResource()
                defer { if granted { url.stopAccessingSecurityScopedResource() } }
                lastExport = ExportReadBack.check(saved: url, built: built)
            }
        case .failure(let failure):
            error = failure.localizedDescription
        }
        invalidateOutput()
    }

    /// Shows the last saved binder in Finder.
    func revealLastExport() {
        guard let url = lastExport?.url else { return }
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    /// Drag-and-drop of PDFs onto the navigator; refused while a job runs.
    func drop(_ urls: [URL]) -> Bool {
        guard !busy else { return false }
        add(urls); return true
    }

    func add(_ urls: [URL]) {
        guard !busy else { return }
        let known = Set(exhibits.map(\.url.standardizedFileURL))
        let fresh = urls.filter { $0.pathExtension.lowercased() == "pdf" && !known.contains($0.standardizedFileURL) }
        guard !fresh.isEmpty else { return }
        exhibits += fresh.map { Exhibit(url: $0, granted: $0.startAccessingSecurityScopedResource()) }
        if selection == nil { selection = exhibits.first?.id }
        // Undo entries hold exhibits that a new file would not be in; dropping them keeps undo from losing files.
        undoManager?.removeAllActions(withTarget: self)
        releaseRetiredGrants()
        invalidate()
    }

    func remove(_ ids: Set<UUID>) {
        guard !busy, exhibits.contains(where: { ids.contains($0.id) }) else { return }
        let before = exhibits
        let count = exhibits.filter { ids.contains($0.id) }.count
        replaceExhibits(exhibits.filter { !ids.contains($0.id) })
        if let selection, ids.contains(selection) { self.selection = exhibits.first?.id }
        invalidate()
        registerRestore(before, actionName: count > 1 ? String(localized: "Remove Exhibits") : String(localized: "Remove Exhibit"))
    }

    func move(from source: IndexSet, to destination: Int) {
        guard !busy else { return }
        let before = exhibits
        exhibits.move(fromOffsets: source, toOffset: destination)
        inputGeneration &+= 1
        invalidateOutput()
        recordOrder(before, actionName: String(localized: "Move Exhibit"))
    }

    func moveSelected(by offset: Int) {
        guard !busy else { return }
        guard let index = exhibits.firstIndex(where: { $0.id == selection }) else { return }
        let target = index + offset
        guard exhibits.indices.contains(target) else { return }
        let before = exhibits
        exhibits.swapAt(index, target)
        inputGeneration &+= 1
        invalidateOutput()
        recordOrder(before, actionName: String(localized: "Move Exhibit"))
    }

    /// Stops access held for removed exhibits. Undo can no longer restore them once this runs.
    func releaseRetiredGrants() {
        for exhibit in retiredGrants { exhibit.url.stopAccessingSecurityScopedResource() }
        retiredGrants = []
    }

    func jump(to finding: Finding) {
        selection = finding.exhibitID
        focusedPage = finding.page - 1
    }

    func step(finding offset: Int) {
        let open = findings.filter { !reviewed.contains($0.id) }
        let list = open.isEmpty ? findings : open
        guard !list.isEmpty else { return }
        let current = list.firstIndex { $0.exhibitID == selection && $0.page == focusedPage + 1 } ?? (offset > 0 ? -1 : 0)
        jump(to: list[(current + offset + list.count) % list.count])
    }

    func toggleReviewed(_ finding: Finding) {
        guard !busy else { return }
        if reviewed.contains(finding.id) { reviewed.remove(finding.id) } else { reviewed.insert(finding.id) }
    }

    /// The finding on the page being viewed; an open one is preferred over a reviewed one on the same page.
    var currentFinding: Finding? {
        let here = findings.filter { $0.exhibitID == selection && $0.page == focusedPage + 1 }
        return here.first { !reviewed.contains($0.id) } ?? here.first
    }

    /// Keyboard toggle (⌘↩) for the finding on the current page.
    func toggleCurrentReviewed() {
        guard !busy, let finding = currentFinding else { return }
        toggleReviewed(finding)
    }

    /// Keyboard review (⇧⌘↩): mark the current finding reviewed, then show the next open one, wrapping.
    func reviewCurrentAndAdvance() {
        guard !busy, let finding = currentFinding else { return }
        reviewed.insert(finding.id)
        let all = findings
        guard let index = all.firstIndex(where: { $0.id == finding.id }) else { return }
        let ordered = all[(index + 1)...] + all[..<index]
        if let next = ordered.first(where: { !reviewed.contains($0.id) }) { jump(to: next) }
    }

    func cancel() { work?.cancel() }

    /// Scanning resets every review disposition: a new scan is new evidence.
    func scan() {
        guard !busy, !exhibits.isEmpty else { return }
        invalidate(); busy = true
        let urls = exhibits.map(\.url), ids = exhibits.map(\.id), generation = inputGeneration
        work = Task {
            defer { busy = false }
            do {
                let scans = try await engine.scan(urls)
                guard inputGeneration == generation else { return }
                for (id, scan) in zip(ids, scans) {
                    if let index = exhibits.firstIndex(where: { $0.id == id }) { exhibits[index].scan = scan }
                }
            } catch is CancellationError {
            } catch { self.error = error.localizedDescription }
        }
    }

    func build() {
        guard canBuild else { return }
        busy = true
        let urls = exhibits.map(\.url), p = prefix, n = start, o = options
        let scans = exhibits.compactMap(\.scan), generation = inputGeneration
        guard scans.count == urls.count else { busy = false; return }
        output = nil
        work = Task {
            defer { busy = false }
            do {
                let data = try await engine.build(urls, prefix: p, start: n, options: o, reviewedScans: scans)
                try Task.checkCancellation()
                guard inputGeneration == generation else { return }
                output = ExportDocument(data: data)
                exporting = true
            } catch is CancellationError {
            } catch {
                invalidate()
                self.error = error.localizedDescription
            }
        }
    }

    func invalidateOutput() { output = nil }

    #if DEBUG
    /// Loads and scans the synthetic demo set from a folder of PDFs (Debug builds only).
    func loadDemo(from dir: String) {
        guard let names = try? FileManager.default.contentsOfDirectory(atPath: dir) else { return }
        add(names.filter { $0.hasSuffix(".pdf") && !$0.contains("Binder") }.sorted()
            .map { URL(fileURLWithPath: dir).appendingPathComponent($0) })
        prefix = "SMITH"
        scan()
    }
    #endif

    /// Undo for a reorder or removal. Restoring a different set of exhibits clears every scan, as removal does.
    private func restoreOrder(_ snapshot: [Exhibit], actionName: String) {
        // Refused while busy. The entry is dropped rather than re-registered: a re-registered copy of this
        // restore would land on the redo stack and make redo move the list backwards.
        guard !busy else { return }
        let previous = exhibits
        let membershipChanged = Set(previous.map(\.id)) != Set(snapshot.map(\.id))
        // A pure reorder restores order only: the current values (and scans) are kept, never a stale snapshot.
        let current = Dictionary(uniqueKeysWithValues: previous.map { ($0.id, $0) })
        replaceExhibits(membershipChanged ? snapshot : snapshot.compactMap { current[$0.id] })
        if !exhibits.contains(where: { $0.id == selection }) { selection = exhibits.first?.id }
        if membershipChanged { invalidate() } else { inputGeneration &+= 1; invalidateOutput() }
        registerRestore(previous, actionName: actionName)
    }

    /// Replaces the list. Access held for dropped exhibits is parked (not released) so undo can restore them.
    private func replaceExhibits(_ new: [Exhibit]) {
        let kept = Set(new.map(\.id))
        retire(exhibits.filter { $0.granted && !kept.contains($0.id) })
        retiredGrants.removeAll { kept.contains($0.id) }
        exhibits = new
    }

    /// Parks grants for removed exhibits, releasing the oldest once the bound is exceeded.
    private func retire(_ dropped: [Exhibit]) {
        retiredGrants += dropped
        let excess = retiredGrants.count - retiredGrantLimit
        guard excess > 0 else { return }
        for exhibit in retiredGrants.prefix(excess) { exhibit.url.stopAccessingSecurityScopedResource() }
        retiredGrants.removeFirst(excess)
    }

    /// Registers undo only when the order actually changed.
    private func recordOrder(_ before: [Exhibit], actionName: String) {
        guard before.map(\.id) != exhibits.map(\.id) else { return }
        registerRestore(before, actionName: actionName)
    }

    private func registerRestore(_ snapshot: [Exhibit], actionName: String) {
        // Undo handlers run on the main thread; older SDKs do not mark the handler main-actor isolated.
        undoManager?.registerUndo(withTarget: self) { target in
            MainActor.assumeIsolated { target.restoreOrder(snapshot, actionName: actionName) }
        }
        undoManager?.setActionName(actionName)
    }

    private func invalidate() {
        inputGeneration &+= 1
        for index in exhibits.indices { exhibits[index].scan = nil }
        reviewed = []; acknowledged = false; output = nil; lastExport = nil
    }
}
