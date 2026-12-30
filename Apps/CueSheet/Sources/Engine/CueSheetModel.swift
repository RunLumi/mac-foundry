import Foundation

extension String {
    /// The string without leading and trailing whitespace or newlines.
    var trimmedText: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}

/// Usage codes used on music cue sheets filed with performing rights organisations.
enum UsageCode: String, CaseIterable, Sendable, Codable {
    case bi = "BI", bv = "BV", vi = "VI", vv = "VV", mt = "MT", et = "ET", lo = "LO"

    var title: String {
        switch self {
        case .bi: String(localized: "Background instrumental")
        case .bv: String(localized: "Background vocal")
        case .vi: String(localized: "Visual instrumental")
        case .vv: String(localized: "Visual vocal")
        case .mt: String(localized: "Main title")
        case .et: String(localized: "End title")
        case .lo: String(localized: "Logo")
        }
    }
}

enum PartyRole: String, Sendable, Codable, CaseIterable {
    case composer = "Composer"
    case publisher = "Publisher"
}

/// A composer or publisher credited on the sheet, with a performing rights society and a share.
struct Party: Sendable, Hashable, Codable, Identifiable {
    /// 100.00% expressed in basis points.
    static let fullShare = 10_000

    var id: UUID
    var name: String
    var role: PartyRole
    /// Free text such as "ASCAP". May be empty.
    var society: String
    /// Hundredths of a percent: 100.00% is 10_000.
    var shareBasisPoints: Int

    init(id: UUID = UUID(), name: String, role: PartyRole, society: String = "", shareBasisPoints: Int) {
        self.id = id
        self.name = name
        self.role = role
        self.society = society
        self.shareBasisPoints = shareBasisPoints
    }

    var percentText: String { Party.formatPercent(shareBasisPoints) }

    /// Parses "50", "33.33", "33,33" or "50%". Rejects negatives, values above 100 and more than two decimals.
    static func basisPoints(fromPercentText text: String) -> Int? {
        var body = text.trimmedText
        if body.hasSuffix("%") { body = String(body.dropLast()).trimmedText }
        let parts = body.replacingOccurrences(of: ",", with: ".")
            .split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count <= 2, let whole = parts.first,
              (1...3).contains(whole.count), whole.allSatisfy(isASCIIDigit),
              let wholeValue = Int(whole) else { return nil }
        var cents = 0
        if parts.count == 2 {
            guard let fractionValue = centsValue(parts[1]) else { return nil }
            cents = fractionValue
        }
        let total = wholeValue * 100 + cents
        return total <= fullShare ? total : nil
    }

    /// Formats basis points as a percentage without trailing zeros: 5000 is "50", 3333 is "33.33", 3330 is "33.3".
    static func formatPercent(_ basisPoints: Int) -> String {
        let whole = basisPoints / 100
        let cents = basisPoints % 100
        guard cents > 0 else { return "\(whole)" }
        var fraction = twoDigits(cents)
        if fraction.hasSuffix("0") { fraction.removeLast() }
        return "\(whole).\(fraction)"
    }

    private static func centsValue(_ fraction: Substring) -> Int? {
        guard (1...2).contains(fraction.count), fraction.allSatisfy(isASCIIDigit) else { return nil }
        let padded = fraction.count == 1 ? String(fraction) + "0" : String(fraction)
        return Int(padded)
    }
}

/// One cue on the sheet. `end` is nil until the out point is known.
struct Cue: Sendable, Hashable, Codable, Identifiable {
    var id: UUID
    var number: String
    var title: String
    var start: Timecode
    var end: Timecode?
    var usage: UsageCode
    /// Credits for this cue only. Nil means the cue uses the sheet-level `CueSheet.parties`.
    var partiesOverride: [Party]?
    /// Library or source the music comes from, such as a production library name. Nil or empty means original score.
    var library: String?

    init(
        id: UUID = UUID(),
        number: String = "",
        title: String,
        start: Timecode,
        end: Timecode? = nil,
        usage: UsageCode = .bi,
        partiesOverride: [Party]? = nil,
        library: String? = nil
    ) {
        self.id = id
        self.number = number
        self.title = title
        self.start = start
        self.end = end
        self.usage = usage
        self.partiesOverride = partiesOverride
        self.library = library
    }

    /// The library name without surrounding whitespace, or an empty string when none is set.
    var libraryText: String { library?.trimmedText ?? "" }

    var duration: Timecode? {
        end.flatMap { Timecode.duration(from: start, to: $0) }
    }

    /// True when an out-time is set but is earlier than the in-time, so no duration exists.
    var endsBeforeStart: Bool {
        guard let end else { return false }
        return end.frames < start.frames
    }
}

/// A project's cue sheet. Composers and publishers apply to every cue in this first slice.
struct CueSheet: Sendable, Equatable, Codable {
    var production: String
    var episode: String
    var rate: FrameRate
    var cues: [Cue]
    var parties: [Party]

    init(production: String = "", episode: String = "", rate: FrameRate = .fps24, cues: [Cue] = [], parties: [Party] = []) {
        self.production = production
        self.episode = episode
        self.rate = rate
        self.cues = cues
        self.parties = parties
    }

    var composers: [Party] { parties.filter { $0.role == .composer } }

    var publishers: [Party] { parties.filter { $0.role == .publisher } }

    /// The credits that apply to one cue: its override when it has one, otherwise the sheet-level parties.
    func effectiveParties(for cue: Cue) -> [Party] {
        cue.partiesOverride ?? parties
    }

    func composers(for cue: Cue) -> [Party] {
        effectiveParties(for: cue).filter { $0.role == .composer }
    }

    func publishers(for cue: Cue) -> [Party] {
        effectiveParties(for: cue).filter { $0.role == .publisher }
    }

    /// Sum of each cue's rounded-up duration. Cues without an out point are excluded.
    var totalMusicSeconds: Int {
        cues.reduce(0) { $0 + ($1.duration?.wholeSecondsRoundedUp ?? 0) }
    }
}
