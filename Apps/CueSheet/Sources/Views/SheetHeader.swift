import SwiftUI

/// Production and episode fields, with the cue count and total music time on the right.
struct SheetHeader: View {
    let store: SheetStore
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let increased = contrast == .increased
        HStack(alignment: .firstTextBaseline, spacing: 16) {
            TextField("Production", text: productionBinding)
                .textFieldStyle(.plain)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Palette.text(increased: increased))
                .frame(minWidth: 200)
                .accessibilityLabel(String(localized: "Production"))
                .accessibilityIdentifier("production")

            HStack(spacing: 6) {
                Text("Episode")
                    .font(.callout)
                    .foregroundStyle(Palette.secondaryText(increased: increased))
                TextField("Episode", text: episodeBinding)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 160)
                    .accessibilityLabel(String(localized: "Episode"))
                    .accessibilityIdentifier("episode")
            }

            Spacer(minLength: 12)

            Text(store.summaryText)
                .font(.callout)
                .monospacedDigit()
                .foregroundStyle(Palette.secondaryText(increased: increased))
                .accessibilityIdentifier("summary")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }

    private var productionBinding: Binding<String> {
        Binding(get: { store.sheet.production }, set: { store.setProduction($0) })
    }

    private var episodeBinding: Binding<String> {
        Binding(get: { store.sheet.episode }, set: { store.setEpisode($0) })
    }
}
