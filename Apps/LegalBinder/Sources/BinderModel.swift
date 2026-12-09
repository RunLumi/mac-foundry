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
        guard let scan else { return "Not scanned" }
        let pages = scan.pages == 1 ? "1 page" : "\(scan.pages) pages"
        guard let range else { return pages }
        return "\(pages) · \(range.batesRange(prefix: prefix))"
    }
    static func == (a: Exhibit, b: Exhibit) -> Bool { a.id == b.id && a.scan?.id == b.scan?.id }
}

/// A page-linked review item. A regex hit is not a determination; no hit is not assurance.
struct Finding: Identifiable, Equatable {
    enum Kind: String { case possibleIdentifier = "Possible identifier", noText = "No text layer" }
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
    private var work: Task<Void, Never>?
    private var inputGeneration: UInt64 = 0
    private let engine = ExhibitEngine()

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
        if exhibits.isEmpty { return "Add exhibits to begin." }
        if !scanned { return "Not scanned. Scan text (⌘R) to list possible identifiers and text-less pages." }
        if findings.isEmpty { return "No flags found. That is not assurance: review every page yourself." }
        return "\(openFindings) of \(counted(findings.count, "item")) still to review · ⌘] next"
    }

    /// Export plan summary: exhibit/page totals and the Bates span, or a prompt to scan first.
    var planSummary: String {
        guard scanned, let first = ranges.first, let last = ranges.last else {
            return "Scan to plan Bates numbers."
        }
        return "\(counted(exhibits.count, "exhibit")) · \(counted(totalPages, "page"))\n"
            + BatesNumber.format(prefix: prefix, number: first.firstNumber) + " – "
            + BatesNumber.format(prefix: prefix, number: last.lastNumber)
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

    /// Save panel outcome. The built output is discarded either way; a failed save is reported.
    func exportFinished(_ result: Result<URL, Error>) {
        if case .failure(let failure) = result { error = failure.localizedDescription }
        invalidateOutput()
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
        invalidate()
    }

    func remove(_ ids: Set<UUID>) {
        guard !busy, exhibits.contains(where: { ids.contains($0.id) }) else { return }
        for exhibit in exhibits where ids.contains(exhibit.id) && exhibit.granted {
            exhibit.url.stopAccessingSecurityScopedResource()
        }
        exhibits.removeAll { ids.contains($0.id) }
        if let selection, ids.contains(selection) { self.selection = exhibits.first?.id }
        invalidate()
    }

    func move(from source: IndexSet, to destination: Int) {
        guard !busy else { return }
        exhibits.move(fromOffsets: source, toOffset: destination)
        inputGeneration &+= 1
        invalidateOutput()
    }

    func moveSelected(by offset: Int) {
        guard !busy else { return }
        guard let index = exhibits.firstIndex(where: { $0.id == selection }) else { return }
        let target = index + offset
        guard exhibits.indices.contains(target) else { return }
        exhibits.swapAt(index, target)
        inputGeneration &+= 1
        invalidateOutput()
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

    private func invalidate() {
        inputGeneration &+= 1
        for index in exhibits.indices { exhibits[index].scan = nil }
        reviewed = []; acknowledged = false; output = nil
    }
}
