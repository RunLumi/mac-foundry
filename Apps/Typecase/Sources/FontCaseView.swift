import SwiftUI
import FoundryUI
import CoreText
import FoundryFonts

/// Renders each face straight from its file, without activating anything globally.
@MainActor final class SpecimenFonts {
    static let shared = SpecimenFonts()
    private var cache: [String: Font] = [:]
    private var missing = Set<String>()

    func font(for face: FontFace, size: CGFloat) -> Font? {
        let key = "\(face.id)@\(Int(size))"
        if let cached = cache[key] { return cached }
        if missing.contains(key) { return nil }
        if cache.count > 3_000 { cache.removeAll(keepingCapacity: true) }
        guard let ctFont = FontMetadataReader.font(for: face, size: size) else { missing.insert(key); return nil }
        let font = Font(ctFont)
        cache[key] = font
        return font
    }
}

/// The composing stick: type the specimen line once, see it set in every face below.
struct ComposingStick: View {
    @Binding var text: String
    @Binding var size: Double

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "character.cursor.ibeam").foregroundStyle(CaseStyle.ink)
                .accessibilityHidden(true)
            TextField("Specimen text", text: $text, prompt: Text("Type your own specimen"))
                .textFieldStyle(.plain)
                .font(.title3)
                .accessibilityLabel("Specimen text")
            Divider().frame(height: 20)
            Slider(value: $size, in: 10...48, step: 1) { Text("Size") }
                .frame(width: 140)
                .accessibilityValue(String(format: String(localized: "%lld points"), Int64(Int(size))))
            Text("\(Int(size)) pt").monospacedDigit().foregroundStyle(.foundrySecondary).frame(width: 40, alignment: .trailing)
        }
        .padding(.horizontal, 14).padding(.vertical, 9)
        .background(CaseStyle.wood)
        .overlay(alignment: .bottom) { Rectangle().fill(CaseStyle.rule).frame(height: 1) }
    }
}

struct FontCaseView: View {
    @Environment(LibraryModel.self) private var model
    @Binding var selection: Set<String>
    @AppStorage("specimenText") private var specimen = "Handgloves & quartz 0123"
    @AppStorage("specimenSize") private var size = 18.0
    @State private var filter = FontFilter()

    var body: some View {
        VStack(spacing: 0) {
            ComposingStick(text: $specimen, size: $size)
            FilterBar(filter: $filter)
            if model.faces.isEmpty {
                ContentUnavailableView {
                    Label {
                        Text(String(localized: "The case is empty")).foregroundStyle(.primary)
                    } icon: {
                        Image(systemName: "square.grid.3x3")
                    }
                } description: {
                    Text(String(localized: "Add a folder of fonts. Typecase reads them where they are and never changes the files."))
                        .foregroundStyle(.foundrySecondary)
                } actions: {
                    Button("Add Fonts or Folders…") { model.importRequested = true }.buttonStyle(.borderedProminent)
                }
                .frame(maxHeight: .infinity)
            } else {
                FaceTable(faces: results, specimen: specimen, size: size, selection: $selection)
            }
        }
        .searchable(text: $filter.query, placement: .toolbar, prompt: String(localized: "Family, style, PostScript or file name"))
    }

    private var results: [FontFace] {
        let statuses = filter.status == nil ? [:] : statusMap
        return model.index.search(filter, projects: model.library.projects, statuses: statuses)
    }

    /// Licence status in the selected project's context, or in-house context without a project.
    private var statusMap: [String: CoverageStatus] {
        let project = filter.projectID.flatMap(model.project)
        return CoverageCheck.statusMap(faces: model.faces, client: project?.clientName,
                                       use: project?.requiredUse, licences: model.library.licences)
    }
}

struct FilterBar: View {
    @Environment(LibraryModel.self) private var model
    @Binding var filter: FontFilter

    var body: some View {
        HStack(spacing: 10) {
            Picker("Family", selection: $filter.family) {
                Text("All families").tag(String?.none)
                ForEach(model.index.families, id: \.self) { Text($0).tag(String?.some($0)) }
            }.frame(maxWidth: 220)
            Picker("Style", selection: $filter.style) {
                Text("All styles").tag(String?.none)
                ForEach(model.index.styles, id: \.self) { Text($0).tag(String?.some($0)) }
            }.frame(maxWidth: 180)
            Picker("Project", selection: $filter.projectID) {
                Text("Any project").tag(UUID?.none)
                ForEach(model.library.projects) { Text($0.name).tag(UUID?.some($0.id)) }
            }.frame(maxWidth: 200)
            Picker("Licence", selection: $filter.status) {
                Text("Any status").tag(CoverageStatus?.none)
                ForEach(CoverageStatus.allCases) { Text($0.label).tag(CoverageStatus?.some($0)) }
            }.frame(maxWidth: 180)
            Spacer()
            if !filter.isEmpty { Button("Clear Filters") { filter = FontFilter() } }
        }
        .controlSize(.small)
        .padding(.horizontal, 12).padding(.vertical, 6)
    }
}

struct FaceTable: View {
    @Environment(LibraryModel.self) private var model
    let faces: [FontFace]
    let specimen: String
    let size: Double
    @Binding var selection: Set<String>

    var body: some View {
        Table(of: FontFace.self, selection: $selection) {
            TableColumn("Specimen") { face in SpecimenCell(face: face, text: specimen, size: size) }
                .width(min: 220, ideal: 420)
            TableColumn("Family") { Text($0.familyName) }.width(min: 100, ideal: 160)
            TableColumn("Style") { Text($0.styleName) }.width(min: 70, ideal: 110)
            TableColumn("PostScript name") { Text($0.postScriptName).font(.callout.monospaced()) }.width(min: 120, ideal: 180)
            TableColumn("File") { face in
                Text(face.faceIndex > 0 ? "\(face.fileName) [\(face.faceIndex)]" : face.fileName).foregroundStyle(.foundrySecondary)
            }.width(min: 100, ideal: 160)
        } rows: {
            ForEach(faces) { face in
                TableRow(face).draggable(dragPayload(for: face))
            }
        }
        .contextMenu(forSelectionType: String.self) { ids in
            Menu(String(localized: "Add to Project")) {
                ForEach(model.library.projects) { project in
                    Button(project.name) { model.add(Array(ids), to: project.id) }
                }
                if model.library.projects.isEmpty { Text(String(localized: "Create a project first")) }
            }.disabled(ids.isEmpty)
        }
        .overlay { if faces.isEmpty { ContentUnavailableView.search } }
    }

    /// Dragging a selected row carries the whole selection; otherwise just that row.
    private func dragPayload(for face: FontFace) -> String {
        selection.contains(face.id) ? selection.sorted().joined(separator: "\n") : face.id
    }
}

struct SpecimenCell: View {
    let face: FontFace
    let text: String
    let size: Double

    var body: some View {
        if let font = SpecimenFonts.shared.font(for: face, size: size) {
            Text(text.isEmpty ? face.fullName : text)
                .font(font).lineLimit(1)
                .accessibilityLabel(TypecaseText.specimenIn(face.fullName))
        } else {
            Label("Cannot render: file unavailable", systemImage: "exclamationmark.triangle")
                .foregroundStyle(.foundrySecondary).font(.caption)
        }
    }
}
