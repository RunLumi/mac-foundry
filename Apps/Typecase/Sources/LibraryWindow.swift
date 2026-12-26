import FoundryCore
import SwiftUI
import UniformTypeIdentifiers
import FoundryUI
import FoundryFonts

enum SidebarItem: Hashable {
    case allFonts, problems, licences
    case project(UUID)
}

extension SidebarItem {
    @MainActor func title(in model: LibraryModel) -> String {
        switch self {
        case .allFonts: String(localized: "All Fonts")
        case .problems: String(localized: "Problems")
        case .licences: String(localized: "Licences")
        case .project(let id): model.project(id)?.name ?? String(localized: "Project")
        }
    }
}

struct LibraryWindow: View {
    @Environment(LibraryModel.self) private var model
    @State private var sidebar: SidebarItem? = .allFonts
    @State private var selectedFaces = Set<String>()
    @State private var selectedLicence: UUID?
    @State private var showInspector = true

    var body: some View {
        @Bindable var model = model
        NavigationSplitView {
            CaseSidebar(selection: $sidebar)
                .navigationSplitViewColumnWidth(min: 220, ideal: 250, max: 320)
        } detail: {
            VStack(spacing: 0) {
                detail
                StatusStrip()
            }
            .inspector(isPresented: $showInspector) {
                InspectorPane(sidebar: sidebar, faceIDs: selectedFaces, licenceID: selectedLicence)
                    .inspectorColumnWidth(min: 260, ideal: 300, max: 380)
            }
        }
        .navigationTitle(title)
        .toolbar { toolbar }
        .fileImporter(isPresented: $model.importRequested, allowedContentTypes: [.folder, .font],
                      allowsMultipleSelection: true) { result in
            switch result {
            case .success(let urls): model.addSources(urls)
            case .failure(let failure): model.error = failure.localizedDescription
            }
        }
        .onChange(of: model.newProjectRequested) { _, requested in
            guard requested else { return }
            model.newProjectRequested = false
            sidebar = .project(model.newProject().id)
        }
        .onChange(of: sidebar) { selectedFaces = []; selectedLicence = nil }
        .onChange(of: selectedFaces) { _, faces in model.selectedFaceIDs = faces }
        .alert("Typecase", isPresented: Binding(get: { model.error != nil }, set: { if !$0 { model.error = nil } })) {
            Button("OK") { model.error = nil }
        } message: { Text(model.error ?? "") }
    }

    @ViewBuilder private var detail: some View {
        switch sidebar {
        case .allFonts, nil: FontCaseView(selection: $selectedFaces)
        case .problems: ProblemsView(selection: $selectedFaces)
        case .licences: LicenceLedger(selection: $selectedLicence)
        case .project(let id):
            if model.project(id) != nil { ProjectDrawer(projectID: id, selection: $selectedFaces) }
            else { ContentUnavailableView(String(localized: "Project removed"), systemImage: "tray") }
        }
    }

    private var title: String { (sidebar ?? .allFonts).title(in: model) }

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            Button("Add Fonts", systemImage: "folder.badge.plus") { model.importRequested = true }
                .help("Add font files or folders. Files stay where they are.")
                .disabled(model.scanning)
            Button("Inspector", systemImage: "sidebar.trailing") { showInspector.toggle() }
                .help("Show or hide the inspector")
        }
    }
}

/// Bottom status line: real counts and the current job, with cancel.
struct StatusStrip: View {
    @Environment(LibraryModel.self) private var model
    var body: some View {
        HStack(spacing: 10) {
            if model.scanning, let progress = model.scanProgress {
                if progress.total > 0 {
                    ProgressView(value: progress.fraction).frame(width: 140)
                        .accessibilityLabel("Scan progress")
                        .accessibilityValue("\(progress.completed) of \(counted(progress.total, "file"))")
                    Text("\(progress.completed) of \(counted(progress.total, "file")) scanned").monospacedDigit()
                } else {
                    ProgressView().controlSize(.small)
                    Text("Listing font files…")
                }
                Button("Stop") { model.cancelScan() }
            } else {
                Text(model.status.isEmpty ? "\(counted(model.faces.count, "face")) in the case · processed on this Mac" : model.status)
                    .lineLimit(1).truncationMode(.middle)
            }
            Spacer()
            Text("\(counted(model.activeProjects.count, "project")) active this session").foregroundStyle(.foundrySecondary)
        }
        .font(.callout)
        .padding(.horizontal, 12).padding(.vertical, 6)
        .background(.bar)
    }
}
