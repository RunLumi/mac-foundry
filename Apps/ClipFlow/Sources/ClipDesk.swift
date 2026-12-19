import SwiftUI
import AppKit
import FoundryUI

struct ClipDesk: View {
    @ObservedObject var history: ClipHistory
    @FocusState private var searchFocused: Bool

    private var selection: Binding<UUID?> {
        Binding(get: { history.selectedID }, set: { history.select($0) })
    }

    private var captureBinding: Binding<Bool> {
        Binding(get: { history.isCapturing }, set: { $0 ? history.startCapture() : history.pauseCapture() })
    }

    /// Shown in the reading pane when no clip is selected. Falls back to the selection prompt, which is what applies here.
    private var emptyState: ClipEmptyState {
        ClipEmptyState.resolve(
            clipCount: history.clips.count,
            visibleCount: history.visibleClips.count,
            isCapturing: history.isCapturing,
            hasSelection: history.hasSelection
        ) ?? .nothingSelected
    }

    private func factsRow(for clip: Clip) -> some View {
        let facts = ClipFacts(text: clip.text)
        return VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 8) {
                Label(facts.kind.title, systemImage: facts.kind.systemImage)
                Text(facts.summary)
            }
            HStack(spacing: 8) {
                if clip.copyCount > 1 {
                    Text(ClipCount.copiedTimes(clip.copyCount))
                }
                Text("Last copied at \(clip.date, style: .time)")
            }
            if let note = facts.edgeWhitespaceNote {
                Label(note, systemImage: "exclamationmark.circle")
                    .foregroundStyle(.primary)
            }
        }
        .font(.caption)
        .foregroundStyle(.foundrySecondary)
        .monospacedDigit()
        .accessibilityElement(children: .combine)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                WorkspaceTitle(String(localized: "Recent copies"))
                Spacer()
                TimelineView(.periodic(from: .now, by: 30)) { _ in
                    let minutes = history.remainingMinutes()
                    Toggle(isOn: captureBinding) {
                        Text(ClipAccessibility.captureTitle(isCapturing: history.isCapturing, remainingMinutes: minutes))
                    }
                    .toggleStyle(.switch)
                    .accessibilityIdentifier("clip.captureToggle")
                    .accessibilityValue(ClipAccessibility.captureLabel(isCapturing: history.isCapturing, remainingMinutes: minutes))
                }
                ClipClearMenu(history: history)
            }
            ProductNotice(String(localized: "Capture starts only when you turn it on. The menu-bar icon shows when it is active. Capture pauses after 15 minutes. History stays in memory until you clear it or quit ClipFlow. Known private clipboard markers are skipped; other secrets may still be captured."))
            HSplitView {
                VStack(alignment: .leading, spacing: 8) {
                    TextField("Search history", text: $history.query).accessibilityLabel("Search history")
                        .focused($searchFocused)
                    Toggle("Pinned only", isOn: $history.pinnedOnly)
                    List(history.visibleClips, selection: selection) { clip in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                if clip.pinned { Image(systemName: "pin.fill").accessibilityLabel("Pinned") }
                                Text(clip.text).lineLimit(2)
                            }
                            Text(clip.date, style: .time).font(.caption).foregroundStyle(.foundrySecondary)
                        }
                        .padding(.vertical, 4)
                        .tag(clip.id)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(ClipAccessibility.rowLabel(for: clip))
                        .accessibilityAction(named: "Copy") { history.copyBack(clip.id) }
                        .accessibilityAction(named: clip.pinned ? String(localized: "Unpin") : String(localized: "Pin")) { history.togglePinned(clip.id) }
                        .accessibilityAction(named: "Remove from history") { history.remove(clip.id) }
                    }
                    .onDeleteCommand { history.removeSelection() }
                    .onKeyPress(.return) {
                        guard history.hasSelection else { return .ignored }
                        history.copySelection()
                        return .handled
                    }
                }
                .frame(minWidth: 240, idealWidth: 300)

                if let clip = history.selectedClip {
                    VStack(alignment: .leading, spacing: 12) {
                        factsRow(for: clip)
                        ScrollView {
                            Text(clip.text)
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        HStack {
                            Button("Copy again", systemImage: "doc.on.doc") {
                                history.copyBack(clip.id)
                            }
                            .buttonStyle(.borderedProminent)
                            if ClipTrim.trimmed(clip.text) != nil {
                                Button("Copy Trimmed", systemImage: "scissors") {
                                    history.copyBack(clip.id, trimmed: true)
                                }
                                .help("Copy without leading or trailing spaces and line breaks. The saved item is not changed.")
                            }
                            Button(clip.pinned ? String(localized: "Unpin") : String(localized: "Pin")) { history.togglePinned(clip.id) }
                            Button("Remove from history", role: .destructive) { history.remove(clip.id) }
                        }
                    }
                    .padding(12)
                    .frame(minWidth: 280)
                } else {
                    ClipEmptyStateView(state: emptyState, history: history)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            HStack {
                Text(ClipCount.itemsOfLimit(history.clips.count) + " · " + history.status)
                    .font(.callout).foregroundStyle(.foundrySecondary)
                if history.canUndoRemove {
                    Button("Undo") { history.undoRemove() }
                        .buttonStyle(.link)
                }
                Spacer()
            }
        }
        .clipQuickCopyKeys(history)
        .foundryWorkspace()
        .onChange(of: history.searchFocusToken) { _, _ in searchFocused = true }
        .onDisappear { history.mainWindowDidClose() }
    }
}
