import StoreKit

public enum StoreEntitlements {
    /// Product-specific allowlist. UI must also distinguish unavailable, pending and expired access.
    public static func verifiedProductIDs(allowing productIDs: Set<String>) async -> Set<String> {
        var active = Set<String>()
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  productIDs.contains(transaction.productID),
                  transaction.revocationDate == nil,
                  !transaction.isUpgraded else { continue }
            active.insert(transaction.productID)
        }
        return active
    }

    /// Call only after an explicit user action (Restore Purchases).
    public static func restore() async throws {
        try await AppStore.sync()
    }
}
