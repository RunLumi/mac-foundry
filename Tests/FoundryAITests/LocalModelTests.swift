import XCTest
@testable import FoundryAI

final class LocalModelTests: XCTestCase {
    func testUnavailableModelThrowsUnavailableForAnyPrompt() async {
        let model: any LocalTextModel = UnavailableLocalModel()
        for prompt in ["", "summarise this", String(repeating: "x", count: 10_000)] {
            do {
                _ = try await model.generate(prompt: prompt)
                XCTFail("an unavailable model must never return text (no implicit cloud fallback)")
            } catch let error as LocalModelError {
                XCTAssertEqual(error, .unavailable)
            } catch {
                XCTFail("unexpected error \(error)")
            }
        }
    }

    func testProtocolAdmitsALocalImplementation() async throws {
        struct Echo: LocalTextModel {
            func generate(prompt: String) async throws -> String { prompt.uppercased() }
        }
        let output = try await Echo().generate(prompt: "hi")
        XCTAssertEqual(output, "HI")
    }
}
