import SwiftUI
import FoundryUI

/// "Largest folders" summary: the top four immediate subfolders of the scanned root, each a link that
/// filters the file table to that folder.
struct LargestFoldersSummary: View {
    let folders: [ReclaimFolderShare]
    let select: (ReclaimFolderShare) -> Void

    var body: some View {
        Text("Largest folders · logical bytes").font(.caption).foregroundStyle(.foundrySecondary)
        HStack(alignment: .top, spacing: 16) {
            ForEach(Array(folders.prefix(4))) { item in
                VStack(alignment: .leading, spacing: 4) {
                    Button(item.name) { select(item) }.buttonStyle(.link)
                        .accessibilityLabel(ReclaimText.typeSummary(name: item.name, bytes: item.bytes))
                    Text(item.bytes, format: .byteCount(style: .file)).monospacedDigit()
                    ProgressView(value: ReclaimFolders.barFraction(item, in: folders), total: 1)
                        .accessibilityHidden(true)
                }.frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

/// Second filter row: "Untouched for" and the removable folder token, plus the note that the age filter
/// hides files without a modification date.
struct AgeAndFolderFilters: View {
    @Binding var untouchedMonths: Int
    let selectedFolder: ReclaimFolderShare?
    let clearFolder: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Picker("Untouched for", selection: $untouchedMonths) {
                Text("Any time").tag(0)
                Text("6 months").tag(6)
                Text("1 year").tag(12)
                Text("2 years").tag(24)
            }.fixedSize()
            if let selectedFolder {
                Button(action: clearFolder) {
                    Label(ReclaimText.folderFilter(selectedFolder.name), systemImage: "xmark.circle.fill")
                }
                .buttonStyle(.bordered)
                .accessibilityLabel(ReclaimText.removeFolderFilter(selectedFolder.name))
            }
            Spacer()
        }
        if untouchedMonths != 0 {
            Text("Files without a modification date are hidden by this filter.")
                .font(.caption).foregroundStyle(.foundrySecondary)
        }
    }
}
