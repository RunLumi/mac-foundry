import SwiftUI
import FoundryUI
import FoundryCore
import FoundryMerge

/// The trays beside the proof: mapping, the row stack, the check report and results.
struct Trays: View {
    @Bindable var model: WorkspaceModel
    @Binding var exportingLog: Bool

    var body: some View {
        VStack(spacing: 0) {
            Picker("Tray", selection: $model.inspectorTab) {
                ForEach(InspectorTab.allCases) { tab in Text(title(tab)).tag(tab) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(10)
            Divider()
            switch model.inspectorTab {
            case .mapping: MappingTray(model: model)
            case .rows: RowsTray(model: model)
            case .check: CheckTray(model: model)
            case .results: ResultsTray(model: model, exportingLog: $exportingLog)
            }
        }
    }

    private func title(_ tab: InspectorTab) -> String {
        guard tab == .check, let report = model.report, report.errorCount > 0 else { return tab.title }
        return String(localized: "Check (\(report.errorCount))")
    }
}

struct MappingTray: View {
    @Bindable var model: WorkspaceModel

    var body: some View {
        if let template = model.template {
            Table(template.fields) {
                TableColumn("Field") { field in
                    VStack(alignment: .leading) {
                        Text(field.name).lineLimit(1)
                        Text(detail(field)).font(.caption).foregroundStyle(.foundrySecondary).lineLimit(1)
                    }
                    .accessibilityElement(children: .combine)
                }
                TableColumn("Column") { field in columnPicker(field) }
            }
        } else {
            ContentUnavailableView("No template", systemImage: "list.bullet.rectangle",
                                   description: Text("The template's fields appear here."))
        }
    }

    @ViewBuilder private func columnPicker(_ field: FormField) -> some View {
        if !field.isFillable {
            Text(field.isReadOnly ? "Read-only" : "Not filled").foregroundStyle(.foundrySecondary)
        } else if let headers = model.table?.headers {
            HStack(spacing: 4) {
                Picker("Column for \(field.name)", selection: Binding(
                    get: { model.mapping.column(for: field.name) ?? "" },
                    set: { model.assign($0.isEmpty ? nil : $0, to: field.name) })) {
                    Text("— not filled —").tag("")
                    ForEach(Array(Set(headers)).sorted(), id: \.self) { Text($0).tag($0) }
                }
                .labelsHidden()
                .disabled(model.isRunning)
                if model.mapping.isAutomatic(field.name) {
                    Image(systemName: "wand.and.stars").foregroundStyle(.foundrySecondary)
                        .help("Matched automatically by name")
                        .accessibilityLabel("Matched automatically")
                }
            }
        } else {
            Text("Choose a CSV").foregroundStyle(.foundrySecondary)
        }
    }

    private func detail(_ field: FormField) -> String {
        let pages = field.pages.map(String.init).joined(separator: ", ")
        var parts = [field.kind.label, String(localized: "p. \(pages)")]
        if let max = field.maxLength { parts.append(String(localized: "max \(max)")) }
        if !field.options.isEmpty { parts.append(field.options.prefix(4).joined(separator: " / ")) }
        return parts.joined(separator: " · ")
    }
}

struct RowsTray: View {
    @Bindable var model: WorkspaceModel
    @State private var query: String
    @State private var scope: RowScope

    init(model: WorkspaceModel, query: String = "", scope: RowScope = .all) {
        self.model = model
        _query = State(initialValue: query)
        _scope = State(initialValue: scope)
    }

    var body: some View {
        if let table = model.table {
            VStack(spacing: 0) {
                RowFilterBar(query: $query, scope: $scope)
                Divider()
                rowList(headers: table.headers)
            }
        } else {
            ContentUnavailableView("No rows", systemImage: "tablecells", description: Text("Choose a CSV to see its rows."))
        }
    }

    private var visibleRows: [RowItem] {
        RowFilter.matching(model.rowItems, query: query, scope: scope,
                           problemRows: Set(model.report?.rowsWithErrors ?? []),
                           excludedRows: model.excludedRows)
    }

    @ViewBuilder private func rowList(headers: [String]) -> some View {
        let rows = visibleRows
        if rows.isEmpty, !model.rowItems.isEmpty {
            ContentUnavailableView {
                Label("No matching rows", systemImage: "magnifyingglass")
            } description: {
                Text("Try another value, or show all rows.")
            } actions: {
                Button("Show All Rows") {
                    query = ""
                    scope = .all
                }
            }
        } else {
            ScrollViewReader { proxy in
                List(rows) { item in
                    rowLine(item, headers: headers)
                        .id(item.id)
                        .listRowBackground(item.id == model.previewRow ? Ink.accent.opacity(0.12) : Color.clear)
                }
                // No animation: scrolling follows the preview only, and Reduce Motion is honoured.
                .onChange(of: model.previewRow) { _, row in proxy.scrollTo(row) }
            }
        }
    }

    private func rowLine(_ item: RowItem, headers: [String]) -> some View {
        let isIncluded = !model.excludedRows.contains(item.id)
        let hasProblems = model.report?.rowsWithErrors.contains(item.id) == true
        let isOnProof = item.id == model.previewRow
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: "arrowtriangle.right.fill")
                .font(.caption)
                .foregroundStyle(Ink.accent)
                .opacity(isOnProof ? 1 : 0)
                .accessibilityHidden(true)
            Toggle("Include row \(item.id)", isOn: Binding(
                get: { isIncluded },
                set: { model.setIncluded($0, row: item.id) }))
            .labelsHidden().toggleStyle(.checkbox).disabled(model.isRunning)
            Button { model.showRow(item.id, announce: true) } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Row \(item.id)").font(.callout.monospacedDigit().weight(.semibold))
                    Text(summary(item, headers: headers)).font(.caption).foregroundStyle(.foundrySecondary).lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(RowFilter.accessibilitySummary(row: item.id, isIncluded: isIncluded,
                                                               hasProblems: hasProblems, isOnProof: isOnProof))
            .accessibilityHint("Shows this row in the preview")
            if hasProblems {
                StatusLabel(text: String(localized: "Problem"), kind: .problem).labelStyle(.iconOnly)
                    .accessibilityHidden(true)
            }
        }
    }

    private func summary(_ item: RowItem, headers: [String]) -> String {
        zip(headers, item.values).prefix(4).map { "\($0): \($1)" }.joined(separator: " · ")
    }
}

/// The find field and scope picker above the row stack.
private struct RowFilterBar: View {
    @Binding var query: String
    @Binding var scope: RowScope

    var body: some View {
        VStack(spacing: 8) {
            TextField("Find row", text: $query, prompt: Text("Find a row or value"))
                .textFieldStyle(.roundedBorder)
            Picker("Show", selection: $scope) {
                ForEach(RowScope.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
    }
}

struct CheckTray: View {
    @Bindable var model: WorkspaceModel

    var body: some View {
        if let report = model.report {
            List {
                Section { overview(report) }
                if !report.planIssues.isEmpty {
                    Section("Mapping and settings") { ForEach(report.planIssues) { issueRow($0) } }
                }
                ForEach(report.rowIssues.keys.sorted().prefix(500), id: \.self) { row in
                    Section {
                        ForEach(report.rowIssues[row] ?? []) { issueRow($0) }
                    } header: {
                        HStack {
                            Text("Row \(row)")
                            Spacer()
                            Button("Show") { model.showRow(row, announce: true) }.buttonStyle(.link)
                        }
                    }
                }
                if !report.unmappedFields.isEmpty || !report.unusedColumns.isEmpty {
                    Section("For information") {
                        if !report.unmappedFields.isEmpty { Text("Left blank: \(report.unmappedFields.joined(separator: ", "))") }
                        if !report.unusedColumns.isEmpty { Text("Columns not used: \(report.unusedColumns.joined(separator: ", "))") }
                    }
                    .foregroundStyle(.foundrySecondary)
                }
            }
        } else {
            ContentUnavailableView("Nothing to check yet", systemImage: "checklist",
                                   description: Text("Choose a template and a CSV. Every row is checked before any file is written."))
        }
    }

    @ViewBuilder private func overview(_ report: ValidationReport) -> some View {
        let bad = report.rowsWithErrors.count
        if report.canMerge {
            let included = report.includedRows.count
            StatusLabel(text: included == 1
                        ? String(localized: "The included row passes the checks")
                        : String(localized: "All \(included) included rows pass the checks"), kind: .ready)
        } else {
            let rowsText = String(localized: "\(bad) rows with problems")
            let settingsText = String(localized: "\(report.planErrors.count) setting problems")
            StatusLabel(text: "\(rowsText) · \(settingsText)", kind: .problem)
        }
        Text("Checked: column mapping, checkbox words, choice and radio options, text length. Not checked: calculated fields, scripts, how text fits the box.")
            .font(.caption).foregroundStyle(.foundrySecondary)
        if bad > 0 {
            Button("Exclude \(bad) Rows With Problems") { model.excludeRowsWithProblems() }.disabled(model.isRunning)
        }
    }

    private func issueRow(_ issue: MergeIssue) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            if let field = issue.field { Text(field).font(.callout.weight(.semibold)) }
            Text(issue.message).font(.callout).textSelection(.enabled)
        }
        .padding(.leading, 2)
        .overlay(alignment: .leading) {
            Image(systemName: issue.severity == .error ? "xmark.octagon" : "exclamationmark.triangle")
                .foregroundStyle(issue.severity == .error ? .red : .orange)
                .offset(x: -20)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(severityName(issue.severity)): \(issue.field ?? "") \(issue.message)")
    }

    private func severityName(_ severity: MergeIssue.Severity) -> String {
        severity == .error ? String(localized: "Problem") : String(localized: "Warning")
    }
}
