# Release process

Each app gets its own bundle identifier, product IDs, App Store listing, versions, entitlement review and privacy disclosures. Never share a receipt or customer content across products.

## Discovery preflight

For normal commercial releases, use [the discovery standard](../strategy/OFFLINE-DISCOVERY.md) and run `python3 scripts/discovery.py --release <App>`; the real release QA CLI also checks this contract. Compare reviewed listing snapshots with actual store/direct copy and live canonical product page. Verify actual signed-build offline behavior, native localization, search evidence and predeclared metrics. The paid production gate, exact-candidate QA, human approvals and signing are separate, mandatory requirements. A structural pass authenticates no claim and authorizes no release.

## Mac App Store

1. Register bundle ID and create App Store Connect record. Configure product-specific StoreKit products and StoreKit test configuration.
2. Verify sandbox file picker and bookmarks on actual signed builds. Add accurate privacy manifests, purpose strings, support URL, privacy policy and screenshots. The privacy manifest, App Privacy label, listing and privacy policy must all disclose first-party usage telemetry ([TELEMETRY.md](TELEMETRY.md)). Audit required-reason API use including dependencies.
3. Implement purchase, restore, verified transaction updates, expiration/revocation and offline behavior; test via StoreKit and sandbox. The shared module only reads current verified entitlements.
4. Write the telemetry configuration (`python3 scripts/telemetry_config.py write`, see [APP-STORE-UPLOAD.md](APP-STORE-UPLOAD.md)), then archive and sign with the correct team and Mac App Store provisioning. Validate, then upload with the App Store Connect Build Upload API or Xcode/Transporter only after human approval. TestFlight where applicable.
5. Submit after App Review readiness and product-specific acceptance tests. No automatic store submission.

## App Store Connect draft records — 2026-12-06

All 15 app bundle IDs were registered through the App Store Connect API; QuietWeb's separate Safari extension ID was registered too. Apple requires app records to be created in App Store Connect's website. The 15 records are macOS, English (U.S.), SKU equals bundle ID, version `0.1.0`, and state `Prepare for Submission`. No builds are attached and none has been submitted for review.

| Target | Store name | Bundle ID / SKU | App Store Connect ID |
|---|---|---|---:|
| LegalBinder | Legal Binder | `com.runlumi.legalbinder` | `6843587882` |
| PrintPreflight | Print Preflight | `com.runlumi.printpreflight` | `6843589576` |
| PrivateScribe | Private Scribe for Mac | `com.runlumi.privatescribe` | `6843591277` |
| StageCue | Stage Cue for Mac | `com.runlumi.stagecue` | `6843592196` |
| Reference | Mac Foundry Reference | `com.runlumi.macfoundry.reference` | `6843592447` |
| ArchiveFlow | ArchiveFlow for Mac | `com.runlumi.archiveflow` | `6843598466` |
| ClipFlow | ClipFlow for Mac | `com.runlumi.clipflow` | `6843599205` |
| CutFast | CutFast | `com.runlumi.cutfast` | `6843599103` |
| PhotoTidy | PhotoTidy for Mac | `com.runlumi.phototidy` | `6843599211` |
| QuietWeb | QuietWeb for Mac | `com.runlumi.quietweb` | `6843599273` |
| Reclaim | Reclaim for Mac | `com.runlumi.reclaim` | `6843599159` |
| ScreenText | ScreenText for Mac | `com.runlumi.screentext` | `6843599343` |
| ShareReady | ShareReady for Mac | `com.runlumi.shareready` | `6843599309` |
| VoiceLocal | VoiceLocal | `com.runlumi.voicelocal` | `6843599375` |
| WorkspaceFlow | WorkspaceFlow | `com.runlumi.workspaceflow` | `6843599424` |

QuietWeb Safari extension: `com.runlumi.quietweb.blocker` (bundle ID record `C5DB7D4PDV`). Seven names use “for Mac” because Apple reported the shorter names already in use. Store names and app display names are aligned in the project specs.

All 15 English (U.S.) listings now point to [the Mac app privacy policy](https://cjs.vn/mac-app-privacy) and [the Mac app support page](https://cjs.vn/mac-app-support). Both values were set and verified through the App Store Connect API on 2026-12-06.

These are draft records, not public releases. Store descriptions, icons, screenshots, pricing, age ratings and privacy disclosures, signed builds, and product-specific acceptance gates remain unresolved. No Apple Distribution signing identity is installed; no signed App Store build has been archived or uploaded. Reference is an internal smoke-test target. WorkspaceFlow's current Accessibility entitlement and disabled App Sandbox leave Mac App Store eligibility unestablished. StageCue and Reference were created with account-wide App Store Connect user access after Apple reported that the requested access settings could not be saved.

Local checks on 2026-12-06: all 15 targets built unsigned in Debug; the Swift test suite passed 17 tests. These checks do not validate signed sandbox behavior, runtime UX, store metadata, or the release hard gates.

Apple's current workflow was checked on 2026-12-06: the [Apps API](https://developer.apple.com/documentation/appstoreconnectapi/apps) says to create new app records on the website; [Apple's app-record guide](https://developer.apple.com/help/app-store-connect/create-an-app-record/add-a-new-app/) describes that form. Bundle ID registration is supported by the [Bundle IDs API](https://developer.apple.com/documentation/appstoreconnectapi/bundle-ids). Binary upload is supported by the [Build Uploads API](https://developer.apple.com/documentation/appstoreconnectapi/build-uploads), using build-upload and file-reservation requests before transferring and committing the binary. Xcode, Transporter, and `altool` are alternatives ([upload builds](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds); [Apple's API walkthrough](https://developer.apple.com/videos/play/wwdc2025/324/)).

## Developer ID

Use separate signing settings and entitlement files when direct distribution needs different capabilities. Sign with Developer ID Application and hardened runtime; notarize with notarytool, staple, verify codesign and Gatekeeper on a clean Mac. Secure credentials outside repository; never log them. Use Sparkle 2 only after update signature and channel threat model review. Direct billing/activation is opt-in and needs an explicit offline policy. Do not reuse StoreKit entitlement logic for direct licenses.

## CI

Unsigned PR smoke build and Swift tests first. Production signing, notarization and publishing remain manual until credential setup and release approvals exist. Record toolchain versions, artifact hash, app version, commit and test evidence. Rollback by retaining previous known-good signed artifact. No customer files in test fixtures.
