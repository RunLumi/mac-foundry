import FoundryCore
import SwiftUI
import AppKit
import FoundryUI
import FoundryMerge

/// The collating table: job ticket on the left, the proof of one row in the middle,
/// mapping / rows / check / results trays on the right.
struct Workspace: View {
    @Bindable var model: WorkspaceModel
    @State private var exportingLog = false
    @State private var isDropTargeted = false

    var body: some View {
        NavigationSplitView {
            JobTicket(model: model)
                .navigationSplitViewColumnWidth(min: 260, ideal: 290, max: 360)
        } detail: {
            ProofBench(model: model)
                .inspector(isPresented: $model.showsTrays) {
                    Trays(model: model, exportingLog: $exportingLog)
                        .inspectorColumnWidth(min: 320, ideal: 400, max: 560)
                }
        }
        .dropDestination(for: URL.self) { urls, _ in
            model.handleDrop(urls)
        } isTargeted: {
            isDropTargeted = $0
        }
        .overlay {
            if isDropTargeted { DropHint() }
        }
        .navigationTitle(model.templateName.isEmpty ? "Form Merge" : model.templateName)
        .toolbar {
            ToolbarItem {
                Button("Trays", systemImage: "sidebar.trailing") { model.showsTrays.toggle() }
                    .help("Show or hide the mapping, rows, check and results trays")
            }
        }
        .fileImporter(isPresented: importPresented, allowedContentTypes: model.pendingImport?.types ?? [.pdf]) { result in
            model.finishImport(result)
        }
        .fileExporter(isPresented: $exportingLog, document: model.logDocumentData().map(ExportDocument.init),
                      contentType: .commaSeparatedText, defaultFilename: String(localized: "Form Merge log")) { result in
            model.reportExportResult(result)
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

/// The dashed outline shown while a file hovers over the window. No animation; it never takes clicks.
struct DropHint: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .strokeBorder(Color(nsColor: .separatorColor), style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
            .padding(8)
            .overlay {
                Text("Drop a fillable PDF or a CSV")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .padding(12)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
            }
            .allowsHitTesting(false)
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
            LabeledContent("Fillable fields", value: String(localized: "\(template.fillableFields.count) of \(template.fields.count)"))
            if template.scripts.any {
                StatusLabel(text: String(localized: "Has calculation or formatting scripts (not run)"), kind: .warning)
            }
        }
        ProductNotice(String(localized: "Fills standard AcroForm fields only. XFA and dynamic forms are not supported; calculated fields and form JavaScript are not run; signatures are not applied."))
    }

    @ViewBuilder private var spreadsheetSection: some View {
        Button(model.table == nil ? "Choose CSV…" : "Replace CSV…", systemImage: "tablecells") {
            model.pendingImport = .csv
        }.disabled(model.isRunning)
        if let table = model.table {
            LabeledContent("File", value: model.csvName)
            LabeledContent("Rows", value: String(localized: "\(table.rows.count.formatted()) (\(model.excludedRows.count) excluded)"))
            LabeledContent("Columns", value: table.headers.count.formatted())
        } else {
            Text("Export from Numbers or Excel as CSV (UTF-8). The first row must hold column names.")
                .font(.callout).foregroundStyle(.foundrySecondary)
        }
    }

    @ViewBuilder private var mergeSection: some View {
        if let notice = model.staleNotice {
            StatusLabel(text: notice, kind: .warning)
        }
        if let reason = blockedReason {
            StatusLabel(text: reason, kind: model.report?.canMerge == false ? .problem : .neutral)
        } else if let report = model.report {
            StatusLabel(text: String(localized: "\(report.includedRows.count) rows ready to merge"), kind: .ready)
        }
        HStack {
            Button("Merge", systemImage: "square.stack.3d.down.right") { model.merge() }
                .buttonStyle(.borderedProminent)
                .disabled(!model.canMerge)
                .help("Fill the template once per included row (⌘↩)")
            if model.staleNotice != nil {
                Button("Reload Inputs", systemImage: "arrow.clockwise") { model.reloadInputs() }
                    .disabled(!model.canReload)
            }
            if model.isRunning {
                Button("Cancel") { model.cancel() }
            }
        }
    }

    private var blockedReason: String? {
        if model.template == nil { return String(localized: "Choose a fillable PDF to begin.") }
        if model.table == nil { return String(localized: "Choose a CSV with one row per form.") }
        guard let report = model.report else { return String(localized: "Checking rows…") }
        if !report.canMerge {
            let settings = String(localized: "\(report.planErrors.count) setting problems")
            let rows = String(localized: "\(report.rowsWithErrors.count) rows with problems")
            return String(localized: "Resolve \(settings) and \(rows) in Check.")
        }
        if model.folder == nil { return String(localized: "Choose an output folder.") }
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
            HStack {
                TextField("File name pattern", text: $model.settings.namePattern, prompt: Text("{Last Name} - {First Name}"))
                    .help("Use {Column Name} for any column and {row} for the row number.")
                insertColumnMenu
            }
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

    /// A menu picker, not a `Menu`: a labelled picker gives VoiceOver and the accessibility audit a description
    /// (a SwiftUI `Menu` pop-up does not). Choosing a token inserts it; the picker then reads "Insert Column" again.
    private var insertColumnMenu: some View {
        Picker("Insert Column", selection: Binding(
            get: { "" },
            set: { token in if !token.isEmpty { insertToken(token) } })) {
            Text("Insert Column").tag("")
            Divider()
            ForEach(NamePatternTokens.insertableColumns(model.table?.headers ?? []), id: \.self) { column in
                Text(verbatim: column).tag(NamePatternTokens.token(for: column))
            }
            Divider()
            Text("Row Number").tag(NamePatternTokens.rowToken)
        }
        .pickerStyle(.menu)
        .labelsHidden()
        .fixedSize()
        .help("Insert a column name into the file name pattern")
        .disabled(model.table == nil || model.isRunning)
    }

    private func insertToken(_ token: String) {
        model.insertIntoNamePattern(token)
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
