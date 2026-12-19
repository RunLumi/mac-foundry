import XCTest
@testable import QuietWeb

final class RulePackCommandsTests: XCTestCase {
    func testIdleStateEnablesCheckingReloadAndChoosingTheOtherPack() {
        let state = RulePackCommandState.make(busy: false, selected: .youtube)
        XCTAssertEqual(state, RulePackCommandState(canCheck: true, canReload: true, canChoosePack: true, selected: .youtube))
        XCTAssertFalse(state.canSelect(.youtube))
        XCTAssertTrue(state.canSelect(.social))
    }

    func testBusyStateDisablesEveryCommand() {
        let state = RulePackCommandState.make(busy: true, selected: .social)
        XCTAssertFalse(state.canCheck)
        XCTAssertFalse(state.canReload)
        XCTAssertFalse(state.canChoosePack)
        XCTAssertFalse(state.canSelect(.youtube))
        XCTAssertFalse(state.canSelect(.social))
    }

    func testStateTracksTheSelectedPackWhileBusy() {
        let state = RulePackCommandState.make(busy: false, selected: .social)
        XCTAssertEqual(state.selected, .social)
        XCTAssertTrue(state.canSelect(.youtube))
        XCTAssertFalse(state.canSelect(.social))
    }
}
