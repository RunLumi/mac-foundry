import SwiftUI

/// Editable cue number, with a warning symbol and the issue sentences when the cue has problems.
struct CueNumberCell: View {
    let cue: Cue
    let issues: [CueIssue]
    /// True when the cue has its own credits. Shown as a symbol with a label, never colour alone.
    let hasCustomCredits: Bool
    let number: Binding<String>

    var body: some View {
        let messages = issues.map(\.message).joined(separator: " ")
        HStack(spacing: 6) {
            if !issues.isEmpty {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                    .help(messages)
                    .accessibilityLabel(String(localized: "Has issues"))
                    .accessibilityValue(messages)
            }
            TextField(String(localized: "Cue"), text: number)
                .textFieldStyle(.plain)
                .monospacedDigit()
                .accessibilityLabel(String(localized: "Cue number for \(cue.title)"))
            if hasCustomCredits {
                Image(systemName: "person.2.fill")
                    .foregroundStyle(.secondary)
                    .help(String(localized: "This cue uses its own credits"))
                    .accessibilityLabel(String(localized: "Custom credits"))
            }
        }
    }
}

/// Usage code picker. The help text names the usage in full.
struct UsagePicker: View {
    let cue: Cue
    let store: SheetStore

    var body: some View {
        Picker(String(localized: "Usage"), selection: usageBinding) {
            ForEach(UsageCode.allCases, id: \.self) { code in
                Text(code.rawValue).tag(code)
            }
        }
        .labelsHidden()
        .fixedSize()
        .help(cue.usage.title)
        .accessibilityLabel(String(localized: "Usage for \(cue.title)"))
        .accessibilityValue(cue.usage.title)
    }

    private var usageBinding: Binding<UsageCode> {
        Binding(get: { cue.usage }, set: { store.setUsage($0, for: cue.id) })
    }
}

/// An In or Out timecode edited in place. Commits on submit and when focus leaves. A rejected entry reverts to the current value.
struct TimecodeCell: View {
    /// The formatted current value. The draft follows it whenever it changes.
    let value: String
    /// Shown while the field is empty, such as the Out time of a cue that has none.
    let prompt: String
    let accessibilityLabel: String
    /// Applies the typed text. Returns false when the text is not a timecode.
    let onCommit: (String) -> Bool
    @State private var draft = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(prompt, text: $draft)
            .textFieldStyle(.plain)
            .monospacedDigit()
            .multilineTextAlignment(.trailing)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .focused($isFocused)
            .onSubmit(commit)
            .onChange(of: isFocused) { _, focused in
                if !focused { commit() }
            }
            .onChange(of: value) { _, newValue in
                draft = newValue
            }
            .onAppear { draft = value }
            .accessibilityLabel(accessibilityLabel)
    }

    private func commit() {
        if !onCommit(draft) { draft = value }
    }
}

/// Duration in monospaced digits, or a prompt when the out-time is missing.
struct DurationCell: View {
    let cue: Cue

    var body: some View {
        if let duration = cue.duration {
            Text(duration.mmss)
                .monospacedDigit()
                .frame(maxWidth: .infinity, alignment: .trailing)
        } else {
            Text(cue.endsBeforeStart ? "Out is before In" : "Needs out-time")
                .foregroundStyle(cue.endsBeforeStart ? Palette.oxblood : .secondary)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}
