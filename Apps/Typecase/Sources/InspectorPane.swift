import FoundryCore
import SwiftUI
import AppKit
import FoundryUI
import FoundryFonts

struct InspectorPane: View {
    @Environment(LibraryModel.self) private var model
    let sidebar: SidebarItem?
    let faceIDs: Set<String>
    let licenceID: UUID?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) { content }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    @ViewBuilder private var content: some View {
        if sidebar == .licences {
            if let id = licenceID, let licence = model.library.licences.first(where: { $0.id == id }) {
                LicenceInspector(licence: licence)
            } else {
                Text("Select a licence record.").foregroundStyle(.foundrySecondary)
            }
        } else if faceIDs.count == 1, let id = faceIDs.first, let face = model.face(id) {
            FaceInspector(face: face)
        } else if faceIDs.count > 1 {
            Text("\(counted(faceIDs.count, "face")) selected").font(.headline)
            Text("Drag them onto a project drawer, or use Add to Project from the context menu.").foregroundStyle(.foundrySecondary)
        } else {
            Text("Select a face to inspect it.").foregroundStyle(.foundrySecondary)
        }
    }
}

struct FaceInspector: View {
    @Environment(LibraryModel.self) private var model
    let face: FontFace

    var body: some View {
        if let font = SpecimenFonts.shared.font(for: face, size: 44) {
            Text("Aa Gg Rr").font(font).lineLimit(1).accessibilityLabel("Large specimen of \(face.fullName)")
        }
        Text(face.fullName).font(.title3.weight(.semibold)).textSelection(.enabled)
        facts([("Family", face.familyName), ("Style", face.styleName), ("PostScript", face.postScriptName),
               ("Weight", face.weight.formatted(.number.precision(.fractionLength(2)))),
               ("Width", face.width.formatted(.number.precision(.fractionLength(2)))),
               ("Italic", face.isItalic ? "Yes" : "No"), ("Monospaced", face.isMonospaced ? "Yes" : "No")])
        Divider()
        facts([("File", face.fileName), ("Face", "\(face.faceIndex + 1) in file"),
               ("Size", face.fileSize.formatted(.byteCount(style: .file))), ("SHA-256", String(face.sha256.prefix(16)) + "…")])
        HStack {
            Button("Reveal in Finder") { UtilityPicker.reveal(face.fileURL) }
            Button("Copy SHA-256") { UtilityPicker.copy(face.sha256) }
        }
        Divider()
        Text("In projects").font(.headline)
        let projects = model.library.projects.filter { $0.faceIDs.contains(face.id) }
        if projects.isEmpty { Text("None").foregroundStyle(.foundrySecondary) }
        ForEach(projects) { project in
            let verdict = CoverageCheck.verdict(family: face.familyName, client: project.clientName,
                                                use: project.requiredUse, licences: model.library.licences)
            VStack(alignment: .leading, spacing: 2) {
                Text(project.name)
                StatusBadge(status: verdict.status).font(.callout)
            }
        }
        Divider()
        HStack {
            Text("System check").font(.headline)
            Spacer()
            Button("Check") { model.verify(face) }
        }
        if let resolution = model.resolutions[face.id] {
            Label(resolution.text, systemImage: resolution.symbol).font(.callout)
        }
    }

    private func facts(_ rows: [(String, String)]) -> some View {
        Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 4) {
            ForEach(rows, id: \.0) { row in
                GridRow {
                    Text(row.0).foregroundStyle(.foundrySecondary)
                    Text(row.1).textSelection(.enabled).lineLimit(2)
                }
            }
        }.font(.callout)
    }
}

struct LicenceInspector: View {
    @Environment(LibraryModel.self) private var model
    let licence: LicenceRecord

    var body: some View {
        Text(licence.vendor).font(.title3.weight(.semibold))
        Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 4) {
            row("Families", licence.families.joined(separator: ", "))
            row("Type", licence.type.label)
            row("Licensee", licence.licensee.label)
            row("Clients", licence.coveredClients.isEmpty ? "—" : licence.coveredClients.joined(separator: ", "))
            if case .studio = licence.licensee { row("Client work", licence.allowsClientWork ? "Recorded as allowed" : "Not recorded") }
            row("Seats", licence.seats.map(String.init) ?? "—")
            row("Purchased", licence.purchaseDate?.formatted(date: .abbreviated, time: .omitted) ?? "—")
            row("Order", licence.orderReference.isEmpty ? "—" : licence.orderReference)
        }.font(.callout)
        if let path = licence.documentPath {
            Button("Reveal \((path as NSString).lastPathComponent)") { reveal() }
        }
        if !licence.notes.isEmpty { Text(licence.notes).font(.callout).textSelection(.enabled) }
        Text("Record-keeping only, not legal advice.").font(.caption).foregroundStyle(.foundrySecondary)
    }

    private func row(_ label: String, _ value: String) -> some View {
        GridRow { Text(label).foregroundStyle(.foundrySecondary); Text(value).textSelection(.enabled) }
    }

    private func reveal() {
        guard let data = licence.documentBookmark,
              let resolved = try? SecurityScopedBookmarks().resolve(data) else {
            model.error = "The linked document cannot be found. Link it again from the licence editor."
            return
        }
        let granted = resolved.url.startAccessingSecurityScopedResource()
        defer { if granted { resolved.url.stopAccessingSecurityScopedResource() } }
        UtilityPicker.reveal(resolved.url)
    }
}
