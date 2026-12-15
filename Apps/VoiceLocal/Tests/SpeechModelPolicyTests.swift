import XCTest
@testable import VoiceLocal

final class SpeechModelPolicyTests: XCTestCase {
    private let gib: UInt64 = 1_073_741_824
    func testRecommendedTier() {
        XCTAssertEqual(SpeechModelPolicy.recommended(memory: 8*gib), "base")
        XCTAssertEqual(SpeechModelPolicy.recommended(memory: 16*gib), "small")
    }
    func testMissingAndIncompatibleDownloadFallsBack() throws {
        let models = try SpeechModelFiles.catalog()
        XCTAssertEqual(SpeechModelPolicy.choose("turbo", models: models, memory: 8*gib, installed: { $0.bundled })?.id, "base")
        XCTAssertEqual(SpeechModelPolicy.choose("turbo", models: models, memory: 16*gib, installed: { $0.bundled })?.id, "small")
        XCTAssertEqual(SpeechModelPolicy.choose("turbo", models: models, memory: 16*gib, installed: { _ in true })?.id, "turbo")
    }
    func testCorruptWeightsRejected() throws {
        let model = try XCTUnwrap(SpeechModelFiles.catalog().first)
        let path = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: path) }
        try Data("bad weights".utf8).write(to: path)
        XCTAssertThrowsError(try SpeechModelFiles.verify(path, model: model))
    }
}
