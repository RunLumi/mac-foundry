import SwiftUI
import AppKit
import UniformTypeIdentifiers
import FoundryUI
import FoundryDocuments

@main struct PrintPreflightApp: App {
    init() {
        TelemetryRuntime.start()
    }

    var body: some Scene {
        WindowGroup {
            PreflightWorkspace()
                .frame(minWidth: 760, minHeight: 500)
                .foundryDebugHooks()
                .foundryIdentity(FoundryIdentity(symbol: "viewfinder", red: 0.189, green: 0.482, blue: 0.55))
        }
        .defaultSize(width: 1000, height: 680)
        .commands { CommandMenu("Proof") { ProofMenu() } }
        Settings {
            TelemetrySettingsPane()
        }
    }
}

struct PreflightWorkspace: View {
    @State private var files: [URL] = []
    @State private var findings: [PreflightFinding] = []
    @State private var bleed = 3.0
    @State private var targetWidth = 0.0
    @State private var targetHeight = 0.0
    @State private var checkedCriteria = ""
    @State private var warningsOnly = false
    @State private var importing = false
    @State private var exporting = false
    @State private var report: ExportDocument?
    @State private var busy = false
    @State private var error: String?
    @State private var work: Task<Void, Never>?
    @State private var client = ""
    @State private var dropMessage: String?
    @State private var hovering = false
    @State private var selection: PreflightFinding.ID?
    @State private var reportName = "Preflight-Review"
    @State private var inspectedBleed = 3.0
    private let engine = PreflightEngine()

    private var profileProblem: String? {
        ProfileCheck.problem(bleed: bleed, width: targetWidth, height: targetHeight)
    }

    private var commandState: ProofCommandState {
        ProofCommandState.make(fileCount: files.count, findingCount: findings.count,
                               busy: busy, profileValid: profileProblem == nil,
                               warningCount: visibleFindings.filter { $0.level == .warning }.count,
                               hasSelection: selectedFinding != nil)
    }

    private var groups: [FindingGroup] { FindingGroups.group(findings, hideInfo: warningsOnly) }

    /// Findings in on-screen order, so stepping follows what the list shows.
    private var visibleFindings: [PreflightFinding] { groups.flatMap(\.findings) }

    private var selectedFinding: PreflightFinding? {
        guard let selection else { return nil }
        return visibleFindings.first { $0.id == selection }
    }

    private var presetBinding: Binding<TrimPreset> {
        Binding(
            get: { TrimPreset.matching(width: targetWidth, height: targetHeight) },
            set: { preset in
                if let size = preset.size {
                    targetWidth = size.width
                    targetHeight = size.height
                }
            })
    }

    private var proofActions: ProofActions {
        ProofActions(
            state: commandState,
            add: { importing = true },
            inspect: { inspect() },
            cancel: { work?.cancel() },
            export: { makeReport() },
            clear: { clearSelection() },
            nextWarning: { stepWarning(forward: true) },
            previousWarning: { stepWarning(forward: false) },
            copyFinding: { copySelectedFinding() })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            WorkspaceTitle(String(localized: "Print Preflight"),
                           subtitle: String(localized: "Proofing bench for PDF page geometry"))
            ProductNotice(String(localized: "Checks PDF page geometry on this Mac. This does not certify print readiness."))
            selectionRow
            dropNotice
            trimRow
            TextField("Client / job reference (optional)", text: $client)
                .accessibilityLabel("Client or job reference, optional")
            if busy { ProgressView("Inspecting locally…") }
            results
            footer
        }
        .foundryWorkspace()
        .overlay { if hovering { dropOutline } }
        .dropDestination(for: URL.self) { urls, _ in acceptDrop(urls) } isTargeted: { hovering = $0 && !busy }
        .focusedSceneValue(\.proofActions, proofActions)
        .onChange(of: bleed) { _, _ in if !busy { findings = [] } }
        .onChange(of: targetWidth) { _, _ in if !busy { findings = [] } }
        .onChange(of: targetHeight) { _, _ in if !busy { findings = [] } }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.pdf, .folder], allowsMultipleSelection: true) { result in
            do {
                files = try result.get()
                findings = []
                dropMessage = nil
            } catch { self.error = error.localizedDescription }
        }
        .fileExporter(isPresented: $exporting, document: report, contentType: .pdf, defaultFilename: reportName) { result in
            if case .failure(let failure) = result { error = failure.localizedDescription }
        }
        .alert("Preflight", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK") { error = nil }
        } message: { Text(error ?? "") }
        .onDisappear { work?.cancel() }
    }

    private var selectionRow: some View {
        HStack {
            Button("Choose PDFs or folders", systemImage: "folder") { importing = true }
                .disabled(!commandState.canAdd)
            Text("\(files.count) selected").foregroundStyle(.foundrySecondary)
            if !files.isEmpty {
                Button("Clear", systemImage: "xmark.circle") { clearSelection() }
                    .buttonStyle(.borderless)
                    .disabled(!commandState.canClear)
            }
            Spacer()
            Text("Minimum bleed")
            TextField("mm", value: $bleed, format: .number).frame(width: 65).disabled(busy)
                .accessibilityLabel("Minimum bleed in millimetres")
            Text("mm")
            Button("Inspect", systemImage: "doc.text.magnifyingglass") { inspect() }
                .buttonStyle(.borderedProminent)
                .disabled(!commandState.canInspect)
            if busy { Button("Cancel") { work?.cancel() } }
        }
    }

    @ViewBuilder private var dropNotice: some View {
        if let dropMessage {
            Label(dropMessage, systemImage: "exclamationmark.circle")
                .font(.callout).foregroundStyle(.foundrySecondary)
        }
    }

    private var trimRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Target trim (optional)")
                Picker("Trim preset", selection: presetBinding) {
                    ForEach(TrimPreset.allCases) { Text($0.title).tag($0) }
                }
                .labelsHidden()
                .frame(width: 150)
                .accessibilityLabel("Trim preset")
                TextField("Width", value: $targetWidth, format: .number).frame(width: 72)
                    .accessibilityLabel("Target trim width in millimetres")
                Text("×")
                TextField("Height", value: $targetHeight, format: .number).frame(width: 72)
                    .accessibilityLabel("Target trim height in millimetres")
                Text("mm").foregroundStyle(.foundrySecondary)
                Spacer()
                Toggle("Hide informational results", isOn: $warningsOnly)
            }
            .disabled(busy)
            if let profileProblem {
                Label(profileProblem, systemImage: "exclamationmark.triangle")
                    .font(.callout).foregroundStyle(.foundrySecondary)
                    .accessibilityLabel(profileProblem)
            }
        }
    }

    @ViewBuilder private var results: some View {
        if findings.isEmpty {
            WorkspaceEmptyState(
                String(localized: "No findings yet"),
                systemImage: "doc.text.magnifyingglass",
                detail: String(localized: "Choose or drop PDFs or a job folder, then check effective page boxes against the job specification."))
                .frame(maxHeight: .infinity)
        } else {
            HStack(spacing: 0) {
                List(selection: $selection) {
                    ForEach(Array(groups.enumerated()), id: \.offset) { _, group in
                        Section {
                            ForEach(group.findings) { FindingRow(finding: $0).tag($0.id) }
                        } header: {
                            Text(verbatim: FindingGroups.header(group)).font(.headline)
                        }
                    }
                }
                .onCopyCommand {
                    guard let line = selectedFinding?.line else { return [] }
                    return [NSItemProvider(object: line as NSString)]
                }
                Divider()
                GeometryInspector(
                    finding: selectedFinding,
                    url: selectedFinding.flatMap { FindingLocator.url(for: $0.file, in: files) },
                    requiredMM: inspectedBleed)
                    .frame(width: 280)
            }
        }
    }

    private var footer: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                if !findings.isEmpty {
                    Text(verbatim: FindingGroups.summary(findings)).foregroundStyle(.foundrySecondary)
                }
                Text("Unchecked properties are listed in each file's NOT CHECKED row.")
                    .font(.caption).foregroundStyle(.foundrySecondary)
            }
            Spacer()
            Button("Export review PDF", systemImage: "square.and.arrow.up") { makeReport() }
                .disabled(!commandState.canExport)
        }
    }

    private var dropOutline: some View {
        RoundedRectangle(cornerRadius: 10)
            .strokeBorder(Color.secondary, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
            .allowsHitTesting(false)
    }

    private func acceptDrop(_ urls: [URL]) -> Bool {
        guard !busy else { return false }
        let result = FileSelection.liveAdding(urls, to: files)
        let added = result.files.count > files.count
        if added {
            files = result.files
            findings = []
        }
        dropMessage = FileSelection.refusalMessage(result.refusedNames)
        return added
    }

    private func stepWarning(forward: Bool) {
        if let next = WarningStepper.step(from: selection, in: visibleFindings, forward: forward) {
            selection = next
        }
    }

    private func copySelectedFinding() {
        guard let line = selectedFinding?.line else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(line, forType: .string)
    }

    private func clearSelection() {
        selection = nil
        files = []
        findings = []
        dropMessage = nil
    }

    private func inspect() {
        busy = true
        selection = nil
        findings = []
        dropMessage = nil
        let input = files, mm = bleed, w = targetWidth, h = targetHeight
        inspectedBleed = mm
        checkedCriteria = ReportCriteria.line(bleed: mm, width: w, height: h)
        work = Task {
            defer { busy = false }
            do { findings = try await engine.inspect(input, minimumBleedMM: mm, targetWidthMM: w, targetHeightMM: h) }
            catch is CancellationError {} catch { self.error = error.localizedDescription }
        }
    }

    private func makeReport() {
        do {
            let data = try PreflightReviewReport.make(client: client, criteria: checkedCriteria, findings: findings)
            report = ExportDocument(data: data)
            reportName = ReportCriteria.fileName(reference: client, date: Date())
            exporting = true
        } catch { self.error = error.localizedDescription }
    }
}
