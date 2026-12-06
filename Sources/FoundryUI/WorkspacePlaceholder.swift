import SwiftUI

public struct WorkspacePlaceholder: View {
    private let title: String
    private let detail: String
    private let actionTitle: String
    private let action: () -> Void

    public init(title: String, detail: String, actionTitle: String, action: @escaping () -> Void) {
        self.title = title
        self.detail = detail
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: "folder")
        } description: {
            Text(detail)
        } actions: {
            Button(actionTitle, action: action)
                .buttonStyle(.borderedProminent)
        }
    }
}
