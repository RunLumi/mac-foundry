import AppKit
import SwiftUI
import FoundryUI
import UniformTypeIdentifiers

/// One description window: the deed on the left, the plat and its verdict on the right.
struct Workspace: View {
    @Binding var document: TraverseDocument
    var fileURL: URL?
    @State private var session = CheckSession()
    @State private var editor = EditorController()
    @State private var alert: AlertContent?
    @State private var dropTargeted = false

    var body: some View {
        HSplitView {
            descriptionPane
                .frame(minWidth: TraverseStyle.paneMinWidth, idealWidth: 480)
            platPane
                .frame(minWidth: TraverseStyle.platMinWidth, idealWidth: 700)
        }
        .frame(minWidth: 860, minHeight: 540)
        .toolbar { toolbar }
        .foundryDebugHooks()
        .focusedSceneValue(\.traverseActions, actions)
        .onAppear {
            session.update(text: document.text, threshold: document.threshold)
            #if DEBUG
            if let raw = ProcessInfo.processInfo.environment["FOUNDRY_DEMO_SELECT"], let index = Int(raw) {
                Task { try? await Task.sleep(for: .milliseconds(400)); session.selectedCall = index }
            }
            #endif
        }
        .onChange(of: document.text) { _, text in session.update(text: text, threshold: document.threshold) }
        .onChange(of: document.threshold) { _, threshold in session.update(text: document.text, threshold: threshold) }
        .onDisappear { session.cancel() }
        .onDrop(of: [.fileURL], isTargeted: $dropTargeted) { providers in
            guard let provider = providers.first else { return false }
            _ = provider.loadObject(ofClass: URL.self) { url, _ in
                guard let url else { return }
                Task { @MainActor in importDescription(from: url) }
            }
            return true
        }
        .overlay {
            if dropTargeted {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(TraverseStyle.accent, style: StrokeStyle(lineWidth: 3, dash: [8, 5]))
                    .padding(6)
                    .allowsHitTesting(false)
            }
        }
        .alert(alert?.title ?? "", isPresented: Binding(get: { alert != nil }, set: { if !$0 { alert = nil } })) {
            Button("OK") { alert = nil }
        } message: {
            Text(alert?.message ?? "")
        }
    }

    // MARK: Panes

    private var descriptionPane: some View {
        VStack(spacing: 0) {
            PaneHeader(title: "Description") {
                if !session.calls.isEmpty {
                    Text(callCountText)
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
            Divider()
            ZStack(alignment: .topLeading) {
                DescriptionEditor(text: $document.text, calls: session.calls, issues: session.check?.parsed.issues ?? [],
                                  selectedCall: session.selectedCall, controller: editor) { location in
                    if let index = session.callIndex(containing: location) { session.selectedCall = index }
                }
                if document.text.isEmpty { emptyPrompt }
            }
            if let issues = session.check?.parsed.issues, !issues.isEmpty {
                Divider()
                NeedsAttention(issues: issues, text: document.text)
            }
        }
        .background(Color(nsColor: .textBackgroundColor))
    }

    private var emptyPrompt: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Paste a legal description")
                .font(.title3.weight(.semibold))
            Text("Bearings and distances are found as you type, and the parcel is drawn to scale. Or import a text, RTF, Word or PDF file with ⇧⌘I, or drop one here. Your files never leave this Mac.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Button("Import Description…") { chooseImport() }
                    .accessibilityIdentifier("import-description")
                Button("Try the Sample") { editor.replaceAll(with: SampleDescription.text, actionName: "Insert Sample") }
                    .accessibilityIdentifier("insert-sample")
            }
        }
        .padding(18)
        .frame(maxWidth: 420, alignment: .leading)
    }

    private var platPane: some View {
        VStack(spacing: 0) {
            PaneHeader(title: "Plat") {
                if let check = session.check, check.closure != nil {
                    Text("drawn to scale · north up")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Divider()
            PlatView(check: session.check, session: session)
                .accessibilityIdentifier("plat")
            Divider()
            ClosureStamp(check: session.check, suggestions: session.suggestions, isCurrent: isCurrent,
                         failure: session.failure, apply: apply, select: selectBoundaryCall)
                .accessibilityIdentifier("closure-stamp")
        }
    }

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .automatic) {
            Picker("Precision", selection: $document.threshold) {
                ForEach(thresholdChoices, id: \.self) { value in
                    Text(Format.threshold(value)).tag(value)
                }
            }
            .help("Minimum precision ratio for a description to count as closing")
            // In a toolbar the title is hidden; macOS 15 then leaves the pop-up unnamed for VoiceOver.
            .accessibilityLabel("Precision")
        }
        ToolbarItem(placement: .automatic) {
            Button("Previous Call", systemImage: "chevron.backward") { session.selectPrevious() }
                .disabled(session.calls.isEmpty)
                .help("Previous call (⌘[)")
        }
        ToolbarItem(placement: .automatic) {
            Button("Next Call", systemImage: "chevron.forward") { session.selectNext() }
                .disabled(session.calls.isEmpty)
                .help("Next call (⌘])")
        }
        ToolbarItem(placement: .primaryAction) {
            Button("Export Report", systemImage: "square.and.arrow.up") { exportReport() }
                .disabled(session.check?.closure == nil || !isCurrent)
                .help("Export a PDF closure report (⌘E)")
        }
    }

    /// The result on screen describes exactly the text and threshold in the document.
    private var isCurrent: Bool { session.isCurrent(text: document.text, threshold: document.threshold) }

    /// Thresholds offered, including one saved in the document that is not a preset.
    private var thresholdChoices: [Double] {
        DescriptionCheck.thresholds.contains(document.threshold)
            ? DescriptionCheck.thresholds : (DescriptionCheck.thresholds + [document.threshold]).sorted()
    }

    private var callCountText: String {
        let boundary = session.calls.filter { $0.role == .boundary }.count
        let ties = session.calls.count - boundary
        return "\(boundary) \(boundary == 1 ? "call" : "calls")" + (ties > 0 ? " + \(ties) commencement" : "")
    }

    // MARK: Actions

    private var actions: TraverseActions {
        var result = TraverseActions()
        result.importDescription = { chooseImport() }
        result.focusDescription = { [editor] in editor.focus() }
        if session.check?.closure != nil, isCurrent {
            result.exportReport = { exportReport() }
            result.exportCSV = { exportCSV() }
        }
        if !session.calls.isEmpty {
            let session = session
            result.nextCall = { session.selectNext() }
            result.previousCall = { session.selectPrevious() }
        }
        if let best = session.suggestions.first, isCurrent {
            result.applyBestSuggestion = { apply(best) }
        }
        return result
    }

    private func selectBoundaryCall(_ number: Int) {
        let boundary = session.calls.indices.filter { session.calls[$0].role == .boundary }
        if number - 1 < boundary.count { session.selectedCall = boundary[number - 1] }
    }

    private func apply(_ suggestion: TypoSuggestion) {
        let done = editor.replace(suggestion.replaceRange, expected: suggestion.originalText,
                                  with: suggestion.replacementText, actionName: "Apply Suggestion")
        if !done {
            alert = AlertContent(title: "The description changed",
                                 message: "The text of call \(suggestion.callIndex) is no longer what the suggestion was made for. Nothing was changed.")
        }
    }

    private func chooseImport() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = DescriptionImport.readableTypes
        panel.allowsMultipleSelection = false
        panel.message = "Choose a legal description. The file is only read, never changed."
        guard panel.runModal() == .OK, let url = panel.url else { return }
        importDescription(from: url)
    }

    /// Reads the file off the main thread (large PDFs and Word files can take a moment), then
    /// replaces the text as one undoable edit.
    private func importDescription(from url: URL) {
        Task {
            let result = await Task.detached(priority: .userInitiated) { () -> Result<String, Error> in
                let granted = url.startAccessingSecurityScopedResource()
                defer { if granted { url.stopAccessingSecurityScopedResource() } }
                return Result { try DescriptionImport.text(from: url) }
            }.value
            switch result {
            case .success(let text):
                editor.replaceAll(with: text, actionName: "Import Description")
                session.selectedCall = nil
            case .failure(let error):
                alert = AlertContent(title: "Could not import “\(url.lastPathComponent)”",
                                     message: (error as? LocalizedError)?.errorDescription ?? error.localizedDescription)
            }
        }
    }

    private var reportTitle: String {
        fileURL?.deletingPathExtension().lastPathComponent ?? "Untitled Description"
    }

    private func exportReport() {
        guard let check = session.check, isCurrent else { return }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.pdf]
        panel.nameFieldStringValue = "\(reportTitle) closure report.pdf"
        panel.message = "The report is a new file. The description is not changed."
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let data = try ClosureReport.pdfData(for: check, title: reportTitle, source: check.source)
            guard try ClosureReport.verify(pdf: data, check: check) else { throw ClosureReport.Failure.unreadableOutput }
            try data.write(to: url, options: .atomic)
        } catch {
            alert = AlertContent(title: "The report was not saved",
                                 message: (error as? LocalizedError)?.errorDescription ?? error.localizedDescription)
        }
    }

    private func exportCSV() {
        guard let check = session.check, isCurrent else { return }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.commaSeparatedText]
        panel.nameFieldStringValue = "\(reportTitle) calls.csv"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try Data(ClosureReport.csv(for: check).utf8).write(to: url, options: .atomic)
        } catch {
            alert = AlertContent(title: "The CSV was not saved", message: error.localizedDescription)
        }
    }
}

struct AlertContent {
    var title: String
    var message: String
}

/// "Needs attention": each unreadable passage, quoted, with what to do.
private struct NeedsAttention: View {
    var issues: [ParseIssue]
    var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Needs attention", systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.orange)
            ForEach(issues.prefix(4)) { issue in
                VStack(alignment: .leading, spacing: 1) {
                    Text("“\(quote(issue))”").font(.callout.monospaced()).lineLimit(1).truncationMode(.middle)
                    Text(issue.message).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
            if issues.count > 4 {
                Text("and \(issues.count - 4) more, underlined in orange").font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.06))
    }

    private func quote(_ issue: ParseIssue) -> String {
        let ns = text as NSString
        guard issue.range.upperBound <= ns.length else { return "" }
        return ns.substring(with: issue.range)
    }
}
