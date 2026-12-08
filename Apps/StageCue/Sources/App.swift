import SwiftUI
import UniformTypeIdentifiers
import FoundryCore
import FoundryUI

@MainActor @Observable final class ShowState {
    var cues = [ShowCue(title: "Welcome", speaker: "Host", seconds: 120),
                ShowCue(title: "Keynote", speaker: "Guest speaker", seconds: 900),
                ShowCue(title: "Questions", speaker: "Moderator", seconds: 300)]
    var index = 0
    var lowerThird = true
    var blackout = false
    var warningSeconds = 30
    var showNextCue = true
    private var adjustment = 0
    private var wakeActivity: NSObjectProtocol?
    private var started: ContinuousClock.Instant?
    private var accumulated = 0.0
    var current: ShowCue? { cues.indices.contains(index) ? cues[index] : nil }
    var running: Bool { started != nil }
    var elapsed: Double { elapsed(at: .now) }
    func elapsed(at instant: ContinuousClock.Instant) -> Double {
        guard let started else { return accumulated }
        let duration = started.duration(to: instant).components
        return accumulated + Double(duration.seconds) + Double(duration.attoseconds) / 1e18
    }
    var remaining: Int { remaining(at: .now) }
    func remaining(at instant: ContinuousClock.Instant) -> Int {
        (current?.seconds ?? 0) + adjustment - Int(elapsed(at: instant))
    }
    var canMoveCurrentUp: Bool { !running && cues.indices.contains(index) && index > 0 }
    var canMoveCurrentDown: Bool { !running && cues.indices.contains(index) && index < cues.count - 1 }
    var next: ShowCue? { cues.indices.contains(index + 1) ? cues[index + 1] : nil }
    func addTime(_ seconds: Int) {
        let (sum, overflow) = adjustment.addingReportingOverflow(seconds)
        adjustment = overflow ? (seconds < 0 ? -86400 : 86400) : max(-86400, min(86400, sum))
    }
    func moveCurrentCue(to destination: Int) {
        guard !running, cues.indices.contains(index), cues.indices.contains(destination) else { return }
        cues.swapAt(index, destination)
        index = destination
    }
    private func releaseWakeActivity() {
        if let wakeActivity { ProcessInfo.processInfo.endActivity(wakeActivity); self.wakeActivity = nil }
    }
    func toggle(at instant: ContinuousClock.Instant = .now) {
        guard current != nil else { return }
        if running { accumulated = elapsed(at: instant); started = nil; releaseWakeActivity() }
        else {
            started = instant
            wakeActivity = ProcessInfo.processInfo.beginActivity(options: [.idleDisplaySleepDisabled, .idleSystemSleepDisabled], reason: "Active live-event confidence timer")
        }
    }
    func reset() { started = nil; accumulated = 0; adjustment = 0; releaseWakeActivity() }
    func select(_ value: Int) { guard cues.indices.contains(value) else { return }; reset(); index = value }
    func replace(_ value: [ShowCue]) { reset(); cues = value; index = 0 }
    func clockText() -> String { ShowClock.format(remaining: remaining) }
}

@main struct StageCueApp: App {
    @State private var show = ShowState()
    var body: some Scene {
        WindowGroup { OperatorView(show: show).frame(minWidth: 720, minHeight: 480).foundryDebugHooks().foundryIdentity(FoundryIdentity(symbol: "timer", red: 0.492, green: 0.353, blue: 0.84)) }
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
    @State private var editing = false
    @State private var editTitle = ""
    @State private var editSpeaker = ""
    @State private var editSeconds = 120
    @State private var replacingIndex: Int?
    @State private var exporting = false
    @State private var document: ExportDocument?
    var body: some View {
        HSplitView {
            VStack(alignment: .leading, spacing: 10) {
                WorkspaceTitle("Run of show")
                HStack {
                    Button("Import", systemImage: "folder") { importing = true }.disabled(show.running)
                    Button("Save CSV", systemImage: "square.and.arrow.up") {
                        document = ExportDocument(data: Data(ShowCSV.encode(show.cues).utf8)); exporting = true
                    }.disabled(show.running || show.cues.isEmpty)
                }
                HStack {
                    Button("Add cue", systemImage: "plus") { prepareEdit(nil) }.disabled(show.running)
                    Button("Edit", systemImage: "pencil") { prepareEdit(show.index) }.disabled(show.running || show.current == nil)
                    Button("Remove", systemImage: "minus") {
                        var cues = show.cues; cues.remove(at: show.index); show.replace(cues)
                    }.disabled(show.running || show.current == nil)
                }
                HStack {
                    Button("Move up", systemImage: "arrow.up") {
                        show.moveCurrentCue(to: show.index - 1)
                    }.disabled(!show.canMoveCurrentUp)
                    Button("Move down", systemImage: "arrow.down") {
                        show.moveCurrentCue(to: show.index + 1)
                    }.disabled(!show.canMoveCurrentDown)
                }
                Text("title,speaker,seconds").font(.caption.monospaced()).foregroundStyle(.foundrySecondary)
                List {
                    ForEach(Array(show.cues.enumerated()), id: \.element.id) { i, cue in
                        Button { show.select(i) } label: {
                            HStack {
                                Image(systemName: i == show.index ? "play.circle.fill" : "circle")
                                VStack(alignment: .leading) { Text(cue.title).bold(); Text(cue.speaker).foregroundStyle(.foundrySecondary) }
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
                        .foregroundStyle(show.remaining < 0 ? Color.red : show.remaining <= show.warningSeconds ? Color.orange : Color.primary)
                }
                HStack {
                    Button("Previous") { show.select(show.index - 1) }.disabled(show.index == 0 || show.running)
                    Button(show.running ? "Pause" : "Start") { show.toggle() }
                        .buttonStyle(.borderedProminent).keyboardShortcut(.space, modifiers: []).disabled(show.current == nil)
                    Button("Reset") { show.reset() }
                    Button("Next") { show.select(show.index + 1) }.disabled(show.index + 1 >= show.cues.count || show.running)
                }
                HStack {
                    Button("−30 s") { show.addTime(-30) }.disabled(show.current == nil)
                    Button("+30 s") { show.addTime(30) }.disabled(show.current == nil)
                    Stepper("Warning: \(show.warningSeconds)s", value: $show.warningSeconds, in: 5...180, step: 5)
                }
                if let next = show.next {
                    Text("Next: \(next.title) — \(next.speaker)").font(.callout).foregroundStyle(.foundrySecondary)
                }
                Toggle("Show next cue on monitor", isOn: $show.showNextCue)
                Toggle("Show speaker lower-third", isOn: $show.lowerThird)
                Toggle("Blackout monitor", isOn: $show.blackout)
                Button("Open confidence monitor", systemImage: "display") { openWindow(id: "monitor") }
                Text("Move the monitor window to an external display and enter full screen. Local display output only; no NDI integration.")
                    .font(.callout).foregroundStyle(.foundrySecondary).multilineTextAlignment(.center)
                Spacer()
            }.padding(24).frame(minWidth: 390)
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.commaSeparatedText, .plainText]) { result in
            do {
                let url = try result.get()
                let data = try BatchFiles.readBounded(url, maximum: 1_000_000)
                guard let input = String(data: data, encoding: .utf8) else { throw CocoaError(.fileReadCorruptFile) }
                let cues = try ShowCSV.parse(input)
                guard !cues.isEmpty else { throw ShowCSVError.invalidRow(2) }
                show.replace(cues)
            } catch { self.error = error.localizedDescription }
        }
        .fileExporter(isPresented: $exporting, document: document, contentType: .commaSeparatedText, defaultFilename: "Run-of-show") { result in
            if case .failure(let failure) = result { error = failure.localizedDescription }
            document = nil
        }
        .sheet(isPresented: $editing) {
            VStack(alignment: .leading, spacing: 14) {
                Text(replacingIndex == nil ? "New cue" : "Edit cue").font(.title2.bold())
                TextField("Session title", text: $editTitle)
                TextField("Speaker", text: $editSpeaker)
                TextField("Duration in seconds", value: $editSeconds, format: .number)
                HStack {
                    Spacer()
                    Button("Cancel") { editing = false }.keyboardShortcut(.cancelAction)
                    Button("Save") { saveEdit() }.keyboardShortcut(.defaultAction)
                        .disabled(editTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !(1...86400).contains(editSeconds))
                }
            }.padding(24).frame(width: 420)
        }
        .alert("Stage Cue", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK") { error = nil }
        } message: { Text(error ?? "") }
    }

    private func prepareEdit(_ index: Int?) {
        replacingIndex = index
        if let index, show.cues.indices.contains(index) {
            let cue = show.cues[index]
            editTitle = cue.title; editSpeaker = cue.speaker; editSeconds = cue.seconds
        } else { editTitle = ""; editSpeaker = ""; editSeconds = 120 }
        editing = true
    }
    private func saveEdit() {
        let cue = ShowCue(title: editTitle, speaker: editSpeaker, seconds: editSeconds)
        var cues = show.cues
        if let index = replacingIndex, cues.indices.contains(index) { cues[index] = cue }
        else { cues.append(cue) }
        show.replace(cues); editing = false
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
                                .foregroundStyle(show.remaining < 0 ? Color.red : show.remaining <= show.warningSeconds ? Color.orange : Color.white)
                        }
                        if show.lowerThird { Text(show.current?.speaker ?? "").font(.system(size: max(14, geo.size.height * 0.06))).lineLimit(1) }
                        if show.showNextCue, let next = show.next {
                            Text("NEXT  •  \(next.title)").font(.system(size: max(12, geo.size.height * 0.045))).foregroundStyle(.gray).lineLimit(1)
                        }
                    }.foregroundStyle(.white).padding(22)
                }
            }
        }.ignoresSafeArea()
    }
}
