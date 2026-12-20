import AppKit
import SwiftUI
import FoundryUI

/// The Image station's size choice: one of the presets, or a custom value typed in KB or MB.
struct ImageBudgetChoice: Equatable, Sendable {
    /// Picker tag for the "Custom…" entry; presets are byte counts and never negative.
    static let customTag = -1
    static let presets = [500_000, 1_000_000, 2_000_000, 10_000_000]

    var preset = 500_000
    var useCustom = false
    var customValue = 750.0
    var customUnit = ShareReadyBudget.Unit.kilobytes

    /// The picker's selection: a preset's byte count, or `customTag`.
    var tag: Int { useCustom ? Self.customTag : preset }

    /// The byte limit in force, or nil while a custom value is outside the supported range.
    var effectiveLimit: Int? {
        useCustom ? ShareReadyBudget.bytes(value: customValue, unit: customUnit) : preset
    }

    /// Applies a picker selection. Unknown tags are ignored, so a stale value can never become a limit.
    func selecting(_ tag: Int) -> ImageBudgetChoice {
        var next = self
        if tag == Self.customTag {
            next.useCustom = true
        } else if Self.presets.contains(tag) {
            next.useCustom = false
            next.preset = tag
        }
        return next
    }
}

/// "1.2 MB → 450 KB  62% smaller", read by VoiceOver as one sentence.
struct ByteChangeRow: View {
    let sourceBytes: Int
    let outputBytes: Int

    var body: some View {
        let savings = ShareReadyText.savings(sourceBytes: sourceBytes, outputBytes: outputBytes)
        let sourceText = ByteCountFormatter.string(fromByteCount: Int64(sourceBytes), countStyle: .file)
        let outputText = ByteCountFormatter.string(fromByteCount: Int64(outputBytes), countStyle: .file)
        HStack {
            Text(sourceText)
            Image(systemName: "arrow.right")
                .accessibilityHidden(true)
            Text(outputText).fontWeight(.semibold)
            if let savings {
                Text(savings).font(.callout).foregroundStyle(.foundrySecondary)
            }
        }
        .font(.title3)
        .monospacedDigit()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ShareReadyText.sizeChange(source: sourceText, output: outputText, savings: savings))
    }
}

/// The number field and KB/MB switch shown when "Custom…" is chosen, with the range hint while the value is invalid.
struct CustomSizeControls: View {
    @Binding var value: Double
    @Binding var unit: ShareReadyBudget.Unit
    let isValid: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                TextField(String(localized: "Custom size"), value: $value, format: .number)
                    .frame(width: 90)
                    .accessibilityLabel(String(localized: "Custom size"))
                Picker(String(localized: "Custom size unit"), selection: $unit) {
                    Text("KB").tag(ShareReadyBudget.Unit.kilobytes)
                    Text("MB").tag(ShareReadyBudget.Unit.megabytes)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
            }
            if !isValid {
                Text(String(localized: "Enter a size from 20 KB to 100 MB."))
                    .font(.callout)
                    .foregroundStyle(.foundrySecondary)
            }
        }
    }
}

/// Accent outline and label shown while an image is dragged over the station. Never intercepts clicks.
struct ImageDropHighlight: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .stroke(Color.accentColor, lineWidth: 2)
            .overlay(alignment: .bottom) {
                Label(String(localized: "Drop to choose this image"), systemImage: "photo.badge.plus")
                    .font(.callout)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color(nsColor: .controlBackgroundColor), in: Capsule())
                    .padding(.bottom, 12)
            }
            .padding(6)
            .allowsHitTesting(false)
    }
}
