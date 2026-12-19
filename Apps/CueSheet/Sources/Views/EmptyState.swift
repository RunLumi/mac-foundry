import SwiftUI

/// Shown until a marker file is imported. Drag and drop works here as well as on the whole window.
struct EmptyState: View {
    let onImport: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "list.bullet.rectangle")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text("Import a marker file to start a cue sheet.")
                .font(.title2.weight(.semibold))
            Text("CSV or TSV with Name and Start, or a Pro Tools session text file.")
                .foregroundStyle(.secondary)
            Button("Import Markers…", action: onImport)
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("importMarkersEmpty")
                .padding(.top, 4)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(20)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("emptyState")
    }
}
