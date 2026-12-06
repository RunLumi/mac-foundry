import Foundation
@preconcurrency import AVFoundation

struct PlaybackLifecycle: Equatable {
    private(set) var token: UUID?

    var isPlaying: Bool { token != nil }
    func matches(token: UUID) -> Bool { self.token == token }

    mutating func start() -> UUID {
        let token = UUID()
        self.token = token
        return token
    }

    @discardableResult
    mutating func finish(token: UUID) -> Bool {
        guard self.token == token else { return false }
        self.token = nil
        return true
    }

    mutating func stop() {
        token = nil
    }
}

final class AudioPlaybackDelegate: NSObject, AVAudioPlayerDelegate {
    private let token: UUID
    private let onFinish: @MainActor @Sendable (UUID, Bool) -> Void
    private let onDecodeError: @MainActor @Sendable (UUID, String) -> Void

    init(
        token: UUID,
        onFinish: @escaping @MainActor @Sendable (UUID, Bool) -> Void,
        onDecodeError: @escaping @MainActor @Sendable (UUID, String) -> Void
    ) {
        self.token = token
        self.onFinish = onFinish
        self.onDecodeError = onDecodeError
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        let token = token
        let onFinish = onFinish
        Task { @MainActor in onFinish(token, flag) }
    }

    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        let token = token
        let message = error?.localizedDescription ?? "The source audio could not be decoded."
        let onDecodeError = onDecodeError
        Task { @MainActor in onDecodeError(token, message) }
    }
}
