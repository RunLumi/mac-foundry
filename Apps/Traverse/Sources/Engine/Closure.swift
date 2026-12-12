import Foundation

/// A plane point in feet, northing up and easting right, relative to the point of beginning.
struct PlanePoint: Equatable, Sendable {
    var northing: Double
    var easting: Double
}

/// The geometry of a traverse: where the calls lead, how far the end misses the start, and the
/// area of the figure. Pure arithmetic in feet.
struct Closure: Equatable, Sendable {
    /// Boundary vertices from the point of beginning; `points.count == boundaryCalls + 1`.
    var points: [PlanePoint]
    /// Commencement path ending at the point of beginning, or empty.
    var tiePoints: [PlanePoint]
    var errorNorthing: Double
    var errorEasting: Double
    var perimeterFeet: Double
    var areaSquareFeet: Double

    var errorFeet: Double { (errorNorthing * errorNorthing + errorEasting * errorEasting).squareRoot() }
    /// Perimeter ÷ error, e.g. 24,310 for 1:24,310. `nil` when the error is below a thousandth of a foot.
    var precision: Double? { errorFeet < 0.001 ? nil : perimeterFeet / errorFeet }
    var acres: Double { areaSquareFeet / 43_560 }
    var squareMeters: Double { areaSquareFeet * 0.3048 * 0.3048 }
    /// The course from the last point back to the point of beginning, when there is a gap.
    var closingBearing: Bearing? {
        guard errorFeet >= 0.001 else { return nil }
        let azimuth = atan2(-errorEasting, -errorNorthing) * 180 / .pi
        return Bearing(azimuthDegrees: azimuth)
    }

    static func compute(boundary: [Call], ties: [Call]) -> Closure {
        var tiePoints: [PlanePoint] = []
        if !ties.isEmpty {
            // Walk the ties from the commencement point, then shift so the POB is the origin.
            var walk = [PlanePoint(northing: 0, easting: 0)]
            for call in ties { walk.append(step(from: walk[walk.count - 1], call: call)) }
            let pob = walk[walk.count - 1]
            tiePoints = walk.map { PlanePoint(northing: $0.northing - pob.northing, easting: $0.easting - pob.easting) }
        }
        var points = [PlanePoint(northing: 0, easting: 0)]
        var perimeter = 0.0
        for call in boundary {
            points.append(step(from: points[points.count - 1], call: call))
            perimeter += call.feet
        }
        let end = points[points.count - 1]
        // Shoelace over the figure as drawn, closed by the gap if there is one.
        var twiceArea = 0.0
        for index in points.indices {
            let a = points[index]
            let b = points[(index + 1) % points.count]
            twiceArea += a.easting * b.northing - b.easting * a.northing
        }
        return Closure(points: points, tiePoints: tiePoints, errorNorthing: end.northing, errorEasting: end.easting,
                       perimeterFeet: perimeter, areaSquareFeet: abs(twiceArea) / 2)
    }

    static func step(from point: PlanePoint, call: Call) -> PlanePoint {
        let azimuth = call.bearing.azimuthRadians
        return PlanePoint(northing: point.northing + call.feet * cos(azimuth),
                          easting: point.easting + call.feet * sin(azimuth))
    }
}

/// The whole check of one description: parse, compute, decide. Verdicts are conservative:
/// any unreadable course, unplotted curve or too few courses makes the result incomplete.
struct DescriptionCheck: Equatable, Sendable {
    enum Verdict: String, Sendable {
        case empty, incomplete, open, closes
    }

    static let defaultThreshold: Double = 10_000
    static let thresholds: [Double] = [2_500, 5_000, 7_500, 10_000, 15_000, 20_000]

    /// The exact text this check describes; the window and exports compare it with the document.
    var source: String
    var parsed: ParsedDescription
    var closure: Closure?
    var figure: FigureShape
    /// Minimum acceptable precision ratio, e.g. 10,000 for 1:10,000.
    var threshold: Double

    var verdict: Verdict {
        if parsed.calls.isEmpty && parsed.issues.isEmpty { return .empty }
        guard parsed.issues.isEmpty, parsed.boundaryCalls.count >= 3, let closure else { return .incomplete }
        guard let precision = closure.precision else { return .closes }
        return precision >= threshold ? .closes : .open
    }

    var hasChords: Bool { parsed.boundaryCalls.contains(where: \.isChord) }

    static func run(_ text: String, threshold: Double) throws -> DescriptionCheck {
        let parsed = try DescriptionParser.parse(text)
        let boundary = parsed.boundaryCalls
        let closure = boundary.isEmpty ? nil : Closure.compute(boundary: boundary, ties: parsed.tieCalls)
        return DescriptionCheck(source: text, parsed: parsed, closure: closure,
                                figure: closure.map(FigureShape.classify) ?? .degenerate, threshold: threshold)
    }

    /// Area is reported only for a simple figure (or, flagged, when the check was skipped).
    var areaIsMeaningful: Bool { figure == .simple || figure == .notChecked }
}

/// Number formatting shared by the window and the report, so both say the same thing.
/// Survey figures use US notation (1:10,000 · 39,552 sq ft · 533.24 ft) whatever the Mac's
/// region, because metes-and-bounds descriptions and the documents they go into are written that way;
/// mixing a regional grouping mark with the deed's decimal point would make numbers ambiguous.
enum Format {
    private static let survey = Locale(identifier: "en_US")
    private static func grouped(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)).grouping(.automatic).locale(survey))
    }
    static func feet(_ value: Double) -> String { String(format: "%.2f ft", value) }
    static func acres(_ value: Double) -> String { String(format: "%.3f ac", value) }
    static func squareFeet(_ value: Double) -> String {
        grouped(value) + " sq ft"
    }
    static func ratio(_ precision: Double?) -> String {
        guard let precision else { return "exact" }
        if precision >= 1_000_000 { return "better than 1:1,000,000" }
        return "1:" + grouped(precision.rounded())
    }
    static func threshold(_ value: Double) -> String {
        "1:" + grouped(value)
    }
    static func distance(_ call: Call) -> String { "\(call.distanceText) \(call.unit.abbreviation)" }
}
