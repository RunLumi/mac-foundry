import SwiftUI
import FoundryCompare
import FoundryUI

/// The proofreader's desk: two proof slips at the top, the marked-up galley in the middle,
/// numbered margin notes on the right, and a plain status line below.
struct BenchView: View {
    @State private var model = CompareModel()

    var body: some View {
        VStack(spacing: 0) {
            SlotBar(model: model)
            Divider()
            workspace
                .fileImporter(isPresented: $model.importingPair, allowedContentTypes: Desk.acceptedTypes,
                              allowsMultipleSelection: true) { outcome in
                    model.finishPairImport(outcome)
                }
                // A second exporter lives on this inner view; two exporters on one view conflict.
                .fileExporter(isPresented: $model.exportingCSV, document: model.csvDocument,
                              contentType: .commaSeparatedText, defaultFilename: model.csvExportName) { outcome in
                    if case .failure(let failure) = outcome { model.slotMessage = failure.localizedDescription }
                    model.csvDocument = nil
                }
            Divider()
            StatusLine(model: model)
        }
        .background(Desk.surface)
        .navigationTitle(title)
        .toolbar { toolbar }
        .focusedSceneValue(\.compareModel, model)
        .fileImporter(isPresented: importerShown, allowedContentTypes: Desk.acceptedTypes) { outcome in
            model.finishImport(outcome)
        }
        .fileExporter(isPresented: $model.exporting, document: model.exportDocument, contentType: .pdf,
                      defaultFilename: model.exportName) { outcome in
            if case .failure(let failure) = outcome { model.slotMessage = failure.localizedDescription }
            model.exportDocument = nil
        }
        .onChange(of: model.exportJob.result) { _, data in model.exportReady(data) }
        .onChange(of: model.job.result) { _, result in
            if let first = result?.changes.first { model.selected = first.id }
            if let result { ChangeNavigation.announce(ChangeNavigation.finished(result)) }
        }
        .alert("Redline could not finish", isPresented: errorShown) {
            if model.canRecompareAfterError {
                Button("Compare Again") { model.recompareAfterError() }
            }
            Button("OK") { model.dismissError() }
        } message: { Text(model.errorMessage ?? "") }
        .sheet(isPresented: $model.goingToChange) { GoToChangeSheet(model: model) }
        .onDisappear { model.cancel() }
        #if DEBUG
        .task { loadDemoIfRequested() }
        #endif
    }

    #if DEBUG
    /// `FOUNDRY_DEMO_ORIGINAL` / `FOUNDRY_DEMO_REVISED` load and compare a synthetic pair (Debug builds only).
    private func loadDemoIfRequested() {
        DebugSnapshot.scheduleIfRequested(after: .seconds(5))
        let env = ProcessInfo.processInfo.environment
        guard let original = env["FOUNDRY_DEMO_ORIGINAL"], let revised = env["FOUNDRY_DEMO_REVISED"] else { return }
        model.place(URL(fileURLWithPath: original), in: .original)
        model.place(URL(fileURLWithPath: revised), in: .revised)
        model.compare()
    }
    #endif

    @ViewBuilder private var workspace: some View {
        if model.job.busy || model.exportJob.busy {
            BusyDesk(model: model)
        } else if let result = model.result {
            HSplitView {
                RedlineGalley(result: result, selected: model.selected)
                    .frame(minWidth: 460, maxWidth: .infinity, maxHeight: .infinity)
                MarginNotes(result: result, selected: $model.selected, filter: $model.filter,
                            searchText: $model.searchText, focusRequest: model.searchFocusRequest)
                    .frame(minWidth: 260, idealWidth: 310, maxWidth: 380, maxHeight: .infinity)
            }
        } else {
            EmptyDesk(ready: model.canCompare, compare: { model.compare() }, drop: { urls in
                guard !model.isBusy else { return false }
                if urls.count == 1, let url = urls.first { return model.placeInFirstEmptySlot(url) }
                return model.placePair(urls)
            })
        }
    }

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        ToolbarItemGroup {
            Button("Compare", systemImage: "text.badge.checkmark") { model.compare() }
                .help("Compare the two versions (⌘R)")
                .disabled(!model.canCompare)
            Button("Previous Change", systemImage: "chevron.up") { model.step(-1) }
                .help("Previous change (⌘[)")
                .disabled(!model.hasChanges)
            Button("Next Change", systemImage: "chevron.down") { model.step(1) }
                .help("Next change (⌘])")
                .disabled(!model.hasChanges)
            Button("Export Redline PDF", systemImage: "square.and.arrow.up") { model.export() }
                .help("Export the redline as PDF (⌘E)")
                .disabled(!model.canExport)
        }
    }

    private var title: String {
        guard let result = model.result else { return "Redline" }
        return "\(result.original.name) → \(result.revised.name)"
    }

    private var importerShown: Binding<Bool> {
        Binding(get: { model.importing != nil }, set: { if !$0 { model.importing = nil } })
    }

    private var errorShown: Binding<Bool> {
        Binding(get: { model.errorMessage != nil }, set: { if !$0 { model.dismissError() } })
    }
}

struct BusyDesk: View {
    let model: CompareModel

    var body: some View {
        VStack(spacing: 14) {
            ProgressView()
            Text(model.job.busy ? model.job.status : model.exportJob.status)
                .font(.callout).foregroundStyle(.foundrySecondary)
            Button("Cancel", role: .cancel) { model.cancel() }
                .keyboardShortcut(.cancelAction)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct EmptyDesk: View {
    let ready: Bool
    let compare: () -> Void
    /// Receives files dropped on the desk; returns whether anything was placed.
    var drop: ([URL]) -> Bool = { _ in false }

    var body: some View {
        ContentUnavailableView {
            Label("Lay two versions on the desk", systemImage: "doc.on.doc")
        } description: {
            Text(String(localized: "Drop the original contract on the left slip and the revised one on the right, then Compare (⌘R). You can also drop both drafts on this desk at once; the older one becomes the original. Redline reads PDF, Word (.docx, .doc), RTF and plain text, marks every inserted, deleted and moved passage, and exports a redline PDF. Files are read on this Mac and never changed."))
        } actions: {
            Button("Compare", action: compare)
                .buttonStyle(.borderedProminent)
                .disabled(!ready)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .dropDestination(for: URL.self) { urls, _ in drop(urls) }
    }
}

struct StatusLine: View {
    let model: CompareModel

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 16) {
                counts
                Toggle("Treat curly and straight quotes as equal", isOn: Bindable(model).foldQuotes)
                    .toggleStyle(.checkbox)
                    .disabled(model.isBusy)
                Spacer(minLength: 8)
            }
            .font(.callout)
            ProductNotice(Desk.notice).font(.caption)
        }
        .padding(.horizontal, 16).padding(.vertical, 8)
    }

    @ViewBuilder private var counts: some View {
        if let summary = model.result?.summary {
            if let position = ChangeNavigation.position(selected: model.selected, in: model.result, filter: model.filter,
                                                        query: model.searchText) {
                Text(position).monospacedDigit().foregroundStyle(.foundrySecondary)
            }
            Text(RedlineText.counts(summary)).monospacedDigit()
            Text("+\(summary.wordsAdded) / −\(summary.wordsRemoved) words").monospacedDigit()
                .foregroundStyle(.foundrySecondary)
                .accessibilityLabel("\(summary.wordsAdded) words added, \(summary.wordsRemoved) words removed")
        } else {
            Text(model.slotMessage ?? String(localized: "Not compared yet")).foregroundStyle(.foundrySecondary)
        }
    }
}
