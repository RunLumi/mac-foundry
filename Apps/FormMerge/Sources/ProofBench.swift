import FoundryCore
import SwiftUI
import FoundryUI
import PDFKit
import FoundryMerge

/// The signature interaction: step through rows and see the template filled exactly as it will be written.
struct ProofBench: View {
    @Bindable var model: WorkspaceModel

    var body: some View {
        VStack(spacing: 0) {
            if model.template != nil {
                rowSlug
                Divider()
                ProofView(document: model.previewDocument, label: accessibilityLabel)
                Divider()
                footer
            } else {
                ContentUnavailableView {
                    Label("Lay a form on the table", systemImage: "doc.on.doc")
                } description: {
                    Text("Choose a fillable PDF, then a CSV. Each row becomes one finished PDF, made on this Mac.")
                } actions: {
                    Button("Choose Template PDF…") { model.pendingImport = .template }
                        .buttonStyle(.borderedProminent)
                }
            }
        }
    }

    /// The slip sheet on top of each collated set: which row, which file, what state.
    private var rowSlug: some View {
        HStack(spacing: 12) {
            Text(model.rowCount > 0 ? String(localized: "ROW \(model.previewRow)") : String(localized: "TEMPLATE"))
                .font(.headline.monospacedDigit())
                .foregroundStyle(Ink.onAccent)
                .padding(.horizontal, 10).padding(.vertical, 4)
                .background(Ink.accent, in: UnevenRoundedRectangle(bottomLeadingRadius: 6, bottomTrailingRadius: 6))
                .accessibilityElement(children: .combine)
                .accessibilityLabel(model.slugSummary)
            if model.rowCount > 0 {
                Button("Previous row", systemImage: "chevron.left") { model.step(-1) }
                    .labelStyle(.iconOnly)
                    .disabled(model.previewRow <= 1)
                Text("\(model.previewRow) of \(model.rowCount)").monospacedDigit()
                    .accessibilityLabel("Row \(model.previewRow) of \(model.rowCount)")
                Button("Next row", systemImage: "chevron.right") { model.step(1) }
                    .labelStyle(.iconOnly)
                    .disabled(model.previewRow >= model.rowCount)
                if let name = model.previewFileName() {
                    Text(name).font(.callout.monospaced()).lineLimit(1).truncationMode(.middle)
                        .foregroundStyle(.foundrySecondary)
                        .accessibilityLabel("Will be saved as \(name)")
                }
            } else {
                Text("Choose a CSV to fill this form row by row.").foregroundStyle(.foundrySecondary)
            }
            Spacer()
            rowState
        }
        .padding(.horizontal, 16).padding(.bottom, 8)
    }

    @ViewBuilder private var rowState: some View {
        if model.rowCount > 0 {
            if model.excludedRows.contains(model.previewRow) {
                StatusLabel(text: String(localized: "Excluded"), kind: .neutral)
            } else if !model.previewIssues.isEmpty {
                StatusLabel(text: String(localized: "\(model.previewIssues.count) problems, shown blank"), kind: .problem)
                    .help(model.previewIssues.map(\.message).joined(separator: "\n"))
            } else {
                StatusLabel(text: String(localized: "Row ready"), kind: .ready)
            }
        }
    }

    private var footer: some View {
        HStack {
            Text(footerText).font(.caption).foregroundStyle(.foundrySecondary)
            Spacer()
            if model.rowCount > 0 {
                Toggle("Include this row", isOn: Binding(
                    get: { !model.excludedRows.contains(model.previewRow) },
                    set: { model.setIncluded($0, row: model.previewRow) }))
                .disabled(model.isRunning)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 8)
    }

    private var footerText: String {
        guard model.rowCount > 0 else { return String(localized: "Blank template · fields listed in the Mapping tray") }
        let mode = model.settings.flattensOutput ? String(localized: "flattened (not editable)") : String(localized: "editable fields")
        return String(localized: "Exact output for this row · \(mode) · ⌘[ and ⌘] step through rows")
    }

    private var accessibilityLabel: String {
        model.rowCount > 0
            ? String(localized: "Preview of row \(model.previewRow) filled into the template")
            : String(localized: "Blank template preview")
    }
}

/// PDFKit's view, read-only: the preview document's fields are locked by the model.
struct ProofView: NSViewRepresentable {
    let document: PDFDocument?
    let label: String

    func makeNSView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displaysPageBreaks = true
        view.backgroundColor = .underPageBackgroundColor
        return view
    }

    func updateNSView(_ view: PDFView, context: Context) {
        if view.document !== document {
            let page = view.currentPage.flatMap { view.document?.index(for: $0) } ?? 0
            view.document = document
            if let document, page < document.pageCount, let target = document.page(at: page) { view.go(to: target) }
        }
        view.setAccessibilityLabel(label)
    }
}
