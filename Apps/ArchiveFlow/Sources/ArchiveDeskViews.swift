import SwiftUI
// QuickLook together with SwiftUI provides quickLookPreview (the system's SwiftUI overlay for QuickLook).
import QuickLook
import FoundryCore
import FoundryUI

/// Add, Create and Inspect, with the reason Create is blocked written beside them.
struct ArchiveActionRow: View {
    let model: ArchiveDeskModel

    var body: some View {
        HStack(spacing: FoundrySpace.related) {
            Button("Add files", systemImage: "plus") { model.chooseFilesToAdd() }
                .disabled(!model.canAdd)
            Button("Create ZIP") { model.createZIP() }
                .disabled(!model.canCreate)
                .help(model.createHelp)
                .accessibilityHint(model.createHelp)
            Button("Inspect ZIP", systemImage: "doc.zipper") { model.chooseZIPToInspect() }
                .disabled(!model.canInspect)
            if model.job.result == nil, !model.selected.isEmpty, let reason = model.plan.blockingReason {
                // Status colour on the symbol only; the words stay primary (DESIGN.md §5).
                Label {
                    Text(reason).foregroundStyle(.primary)
                } icon: {
                    Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                }
            }
        }
    }
}

/// The file list before Create: sizes, per-row problems, and the removal controls.
struct ArchiveSelectionView: View {
    @Bindable var model: ArchiveDeskModel

    var body: some View {
        VStack(alignment: .leading, spacing: FoundrySpace.related) {
            Table(model.plan.rows, selection: $model.rowSelection) {
                TableColumn("Name") { row in
                    ArchiveRowName(row: row)
                }
                TableColumn("Size") { row in
                    Text(row.bytes.map { ManifestSummary.bytes(Int64($0)) } ?? "—").monospacedDigit()
                }
                .width(min: 70, ideal: 90)
            }
            .contextMenu(forSelectionType: URL.self) { ids in
                Button("Quick Look") { model.quickLook(ids) }
                Button("Show in Finder") { model.showInFinder(ids) }
                Divider()
                Button("Remove from List") { model.removeRows(ids) }
            }
            .onDeleteCommand { model.removeSelectedRows() }
            .quickLookPreview($model.previewURL, in: model.selected)
            .onKeyPress(.space) { model.pressSpace() ? .handled : .ignored }
            HStack(spacing: FoundrySpace.related) {
                Text(footer).font(.callout).foregroundStyle(.foundrySecondary).monospacedDigit()
                Spacer(minLength: FoundrySpace.related)
                Button("Remove") { model.removeSelectedRows() }
                    .disabled(!model.canRemove)
                Button("Clear List") { model.clearList() }
                    .disabled(!model.canClear)
            }
        }
    }

    private var footer: String {
        let count = model.plan.rows.count
        let total = ManifestSummary.bytes(Int64(model.plan.totalBytes))
        if count == 1 { return String(localized: "1 file · \(total)") }
        return String(localized: "\(count) files · \(total)")
    }
}

/// One file name, with its refusal reason underneath when Create would reject it.
private struct ArchiveRowName: View {
    let row: ArchivePlan.Row

    var body: some View {
        VStack(alignment: .leading, spacing: FoundrySpace.tight) {
            Text(row.name)
            if let issue = row.issue {
                Label {
                    Text(ArchivePlan.describe(issue)).foregroundStyle(.foundrySecondary)
                } icon: {
                    Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                }
                .font(.callout)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenLabel)
    }

    private var spokenLabel: String {
        guard let issue = row.issue else { return row.name }
        let problem = ArchivePlan.describe(issue)
        return String(localized: "\(row.name), \(problem)")
    }
}

/// The manifest of a created or inspected ZIP, with the extract and save actions beneath it.
struct ArchiveManifestView: View {
    let model: ArchiveDeskModel
    let result: ArchiveResult

    var body: some View {
        VStack(alignment: .leading, spacing: FoundrySpace.related) {
            Text("\(result.entries.count) archive entries · directory only")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            Text(ManifestSummary.summary(result.entries))
                .font(.callout).foregroundStyle(.foundrySecondary).monospacedDigit()
            Table(result.entries) {
                TableColumn("Entry") { entry in
                    Text(entry.name)
                        .textSelection(.enabled)
                        .accessibilityLabel(ManifestSummary.accessibilityLabel(entry))
                }
                TableColumn("Method") { entry in
                    Text(ManifestSummary.methodName(entry.method))
                }
                TableColumn("Saving") { entry in
                    Text(savingText(entry)).monospacedDigit()
                }
                .width(min: 70, ideal: 90)
                TableColumn("In archive") { entry in
                    Text(ManifestSummary.bytes(Int64(entry.compressedBytes))).monospacedDigit()
                }
                .width(min: 70, ideal: 90)
                TableColumn("Original") { entry in
                    Text(ManifestSummary.bytes(Int64(entry.uncompressedBytes))).monospacedDigit()
                }
                .width(min: 70, ideal: 90)
            }
            HStack(spacing: FoundrySpace.related) {
                Button("Extract flat files…", systemImage: "archivebox") { model.chooseFolderAndExtract() }
                    .disabled(!model.canExtract)
                if let folder = model.extraction.result {
                    Button("Reveal extracted folder") { UtilityPicker.reveal(folder) }
                }
                Text("Flat files only · new folder").foregroundStyle(.foundrySecondary)
            }
            if result.data != nil {
                HStack(spacing: FoundrySpace.related) {
                    Button("Save new ZIP…") { model.chooseDestinationAndSave() }
                        .buttonStyle(.borderedProminent)
                        .disabled(!model.canSave)
                    if let saved = model.saved {
                        Button("Reveal saved ZIP") { UtilityPicker.reveal(saved) }
                    }
                    if let check = model.savedCheck {
                        savedCheckLabel(check)
                    }
                }
            }
        }
    }

    /// Read-back status for the saved file. Colour sits on the symbol only; the words stay in text colour (DESIGN.md §5).
    /// A failure keeps its words in primary text so it reads as more urgent than a match.
    private func savedCheckLabel(_ check: SavedCheck) -> some View {
        Label {
            Text(ArchiveDeskModel.savedCheckText(check))
                .foregroundStyle(check.isMatch ? AnyShapeStyle(.foundrySecondary) : AnyShapeStyle(.primary))
        } icon: {
            Image(systemName: check.symbolName).foregroundStyle(check.isMatch ? Color.green : Color.orange)
        }
        .font(.callout)
    }

    private func savingText(_ entry: ZIPEntry) -> String {
        ManifestSummary.savingPercent(entry).map { "\($0)%" } ?? "—"
    }
}
