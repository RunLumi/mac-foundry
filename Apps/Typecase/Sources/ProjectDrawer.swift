import SwiftUI
import UniformTypeIdentifiers
import FoundryUI
import FoundryFonts

/// One project drawer: who it is for, what is active, and whether each font is licensed for it.
struct ProjectDrawer: View {
    @Environment(LibraryModel.self) private var model
    let projectID: UUID
    @Binding var selection: Set<String>
    @State private var export: PendingExport?

    struct PendingExport {
        let document: ExportDocument
        let type: UTType
        let name: String
    }

    var body: some View {
        if let project = model.project(projectID) {
            let coverage = model.coverage(for: project)
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ProjectHeader(project: project)
                    ProductNotice("Activation registers fonts for your login session: other apps can use them until you deactivate the project or log out. Quitting Typecase does not deactivate them. If an installed font already has the same PostScript name, macOS may keep using the installed copy; the check below shows which file apps actually get.")
                    CoverageLedger(coverage: coverage, export: exportReport)
                    ActivationLedger(project: project)
                }
                .padding(24)
                .frame(maxWidth: 980, alignment: .leading)
            }
            .fileExporter(isPresented: Binding(get: { export != nil }, set: { if !$0 { export = nil } }),
                          document: export?.document, contentType: export?.type ?? .pdf,
                          defaultFilename: export?.name) { result in
                if case .failure(let failure) = result { model.error = failure.localizedDescription }
                else { model.status = "Handoff report exported. Check it before sending to the client." }
                export = nil
            }
        }
    }

    private func exportReport(_ coverage: CoverageResult, _ type: UTType) {
        let report = CoverageReport(result: coverage)
        let base = "\(coverage.project.name) font licences"
        do {
            let data = type == .pdf ? try report.pdf() : Data(report.csv().utf8)
            export = PendingExport(document: ExportDocument(data: data), type: type,
                                   name: base + "." + (type.preferredFilenameExtension ?? "pdf"))
        } catch {
            model.error = error.localizedDescription
        }
    }
}

struct ProjectHeader: View {
    @Environment(LibraryModel.self) private var model
    let project: FontProject

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
            GridRow {
                Text("Project").foregroundStyle(.foundrySecondary)
                TextField("Project name", text: binding(\.name)).font(.title2.weight(.semibold)).textFieldStyle(.plain)
            }
            GridRow {
                Text("Client").foregroundStyle(.foundrySecondary)
                TextField("Client (leave empty for in-house work)", text: Binding(
                    get: { project.clientName ?? "" },
                    set: { var copy = project; copy.clientName = $0.isEmpty ? nil : $0; model.update(copy) }))
            }
            GridRow {
                Text("Intended use").foregroundStyle(.foundrySecondary)
                Picker("Intended use", selection: binding(\.requiredUse)) {
                    Text("Any licence type").tag(LicenceType?.none)
                    ForEach(LicenceType.allCases) { Text($0.label).tag(LicenceType?.some($0)) }
                }.labelsHidden().frame(maxWidth: 220)
            }
        }
    }

    private func binding<Value>(_ path: WritableKeyPath<FontProject, Value>) -> Binding<Value> {
        Binding(get: { project[keyPath: path] }, set: { var copy = project; copy[keyPath: path] = $0; model.update(copy) })
    }
}

/// The signature view: every project font as Covered / Not covered / Unknown, with symbol, word and reason.
struct CoverageLedger: View {
    @Environment(LibraryModel.self) private var model
    let coverage: CoverageResult
    let export: (CoverageResult, UTType) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Licence coverage").font(.headline)
                Spacer()
                Button(String(localized: "Export PDF…"), systemImage: "doc.richtext") { export(coverage, .pdf) }
                Button(String(localized: "Export CSV…"), systemImage: "tablecells") { export(coverage, .commaSeparatedText) }
            }
            .disabled(coverage.lines.isEmpty)
            HStack(spacing: 16) {
                ForEach(CoverageStatus.allCases) { status in
                    HStack(spacing: 4) { StatusBadge(status: status); Text("\(coverage.count(status))").monospacedDigit() }
                }
                if !coverage.missingFaceIDs.isEmpty {
                    Text("\(coverage.missingFaceIDs.count) missing from library").foregroundStyle(.foundrySecondary)
                }
            }
            if coverage.lines.isEmpty {
                Text("Drag fonts from All Fonts onto this drawer in the sidebar, or use Add to Project in a font's context menu.")
                    .foregroundStyle(.foundrySecondary)
            }
            ForEach(coverage.lines) { line in CoverageRow(line: line, projectID: coverage.project.id) }
            Text(CoverageReport.disclaimer).font(.caption).foregroundStyle(.foundrySecondary)
        }
    }
}

struct CoverageRow: View {
    @Environment(LibraryModel.self) private var model
    let line: CoverageLine
    let projectID: UUID

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            StatusBadge(status: line.status).frame(width: 120, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(line.face.fullName).fontWeight(.medium)
                Text(line.verdict.reason).font(.callout).foregroundStyle(.foundrySecondary)
                if !line.verdict.licences.isEmpty {
                    Text(line.verdict.licences.map(\.reference).joined(separator: "; ")).font(.caption).foregroundStyle(.foundrySecondary)
                }
            }
            Spacer()
            Button("Remove", systemImage: "minus.circle") {
                if let project = model.project(projectID) { model.update(project.removing([line.face.id])) }
            }
            .labelStyle(.iconOnly).buttonStyle(.borderless)
            .help(TypecaseText.removeFromProject(line.face.fullName))
        }
        .padding(.vertical, 4)
        .overlay(alignment: .bottom) { Rectangle().fill(CaseStyle.rule).frame(height: 0.5) }
        .accessibilityElement(children: .combine)
    }
}

/// Per-file CoreText results and a live check of which file answers to each PostScript name.
struct ActivationLedger: View {
    @Environment(LibraryModel.self) private var model
    let project: FontProject

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Activation").font(.headline)
                Spacer()
                Button("Check What Apps Get") { model.verify(project) }
            }
            if let record = model.activation[project.id] {
                Text(record.requested ? "Last request: activate (session)" : "Last request: deactivate").foregroundStyle(.foundrySecondary)
                ForEach(record.results) { result in
                    Label("\(result.fileURL.lastPathComponent): \(result.outcome.text)", systemImage: result.outcome.symbol)
                }
                ForEach(record.keptForOtherProjects, id: \.self) { name in
                    Label("\(name): kept active for another active project", systemImage: "link")
                }
            } else {
                Text(String(localized: "Not activated by Typecase in this session.")).foregroundStyle(.foundrySecondary)
            }
            ForEach(project.faceIDs, id: \.self) { id in
                if let face = model.face(id), let resolution = model.resolutions[id] {
                    Label("\(face.postScriptName) — \(resolution.text)", systemImage: resolution.symbol)
                        .font(.callout)
                }
            }
        }
    }
}
