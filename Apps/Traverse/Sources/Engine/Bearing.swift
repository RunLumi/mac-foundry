import Foundation

/// Units a call's distance may be written in. Conversions are exact definitions.
enum LengthUnit: String, Sendable, CaseIterable, Codable {
    case feet, meters, chains, rods, varas

    /// Length of one unit in US survey practice, in feet. The vara is the Texas vara (33⅓ in).
    var feet: Double {
        switch self {
        case .feet: 1
        case .meters: 1 / 0.3048
        case .chains: 66
        case .rods: 16.5
        case .varas: 100.0 / 36.0
        }
    }

    var abbreviation: String {
        switch self {
        case .feet: "ft"
        case .meters: "m"
        case .chains: "ch"
        case .rods: "rd"
        case .varas: "vr"
        }
    }
}

/// A quadrant bearing such as N 45°30'15" E. Angles are validated by the parser.
struct Bearing: Equatable, Hashable, Sendable {
    var north: Bool
    var degrees: Int
    var minutes: Int
    var seconds: Double
    var east: Bool

    /// The angle from the meridian, 0…90 degrees.
    var angleDegrees: Double { Double(degrees) + Double(minutes) / 60 + seconds / 3600 }

    /// Clockwise angle from north, 0..<360 degrees.
    var azimuthDegrees: Double {
        switch (north, east) {
        case (true, true): angleDegrees
        case (false, true): 180 - angleDegrees
        case (false, false): 180 + angleDegrees
        case (true, false): (360 - angleDegrees).truncatingRemainder(dividingBy: 360)
        }
    }

    var azimuthRadians: Double { azimuthDegrees * .pi / 180 }

    static func isValid(degrees: Int, minutes: Int, seconds: Double) -> Bool {
        guard (0..<60).contains(minutes), seconds >= 0, seconds < 60, degrees >= 0 else { return false }
        let angle = Double(degrees) + Double(minutes) / 60 + seconds / 3600
        return angle <= 90
    }

    /// Bearing of a direction given as an azimuth, rounded to a tenth of a second.
    init(azimuthDegrees azimuth: Double) {
        var az = azimuth.truncatingRemainder(dividingBy: 360)
        if az < 0 { az += 360 }
        let angle: Double
        switch az {
        case ...90: (north, east, angle) = (true, true, az)
        case ...180: (north, east, angle) = (false, true, 180 - az)
        case ...270: (north, east, angle) = (false, false, az - 180)
        default: (north, east, angle) = (true, false, 360 - az)
        }
        var tenths = (angle * 36_000).rounded()
        tenths = min(tenths, 90 * 36_000)
        degrees = Int(tenths / 36_000)
        minutes = Int(tenths.truncatingRemainder(dividingBy: 36_000) / 600)
        seconds = tenths.truncatingRemainder(dividingBy: 600) / 10
    }

    init(north: Bool, degrees: Int, minutes: Int, seconds: Double, east: Bool) {
        self.north = north
        self.degrees = degrees
        self.minutes = minutes
        self.seconds = seconds
        self.east = east
    }

    /// Conventional surveyor's notation, e.g. `N 05°16'48" E`. Fractional seconds keep one place;
    /// rounding carries into minutes and degrees, so seconds never read 60.
    var text: String {
        var tenths = Int((angleDegrees * 36_000).rounded())
        tenths = min(tenths, 90 * 36_000)
        let d = tenths / 36_000
        let m = (tenths % 36_000) / 600
        let t = tenths % 600
        let secondsText = t % 10 == 0 ? String(format: "%02d", t / 10) : String(format: "%04.1f", Double(t) / 10)
        return "\(north ? "N" : "S") \(String(format: "%02d", d))°\(String(format: "%02d", m))'\(secondsText)\" \(east ? "E" : "W")"
    }
}
