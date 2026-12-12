import SwiftUI

/// The verdict under the plat: what is true now, the numbers to cite, and when it does not
/// close, the single-call changes that would close it. Nothing is applied without a click.
struct ClosureStamp: View {
    var check: DescriptionCheck?
    var suggestions: [TypoSuggestion]
    /// False while the text on screen is newer than this check.
    var isCurrent: Bool
    var failure: String?
    var apply: (TypoSuggestion) -> Void
    var select: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            verdict
            if let check, let closure = check.closure, check.verdict == .open || check.verdict == .closes {
                numbers(closure, check: check)
            }
            if check?.verdict == .open {
                suggestionList
            }
            if check?.verdict == .incomplete {
                Text(incompleteReason)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.bar)
    }

    @ViewBuilder private var verdict: some View {
        if let failure {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.octagon.fill").foregroundStyle(.red).font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Could not check this description").font(.title3.weight(.semibold))
                    Text(failure).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
            }
            .accessibilityElement(children: .combine)
        } else {
            verdictLine
        }
    }

    private var verdictLine: some View {
        let state = check?.verdict ?? .empty
        return HStack(spacing: 8) {
            Image(systemName: TraverseStyle.symbol(for: state))
                .foregroundStyle(TraverseStyle.tint(for: state))
                .font(.title2)
            Text(check.map(ClosureReport.verdictLine) ?? "No calls found")
                .font(.title3.weight(.semibold))
            if state == .open, let error = check?.closure?.errorFeet {
                Text("off \(Format.feet(error))")
                    .font(.title3.monospacedDigit())
                    .foregroundStyle(.red)
            }
            if !isCurrent && check != nil {
                ProgressView().controlSize(.small)
                Text("Checking…").font(.callout).foregroundStyle(.secondary)
            }
        }
        .opacity(isCurrent || check == nil ? 1 : 0.55)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func numbers(_ closure: Closure, check: DescriptionCheck) -> some View {
        Grid(alignment: .topLeading, horizontalSpacing: 18, verticalSpacing: 4) {
            GridRow {
                figure("Closure error", Format.feet(closure.errorFeet))
                figure("Precision", Format.ratio(closure.precision))
                if check.areaIsMeaningful {
                    figure("Area", Format.acres(closure.acres),
                           detail: Format.squareFeet(closure.areaSquareFeet) + (check.verdict == .open ? ", closed by the gap" : ""))
                } else {
                    figure("Area", "not valid", detail: nil)
                }
                figure("Perimeter", Format.feet(closure.perimeterFeet))
            }
            if let closing = closure.closingBearing, check.verdict == .open {
                GridRow {
                    Text("To close: \(closing.text) \(Format.feet(closure.errorFeet)) from the last point back to the POB")
                        .font(.callout.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .gridCellColumns(4)
                }
            }
            if let note = check.figure.note {
                GridRow {
                    Label(note, systemImage: "exclamationmark.triangle")
                        .font(.callout)
                        .foregroundStyle(.orange)
                        .gridCellColumns(4)
                }
            }
            if check.hasChords {
                GridRow {
                    Label("Curves are plotted as chords; area excludes arc segments.", systemImage: "info.circle")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .gridCellColumns(4)
                }
            }
        }
    }

    private func figure(_ title: String, _ value: String, detail: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.body.monospacedDigit().weight(.medium))
            if let detail { Text(detail).font(.caption.monospacedDigit()).foregroundStyle(.secondary) }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var suggestionList: some View {
        if suggestions.isEmpty {
            Text("No single change to one call closes it. Look for a missing or extra call, or a curve.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            VStack(alignment: .leading, spacing: 6) {
                Text(suggestions.count == 1 ? "One change would close it. Check it against the deed:"
                     : "\(suggestions.count) changes would each close it. Check them against the deed:")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                ForEach(suggestions.prefix(4)) { suggestion in
                    SuggestionRow(suggestion: suggestion, enabled: isCurrent, apply: { apply(suggestion) },
                                  select: { select(suggestion.callIndex) })
                }
            }
        }
    }

    private var incompleteReason: String {
        guard let check else { return "" }
        if !check.parsed.issues.isEmpty {
            let count = check.parsed.issues.count
            return "\(count) \(count == 1 ? "passage needs" : "passages need") attention in the description before closure can be checked."
        }
        return "At least three boundary calls are needed to check closure."
    }
}

private struct SuggestionRow: View {
    var suggestion: TypoSuggestion
    var enabled: Bool
    var apply: () -> Void
    var select: () -> Void
    @State private var hovering = false

    var body: some View {
        HStack(spacing: 10) {
            Button(action: select) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text("Call \(suggestion.callIndex)")
                            .font(.callout.weight(.semibold).monospacedDigit())
                        Text(suggestion.kind.title)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    HStack(spacing: 6) {
                        Text("\(suggestion.originalText) → \(suggestion.replacementText)")
                            .font(.callout.monospaced())
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Text("closes to \(Format.ratio(suggestion.precision))")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Show call \(suggestion.callIndex)")
            Spacer(minLength: 6)
            Button("Apply", action: apply)
                .controlSize(.small)
                .disabled(!enabled)
                .help("Replace the text of call \(suggestion.callIndex). Undo with ⌘Z.")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: 7).fill(hovering ? TraverseStyle.accent.opacity(0.10) : Color.primary.opacity(0.04)))
        .onHover { hovering = $0 }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Call \(suggestion.callIndex): \(suggestion.kind.title). \(suggestion.originalText) becomes \(suggestion.replacementText)")
    }
}
