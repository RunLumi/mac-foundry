import FoundryCore
import SwiftUI
import FoundryUI
import FoundryFonts

/// Sidebar laid out like a type cabinet: the case itself, project drawers, and the licence ledger.
struct CaseSidebar: View {
    @Environment(LibraryModel.self) private var model
    @Binding var selection: SidebarItem?

    var body: some View {
        List(selection: $selection) {
            Section("Type case") {
                Label { HStack { Text("All Fonts"); Spacer(); count(model.faces.count) } } icon: { Image(systemName: "square.grid.3x3") }
                    .tag(SidebarItem.allFonts)
                Label { HStack { Text("Problems"); Spacer(); count(model.library.issues.count) } } icon: { Image(systemName: "exclamationmark.triangle") }
                    .tag(SidebarItem.problems)
            }
            Section("Project drawers") {
                ForEach(model.library.projects) { project in
                    DrawerRow(project: project)
                        .tag(SidebarItem.project(project.id))
                }
                Button("New Project", systemImage: "plus") { model.newProjectRequested = true }
                    .buttonStyle(.borderless)
                    .foregroundStyle(CaseStyle.ink)
            }
            Section("Records") {
                Label { HStack { Text("Licences"); Spacer(); count(model.library.licences.count) } } icon: { Image(systemName: "doc.text.magnifyingglass") }
                    .tag(SidebarItem.licences)
            }
            if !model.library.sources.isEmpty { sources }
        }
        .listStyle(.sidebar)
    }

    private var sources: some View {
        Section("Folders") {
            ForEach(model.library.sources) { source in
                Label((source.path as NSString).lastPathComponent, systemImage: "folder")
                    .help(source.path)
                    .contextMenu {
                        Button("Remove from Library") { model.removeSource(source) }
                    }
            }
            ForEach(model.sourceWarnings, id: \.self) { warning in
                Label(warning, systemImage: "exclamationmark.triangle").font(.caption).foregroundStyle(.foundrySecondary)
            }
        }
    }

    private func count(_ value: Int) -> some View {
        Text(value, format: .number).monospacedDigit().foregroundStyle(.foundrySecondary)
    }
}

/// A project drawer: name, client, an activation switch and a drop target for fonts.
struct DrawerRow: View {
    @Environment(LibraryModel.self) private var model
    let project: FontProject
    @State private var targeted = false
    @State private var busy = false

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: model.activeProjects.contains(project.id) ? "tray.full.fill" : "tray")
                .foregroundStyle(CaseStyle.ink)
            VStack(alignment: .leading, spacing: 1) {
                Text(project.name).lineLimit(1)
                Text(project.clientName.flatMap { $0.isEmpty ? nil : $0 } ?? String(localized: "In-house"))
                    .font(.caption).foregroundStyle(.foundrySecondary).lineLimit(1)
            }
            Spacer()
            if busy { ProgressView().controlSize(.mini) }
            Toggle("Active", isOn: Binding(
                get: { model.activeProjects.contains(project.id) },
                set: { on in
                    busy = true
                    Task { await model.setActive(project.id, on); busy = false }
                }))
                .toggleStyle(.switch).controlSize(.mini).labelsHidden()
                .disabled(busy || project.faceIDs.isEmpty)
                .accessibilityLabel(String(format: String(localized: "Activate %@ for this login session"), project.name))
        }
        .padding(.vertical, 2)
        .background(RoundedRectangle(cornerRadius: 5).stroke(CaseStyle.ink, lineWidth: targeted ? 2 : 0))
        .dropDestination(for: String.self) { items, _ in
            let ids = items.flatMap { $0.split(separator: "\n").map(String.init) }
            model.add(ids, to: project.id)
            return !ids.isEmpty
        } isTargeted: { targeted = $0 }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(String(format: String(localized: "Project %@, %@"), project.name, counted(project.faceIDs.count, "font")))
        .contextMenu {
            Button("Delete Project", role: .destructive) { model.deleteProject(project.id) }
        }
    }
}
