import SwiftUI
import FoundryUI
import AppKit
import FoundryCore
import FoundryMerge

struct ResultsTray: View {
    @Bindable var model: WorkspaceModel
    @Binding var exportingLog: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if model.isRunning, let progress = model.progress {
                ProgressView(value: progress.fraction) {
                    Text("Merging row \(min(progress.completed + 1, progress.total)) of \(progress.total)…")
                } currentValueLabel: {
                    Text("\(progress.completed) of \(progress.total) done").monospacedDigit()
                }
                Button("Cancel") { model.cancel() }
                Text("Cancelling stops before the next row. Files already written stay; a combined PDF is not saved.")
                    .font(.caption).foregroundStyle(.foundrySecondary)
            }
            if let summary = model.summary {
                summaryView(summary)
            } else if !model.isRunning {
                ContentUnavailableView("No merge yet", systemImage: "tray",
                                       description: Text("Results, with each row's file or problem, appear here."))
            }
        }
        .padding(12)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    @ViewBuilder private func summaryView(_ summary: MergeSummary) -> some View {
        StatusLabel(text: summary.headline, kind: headlineKind(summary))
        Text(summary.flattened ? "Flattened output: fields are no longer editable." : "Editable output: values checked by reopening each file with PDFKit.")
            .font(.caption).foregroundStyle(.foundrySecondary)
        HStack {
            Button("Reveal in Finder", systemImage: "folder") { reveal(summary) }
                .disabled(summary.writtenFiles.isEmpty)
            Button("Export Log…", systemImage: "square.and.arrow.up") { exportingLog = true }
        }
        List(summary.results) { result in
            HStack(alignment: .firstTextBaseline) {
                Text("Row \(result.row)").monospacedDigit().frame(width: 70, alignment: .leading)
                StatusLabel(text: result.outcome.detail, kind: kind(result.outcome))
                    .lineLimit(2)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Row \(result.row), \(result.outcome.status): \(result.outcome.detail)")
        }
    }

    private func reveal(_ summary: MergeSummary) {
        NSWorkspace.shared.activateFileViewerSelecting(Self.revealTargets(for: summary))
    }

    /// Selecting hundreds of files in Finder is unusable, so a large run reveals its folder instead.
    static func revealTargets(for summary: MergeSummary) -> [URL] {
        let files = summary.writtenFiles
        return files.count <= 200 ? files : [summary.folder]
    }

    private func headlineKind(_ summary: MergeSummary) -> StatusLabel.Kind {
        if summary.failedCount > 0 { return .problem }
        if summary.wasCancelled || summary.notRunCount > 0 { return .warning }
        return .ready
    }

    private func kind(_ outcome: RowOutcome) -> StatusLabel.Kind {
        switch outcome {
        case .written, .combined: .ready
        case .failed: .problem
        case .notRun: .neutral
        }
    }
}
