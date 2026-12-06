import SwiftUI
import FoundryCore
import FoundryUI

@main struct PhotoTidyApp: App {
    var body: some Scene { WindowGroup { DuplicateDesk().frame(minWidth: 720, minHeight: 480) }.defaultSize(width: 960, height: 640) }
}
struct DuplicateDesk: View {
    @State private var job = UtilityJob<[DuplicateGroup]>()
    @State private var selection: String?
    @State private var folderName = ""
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
                    folderName = root.lastPathComponent; selection = nil
                    job.run("Comparing image sizes and SHA-256 hashes…") { try UtilityFiles.exactImageDuplicates(in: root) }
                }.buttonStyle(.borderedProminent).keyboardShortcut("o", modifiers: .command).disabled(job.busy)
            }
            ProductNotice("Read-only exact duplicates, not visually similar photos. No file is removed.")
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
                                        Button("Reveal in Finder") { UtilityPicker.reveal(file.url) }
                                    }.padding(.vertical, 4)
                                }
                            }.padding(12).frame(minWidth: 300)
                        } else { ContentUnavailableView("Select a match group", systemImage: "photo.on.rectangle.angled") }
                    }
                    Text("Estimated redundant logical bytes: \(groups.reduce(Int64(0)) { $0 + $1.duplicateBytes }.formatted(.byteCount(style: .file)))")
                        .font(.callout).foregroundStyle(.secondary)
                }
            } else { ContentUnavailableView("Your images stay yours", systemImage: "photo.on.rectangle.angled", description: Text("Select a folder. Review matches before making any changes in Finder.")) }
            UtilityJobStatus(job)
        }.padding(20).onDisappear { job.cancel() }
    }
}
