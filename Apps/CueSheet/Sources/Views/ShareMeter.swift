import SwiftUI

/// A horizontal meter for one role's shares, filled to the total and capped at 100%.
/// The state is carried by the symbol and the text as well as the bar, so colour is never the only signal.
struct ShareMeter: View {
    let label: String
    let text: String
    let total: Int
    let identifier: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var contrast

    private var settled: Bool { total == Party.fullShare }

    private var fraction: Double {
        Double(min(max(total, 0), Party.fullShare)) / Double(Party.fullShare)
    }

    var body: some View {
        let increased = contrast == .increased
        HStack(spacing: 8) {
            Image(systemName: settled ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(settled ? Palette.text(increased: increased) : Color.orange)
                .accessibilityHidden(true)
            Text(text)
                .font(.system(size: 13))
                .monospacedDigit()
                .fixedSize()
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Palette.meterTrack)
                    Capsule()
                        .fill(Palette.accent(increased: increased))
                        .frame(width: proxy.size.width * fraction)
                }
            }
            .frame(height: 8)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: fraction)
        }
        .frame(maxWidth: .infinity)
        // A native progress indicator gives VoiceOver and the accessibility audit a real role.
        .accessibilityRepresentation {
            ProgressView(value: fraction) { Text(label) }
                .accessibilityValue(text)
        }
        .accessibilityIdentifier(identifier)
    }
}
