import CoreGraphics
import Foundation

/// Maps survey coordinates (feet, north up) into a drawing rectangle at one uniform scale,
/// so the plat is never stretched. Shared by the window and the PDF report.
struct PlatGeometry {
    var scale: CGFloat
    var origin: CGPoint      // drawing position of northing 0, easting 0
    var flipped: Bool        // true for top-left origin (SwiftUI), false for PDF

    init(closure: Closure, in rect: CGRect, flipped: Bool, inset: CGFloat = 24) {
        let all = closure.points + closure.tiePoints
        let minE = all.map(\.easting).min() ?? 0, maxE = all.map(\.easting).max() ?? 1
        let minN = all.map(\.northing).min() ?? 0, maxN = all.map(\.northing).max() ?? 1
        let spanE = max(maxE - minE, 1), spanN = max(maxN - minN, 1)
        let box = rect.insetBy(dx: inset, dy: inset)
        let s = max(min(box.width / spanE, box.height / spanN), 0.000_1)
        scale = CGFloat(s)
        self.flipped = flipped
        let drawnWidth = CGFloat(spanE) * scale, drawnHeight = CGFloat(spanN) * scale
        let left = box.midX - drawnWidth / 2 - CGFloat(minE) * scale
        if flipped {
            let top = box.midY - drawnHeight / 2
            origin = CGPoint(x: left, y: top + CGFloat(maxN) * scale)
        } else {
            let bottom = box.midY - drawnHeight / 2
            origin = CGPoint(x: left, y: bottom - CGFloat(minN) * scale)
        }
    }

    func point(_ p: PlanePoint) -> CGPoint {
        let x = origin.x + CGFloat(p.easting) * scale
        let y = flipped ? origin.y - CGFloat(p.northing) * scale : origin.y + CGFloat(p.northing) * scale
        return CGPoint(x: x, y: y)
    }

    /// A round scale-bar length in feet about a fifth of the given drawing width.
    func scaleBarFeet(for width: CGFloat) -> Double {
        let target = Double(width / 5 / scale)
        guard target > 0, target.isFinite else { return 1 }
        let magnitude = pow(10, floor(log10(target)))
        for step in [1.0, 2.0, 5.0, 10.0] where step * magnitude >= target { return step * magnitude }
        return 10 * magnitude
    }

    /// Print rendering for the report: black boundary, dashed ties, red gap, numbered vertices.
    static func draw(_ closure: Closure, in rect: CGRect, context: CGContext, selected: Int?) {
        let geometry = PlatGeometry(closure: closure, in: rect, flipped: false)
        context.saveGState()
        context.setStrokeColor(CGColor(gray: 0.8, alpha: 1))
        context.setLineWidth(0.5)
        context.stroke(rect)

        if closure.tiePoints.count > 1 {
            context.setStrokeColor(CGColor(gray: 0.45, alpha: 1))
            context.setLineDash(phase: 0, lengths: [4, 3])
            context.addLines(between: closure.tiePoints.map(geometry.point))
            context.strokePath()
            context.setLineDash(phase: 0, lengths: [])
        }
        context.setStrokeColor(CGColor(gray: 0, alpha: 1))
        context.setLineWidth(1.4)
        context.addLines(between: closure.points.map(geometry.point))
        context.strokePath()

        if closure.errorFeet >= 0.001, let first = closure.points.first, let last = closure.points.last {
            context.setStrokeColor(CGColor(red: 0.8, green: 0.1, blue: 0.1, alpha: 1))
            context.setLineWidth(1.4)
            context.setLineDash(phase: 0, lengths: [2, 2])
            context.addLines(between: [geometry.point(last), geometry.point(first)])
            context.strokePath()
            context.setLineDash(phase: 0, lengths: [])
        }
        let pob = geometry.point(closure.points[0])
        context.setFillColor(CGColor(gray: 0, alpha: 1))
        context.fillEllipse(in: CGRect(x: pob.x - 3, y: pob.y - 3, width: 6, height: 6))

        // North arrow
        let arrowBase = CGPoint(x: rect.maxX - 18, y: rect.maxY - 40)
        context.setStrokeColor(CGColor(gray: 0, alpha: 1))
        context.setLineWidth(1)
        context.move(to: arrowBase); context.addLine(to: CGPoint(x: arrowBase.x, y: arrowBase.y + 24))
        context.move(to: CGPoint(x: arrowBase.x - 4, y: arrowBase.y + 18)); context.addLine(to: CGPoint(x: arrowBase.x, y: arrowBase.y + 24))
        context.addLine(to: CGPoint(x: arrowBase.x + 4, y: arrowBase.y + 18))
        context.strokePath()
        context.restoreGState()
    }
}
