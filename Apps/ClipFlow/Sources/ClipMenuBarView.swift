import SwiftUI
import AppKit
import FoundryUI

struct ClipMenuBarView: View {
    @ObservedObject var history: ClipHistory
    @Environment(\.openWindow) private var openWindow

    private var captureBinding: Binding<Bool> {
        Binding(get: { history.isCapturing }, set: { $0 ? history.startCapture() : history.pauseCapture() })
    }

    private var selection: Binding<UUID?> {
        Binding(get: { history.selectedID }, set: { history.select($0) })
    }

    /// The index only shows its empty state when the visible list is empty, so a selection never applies here.
    private var emptyState: ClipEmptyState {
        ClipEmptyState.resolve(
            clipCount: history.clips.count,
            visibleCount: history.visibleClips.count,
            isCapturing: history.isCapturing,
            hasSelection: true
        ) ?? .noMatches
    }

    /// Up and down move the selection through the visible list; Return copies the selected item back.
    private func recallKeys<Content: View>(_ content: Content) -> some View {
        content
            .onKeyPress(.upArrow) {
                history.selectPrevious()
                return .handled
            }
            .onKeyPress(.downArrow) {
                history.selectNext()
                return .handled
            }
            .onKeyPress(.return) {
                guard history.hasSelection else { return .ignored }
                history.copySelection()
                return .handled
            }
    }

    /// One row: text and time, an optional ⌘1–⌘9 badge for the first nine, then Copy and Pin.
    private func clipRow(_ clip: Clip, badge: String?) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                Text(clip.text).lineLimit(2)
                Text(clip.date, style: .time).font(.caption2).foregroundStyle(.foundrySecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if let badge {
                Text(badge)
                    .font(.caption2.monospaced())
                    .foregroundStyle(.foundrySecondary)
                    .accessibilityHidden(true)
            }
            Button("Copy") { history.copyBack(clip.id) }
                .buttonStyle(.borderless)
                .help("Copy this text back to the clipboard")
            Button {
                history.togglePinned(clip.id)
            } label: {
                Image(systemName: clip.pinned ? "pin.fill" : "pin")
            }
            .buttonStyle(.borderless)
            .help(clip.pinned ? String(localized: "Unpin item") : String(localized: "Pin item"))
            .accessibilityLabel(clip.pinned ? String(localized: "Unpin item") : String(localized: "Pin item"))
        }
        .padding(.vertical, 3)
        .tag(clip.id)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ClipAccessibility.rowLabel(for: clip))
        .accessibilityAction(named: "Copy") { history.copyBack(clip.id) }
        .accessibilityAction(named: clip.pinned ? String(localized: "Unpin") : String(localized: "Pin")) { history.togglePinned(clip.id) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Clipboard index").font(.headline)
                Spacer()
                Text("\(history.clips.count) of 100").font(.caption).monospacedDigit().foregroundStyle(.foundrySecondary)
            }

            TimelineView(.periodic(from: .now, by: 30)) { _ in
                let minutes = history.remainingMinutes()
                Toggle(isOn: captureBinding) {
                    Text(ClipAccessibility.captureTitle(isCapturing: history.isCapturing, remainingMinutes: minutes))
                }
                .toggleStyle(.switch)
                .accessibilityValue(ClipAccessibility.captureLabel(isCapturing: history.isCapturing, remainingMinutes: minutes))
            }
            Text(history.status)
                .font(.callout)
                .foregroundStyle(.foundrySecondary)
                .fixedSize(horizontal: false, vertical: true)

            recallKeys(
                TextField("Search history", text: $history.query)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityLabel("Search clipboard history")
            )
            Toggle("Pinned only", isOn: $history.pinnedOnly)

            if history.visibleClips.isEmpty {
                ClipEmptyStateView(state: emptyState, history: history)
                    .frame(maxHeight: .infinity)
            } else {
                recallKeys(List(selection: selection) {
                    ForEach(Array(history.visibleClips.enumerated()), id: \.element.id) { position in
                        clipRow(position.element, badge: ClipQuickCopy.badge(forVisibleIndex: position.offset))
                    }
                }
                .listStyle(.plain))
            }

            HStack {
                ClipClearMenu(history: history)
                Spacer()
                Button("Open full history…") { openWindow(id: "history") }
            }
        }
        .clipQuickCopyKeys(history)
        .padding(14)
        .frame(width: 400, height: 500)
    }
}
