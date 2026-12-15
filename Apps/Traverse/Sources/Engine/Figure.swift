import Foundation

/// Whether the drawn boundary is a simple polygon. A boundary that crosses or retraces itself
/// can still close, but its shoelace area is meaningless, so the area is withheld.
enum FigureShape: String, Sendable {
    case simple
    case crossesItself
    /// No enclosed area (for example, a line walked out and back).
    case degenerate
    /// Too many calls to test every pair of sides quickly.
    case notChecked

    static let maximumSides = 2_000

    var note: String? {
        switch self {
        case .simple: nil
        case .crossesItself: "The boundary crosses or retraces itself, so the area is not valid."
        case .degenerate: "The boundary encloses no area."
        case .notChecked: "Over 2,000 calls: self-crossing was not checked, so treat the area with care."
        }
    }

    static func classify(_ closure: Closure) -> FigureShape {
        var vertices = closure.points
        // A small misclosure is rounding, not a side: treat the last corner as the first, or a
        // hundredth of a foot past the first side would read as a crossing.
        let nearlyClosed = closure.precision.map { $0 >= 1_000 } ?? true
        if nearlyClosed, vertices.count > 1 { vertices.removeLast() }
        let count = vertices.count
        guard count >= 3 else { return .degenerate }
        guard count <= maximumSides else { return .notChecked }
        let tolerance = 1e-6

        func side(_ i: Int) -> (PlanePoint, PlanePoint) { (vertices[i], vertices[(i + 1) % count]) }
        for i in 0..<count {
            for j in (i + 1)..<count {
                let (a, b) = side(i), (c, d) = side(j)
                let adjacent = j == i + 1 || (i == 0 && j == count - 1)
                if adjacent {
                    // Sharing a corner is normal; turning straight back along the same line is not.
                    let u = j == i + 1 ? difference(a, b) : difference(b, a)
                    let v = j == i + 1 ? difference(d, c) : difference(c, d)
                    if abs(cross(u, v)) <= tolerance * max(length(u) * length(v), 1), dot(u, v) > 0 { return .crossesItself }
                } else if intersects(a, b, c, d, tolerance: tolerance) {
                    return .crossesItself
                }
            }
        }
        return closure.areaSquareFeet < 0.5 ? .degenerate : .simple
    }

    private static func difference(_ p: PlanePoint, _ q: PlanePoint) -> (Double, Double) {
        (p.easting - q.easting, p.northing - q.northing)
    }
    private static func cross(_ u: (Double, Double), _ v: (Double, Double)) -> Double { u.0 * v.1 - u.1 * v.0 }
    private static func dot(_ u: (Double, Double), _ v: (Double, Double)) -> Double { u.0 * v.0 + u.1 * v.1 }
    private static func length(_ u: (Double, Double)) -> Double { (u.0 * u.0 + u.1 * u.1).squareRoot() }

    private static func orientation(_ p: PlanePoint, _ q: PlanePoint, _ r: PlanePoint) -> Double {
        (q.easting - p.easting) * (r.northing - p.northing) - (q.northing - p.northing) * (r.easting - p.easting)
    }

    private static func onSegment(_ p: PlanePoint, _ q: PlanePoint, _ r: PlanePoint, tolerance: Double) -> Bool {
        r.easting >= min(p.easting, q.easting) - tolerance && r.easting <= max(p.easting, q.easting) + tolerance
            && r.northing >= min(p.northing, q.northing) - tolerance && r.northing <= max(p.northing, q.northing) + tolerance
    }

    private static func intersects(_ a: PlanePoint, _ b: PlanePoint, _ c: PlanePoint, _ d: PlanePoint, tolerance: Double) -> Bool {
        let o1 = orientation(a, b, c), o2 = orientation(a, b, d)
        let o3 = orientation(c, d, a), o4 = orientation(c, d, b)
        if ((o1 > tolerance && o2 < -tolerance) || (o1 < -tolerance && o2 > tolerance))
            && ((o3 > tolerance && o4 < -tolerance) || (o3 < -tolerance && o4 > tolerance)) { return true }
        if abs(o1) <= tolerance && onSegment(a, b, c, tolerance: tolerance) { return true }
        if abs(o2) <= tolerance && onSegment(a, b, d, tolerance: tolerance) { return true }
        if abs(o3) <= tolerance && onSegment(c, d, a, tolerance: tolerance) { return true }
        if abs(o4) <= tolerance && onSegment(c, d, b, tolerance: tolerance) { return true }
        return false
    }
}
