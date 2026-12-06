import SwiftUI
import UniformTypeIdentifiers
import FoundryCore

@MainActor @Observable final class ShowState {
    var cues = [ShowCue(title: "Welcome", speaker: "Host", seconds: 120),
                ShowCue(title: "Keynote", speaker: "Guest speaker", seconds: 900),
                ShowCue(title: "Questions", speaker: "Moderator", seconds: 300)]
    var index = 0
    var lowerThird = true
    var blackout = false
    private var started: ContinuousClock.Instant?
    private var accumulated = 0.0
    var current: ShowCue? { cues.indices.contains(index) ? cues[index] : nil }
    var running: Bool { started != nil }
    var elapsed: Double {
        guard let started else { return accumulated }
        let duration = started.duration(to: ContinuousClock.now).components
        return accumulated + Double(duration.seconds) + Double(duration.attoseconds) / 1e18
    }
    var remaining: Int { (current?.seconds ?? 0) - Int(elapsed) }
    func toggle() {
        guard current != nil else { return }
        if running { accumulated = elapsed; started = nil }
        else { started = .now }
    }
    func reset() { started = nil; accumulated = 0 }
    func select(_ value: Int) { guard cues.indices.contains(value) else { return }; reset(); index = value }
    func replace(_ value: [ShowCue]) { reset(); cues = value; index = 0 }
    func clockText() -> String {
        let seconds = abs(remaining)
        return (remaining < 0 ? "+" : "") + String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

@main struct StageCueApp: App {
    @State private var show = ShowState()
    var body: some Scene {
        WindowGroup { OperatorView(show: show).frame(minWidth: 720, minHeight: 480) }
        Window("Confidence Monitor", id: "monitor") {
            ConfidenceView(show: show).frame(minWidth: 480, minHeight: 270)
        }
    }
}
struct OperatorView: View {
    @Bindable var show: ShowState
    @Environment(\.openWindow) private var openWindow
    @State private var importing = false
    @State private var error: String?
    var body: some View {
        HSplitView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Run of show").font(.title2.bold())
                Button("Import CSV", systemImage: "folder") { importing = true }.disabled(show.running)
                Text("title,speaker,seconds").font(.caption.monospaced()).foregroundStyle(.secondary)
                List {
                    ForEach(Array(show.cues.enumerated()), id: \.element.id) { i, cue in
                        Button { show.select(i) } label: {
                            HStack {
                                Image(systemName: i == show.index ? "play.circle.fill" : "circle")
                                VStack(alignment: .leading) { Text(cue.title).bold(); Text(cue.speaker).foregroundStyle(.secondary) }
                                Spacer()
                                Text("\(cue.seconds)s").monospacedDigit()
                            }
                        }.buttonStyle(.plain).disabled(show.running)
                    }
                }
            }.padding(18).frame(minWidth: 270)
            VStack(spacing: 20) {
                Text(show.current?.title ?? "No cue").font(.title.bold())
                TimelineView(.periodic(from: .now, by: 0.2)) { _ in
                    Text(show.clockText()).font(.system(size: 66, weight: .bold, design: .monospaced))
                        .foregroundStyle(show.remaining < 0 ? Color.red : show.remaining <= 30 ? Color.orange : Color.primary)
                }
                HStack {
                    Button("Previous") { show.select(show.index - 1) }.disabled(show.index == 0)
                    Button(show.running ? "Pause" : "Start") { show.toggle() }
                        .buttonStyle(.borderedProminent).keyboardShortcut(.space, modifiers: []).disabled(show.current == nil)
                    Button("Reset") { show.reset() }
                    Button("Next") { show.select(show.index + 1) }.disabled(show.index + 1 >= show.cues.count)
                }
                Toggle("Show speaker lower-third", isOn: $show.lowerThird)
                Toggle("Blackout monitor", isOn: $show.blackout)
                Button("Open confidence monitor", systemImage: "display") { openWindow(id: "monitor") }
                Text("Move the monitor window to an external display and enter full screen. Local display output only; no NDI integration.")
                    .font(.callout).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Spacer()
            }.padding(24).frame(minWidth: 390)
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.commaSeparatedText, .plainText]) { result in
            do {
                let url = try result.get()
                let data = try LocalFiles.withAccess(to: url) { try Data(contentsOf: $0) }
                guard data.count <= 1_000_000, let input = String(data: data, encoding: .utf8) else { throw CocoaError(.fileReadCorruptFile) }
                let cues = try ShowCSV.parse(input)
                guard !cues.isEmpty else { throw ShowCSVError.invalidRow(2) }
                show.replace(cues)
            } catch { self.error = error.localizedDescription }
        }
        .alert("CSV import failed", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK") { error = nil }
        } message: { Text(error ?? "") }
    }
}
struct ConfidenceView: View {
    let show: ShowState
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black
                if !show.blackout {
                    VStack(spacing: 12) {
                        Text(show.current?.title ?? "Stand by").font(.system(size: max(18, geo.size.height * 0.075), weight: .semibold)).lineLimit(2)
                        TimelineView(.periodic(from: .now, by: 0.2)) { _ in
                            Text(show.clockText())
                                .font(.system(size: max(32, geo.size.height * 0.32), weight: .bold, design: .monospaced))
                                .minimumScaleFactor(0.3).lineLimit(1)
                                .foregroundStyle(show.remaining < 0 ? Color.red : show.remaining <= 30 ? Color.orange : Color.white)
                        }
                        if show.lowerThird { Text(show.current?.speaker ?? "").font(.system(size: max(14, geo.size.height * 0.06))).lineLimit(1) }
                    }.foregroundStyle(.white).padding(22)
                }
            }
        }.ignoresSafeArea()
    }
}
