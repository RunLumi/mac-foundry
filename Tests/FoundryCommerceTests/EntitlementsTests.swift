import XCTest
@testable import FoundryCommerce

final class EntitlementsTests: XCTestCase {
    private let allowed: Set<String> = ["pro", "plus"]

    func testAllowlistedActiveProductIsEntitled() {
        XCTAssertTrue(StoreEntitlements.isEntitled(productID: "pro", revocationDate: nil, isUpgraded: false, allowing: allowed))
    }

    func testProductOutsideAllowlistIsNotEntitled() {
        XCTAssertFalse(StoreEntitlements.isEntitled(productID: "other", revocationDate: nil, isUpgraded: false, allowing: allowed))
        XCTAssertFalse(StoreEntitlements.isEntitled(productID: "pro", revocationDate: nil, isUpgraded: false, allowing: []))
    }

    func testRevokedProductIsNotEntitled() {
        XCTAssertFalse(StoreEntitlements.isEntitled(productID: "pro", revocationDate: Date(), isUpgraded: false, allowing: allowed))
    }

    func testUpgradedProductIsNotEntitled() {
        XCTAssertFalse(StoreEntitlements.isEntitled(productID: "pro", revocationDate: nil, isUpgraded: true, allowing: allowed))
    }

    /// No StoreKit session is configured under test, so no entitlement can be verified.
    func testNoVerifiedEntitlementsWithoutAStoreSession() async {
        let ids = await StoreEntitlements.verifiedProductIDs(allowing: allowed)
        XCTAssertTrue(ids.isEmpty)
    }
}
