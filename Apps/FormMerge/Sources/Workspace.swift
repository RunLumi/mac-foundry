import FoundryCore
import SwiftUI
import AppKit
import FoundryUI
import FoundryMerge

/// The collating table: job ticket on the left, the proof of one row in the middle,
/// mapping / rows / check / results trays on the right.
struct Workspace: View {
    @Bindable var model: WorkspaceModel
    @State private var showInspector = true
    @State private var exportingLog = false

    var body: some View {
        NavigationSplitView {
            JobTicket(model: model)
                .navigationSplitViewColumnWidth(min: 260, ideal: 290, max: 360)
        } detail: {
            ProofBench(model: model)
                .inspector(isPresented: $showInspector) {
                    Trays(model: model, exportingLog: $exportingLog)
                        .inspectorColumnWidth(min: 320, ideal: 400, max: 560)
                }
        }
        .navigationTitle(model.templateName.isEmpty ? "Form Merge" : model.templateName)
        .toolbar {
            ToolbarItem {
                Button("Trays", systemImage: "sidebar.trailing") { showInspector.toggle() }
                    .help("Show or hide the mapping, rows, check and results trays")
            }
        }
        .fileImporter(isPresented: importPresented, allowedContentTypes: model.pendingImport?.types ?? [.pdf]) { result in
            guard let target = model.pendingImport else { return }
            model.pendingImport = nil
            switch result {
            case .success(let url): model.importChosen(url, as: target)
            case .failure(let error): model.alert = error.localizedDescription
            }
        }
        .fileExporter(isPresented: $exportingLog, document: model.logDocumentData().map(ExportDocument.init),
                      contentType: .commaSeparatedText, defaultFilename: "Form Merge log") { result in
            if case .failure(let error) = result { model.alert = error.localizedDescription }
        }
        .alert("Form Merge", isPresented: Binding(get: { model.alert != nil }, set: { if !$0 { model.alert = nil } })) {
            Button("OK") { model.alert = nil }
        } message: { Text(model.alert ?? "") }
        .onDisappear { model.cancel() }
    }

    private var importPresented: Binding<Bool> {
        Binding(get: { model.pendingImport != nil }, set: { if !$0 { model.pendingImport = nil } })
    }
}

/// The job ticket: what goes in, how it comes out, where it goes.
struct JobTicket: View {
    @Bindable var model: WorkspaceModel

    var body: some View {
        Form {
            Section("1 · Template") { templateSection }
            Section("2 · Spreadsheet") { spreadsheetSection }
            Section("3 · Output") { OutputSettings(model: model) }
            Section { mergeSection }
        }
        .formStyle(.grouped)
        .disabled(model.isLoading)
    }

    @ViewBuilder private var templateSection: some View {
        Button(model.template == nil ? "Choose Template PDF…" : "Replace Template…", systemImage: "doc.richtext") {
            model.pendingImport = .template
        }.disabled(model.isRunning)
        if let template = model.template {
            LabeledContent("File", value: model.templateName)
            LabeledContent("Pages", value: template.pageCount.formatted())
            LabeledContent("Fillable fields", value: "\(template.fillableFields.count) of \(template.fields.count)")
            if template.scripts.any {
                StatusLabel(text: "Has calculation or formatting scripts (not run)", kind: .warning)
            }
        }
        ProductNotice("Fills standard AcroForm fields only. XFA and dynamic forms are not supported; calculated fields and form JavaScript are not run; signatures are not applied.")
    }

    @ViewBuilder private var spreadsheetSection: some View {
        Button(model.table == nil ? "Choose CSV…" : "Replace CSV…", systemImage: "tablecells") {
            model.pendingImport = .csv
        }.disabled(model.isRunning)
        if let table = model.table {
            LabeledContent("File", value: model.csvName)
            LabeledContent("Rows", value: "\(table.rows.count.formatted()) (\(model.excludedRows.count) excluded)")
            LabeledContent("Columns", value: table.headers.count.formatted())
        } else {
            Text("Export from Numbers or Excel as CSV (UTF-8). The first row must hold column names.")
                .font(.callout).foregroundStyle(.foundrySecondary)
        }
    }

    @ViewBuilder private var mergeSection: some View {
        if let reason = blockedReason {
            StatusLabel(text: reason, kind: model.report?.canMerge == false ? .problem : .neutral)
        } else if let report = model.report {
            StatusLabel(text: "\(counted(report.includedRows.count, "row")) ready to merge", kind: .ready)
        }
        HStack {
            Button("Merge", systemImage: "square.stack.3d.down.right") { model.merge() }
                .buttonStyle(.borderedProminent)
                .disabled(!model.canMerge)
                .help("Fill the template once per included row (⌘↩)")
            if model.isRunning {
                Button("Cancel") { model.cancel() }
            }
        }
    }

    private var blockedReason: String? {
        if model.template == nil { return "Choose a fillable PDF to begin." }
        if model.table == nil { return "Choose a CSV with one row per form." }
        guard let report = model.report else { return "Checking rows…" }
        if !report.canMerge {
            let rows = report.rowsWithErrors.count
            return "Resolve \(counted(report.planErrors.count, "setting problem")) and \(counted(rows, "row")) with problems in Check."
        }
        if model.folder == nil { return "Choose an output folder." }
        return nil
    }
}

struct OutputSettings: View {
    @Bindable var model: WorkspaceModel

    var body: some View {
        Picker("Files", selection: $model.settings.output) {
            Text("One PDF per row").tag(OutputMode.separateFiles)
            Text("One combined PDF").tag(OutputMode.combinedPDF)
        }
        if model.settings.output == .separateFiles {
            Picker("Fields", selection: $model.settings.flatten) {
                Text("Keep editable").tag(false)
                Text("Flatten").tag(true)
            }
            .pickerStyle(.segmented)
            TextField("File name pattern", text: $model.settings.namePattern, prompt: Text("{Last Name} - {First Name}"))
                .help("Use {Column Name} for any column and {row} for the row number.")
            namePreview
        } else {
            TextField("Combined file name", text: $model.settings.combinedFileName)
            Text("A combined PDF is always flattened: repeated field names would otherwise share one value on every page.")
                .font(.caption).foregroundStyle(.foundrySecondary)
        }
        Button(model.folder == nil ? "Choose Output Folder…" : "Change Folder…", systemImage: "folder") {
            model.pendingImport = .folder
        }.disabled(model.isRunning)
        if let folder = model.folder {
            LabeledContent("Folder", value: folder.lastPathComponent)
                .help(folder.path)
        }
        Text("Existing files are never replaced; a clash gets “ (2)”. The template is never changed.")
            .font(.caption).foregroundStyle(.foundrySecondary)
    }

    @ViewBuilder private var namePreview: some View {
        if let names = model.plan?.previewFileNames(3), !names.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                ForEach(names, id: \.self) { Text($0).font(.callout.monospaced()).lineLimit(1).truncationMode(.middle) }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("First file names: " + names.joined(separator: ", "))
        }
    }
}
