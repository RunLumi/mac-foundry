import StoreKit

public enum StoreEntitlements {
    /// Product-specific allowlist. UI must also distinguish unavailable, pending and expired access.
    public static func verifiedProductIDs(allowing productIDs: Set<String>) async -> Set<String> {
        var active = Set<String>()
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  isEntitled(productID: transaction.productID, revocationDate: transaction.revocationDate,
                             isUpgraded: transaction.isUpgraded, allowing: productIDs) else { continue }
            active.insert(transaction.productID)
        }
        return active
    }

    /// The per-transaction rule: an allowlisted product that was neither revoked nor upgraded.
    static func isEntitled(productID: String, revocationDate: Date?, isUpgraded: Bool,
                           allowing productIDs: Set<String>) -> Bool {
        productIDs.contains(productID) && revocationDate == nil && !isUpgraded
    }

    /// Call only after an explicit user action (Restore Purchases).
    public static func restore() async throws {
        try await AppStore.sync()
    }
}
