import SwiftUI

/// The selected span as a track with start and end brackets and timecode under them.
/// One accessibility element: the label names the control, the value reads the interval.
struct RangeTrack: View {
    let range: TrimRange
    /// Called with +1 or -1 when VoiceOver adjusts the track. Nil leaves the track read-only.
    var adjust: ((Double) -> Void)? = nil

    private static let trackHeight: CGFloat = 10
    private static let bracketWidth: CGFloat = 6
    private static let bracketHeight: CGFloat = 18
    /// Closer than this, the two labels would collide, so one combined label is shown.
    private static let collapseDistance: CGFloat = 70

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let startX = Self.position(range.start, duration: range.duration, width: width)
            let endX = Self.position(range.end, duration: range.duration, width: width)
            VStack(alignment: .leading, spacing: 4) {
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(.quaternary)
                        .frame(height: Self.trackHeight)
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color.accentColor.opacity(0.35))
                        .frame(width: max(0, endX - startX), height: Self.trackHeight)
                        .offset(x: startX)
                    Bracket(isStart: true)
                        .stroke(.primary, lineWidth: 2)
                        .frame(width: Self.bracketWidth, height: Self.bracketHeight)
                        .offset(x: startX)
                    Bracket(isStart: false)
                        .stroke(.primary, lineWidth: 2)
                        .frame(width: Self.bracketWidth, height: Self.bracketHeight)
                        .offset(x: endX - Self.bracketWidth)
                }
                .frame(width: width, height: Self.bracketHeight + 4, alignment: .leading)
                labels(startX: startX, endX: endX, width: width)
            }
            .frame(width: width, height: geometry.size.height, alignment: .topLeading)
        }
        .frame(height: 44)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Trim range")
        .accessibilityValue(Self.spokenValue(range))
        .accessibilityHint(adjust == nil ? Text(verbatim: "") : Text("Adjust to move the end by one second."))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: adjust?(1)
            case .decrement: adjust?(-1)
            @unknown default: break
            }
        }
    }

    @ViewBuilder
    private func labels(startX: CGFloat, endX: CGFloat, width: CGFloat) -> some View {
        if abs(endX - startX) < Self.collapseDistance {
            Text("\(Timecode.string(range.start)) – \(Timecode.string(range.end))")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: width, alignment: .center)
        } else {
            RangeTrackLabels(startX: startX, endX: endX) {
                Text(Timecode.string(range.start))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                Text(Timecode.string(range.end))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
    }

    /// The reading for VoiceOver: the interval, its length and the whole video.
    static func spokenValue(_ range: TrimRange) -> String {
        String(localized: "from \(Timecode.string(range.start)) to \(Timecode.string(range.end)), \(range.length.formatted(.number.precision(.fractionLength(2)))) seconds of \(range.duration.formatted(.number.precision(.fractionLength(2))))")
    }

    private static func position(_ time: Double, duration: Double, width: CGFloat) -> CGFloat {
        guard time.isFinite, duration > 0 else { return 0 }
        let fraction = min(max(time / duration, 0), 1)
        return width * CGFloat(fraction)
    }
}

/// Start label under the start bracket, end label under the end bracket, both kept inside the track's width.
private struct RangeTrackLabels: Layout {
    let startX: CGFloat
    let endX: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let height = subviews.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0
        return CGSize(width: proposal.width ?? 0, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let startSize = subviews[0].sizeThatFits(.unspecified)
        let endSize = subviews[1].sizeThatFits(.unspecified)
        let startLeft = min(max(bounds.minX + startX, bounds.minX), bounds.maxX - startSize.width)
        let endLeft = min(max(bounds.minX + endX - endSize.width, bounds.minX), bounds.maxX - endSize.width)
        subviews[0].place(at: CGPoint(x: startLeft, y: bounds.minY), anchor: .topLeading, proposal: .unspecified)
        subviews[1].place(at: CGPoint(x: endLeft, y: bounds.minY), anchor: .topLeading, proposal: .unspecified)
    }
}

/// A bracket drawn as a shape, so the start and end are shown by form, not colour alone.
private struct Bracket: Shape {
    let isStart: Bool

    func path(in rect: CGRect) -> Path {
        let tick: CGFloat = 4
        var path = Path()
        if isStart {
            let edge = rect.minX + 1
            path.move(to: CGPoint(x: edge + tick, y: rect.minY + 1))
            path.addLine(to: CGPoint(x: edge, y: rect.minY + 1))
            path.addLine(to: CGPoint(x: edge, y: rect.maxY - 1))
            path.addLine(to: CGPoint(x: edge + tick, y: rect.maxY - 1))
        } else {
            let edge = rect.maxX - 1
            path.move(to: CGPoint(x: edge - tick, y: rect.minY + 1))
            path.addLine(to: CGPoint(x: edge, y: rect.minY + 1))
            path.addLine(to: CGPoint(x: edge, y: rect.maxY - 1))
            path.addLine(to: CGPoint(x: edge - tick, y: rect.maxY - 1))
        }
        return path
    }
}
