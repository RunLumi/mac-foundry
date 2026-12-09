import SwiftUI
import AppKit
import FoundryCore
import FoundryUI

@main struct PhotoTidyApp: App {
    var body: some Scene { WindowGroup { TabView {
            DuplicateDesk().tabItem { Label("Exact duplicates", systemImage: "doc.on.doc") }
            SimilarDesk().tabItem { Label("Similar photos", systemImage: "photo.on.rectangle") }
        }.frame(minWidth: 720, minHeight: 480).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "photo.on.rectangle.angled", red: 0.415, green: 0.402, blue: 0.75)) }.defaultSize(width: 960, height: 640) }
}
struct DuplicateDesk: View {
    @State private var model = DuplicateReviewModel()
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                WorkspaceTitle("Duplicate photo review", subtitle: model.subtitle)
                Spacer()
                Button("Scan folder", systemImage: "folder") {
                    guard let root = UtilityPicker.folder() else { return }
                    model.startScan(root)
                }.buttonStyle(.borderedProminent).keyboardShortcut("o", modifiers: .command)
                    .disabled(model.scanDisabled)
            }
            ProductNotice("Exact duplicates are candidates, not deletion advice. Choose one file and confirm before moving it to Finder Trash. PhotoTidy checks that its bytes still match the scan.")
            if let groups = model.job.result {
                if groups.isEmpty {
                    WorkspaceEmptyState("No exact duplicates found", systemImage: "checkmark.seal", detail: "Within the scanned scope only.")
                } else {
                    HSplitView {
                        List(groups, selection: $model.selection) { group in
                            VStack(alignment: .leading) {
                                Text("\(group.files.count) matching files").font(.headline)
                                Text(group.duplicateBytes, format: .byteCount(style: .file)).foregroundStyle(.secondary)
                            }.tag(group.id)
                        }.frame(minWidth: 230)
                        if let group = model.selectedGroup(in: groups) {
                            VStack(alignment: .leading) {
                                Text("Identical file bytes at scan time").font(.headline)
                                List(group.files) { file in
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text(file.url.lastPathComponent).fontWeight(.medium)
                                        Text(file.url.path).font(.caption).foregroundStyle(.secondary).textSelection(.enabled)
                                        HStack {
                                            Button("Reveal in Finder") { UtilityPicker.reveal(file.url) }
                                            Spacer(minLength: 8)
                                            Button("Move to Trash…", systemImage: "trash") {
                                                model.requestTrash(of: file, in: group)
                                            }
                                            .buttonStyle(.borderless)
                                            .disabled(model.trashDisabled)
                                            .accessibilityLabel("Move \(file.url.lastPathComponent) to Finder Trash")
                                            .accessibilityHint("Requires confirmation and a fresh check that another exact copy remains.")
                                        }
                                    }.padding(.vertical, 4)
                                }
                            }.padding(12).frame(minWidth: 300)
                        } else { WorkspaceEmptyState("Select a match group", systemImage: "photo.on.rectangle.angled") }
                    }
                    Text(PhotoTidyText.redundantBytesSummary(groups))
                        .font(.callout).foregroundStyle(.secondary)
                }
            } else { WorkspaceEmptyState("Your images stay yours", systemImage: "photo.on.rectangle.angled", detail: "Select a folder. Review matches before making any changes in Finder.") }
            if let result = model.cleanupJob.result {
                Text(PhotoTidyText.trashedMessage(for: result))
                    .font(.callout).foregroundStyle(.secondary)
            }
            UtilityJobStatus(model.job)
            if model.showsCleanupStatus {
                UtilityJobStatus(model.cleanupJob)
            }
        }.foundryWorkspace()
            .confirmationDialog(
                PhotoTidyText.trashDialogTitle(fileName: model.pendingCleanup?.file.url.lastPathComponent),
                isPresented: Binding(
                    get: { model.pendingCleanup != nil },
                    set: { if !$0 { model.cancelTrash() } }
                ),
                titleVisibility: .visible
            ) {
                Button("Move to Trash", role: .destructive) { model.confirmTrash() }
                Button("Cancel", role: .cancel) { model.cancelTrash() }
            } message: {
                Text("Only this chosen file will move, and only while another unchanged exact copy remains in the selected folder. It goes to Finder Trash, not permanent deletion.")
            }
            .onChange(of: model.cleanupJob.result?.fileName) { _, result in
                model.cleanupResultChanged(result)
            }
            .onDisappear { model.disappear() }
    }
}

struct SimilarDesk: View {
    @State private var model = SimilarReviewModel()
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                WorkspaceTitle("Compare similar photos")
                Spacer()
                Picker("Sensitivity", selection: $model.threshold) {
                    Text("Strict").tag(3); Text("Normal").tag(6); Text("Broad").tag(10)
                }.fixedSize().disabled(model.job.busy).onChange(of: model.threshold) { _, _ in model.thresholdChanged() }
                Button("Scan images", systemImage: "folder") {
                    guard let folder = UtilityPicker.folder() else { return }
                    model.startScan(folder)
                }.buttonStyle(.borderedProminent).disabled(model.scanDisabled)
            }
            ProductNotice("Visual similarity is a heuristic, not proof of duplicates. Different images can match. Review both photos; nothing is deleted.")
            if let scan = model.job.result {
                Text(PhotoTidyText.similarSummary(scan))
                    .foregroundStyle(.secondary)
                HSplitView {
                    List(scan.pairs, selection: $model.selected) { pair in
                        VStack(alignment: .leading) {
                            Text(pair.first.file.url.lastPathComponent).lineLimit(1)
                            Text(pair.second.file.url.lastPathComponent).lineLimit(1).foregroundStyle(.secondary)
                            Text("Fingerprint distance: \(pair.distance)").font(.caption)
                        }.tag(pair.id)
                    }.frame(minWidth: 230)
                    if let pair = model.selectedPair(in: scan) {
                        HStack(alignment: .top, spacing: 16) {
                            photo(pair.first); photo(pair.second)
                        }.padding().frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else { WorkspaceEmptyState("Select a pair", systemImage: "photo.on.rectangle") }
                }
            } else { WorkspaceEmptyState("Find visual lookalikes", systemImage: "photo.on.rectangle.angled", detail: "Select a folder with up to 1,000 still images.") }
            UtilityJobStatus(model.job)
        }.foundryWorkspace().onDisappear { model.disappear() }
    }
    private func photo(_ photo: VisualPhoto) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if let image = NSImage(data: photo.thumbnail) {
                Image(nsImage: image).resizable().scaledToFit().frame(maxWidth: .infinity, maxHeight: 240)
                    .accessibilityLabel(photo.file.url.lastPathComponent)
            }
            Text(photo.file.url.lastPathComponent).lineLimit(2).textSelection(.enabled)
            Text(photo.file.bytes, format: .byteCount(style: .file)).foregroundStyle(.secondary)
            Button("Reveal in Finder") { UtilityPicker.reveal(photo.file.url) }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}
