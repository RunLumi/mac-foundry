import SwiftUI

/// Draw tokens. One accent, ledger green, for progress and selection. Status colours are semantic and
/// always come with a symbol and words.
enum DrawStyle {
    static let accent = Color("Ledger")
    /// Fill for prominent buttons: darker than the accent in dark mode, so white labels keep contrast.
    static let buttonFill = Color("LedgerButton")
    /// The paper of the tape: warm in light mode, a quiet graphite in dark mode.
    static let paper = Color("Paper")

    static let tapeWidth: CGFloat = 300
    static let barHeight: CGFloat = 12

    static func tint(_ severity: Severity) -> Color { severity == .error ? .red : .orange }
    static func symbol(_ severity: Severity) -> String { severity == .error ? "xmark.octagon.fill" : "exclamationmark.triangle.fill" }

    static func symbol(_ level: Verdict.Level) -> String {
        switch level {
        case .blocked: "xmark.octagon.fill"
        case .review: "exclamationmark.triangle.fill"
        case .clean: "checkmark.seal.fill"
        }
    }

    static func tint(_ level: Verdict.Level) -> Color {
        switch level {
        case .blocked: .red
        case .review: .orange
        case .clean: .green
        }
    }
}

/// A ruler of small notches along the edge of the tape, like a receipt torn from a roll.
struct Perforation: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let step: CGFloat = 12, radius: CGFloat = 3.5
        var x = step / 2
        while x < rect.width {
            path.addEllipse(in: CGRect(x: x - radius, y: rect.midY - radius, width: radius * 2, height: radius * 2))
            x += step
        }
        return path
    }
}

/// The progress of one line: work before this period, work this period, materials stored, and what is left.
/// Dragging sets percent complete to date in whole percents.
struct ProgressBar: View {
    let row: LineResult
    let editable: Bool
    /// Called with the new percent complete to date, in basis points, while dragging; `finished` at the end.
    let onDrag: (Int, Bool) -> Void

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let scheduled = max(row.line.scheduledCents, 1)
            let fraction: (Cents) -> CGFloat = { CGFloat(min(max(Double($0) / Double(scheduled), 0), 1)) * width }
            let previous = fraction(row.previous)
            let work = fraction(row.previous + max(row.work, 0)) - previous
            let stored = fraction(row.previous + max(row.work, 0) + max(row.stored, 0)) - previous - work
            ZStack(alignment: .leading) {
                Capsule().fill(Color.primary.opacity(0.10))
                HStack(spacing: 0) {
                    Rectangle().fill(DrawStyle.accent.opacity(0.55)).frame(width: previous)
                    Rectangle().fill(DrawStyle.accent).frame(width: max(work, 0))
                    Rectangle().fill(DrawStyle.accent.opacity(0.28)).frame(width: max(stored, 0))
                }
                .frame(width: width, alignment: .leading)
                .clipShape(Capsule())
                if row.completed > row.line.scheduledCents && row.line.scheduledCents > 0 {
                    Capsule().stroke(Color.red, lineWidth: 2)
                }
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 4)
                .onChanged { value in
                    guard editable, width > 0 else { return }
                    let share = min(max(value.location.x / width, 0), 1)
                    onDrag(Int((share * 100).rounded()) * 100, false)
                }
                .onEnded { _ in if editable { onDrag(-1, true) } })
        }
        .frame(height: DrawStyle.barHeight)
        .accessibilityElement()
        .accessibilityLabel("Progress")
        .accessibilityValue(row.percentBP.map { Money.percentText($0) + " complete to date" } ?? "No scheduled value")
        .accessibilityAdjustableAction { direction in
            guard editable, let bp = row.percentBP else { return }
            switch direction {
            case .increment: onDrag(min(bp + 500, 10_000), false); onDrag(-1, true)
            case .decrement: onDrag(max(bp - 500, 0), false); onDrag(-1, true)
            @unknown default: break
            }
        }
    }
}
