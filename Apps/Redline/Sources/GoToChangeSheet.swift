import SwiftUI
import FoundryUI

/// Sheet that jumps to a change by its number. A refused number explains the valid range and keeps the sheet open.
struct GoToChangeSheet: View {
    let model: CompareModel
    @State private var text = ""
    @FocusState private var fieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Go to Change").font(.headline)
            TextField("Change number", text: $text)
                .textFieldStyle(.roundedBorder)
                .focused($fieldFocused)
                .onSubmit { go() }
            if count > 0 {
                Text(String(localized: "Changes 1–\(count)")).font(.caption).foregroundStyle(.foundrySecondary)
            }
            if let message = model.goToMessage {
                Text(message).font(.callout).foregroundStyle(.foundrySecondary)
                    .accessibilityLabel(message)
            }
            HStack {
                Spacer()
                Button("Cancel") {
                    model.goToMessage = nil
                    model.goingToChange = false
                }
                .keyboardShortcut(.cancelAction)
                Button("Go") { go() }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 300)
        .onAppear { fieldFocused = true }
    }

    private var count: Int { model.result?.changes.count ?? 0 }

    private func go() {
        if model.goToChange(text) { model.goingToChange = false }
    }
}
