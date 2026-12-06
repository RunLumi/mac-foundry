import SwiftUI
import AppKit
import Combine
import FoundryUI

private struct Clip: Identifiable {
    let id = UUID()
    let text: String
    let date = Date()
    var pinned = false
}
@main struct ClipFlowApp: App {
    var body: some Scene { WindowGroup { ClipDesk().frame(minWidth: 640, minHeight: 420) }.defaultSize(width: 820, height: 550) }
}
struct ClipDesk: View {
    @State private var clips: [Clip] = []
    @State private var active = false
    @State private var lastChange = 0
    @State private var query = ""
    @State private var selection: UUID?
    @State private var status = "Capture is off."
    @State private var pinnedOnly = false
    @State private var deadline: ContinuousClock.Instant?
    @FocusState private var searchFocused: Bool
    private let timer = Timer.publish(every: 0.6, on: .main, in: .common).autoconnect()
    private var visible: [Clip] { clips.filter { (!pinnedOnly || $0.pinned) && (query.isEmpty || $0.text.localizedCaseInsensitiveContains(query)) } }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent copies").font(.title2.weight(.semibold))
                Spacer()
                Toggle("Capture for 15 min", isOn: $active).toggleStyle(.switch)
                    .onChange(of: active) { _, enabled in
                        lastChange = NSPasteboard.general.changeCount
                        deadline = enabled ? ContinuousClock.now + .seconds(900) : nil
                        status = enabled ? "Capturing new plain-text copies." : "Paused. Existing history remains until cleared or the window closes."
                    }
                Button("Clear history", role: .destructive) { clear() }.disabled(clips.isEmpty)
            }
            ProductNotice("Only while this window is open and capture is on. Known private clipboard markers are skipped, but some secrets may still be copied. Capture automatically pauses after 15 minutes. History is held in memory, not saved.")
            HSplitView {
                VStack(alignment: .leading, spacing: 8) {
                    TextField("Search history", text: $query).focused($searchFocused)
                    Toggle("Pinned only", isOn: $pinnedOnly)
                    List(visible, selection: $selection) { clip in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack { if clip.pinned { Image(systemName: "pin.fill").accessibilityLabel("Pinned") }; Text(clip.text).lineLimit(2) }
                            Text(clip.date, style: .time).font(.caption).foregroundStyle(.secondary)
                        }.padding(.vertical, 4).tag(clip.id)
                    }
                }.frame(minWidth: 240, idealWidth: 300)
                if let clip = clips.first(where: { $0.id == selection }) {
                    VStack(alignment: .leading, spacing: 12) {
                        ScrollView { Text(clip.text).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading) }
                        HStack {
                            Button("Copy again", systemImage: "doc.on.doc") {
                                UtilityPicker.copy(clip.text)
                                lastChange = NSPasteboard.general.changeCount
                                status = "Copied selected text."
                            }.buttonStyle(.borderedProminent)
                            Button(clip.pinned ? "Unpin" : "Pin") {
                                if let i = clips.firstIndex(where: { $0.id == clip.id }) {
                                    if !clips[i].pinned && clips.filter(\.pinned).count >= 20 { status = "At most 20 pinned items." }
                                    else { clips[i].pinned.toggle() }
                                }
                            }
                            Button("Remove from history") {
                                clips.removeAll { $0.id == clip.id }; selection = nil
                            }
                        }
                    }.padding(12).frame(minWidth: 280)
                } else {
                    ContentUnavailableView("Select a recent copy", systemImage: "clipboard", description: Text("Enable capture, then copy text in any app."))
                }
            }
            HStack {
                Text("\(clips.count) of 100 items · \(status)").font(.callout).foregroundStyle(.secondary)
                Spacer()
                Button("Find") { searchFocused = true }.keyboardShortcut("f", modifiers: .command)
            }
        }.padding(20).onReceive(timer) { _ in
            guard active else { return }
            if let deadline, ContinuousClock.now >= deadline { active = false }
            else { poll() }
        }
            .onDisappear { active = false; clear() }
    }
    private func clear() {
        clips.removeAll(); selection = nil; query = ""
        lastChange = NSPasteboard.general.changeCount
        status = "History cleared."
    }
    private func poll() {
        let board = NSPasteboard.general
        let count = board.changeCount
        guard count != lastChange else { return }
        lastChange = count
        let blocked = Set(["org.nspasteboard.ConcealedType", "org.nspasteboard.TransientType",
            "org.nspasteboard.AutoGeneratedType", "com.agilebits.onepassword"])
        guard !(board.types ?? []).contains(where: { blocked.contains($0.rawValue) }),
              let text = board.string(forType: .string), board.changeCount == count,
              !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              text.utf16.count <= 32_768 else { return }
        let previous = clips.first(where: { $0.text == text })
        clips.removeAll { $0.text == text }
        let clip = Clip(text: text, pinned: previous?.pinned ?? false); clips.insert(clip, at: 0)
        if let previous, selection == previous.id { selection = clip.id }
        while clips.count > 100, let i = clips.lastIndex(where: { !$0.pinned }) { clips.remove(at: i) }
        if let selection, !clips.contains(where: { $0.id == selection }) { self.selection = nil }
        status = "Captured new text."
    }
}
