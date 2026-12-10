# Release process

Each app gets its own bundle identifier, product IDs, App Store listing, versions, entitlement review and privacy disclosures. Never share a receipt or customer content across products.

## Discovery preflight

For normal commercial releases, use [the discovery standard](../strategy/OFFLINE-DISCOVERY.md) and run `python3 scripts/discovery.py --release <App>`; the real release QA CLI also checks this contract. Compare reviewed listing snapshots with actual store/direct copy and live canonical product page. Verify actual signed-build offline behavior, native localization, search evidence and predeclared metrics. The paid production gate, exact-candidate QA, human approvals and signing are separate, mandatory requirements. A structural pass authenticates no claim and authorizes no release.

## Mac App Store

1. Register bundle ID and create App Store Connect record. Configure product-specific StoreKit products and StoreKit test configuration.
2. Verify sandbox file picker and bookmarks on actual signed builds. Add accurate privacy manifests, purpose strings, support URL, privacy policy and screenshots. Audit required-reason API use including dependencies.
3. Implement purchase, restore, verified transaction updates, expiration/revocation and offline behavior; test via StoreKit and sandbox. The shared module only reads current verified entitlements.
4. Archive using Xcode with the correct team and provisioning. Validate and upload only after human approval. TestFlight where applicable.
5. Submit after App Review readiness and product-specific acceptance tests. No automatic store submission.

## Developer ID

Use separate signing settings and entitlement files when direct distribution needs different capabilities. Sign with Developer ID Application and hardened runtime; notarize with notarytool, staple, verify codesign and Gatekeeper on a clean Mac. Secure credentials outside repository; never log them. Use Sparkle 2 only after update signature and channel threat model review. Direct billing/activation is opt-in and needs an explicit offline policy. Do not reuse StoreKit entitlement logic for direct licenses.

## CI

Unsigned PR smoke build and Swift tests first. Production signing, notarization and publishing remain manual until credential setup and release approvals exist. Record toolchain versions, artifact hash, app version, commit and test evidence. Rollback by retaining previous known-good signed artifact. No customer files in test fixtures.
