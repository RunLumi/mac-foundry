import SwiftUI
import AppKit
import FoundryCore
import FoundryUI

@main struct PhotoTidyApp: App {
    var body: some Scene { WindowGroup { TabView {
            DuplicateDesk().tabItem { Label("Exact duplicates", systemImage: "doc.on.doc") }
            SimilarDesk().tabItem { Label("Similar photos", systemImage: "photo.on.rectangle") }
        }.frame(minWidth: 720, minHeight: 480) }.defaultSize(width: 960, height: 640) }
}
struct DuplicateDesk: View {
    @State private var job = UtilityJob<[DuplicateGroup]>()
    @State private var selection: String?
    @State private var folderName = ""
    @State private var scannedFolder: URL?
    @State private var cleanupJob = UtilityJob<PhotoTidyTrashResult>()
    @State private var pendingCleanup: PhotoTidyCleanupCandidate?
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Duplicate photo review").font(.title2.weight(.semibold))
                    Text(folderName.isEmpty ? "Choose a folder of images" : folderName).foregroundStyle(.secondary)
                }
                Spacer()
                Button("Scan folder", systemImage: "folder") {
                    guard let root = UtilityPicker.folder() else { return }
                    folderName = root.lastPathComponent; scannedFolder = root; selection = nil; pendingCleanup = nil
                    cleanupJob.reset()
                    job.run("Comparing image sizes and SHA-256 hashes…") { try UtilityFiles.exactImageDuplicates(in: root) }
                }.buttonStyle(.borderedProminent).keyboardShortcut("o", modifiers: .command)
                    .disabled(job.busy || cleanupJob.busy || pendingCleanup != nil)
            }
            ProductNotice("Exact duplicates are candidates, not deletion advice. Choose one file and confirm before moving it to Finder Trash. PhotoTidy checks that its bytes still match the scan.")
            if let groups = job.result {
                if groups.isEmpty {
                    ContentUnavailableView("No exact duplicates found", systemImage: "checkmark.seal", description: Text("Within the scanned scope only."))
                } else {
                    HSplitView {
                        List(groups, selection: $selection) { group in
                            VStack(alignment: .leading) {
                                Text("\(group.files.count) matching files").font(.headline)
                                Text(group.duplicateBytes, format: .byteCount(style: .file)).foregroundStyle(.secondary)
                            }.tag(group.id)
                        }.frame(minWidth: 230)
                        if let group = groups.first(where: { $0.id == selection }) {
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
                                                guard let scannedFolder else { return }
                                                pendingCleanup = PhotoTidyCleanupCandidate(
                                                    file: file,
                                                    accessRoot: scannedFolder,
                                                    expectedSHA256: group.id,
                                                    duplicateGroupCount: group.files.count
                                                )
                                            }
                                            .buttonStyle(.borderless)
                                            .disabled(job.busy || cleanupJob.busy)
                                            .accessibilityLabel("Move \(file.url.lastPathComponent) to Finder Trash")
                                            .accessibilityHint("Requires confirmation and a fresh exact-byte check.")
                                        }
                                    }.padding(.vertical, 4)
                                }
                            }.padding(12).frame(minWidth: 300)
                        } else { ContentUnavailableView("Select a match group", systemImage: "photo.on.rectangle.angled") }
                    }
                    Text("Estimated redundant logical bytes: \(groups.reduce(Int64(0)) { $0 + $1.duplicateBytes }.formatted(.byteCount(style: .file)))")
                        .font(.callout).foregroundStyle(.secondary)
                }
            } else { ContentUnavailableView("Your images stay yours", systemImage: "photo.on.rectangle.angled", description: Text("Select a folder. Review matches before making any changes in Finder.")) }
            if let result = cleanupJob.result {
                Text("\(result.fileName) moved to Finder Trash. Restore it there before emptying the Trash.")
                    .font(.callout).foregroundStyle(.secondary)
            }
            UtilityJobStatus(job)
            if cleanupJob.busy || !cleanupJob.status.isEmpty || cleanupJob.error != nil {
                UtilityJobStatus(cleanupJob)
            }
        }.padding(20)
            .confirmationDialog(
                "Move \(pendingCleanup?.file.url.lastPathComponent ?? "this file") to Finder Trash?",
                isPresented: Binding(
                    get: { pendingCleanup != nil },
                    set: { if !$0 { pendingCleanup = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Move to Trash", role: .destructive) { startTrash() }
                Button("Cancel", role: .cancel) { pendingCleanup = nil }
            } message: {
                Text("Only this chosen file will move, and only if its current bytes still match the exact-duplicate scan. It goes to Finder Trash, not permanent deletion.")
            }
            .onChange(of: cleanupJob.result?.fileName) { _, result in
                guard result != nil else { return }
                selection = nil
                job.reset()
            }
            .onDisappear {
                pendingCleanup = nil
                job.cancel()
                cleanupJob.cancel()
            }
    }

    private func startTrash() {
        guard let candidate = pendingCleanup else { return }
        pendingCleanup = nil
        cleanupJob.run("Rechecking the chosen image before moving it to Trash…", publishesExternalChanges: true) {
            guard let result = try PhotoTidyCleanup.moveToTrash(
                candidate.file,
                accessRoot: candidate.accessRoot,
                expectedSHA256: candidate.expectedSHA256,
                duplicateGroupCount: candidate.duplicateGroupCount,
                confirmed: true,
                mover: SystemPhotoTidyTrashMover()
            ) else {
                throw PhotoTidyCleanupError.couldNotVerify
            }
            return result
        }
    }
}

struct SimilarDesk: View {
    @State private var job = UtilityJob<VisualScan>()
    @State private var selected: String?
    @State private var threshold = 6
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Compare similar photos").font(.title2.weight(.semibold))
                Spacer()
                Picker("Sensitivity", selection: $threshold) {
                    Text("Strict").tag(3); Text("Normal").tag(6); Text("Broad").tag(10)
                }.fixedSize().disabled(job.busy).onChange(of: threshold) { _, _ in job.reset(); selected = nil }
                Button("Scan images", systemImage: "folder") {
                    guard let folder = UtilityPicker.folder() else { return }
                    let limit = threshold; selected = nil
                    job.run("Comparing bounded visual fingerprints…") { try PhotoSimilarity.scan(folder, threshold: limit) }
                }.buttonStyle(.borderedProminent).disabled(job.busy)
            }
            ProductNotice("Visual similarity is a heuristic, not proof of duplicates. Different images can match. Review both photos; nothing is deleted.")
            if let scan = job.result {
                Text("\(scan.examined) examined · \(scan.skipped) skipped · \(scan.pairs.count) candidate pairs\(scan.truncated ? " · more matches omitted" : "")")
                    .foregroundStyle(.secondary)
                HSplitView {
                    List(scan.pairs, selection: $selected) { pair in
                        VStack(alignment: .leading) {
                            Text(pair.first.file.url.lastPathComponent).lineLimit(1)
                            Text(pair.second.file.url.lastPathComponent).lineLimit(1).foregroundStyle(.secondary)
                            Text("Fingerprint distance: \(pair.distance)").font(.caption)
                        }.tag(pair.id)
                    }.frame(minWidth: 230)
                    if let pair = scan.pairs.first(where: { $0.id == selected }) {
                        HStack(alignment: .top, spacing: 16) {
                            photo(pair.first); photo(pair.second)
                        }.padding().frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else { ContentUnavailableView("Select a pair", systemImage: "photo.on.rectangle") }
                }
            } else { ContentUnavailableView("Find visual lookalikes", systemImage: "photo.on.rectangle.angled", description: Text("Select a folder with up to 1,000 still images.")) }
            UtilityJobStatus(job)
        }.padding(20).onDisappear { job.cancel() }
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
