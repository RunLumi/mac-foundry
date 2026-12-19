import SwiftUI
import FoundryUI
import AppKit
import UniformTypeIdentifiers
import FoundryCompare

/// Visual vocabulary of the proofreader's desk. Deletion red and insertion blue are semantic marks,
/// always paired with strikethrough or underline; the brand accent is galley ochre, used for slip labels.
/// The inks are measured at 4.5:1 or better against the paper and the highlighted paper (see `DeskPalette`).
enum Desk {
    static let notice = String(localized: "Text comparison only. Formatting, tables, images and tracked changes inside the files are not compared. Review before relying on it.")
    static let acceptedTypes: [UTType] = SourceFormat.supportedExtensions.compactMap { UTType(filenameExtension: $0) }
    static let deletion = Color(nsColor: DeskPalette.dynamic(
        name: "RedlineDeletion", light: DeskPalette.deletionLight, dark: DeskPalette.deletionDark,
        lightHigh: DeskPalette.deletionLightHigh, darkHigh: DeskPalette.deletionDarkHigh))
    static let insertion = Color(nsColor: DeskPalette.dynamic(
        name: "RedlineInsertion", light: DeskPalette.insertionLight, dark: DeskPalette.insertionDark,
        lightHigh: DeskPalette.insertionLightHigh, darkHigh: DeskPalette.insertionDarkHigh))
    static let ochre = Color(nsColor: DeskPalette.dynamic(
        name: "RedlineOchre", light: DeskPalette.ochreLight, dark: DeskPalette.ochreDark))
    static let surface = Color(nsColor: .underPageBackgroundColor)
    static let paper = Color(nsColor: .textBackgroundColor)
    static let highlight = Color(nsColor: DeskPalette.dynamic(
        name: "RedlineHighlight", light: DeskPalette.highlightLight, dark: DeskPalette.highlightDark))
        .opacity(DeskPalette.highlightAlpha)
}

/// Two proof slips side by side, Original and Revised, each a drop target with a file picker.
struct SlotBar: View {
    let model: CompareModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 12) {
                SlotSlip(slot: .original, model: model)
                Button("Swap Original and Revised", systemImage: "arrow.left.arrow.right") { model.swap() }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                    .help("Swap Original and Revised")
                    .disabled(model.isBusy || (model.original == nil && model.revised == nil))
                SlotSlip(slot: .revised, model: model)
            }
            if model.showsOrderWarning {
                HStack(spacing: 12) {
                    Label(SlipDetails.orderWarning, systemImage: "exclamationmark.triangle")
                        .font(.callout)
                        .foregroundStyle(.foundrySecondary)
                    Button("Swap") { model.swap() }
                        .controlSize(.small)
                        .disabled(model.isBusy)
                    Spacer(minLength: 8)
                }
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }
}

struct SlotSlip: View {
    let slot: Slot
    let model: CompareModel
    @State private var targeted = false

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(slot.title.uppercased())
                    .font(.caption.weight(.semibold)).tracking(1.2)
                    .foregroundStyle(Desk.ochre)
                if let url = model.url(for: slot) {
                    Text(url.lastPathComponent).font(.headline).lineLimit(1).truncationMode(.middle)
                    Text(SlipDetails.caption(format: format(url), bytes: model.info(for: slot)?.bytes,
                                             modified: model.info(for: slot)?.modified))
                        .font(.caption).foregroundStyle(.foundrySecondary)
                        .lineLimit(1).truncationMode(.tail)
                } else {
                    Text("Drop a file here").font(.headline).foregroundStyle(.foundrySecondary)
                    Text("PDF, Word, RTF or text").font(.caption).foregroundStyle(.foundrySecondary)
                }
            }
            Spacer(minLength: 8)
            if model.url(for: slot) != nil {
                Button("Remove \(slot.title)", systemImage: "xmark.circle") { model.clear(slot) }
                    .labelStyle(.iconOnly).buttonStyle(.borderless)
                    .disabled(model.isBusy)
            }
            Button("Choose…") { model.importing = slot }
                .disabled(model.isBusy)
                .accessibilityLabel("Choose \(slot.title) file")
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 64)
        .background(Desk.paper, in: .rect(cornerRadius: 6))
        .overlay {
            RoundedRectangle(cornerRadius: 6)
                .strokeBorder(targeted ? Desk.ochre : Color.secondary.opacity(0.35),
                              style: StrokeStyle(lineWidth: targeted ? 2 : 1, dash: model.url(for: slot) == nil ? [5, 3] : []))
        }
        .shadow(color: .black.opacity(0.06), radius: 1.5, y: 1)
        .dropDestination(for: URL.self) { urls, _ in
            guard !model.isBusy else { return false }
            if urls.count == 1, let url = urls.first { return model.place(url, in: slot) }
            return model.placePair(urls)
        } isTargeted: { targeted = $0 }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(slot.title) file slip")
        .contextMenu {
            if let url = model.url(for: slot) { SlipMenuItems(slot: slot, url: url, model: model) }
        }
        .accessibilityActions {
            if let url = model.url(for: slot) {
                Button(SlipAction.showInFinder.title) { SlipActions.perform(.showInFinder, url: url) }
            }
        }
    }

    private func format(_ url: URL) -> String {
        SourceFormat.detect(pathExtension: url.pathExtension)?.displayName ?? String(localized: "Unsupported")
    }
}

/// A filled slip's shortcut menu: Show in Finder, Open in Default App and Remove File. None changes the file.
struct SlipMenuItems: View {
    let slot: Slot
    let url: URL
    let model: CompareModel

    var body: some View {
        ForEach(SlipActions.available(hasFile: true), id: \.self) { action in
            Button { Self.run(action, slot: slot, url: url, model: model) } label: {
                Label(action.title, systemImage: action.systemImage)
            }
            .disabled(!SlipActions.isEnabled(action, busy: model.isBusy,
                                             fileExists: FileManager.default.fileExists(atPath: url.path)))
        }
    }

    /// Runs a shortcut-menu action: Remove empties the slot, the others go to `SlipActions`.
    static func run(_ action: SlipAction, slot: Slot, url: URL, model: CompareModel) {
        switch action {
        case .remove: model.clear(slot)
        case .showInFinder, .open: SlipActions.perform(action, url: url)
        }
    }
}
