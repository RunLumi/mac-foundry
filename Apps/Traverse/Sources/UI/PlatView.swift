import SwiftUI

/// The parcel drawn to scale on drafting film: boundary in ink, commencement dashed, the gap
/// back to the point of beginning in red. Click a leg to select its call.
struct PlatView: View {
    var check: DescriptionCheck?
    var session: CheckSession
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let rect = CGRect(origin: .zero, size: proxy.size)
            if let closure = check?.closure {
                let geometry = PlatGeometry(closure: closure, in: rect, flipped: true, inset: 56)
                Canvas { context, size in
                    draw(closure, geometry: geometry, in: &context, size: size)
                }
                .contentShape(Rectangle())
                .onTapGesture { location in
                    session.selectedCall = nearestCall(to: location, closure: closure, geometry: geometry)
                }
                .animation(reduceMotion ? nil : .easeOut(duration: 0.15), value: session.selectedCall)
                .accessibilityRepresentation { accessibleCalls }
            } else {
                VStack(spacing: 6) {
                    Image(systemName: "point.topleft.down.to.point.bottomright.curvepath")
                        .font(.system(size: 30, weight: .light))
                        .foregroundStyle(.tertiary)
                    Text("No calls yet")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Text("Bearings and distances appear here, drawn to scale.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityElement(children: .combine)
            }
        }
        .background(PlatBackground())
    }

    private var accessibleCalls: some View {
        VStack {
            ForEach(Array(session.calls.indices), id: \.self) { index in
                Button(session.spokenDescription(of: index)) { session.selectedCall = index }
                    .accessibilityAddTraits(session.selectedCall == index ? .isSelected : [])
            }
        }
        .accessibilityLabel("Plat")
    }

    // MARK: Drawing

    private func draw(_ closure: Closure, geometry: PlatGeometry, in context: inout GraphicsContext, size: CGSize) {
        let calls = session.calls
        let boundaryIndices = calls.indices.filter { calls[$0].role == .boundary }
        let tieIndices = calls.indices.filter { calls[$0].role == .tie }
        let ink = TraverseStyle.accent

        // Commencement (tie) courses.
        if closure.tiePoints.count > 1 {
            var path = Path()
            path.addLines(closure.tiePoints.map(geometry.point))
            context.stroke(path, with: .color(.secondary), style: StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
            if let start = closure.tiePoints.first.map(geometry.point) {
                context.stroke(Path(ellipseIn: CGRect(x: start.x - 4, y: start.y - 4, width: 8, height: 8)), with: .color(.secondary), lineWidth: 1.2)
            }
        }

        // Parcel fill and boundary.
        var parcel = Path()
        parcel.addLines(closure.points.map(geometry.point))
        // Fill only a figure whose closure was checked; an unchecked outline is not a parcel.
        if check?.verdict == .open || check?.verdict == .closes {
            var filled = parcel
            filled.closeSubpath()
            context.fill(filled, with: .color(ink.opacity(0.07)))
        }
        context.stroke(parcel, with: .color(ink), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))

        // Gap back to the POB, only when closure was actually checked.
        let checked = check?.verdict == .open || check?.verdict == .closes
        if checked, closure.errorFeet >= 0.001, let first = closure.points.first, let last = closure.points.last {
            var gap = Path()
            gap.move(to: geometry.point(last))
            gap.addLine(to: geometry.point(first))
            context.stroke(gap, with: .color(.red), style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
        }

        // Selected leg: heavier line, direction arrow and its call.
        if let selected = session.selectedCall, selected < calls.count {
            let (from, to): (PlanePoint?, PlanePoint?)
            if let order = boundaryIndices.firstIndex(of: selected), order + 1 < closure.points.count {
                (from, to) = (closure.points[order], closure.points[order + 1])
            } else if let order = tieIndices.firstIndex(of: selected), order + 1 < closure.tiePoints.count {
                (from, to) = (closure.tiePoints[order], closure.tiePoints[order + 1])
            } else {
                (from, to) = (nil, nil)
            }
            if let from, let to {
                let a = geometry.point(from), b = geometry.point(to)
                var leg = Path()
                leg.move(to: a); leg.addLine(to: b)
                context.stroke(leg, with: .color(ink), style: StrokeStyle(lineWidth: 4.5, lineCap: .round))
                drawArrowhead(at: b, from: a, in: &context, color: ink)
                let call = calls[selected]
                let caption = Text("\(call.bearing.text)  \(Format.distance(call))")
                    .font(.system(size: 12, weight: .medium).monospacedDigit())
                    .foregroundStyle(.primary)
                // Offset the caption to the upper side of the leg so it does not cover the leg's number.
                let dx = b.x - a.x, dy = b.y - a.y, length = max(hypot(dx, dy), 1)
                var normal = CGPoint(x: -dy / length, y: dx / length)
                if normal.y > 0 { normal = CGPoint(x: -normal.x, y: -normal.y) }
                let mid = CGPoint(x: (a.x + b.x) / 2 + normal.x * 26, y: (a.y + b.y) / 2 + normal.y * 26)
                let resolved = context.resolve(caption)
                let textSize = resolved.measure(in: size)
                let plate = CGRect(x: mid.x - textSize.width / 2 - 6, y: mid.y - textSize.height / 2 - 3,
                                   width: textSize.width + 12, height: textSize.height + 6)
                context.fill(Path(roundedRect: plate, cornerRadius: 5), with: .color(Color(nsColor: .textBackgroundColor).opacity(0.92)))
                context.draw(resolved, at: mid)
            }
        }

        // Leg numbers at midpoints.
        for (order, index) in boundaryIndices.enumerated() where order + 1 < closure.points.count {
            let a = geometry.point(closure.points[order]), b = geometry.point(closure.points[order + 1])
            let mid = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
            let selected = session.selectedCall == index
            let label = Text("\(order + 1)").font(.system(size: 11, weight: .semibold).monospacedDigit())
                .foregroundStyle(selected ? Color.white : Color.primary)
            let bubble = CGRect(x: mid.x - 10, y: mid.y - 10, width: 20, height: 20)
            context.fill(Path(ellipseIn: bubble), with: .color(selected ? ink : Color(nsColor: .textBackgroundColor)))
            context.stroke(Path(ellipseIn: bubble), with: .color(ink.opacity(selected ? 1 : 0.5)), lineWidth: 1)
            context.draw(label, at: mid)
        }

        // Point of beginning.
        let pob = geometry.point(closure.points[0])
        context.fill(Path(ellipseIn: CGRect(x: pob.x - 5, y: pob.y - 5, width: 10, height: 10)), with: .color(ink))
        context.draw(Text("POB").font(.caption2.weight(.bold)).foregroundStyle(ink), at: CGPoint(x: pob.x + 18, y: pob.y + 12))

        drawNorthArrow(in: &context, size: size)
        drawScaleBar(geometry: geometry, in: &context, size: size)
    }

    private func drawArrowhead(at tip: CGPoint, from tail: CGPoint, in context: inout GraphicsContext, color: Color) {
        let angle = atan2(tip.y - tail.y, tip.x - tail.x)
        var head = Path()
        head.move(to: tip)
        head.addLine(to: CGPoint(x: tip.x - 12 * cos(angle - .pi / 7), y: tip.y - 12 * sin(angle - .pi / 7)))
        head.addLine(to: CGPoint(x: tip.x - 12 * cos(angle + .pi / 7), y: tip.y - 12 * sin(angle + .pi / 7)))
        head.closeSubpath()
        context.fill(head, with: .color(color))
    }

    private func drawNorthArrow(in context: inout GraphicsContext, size: CGSize) {
        let base = CGPoint(x: size.width - 28, y: 52)
        var arrow = Path()
        arrow.move(to: CGPoint(x: base.x, y: base.y))
        arrow.addLine(to: CGPoint(x: base.x, y: base.y - 26))
        arrow.move(to: CGPoint(x: base.x - 5, y: base.y - 19))
        arrow.addLine(to: CGPoint(x: base.x, y: base.y - 26))
        arrow.addLine(to: CGPoint(x: base.x + 5, y: base.y - 19))
        context.stroke(arrow, with: .color(.secondary), lineWidth: 1.4)
        context.draw(Text("N").font(.caption.weight(.semibold)).foregroundStyle(.secondary), at: CGPoint(x: base.x, y: base.y - 36))
    }

    private func drawScaleBar(geometry: PlatGeometry, in context: inout GraphicsContext, size: CGSize) {
        let feet = geometry.scaleBarFeet(for: size.width)
        let length = CGFloat(feet) * geometry.scale
        guard length.isFinite, length > 4 else { return }
        let y = size.height - 22
        var bar = Path()
        bar.move(to: CGPoint(x: 20, y: y)); bar.addLine(to: CGPoint(x: 20 + length, y: y))
        bar.move(to: CGPoint(x: 20, y: y - 4)); bar.addLine(to: CGPoint(x: 20, y: y + 4))
        bar.move(to: CGPoint(x: 20 + length, y: y - 4)); bar.addLine(to: CGPoint(x: 20 + length, y: y + 4))
        context.stroke(bar, with: .color(.secondary), lineWidth: 1.2)
        let label = feet >= 1 ? String(format: "%.0f ft", feet) : String(format: "%.2f ft", feet)
        context.draw(Text(label).font(.caption2.monospacedDigit()).foregroundStyle(.secondary),
                     at: CGPoint(x: 20 + length / 2, y: y - 10))
    }

    private func nearestCall(to location: CGPoint, closure: Closure, geometry: PlatGeometry) -> Int? {
        let calls = session.calls
        var best: (index: Int, distance: CGFloat)?
        func consider(_ index: Int, _ a: CGPoint, _ b: CGPoint) {
            let d = distance(from: location, toSegment: a, b)
            if d < (best?.distance ?? 14) { best = (index, d) }
        }
        var boundaryOrder = 0, tieOrder = 0
        for (index, call) in calls.enumerated() {
            if call.role == .boundary, boundaryOrder + 1 < closure.points.count {
                consider(index, geometry.point(closure.points[boundaryOrder]), geometry.point(closure.points[boundaryOrder + 1]))
                boundaryOrder += 1
            } else if call.role == .tie, tieOrder + 1 < closure.tiePoints.count {
                consider(index, geometry.point(closure.tiePoints[tieOrder]), geometry.point(closure.tiePoints[tieOrder + 1]))
                tieOrder += 1
            }
        }
        return best?.index
    }

    private func distance(from p: CGPoint, toSegment a: CGPoint, _ b: CGPoint) -> CGFloat {
        let dx = b.x - a.x, dy = b.y - a.y
        let lengthSquared = dx * dx + dy * dy
        guard lengthSquared > 0 else { return hypot(p.x - a.x, p.y - a.y) }
        let t = max(0, min(1, ((p.x - a.x) * dx + (p.y - a.y) * dy) / lengthSquared))
        return hypot(p.x - (a.x + t * dx), p.y - (a.y + t * dy))
    }
}

/// Drafting film: a faint grid on the window background, adapting to light and dark.
struct PlatBackground: View {
    var body: some View {
        Canvas { context, size in
            let step: CGFloat = 24
            var grid = Path()
            var x: CGFloat = 0
            while x <= size.width { grid.move(to: CGPoint(x: x, y: 0)); grid.addLine(to: CGPoint(x: x, y: size.height)); x += step }
            var y: CGFloat = 0
            while y <= size.height { grid.move(to: CGPoint(x: 0, y: y)); grid.addLine(to: CGPoint(x: size.width, y: y)); y += step }
            context.stroke(grid, with: .color(.primary.opacity(0.045)), lineWidth: 0.5)
        }
        .background(Color(nsColor: .textBackgroundColor))
        .accessibilityHidden(true)
    }
}
