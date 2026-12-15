import SwiftUI

/// App-specific empty state: what belongs here and the one action that adds it (DESIGN.md §7).
/// The symbol defaults to the app's signature symbol, drawn in its accent.
public struct WorkspacePlaceholder: View {
    @Environment(\.foundryIdentity) private var identity
    private let title: String
    private let detail: String
    private let actionTitle: String
    private let systemImage: String?
    private let action: () -> Void

    public init(title: String, detail: String, actionTitle: String, systemImage: String? = nil,
                action: @escaping () -> Void) {
        self.title = title
        self.detail = detail
        self.actionTitle = actionTitle
        self.systemImage = systemImage
        self.action = action
    }

    public var body: some View {
        ContentUnavailableView {
            Label {
                Text(title)
            } icon: {
                Image(systemName: systemImage ?? identity.symbol)
                    .foregroundStyle(identity.accent)
            }
        } description: {
            Text(detail)
        } actions: {
            Button(actionTitle, action: action)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// An empty, no-selection or waiting state that fills its area and stays centred, with the symbol in the
/// app's accent. Say what belongs here and how to add it; the action itself lives in the workspace header.
public struct WorkspaceEmptyState: View {
    @Environment(\.foundryIdentity) private var identity
    private let title: String
    private let systemImage: String?
    private let detail: String?

    public init(_ title: String, systemImage: String? = nil, detail: String? = nil) {
        self.title = title
        self.systemImage = systemImage
        self.detail = detail
    }

    public var body: some View {
        ContentUnavailableView {
            Label {
                Text(title)
            } icon: {
                Image(systemName: systemImage ?? identity.symbol)
                    .foregroundStyle(identity.accent)
            }
        } description: {
            if let detail { Text(detail) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
