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
    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        WindowGroup("Stage Cue for Mac") {
            OperatorView(show: show)
                .frame(minWidth: 720, minHeight: 480)
                .foundryDebugHooks()
                .foundryIdentity(FoundryIdentity(symbol: "timer", red: 0.492, green: 0.353, blue: 0.84))
        }
        .commands { ShowCommands() }
        Window("Confidence Monitor", id: "monitor") {
            ConfidenceView(show: show).frame(minWidth: 480, minHeight: 270)
        }
        Settings {
            TelemetrySettingsPane()
        }
    }
}
struct OperatorView: View {
    @Bindable var show: ShowState
    @Environment(\.openWindow) private var openWindow
    @State private var importing = false
    @State private var error: String?
    @State private var editing = false
    @State private var editor = CueEditor()
    @State private var exporting = false
    @State private var document: ExportDocument?

    private var commandState: OperatorCommandState {
        OperatorCommandState.make(
            isRunning: show.running,
            hasCurrent: show.current != nil,
            cueCount: show.cues.count,
            canPrevious: show.canSelectPrevious,
            canNext: show.canSelectNext)
    }

    private var schedule: ShowSchedule { ShowSchedule(cues: show.cues) }

    private var actions: OperatorActions {
        OperatorActions(
            state: commandState,
            toggle: { show.toggle() },
            reset: { show.reset() },
            previous: { show.select(show.index - 1) },
            next: { show.select(show.index + 1) },
            subtract30: { show.addTime(-30) },
            add30: { show.addTime(30) },
            toggleBlackout: { show.blackout.toggle() },
            openMonitor: { openWindow(id: "monitor") },
            importCSV: { importing = true },
            exportCSV: {
                document = ExportDocument(data: show.csvData)
                exporting = true
            })
    }

    var body: some View {
        HSplitView {
            VStack(alignment: .leading, spacing: 10) {
                WorkspaceTitle(String(localized: "Run of show"))
                Text(ShowText.scheduleSummary(cueCount: show.cues.count, totalSeconds: schedule.totalSeconds))
                    .font(.caption).foregroundStyle(.foundrySecondary)
                HStack {
                    Button("Import", systemImage: "folder") { importing = true }.disabled(show.running)
                    Button("Save CSV", systemImage: "square.and.arrow.up") {
                        document = ExportDocument(data: show.csvData); exporting = true
                    }.disabled(show.running || show.cues.isEmpty)
                }
                HStack {
                    Button("Add cue", systemImage: "plus") { prepareEdit(nil) }.disabled(show.running)
                    Button("Edit", systemImage: "pencil") { prepareEdit(show.index) }.disabled(show.running || show.current == nil)
                    Button("Remove", systemImage: "minus") {
                        show.removeCurrent()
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
                                VStack(alignment: .trailing) {
                                    Text(ShowText.duration(seconds: cue.seconds)).monospacedDigit()
                                    Text(ShowText.startOffsetBadge(seconds: schedule.startOffset(of: i)))
                                        .font(.caption).monospacedDigit().foregroundStyle(.foundrySecondary)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .disabled(show.running)
                        .accessibilityLabel(ShowText.cueRow(
                            title: cue.title, speaker: cue.speaker, seconds: cue.seconds, isCurrent: i == show.index,
                            plannedStart: schedule.startOffset(of: i)))
                    }
                }
            }.padding(18).frame(minWidth: 270)
            VStack(spacing: 20) {
                Text(show.current?.title ?? String(localized: "No cue")).font(.title.bold())
                TimelineView(.periodic(from: .now, by: 0.2)) { _ in
                    VStack(spacing: 4) {
                        Text(show.clockText()).font(.system(size: 66, weight: .bold, design: .monospaced))
                            .foregroundStyle(show.clockTone.color(normal: .primary))
                            .accessibilityLabel(ShowText.clockStatus(remaining: show.remaining))
                        if ClockTone.showsOvertimeLabel(remaining: show.remaining) {
                            Text(ShowText.overtimeLabel).font(.caption.bold())
                                .foregroundStyle(ClockTone.overtime.color(normal: .primary))
                        }
                    }
                }
                HStack {
                    Button("Previous") { show.select(show.index - 1) }.disabled(!show.canSelectPrevious)
                    Button(show.running ? String(localized: "Pause") : String(localized: "Start")) { show.toggle() }
                        .buttonStyle(.borderedProminent).keyboardShortcut(.space, modifiers: []).disabled(!commandState.canToggle)
                    Button("Reset") { show.reset() }
                    Button("Next") { show.select(show.index + 1) }.disabled(!show.canSelectNext)
                }
                HStack {
                    Button("−30 s") { show.addTime(-30) }.disabled(!commandState.canAdjust)
                    Button("+30 s") { show.addTime(30) }.disabled(!commandState.canAdjust)
                    Stepper(ShowText.warning(seconds: show.warningSeconds), value: $show.warningSeconds, in: 5...180, step: 5)
                }
                if let next = show.next {
                    Text(ShowText.nextCue(title: next.title, speaker: next.speaker))
                        .font(.callout).foregroundStyle(.foundrySecondary)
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
        .focusedSceneValue(\.operatorActions, actions)
        .fileImporter(isPresented: $importing, allowedContentTypes: [.commaSeparatedText, .plainText]) { result in
            do {
                try show.importCues(from: result.get())
            } catch { self.error = error.localizedDescription }
        }
        .fileExporter(isPresented: $exporting, document: document, contentType: .commaSeparatedText, defaultFilename: "Run-of-show") { result in
            if case .failure(let failure) = result { error = failure.localizedDescription }
            document = nil
        }
        .sheet(isPresented: $editing) {
            CueEditorSheet(editor: $editor, cancel: { editing = false }, save: { saveEdit() })
        }
        .alert("Stage Cue", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK") { error = nil }
        } message: { Text(error ?? "") }
    }

    private func prepareEdit(_ index: Int?) {
        editor.prepare(index, in: show.cues)
        editing = true
    }
    private func saveEdit() {
        show.replace(editor.saving(into: show.cues)); editing = false
    }
}
struct CueEditorSheet: View {
    @Binding var editor: CueEditor
    let cancel: () -> Void
    let save: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(editor.title).font(.title2.bold())
            TextField("Session title", text: $editor.cueTitle)
            TextField("Speaker", text: $editor.speaker)
            TextField("Duration in seconds", value: $editor.seconds, format: .number)
            HStack {
                Spacer()
                Button("Cancel") { cancel() }.keyboardShortcut(.cancelAction)
                Button("Save") { save() }.keyboardShortcut(.defaultAction)
                    .disabled(!editor.canSave)
            }
        }.padding(24).frame(width: 420)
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
                        Text(show.current?.title ?? String(localized: "Stand by")).font(.system(size: ConfidenceLayout.titleSize(height: geo.size.height), weight: .semibold)).lineLimit(2)
                        TimelineView(.periodic(from: .now, by: 0.2)) { _ in
                            VStack(spacing: 6) {
                                Text(show.clockText())
                                    .font(.system(size: ConfidenceLayout.clockSize(height: geo.size.height), weight: .bold, design: .monospaced))
                                    .minimumScaleFactor(0.3).lineLimit(1)
                                    .foregroundStyle(show.clockTone.color(normal: .white))
                                if ClockTone.showsOvertimeLabel(remaining: show.remaining) {
                                    Text(ShowText.overtimeLabel)
                                        .font(.system(size: ConfidenceLayout.nextSize(height: geo.size.height), weight: .bold))
                                        .foregroundStyle(ClockTone.overtime.color(normal: .white))
                                        .lineLimit(1)
                                }
                            }
                        }
                        if show.lowerThird { Text(show.current?.speaker ?? "").font(.system(size: ConfidenceLayout.speakerSize(height: geo.size.height))).lineLimit(1) }
                        if show.showNextCue, let next = show.next {
                            Text(ShowText.monitorNext(title: next.title))
                                .font(.system(size: ConfidenceLayout.nextSize(height: geo.size.height)))
                                .foregroundStyle(.gray).lineLimit(1)
                        }
                    }.foregroundStyle(.white).padding(22)
                }
            }
        }.ignoresSafeArea()
    }
}
