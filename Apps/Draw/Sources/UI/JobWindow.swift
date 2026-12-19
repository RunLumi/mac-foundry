import SwiftUI
import UniformTypeIdentifiers

struct DrawActions {
    var importSchedule: (() -> Void)?
    var editSchedule: (() -> Void)?
    var jobDetails: (() -> Void)?
    var newApplication: (() -> Void)?
    var previousApplication: (() -> Void)?
    var nextApplication: (() -> Void)?
    var exportPDF: (() -> Void)?
    var exportCSV: (() -> Void)?
    var nextProblem: (() -> Void)?
    var previousProblem: (() -> Void)?
    var useSample: (() -> Void)?
}

extension FocusedValues {
    @Entry var drawActions: DrawActions?
}

struct Notice: Identifiable {
    let id = UUID()
    var title: String
    var message: String
}

struct JobWindow: View {
    @ObservedObject var document: DrawDocument
    @Environment(\.undoManager) private var undoManager

    @State private var viewing: Int?
    @State private var selection: Line.ID?
    @State private var importing = false
    @State private var showingDetails = false
    @State private var showingSchedule = false
    @State private var exportFile: ExportFile?
    @State private var exportType: UTType = .pdf
    @State private var exportName = "Application"
    @State private var exporting = false
    @State private var notice: Notice?

    private var job: Job { document.job }
    private var index: Int { min(viewing ?? (job.applications.count - 1), job.applications.count - 1) }
    private var editable: Bool { job.isEditable(index) }

    var body: some View {
        Group {
            if job.lines.isEmpty || job.applications.isEmpty {
                WelcomeView(importSchedule: { importing = true }, useSample: useSample, details: { showingDetails = true })
            } else {
                let sheet = Calculator.sheet(job, applicationIndex: index)
                let findings = Checks.run(job, applicationIndex: index)
                HStack(spacing: 0) {
                    VStack(spacing: 0) {
                        applicationBar(sheet)
                        Divider()
                        SheetView(sheet: sheet, findings: findings, editable: editable, selection: $selection,
                                  setWork: setWork, setStored: setStored, drag: drag)
                    }
                    Divider()
                    TapeView(job: job, sheet: sheet, findings: findings, editable: editable) { selection = $0 }
                }
            }
        }
        .frame(minWidth: 1180, minHeight: 540)
        .navigationSubtitle(job.applications.isEmpty ? "" : "Application \(index + 1) of \(job.applications.count)")
        .toolbar { toolbar }
        .focusedSceneValue(\.drawActions, actions)
        .fileImporter(isPresented: $importing, allowedContentTypes: [.commaSeparatedText, .tabSeparatedText, .plainText]) { result in
            switch result {
            case .success(let url): importSchedule(from: url)
            case .failure(let error): notice = Notice(title: "Could not open the file", message: error.localizedDescription)
            }
        }
        .fileExporter(isPresented: $exporting, document: exportFile, contentType: exportType, defaultFilename: exportName) { result in
            if case .failure(let error) = result { notice = Notice(title: "Could not save", message: error.localizedDescription) }
            exportFile = nil
        }
        .sheet(isPresented: $showingDetails) { JobDetailsSheet(job: job) { document.apply($0, "Change Job Details", undoManager: undoManager) } }
        .sheet(isPresented: $showingSchedule) { ScheduleEditor(job: job) { document.apply($0, "Edit Schedule of Values", undoManager: undoManager) } }
        .alert(item: $notice) { Alert(title: Text($0.title), message: Text($0.message)) }
    }

    // MARK: Pieces

    private func applicationBar(_ sheet: Sheet) -> some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 1) {
                Text(job.name.isEmpty ? "Untitled job" : job.name).font(.headline).lineLimit(1)
                Text([job.contractor, job.owner].filter { !$0.isEmpty }.joined(separator: " → "))
                    .font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer()
            if editable {
                DatePicker("Through", selection: periodBinding, displayedComponents: .date)
                    .environment(\.timeZone, TimeZone(identifier: "UTC") ?? .gmt)
                    .labelsHidden()
                    .accessibilityLabel("Period end date")
            } else {
                Text("Through \(PeriodDate.display(sheet.periodTo))").foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .navigation) {
            Button { step(-1) } label: { Label("Previous Application", systemImage: "chevron.left") }
                .disabled(job.applications.isEmpty || index == 0)
            Button { step(1) } label: { Label("Next Application", systemImage: "chevron.right") }
                .disabled(job.applications.isEmpty || index >= job.applications.count - 1)
        }
        ToolbarItemGroup(placement: .primaryAction) {
            Button { newApplication() } label: { Label("New Application", systemImage: "plus.rectangle.on.rectangle") }
                .disabled(job.lines.isEmpty)
                .help("Start next month's application (⇧⌘N)")
            Button { showingSchedule = true } label: { Label("Edit Schedule", systemImage: "list.bullet.indent") }
                .disabled(job.applications.isEmpty)
                .help("Edit the schedule of values and change orders")
            Button { exportPDF() } label: { Label("Export PDF", systemImage: "square.and.arrow.up") }
                .disabled(job.lines.isEmpty)
                .help("Export this application as a verified PDF (⌘E)")
        }
    }

    private var periodBinding: Binding<Date> {
        Binding(
            get: { PeriodDate.date(from: job.applications[index].periodTo) ?? Date() },
            set: { date in
                var copy = job
                copy.applications[index].periodTo = PeriodDate.string(from: date)
                document.apply(copy, "Change Period", undoManager: undoManager)
            })
    }

    private var actions: DrawActions {
        var actions = DrawActions()
        actions.importSchedule = { importing = true }
        actions.jobDetails = { showingDetails = true }
        if job.lines.isEmpty { actions.useSample = useSample }
        guard !job.lines.isEmpty, !job.applications.isEmpty else { return actions }
        actions.editSchedule = { showingSchedule = true }
        actions.newApplication = { newApplication() }
        if index > 0 { actions.previousApplication = { step(-1) } }
        if index < job.applications.count - 1 { actions.nextApplication = { step(1) } }
        actions.exportPDF = { exportPDF() }
        actions.exportCSV = { exportCSV() }
        actions.nextProblem = { jump(1) }
        actions.previousProblem = { jump(-1) }
        return actions
    }

    // MARK: Editing

    private func setWork(_ id: Line.ID, _ value: CellValue) -> String? {
        guard let new = job.settingWork(value, line: id, applicationIndex: index) else { return nil }
        document.apply(new, "Edit This Period", undoManager: undoManager)
        return Calculator.sheet(new, applicationIndex: index).lines.first { $0.id == id }.map { Money.cell($0.work) }
    }

    private func setStored(_ id: Line.ID, _ cents: Cents) -> Cents? {
        guard let new = job.settingStored(cents, line: id, applicationIndex: index) else { return nil }
        document.apply(new, "Edit Stored Materials", undoManager: undoManager)
        return cents
    }

    /// Dragging a progress bar. Work never goes below zero by dragging; a credit is typed on purpose.
    private func drag(_ id: Line.ID, _ bp: Int, _ finished: Bool) {
        if finished { document.endDrag("Set Progress", undoManager: undoManager); return }
        guard let row = Calculator.sheet(job, applicationIndex: index).lines.first(where: { $0.id == id }) else { return }
        let target = Money.share(of: row.line.scheduledCents, bp: bp)
        let work = target - row.previous - row.stored
        let value: CellValue = work < 0 ? .amount(0) : .amount(work)
        if let new = job.settingWork(value, line: id, applicationIndex: index) { document.drag(new) }
    }

    private func step(_ delta: Int) {
        let next = index + delta
        guard job.applications.indices.contains(next) else { return }
        viewing = next == job.applications.count - 1 ? nil : next
    }

    private func newApplication() {
        var copy = job
        copy.addApplication()
        document.apply(copy, "New Application", undoManager: undoManager)
        viewing = nil
    }

    private func jump(_ delta: Int) {
        let withLines = Checks.run(job, applicationIndex: index).compactMap(\.lineID)
        guard !withLines.isEmpty else { return }
        let current = selection.flatMap { withLines.firstIndex(of: $0) } ?? (delta > 0 ? -1 : withLines.count)
        selection = withLines[((current + delta) % withLines.count + withLines.count) % withLines.count]
    }

    private func useSample() {
        document.apply(SampleJob.make(), "Load Sample Job", undoManager: undoManager)
        viewing = nil
    }

    // MARK: Import and export

    private func importSchedule(from url: URL) {
        let granted = url.startAccessingSecurityScopedResource()
        defer { if granted { url.stopAccessingSecurityScopedResource() } }
        let billedAlready = job.applications.contains { $0.entries.contains { $0.workCents != 0 || $0.storedCents != 0 } }
        guard !billedAlready else {
            notice = Notice(title: "This job already has billing", message: "Importing would change earlier applications. Use Edit Schedule to add lines or change orders.")
            return
        }
        do {
            let imported = try ScheduleImport.load(url)
            var copy = job
            // The import replaces the original schedule; change-order lines already in the job stay.
            copy.lines = imported.lines + job.lines.filter { $0.changeOrder != nil }
            if copy.applications.isEmpty { copy.addApplication() }
            if copy.name.isEmpty { copy.name = url.deletingPathExtension().lastPathComponent }
            document.apply(copy, "Import Schedule of Values", undoManager: undoManager)
            viewing = nil
            if !imported.skipped.isEmpty {
                notice = Notice(title: "Imported \(imported.lines.count) lines, \(imported.skipped.count) skipped",
                                message: imported.skipped.prefix(6).joined(separator: "\n") + (imported.skipped.count > 6 ? "\n…" : ""))
            }
        } catch {
            notice = Notice(title: "Could not import", message: error.localizedDescription)
        }
    }

    private func exportPDF() {
        do {
            exportFile = ExportFile(data: try PayApplicationPDF.make(job: job, applicationIndex: index))
            exportType = .pdf
            exportName = fileName(extension: nil)
            exporting = true
        } catch {
            notice = Notice(title: "Not exported", message: error.localizedDescription)
        }
    }

    private func exportCSV() {
        guard let csv = PayApplicationCSV.make(job: job, applicationIndex: index) else { return }
        // A UTF-8 byte order mark makes Excel read accented descriptions correctly.
        exportFile = ExportFile(data: Data([0xEF, 0xBB, 0xBF]) + Data(csv.utf8))
        exportType = .commaSeparatedText
        exportName = fileName(extension: nil)
        exporting = true
    }

    private func fileName(extension: String?) -> String {
        let base = job.name.isEmpty ? "Pay Application" : job.name
        let safe = base.replacingOccurrences(of: "/", with: "-").replacingOccurrences(of: ":", with: "-")
        return "\(safe) – Application \(index + 1)"
    }
}
