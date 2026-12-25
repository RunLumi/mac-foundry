import SwiftUI

/// Cue number, with a warning symbol and the issue sentences when the cue has problems.
struct CueNumberCell: View {
    let cue: Cue
    let issues: [CueIssue]
    /// True when the cue has its own credits instead of the sheet-level ones.
    var hasCustomCredits: Bool = false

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
            Text(cue.number.trimmedText.isEmpty ? "—" : cue.number)
                .monospacedDigit()
            if hasCustomCredits {
                // A shape, not a colour, marks the cue; the tooltip and label say what it means.
                Image(systemName: "person.2.badge.gearshape")
                    .foregroundStyle(.secondary)
                    .help(String(localized: "This cue has its own credits, not the sheet credits"))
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

/// Duration in monospaced digits, or a prompt when the out-time is missing.
struct DurationCell: View {
    let cue: Cue

    var body: some View {
        if let duration = cue.duration {
            Text(duration.mmss)
                .monospacedDigit()
                .frame(maxWidth: .infinity, alignment: .trailing)
        } else {
            Text("Needs out-time")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}
