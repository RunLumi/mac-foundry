import SwiftUI
import UniformTypeIdentifiers
import FoundryUI
import FoundryInvoice

/// The ledger desk: clients (left), the selected client's entries (centre), the live invoice (right).
struct LedgerDesk: View {
    @Bindable var model: BillableModel
    @State private var dropTargeted = false
    @Environment(\.undoManager) private var undoManager

    var body: some View {
        NavigationSplitView {
            ClientColumn(model: model)
                .navigationSplitViewColumnWidth(min: 220, ideal: 250, max: 320)
        } content: {
            Group {
                if model.selectedClient == nil { importInvitation } else { EntryLedger(model: model) }
            }
            .navigationSplitViewColumnWidth(min: 420, ideal: 560)
        } detail: {
            InvoicePreview(model: model)
                .frame(minWidth: 340)
        }
        .navigationTitle(model.selectedClient ?? "Billable")
        .toolbar { toolbar }
        .safeAreaInset(edge: .bottom) { statusLine }
        .dropDestination(for: URL.self) { urls, _ in
            guard let url = urls.first(where: { ["csv", "txt", "tsv"].contains($0.pathExtension.lowercased()) }) else {
                model.error = String(localized: "Drop a .csv time export (Toggl, Clockify, Harvest, Timing or similar).")
                return false
            }
            model.read(url)
            return true
        } isTargeted: { dropTargeted = $0 }
        .fileImporter(isPresented: $model.requestImport,
                      allowedContentTypes: [.commaSeparatedText, .tabSeparatedText, .plainText]) { result in
            switch result {
            case .success(let url): model.read(url)
            case .failure(let failure): model.error = failure.localizedDescription
            }
        }
        .fileExporter(isPresented: Binding(get: { model.exporterShown },
                                           set: { if !$0 { model.exporterDismissed() } }),
                      document: model.exportItem.map { ExportDocument(data: $0.data) },
                      contentType: model.exportItem?.type ?? .data,
                      defaultFilename: model.exportItem?.fileName) { model.finishExport($0) }
        .sheet(item: Binding(get: { model.pending.map(PendingBox.init) }, set: { if $0 == nil { model.pending = nil } })) { _ in
            MappingSheet(model: model)
        }
        .sheet(isPresented: $model.issuing) { IssueSheet(model: model) }
        .alert("Billable", isPresented: Binding(get: { model.error != nil }, set: { if !$0 { model.error = nil } })) {
            Button("OK") { model.error = nil }
        } message: { Text(model.error ?? "") }
        .overlay {
            if dropTargeted {
                RoundedRectangle(cornerRadius: 10).strokeBorder(Ledger.ink, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
                    .padding(6).allowsHitTesting(false)
            }
        }
        .onChange(of: model.message) { old, new in
            if LedgerAccessibility.shouldAnnounce(old: old, new: new), let new {
                AccessibilityNotification.Announcement(LedgerAccessibility.announcement(for: new)).post()
            }
        }
        .onAppear { model.undoManager = undoManager }
        .onChange(of: undoManager) { _, new in model.undoManager = new }
    }

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            Button("Import", systemImage: "square.and.arrow.down.on.square") { model.requestImport = true }
                .help("Import a time export CSV (⌘O)")
            Button("Issue Invoice", systemImage: "checkmark.seal") { model.issuing = true }
                .disabled(!model.canIssue)
                .help("Number this invoice, record it in the ledger and save the PDF (⌘↩)")
        }
    }

    private var importInvitation: some View {
        VStack(spacing: 14) {
            Image(systemName: "tablecells").font(.system(size: 40)).foregroundStyle(Ledger.ink)
                .accessibilityHidden(true)
            Text("Bring the time export you already have").font(Ledger.heading)
            Text("Drop a CSV from Toggl Track, Clockify, Harvest or Timing here, or choose one. Billable maps the columns, shows every row it cannot read, and turns the hours into an invoice. It does not track time itself.")
                .multilineTextAlignment(.center).foregroundStyle(.foundrySecondary).frame(maxWidth: 460)
            Button("Choose Time Export…") { model.requestImport = true }
                .buttonStyle(.borderedProminent).tint(Ledger.ink)
            if model.reading { ProgressView("Reading locally…").controlSize(.small) }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Ledger.paper)
    }

    private var statusLine: some View {
        HStack(spacing: 8) {
            if let problem = model.storeProblem {
                Label {
                    Text("Ledger not saved: \(problem)")
                } icon: {
                    Image(systemName: "exclamationmark.triangle").foregroundStyle(.orange)
                }
            } else if let message = model.message {
                Text(message).foregroundStyle(.foundrySecondary).lineLimit(1).textSelection(.enabled)
            } else {
                Text("Local only: files are read on this Mac; nothing is uploaded.").foregroundStyle(.foundrySecondary)
            }
            Spacer()
            if model.reading {
                ProgressView().controlSize(.small)
                Button("Cancel") { model.readTask?.cancel() }
            }
        }
        .font(.callout)
        .padding(.horizontal, 12).padding(.vertical, 6)
        .background(.bar)
    }
}

/// Identifiable wrapper so the mapping sheet can use `sheet(item:)`.
struct PendingBox: Identifiable {
    let pending: PendingImport
    var id: String { pending.fileName }
}
