# Mac App Store listing preparation

All 14 commercial apps have an English (US) copy draft. All 15 ASC records have a primary category synced from the app project category. These files are drafts, not approvals for submission. Reference remains an internal smoke target with no public listing copy.

Apple's current references set limits of 30 characters for app name and subtitle, 170 for promotional text, 4,000 for description, and 100 bytes for keywords. The description is plain text. See [App information](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information/), [platform version information](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information), and [Apple product-page guidance](https://developer.apple.com/app-store/product-page/).

| App | Draft |
|---|---|
| ArchiveFlow for Mac | [STORE-LISTING.md](../Apps/ArchiveFlow/STORE-LISTING.md) |
| PhotoTidy for Mac | [STORE-LISTING.md](../Apps/PhotoTidy/STORE-LISTING.md) |
| Reclaim for Mac | [STORE-LISTING.md](../Apps/Reclaim/STORE-LISTING.md) |
| ShareReady for Mac | [STORE-LISTING.md](../Apps/ShareReady/STORE-LISTING.md) |
| ClipFlow for Mac | [STORE-LISTING.md](../Apps/ClipFlow/STORE-LISTING.md) |
| QuietWeb for Mac | [STORE-LISTING.md](../Apps/QuietWeb/STORE-LISTING.md) |
| ScreenText for Mac | [STORE-LISTING.md](../Apps/ScreenText/STORE-LISTING.md) |
| WorkspaceFlow | [STORE-LISTING.md](../Apps/WorkspaceFlow/STORE-LISTING.md) |
| VoiceLocal | [STORE-LISTING.md](../Apps/VoiceLocal/STORE-LISTING.md) |
| CutFast | [STORE-LISTING.md](../Apps/CutFast/STORE-LISTING.md) |
| Print Preflight | [STORE-LISTING.md](../Apps/PrintPreflight/STORE-LISTING.md) |
| Legal Binder | [STORE-LISTING.md](../Apps/LegalBinder/STORE-LISTING.md) |
| Private Scribe for Mac | [STORE-LISTING.md](../Apps/PrivateScribe/STORE-LISTING.md) |
| Stage Cue for Mac | [STORE-LISTING.md](../Apps/StageCue/STORE-LISTING.md) |

## Long-tail metadata review

Follow [the discovery contract](../strategy/OFFLINE-DISCOVERY.md). An app-owned DISCOVERY.json records the selected market, native query, dated evidence, reviewed copy snapshot and actual listing source. Validate Apple 100-byte keywords and field lengths; verify against the actual upload, and check current Mac-specific eligibility. Candidate keywords in these drafts remain unmeasured until verified. Do not change live listings or claim offline/compliance without signed-build evidence.

## ASC primary categories synced — 2026-12-08

| App | ASC primary category | Source category |
|---|---|---|
| ArchiveFlow | Utilities | `public.app-category.utilities` |
| ClipFlow | Productivity | `public.app-category.productivity` |
| CutFast | Photo & Video | `public.app-category.video` |
| LegalBinder | Productivity | `public.app-category.productivity` |
| PhotoTidy | Photo & Video | `public.app-category.photography` |
| PrintPreflight | Productivity | `public.app-category.productivity` |
| PrivateScribe | Productivity | `public.app-category.productivity` |
| QuietWeb | Productivity | `public.app-category.productivity` |
| Reclaim | Utilities | `public.app-category.utilities` |
| Reference | Productivity | `public.app-category.productivity` |
| ScreenText | Productivity | `public.app-category.productivity` |
| ShareReady | Utilities | `public.app-category.utilities` |
| StageCue | Productivity | `public.app-category.productivity` |
| VoiceLocal | Productivity | `public.app-category.productivity` |
| WorkspaceFlow | Productivity | `public.app-category.productivity` |

## Release state

- Authenticated API readback on 2026-12-08 found 15 MAC_OS 0.1.0 versions in PREPARE_FOR_SUBMISSION, with no attached builds. The 14 commercial en-US names, subtitles, descriptions, support URLs and privacy URLs match their drafts. All 15 bundle IDs have at least one ACTIVE MAC_APP_STORE profile and a primary category. Reference is still an internal smoke-test app with no public listing copy.
- Keywords and promotional text remain blank. Age declarations for all 15 records now have `NONE`/`false` content answers; ASC readback calculates `FOUR_PLUS` for each. This is draft metadata from current product scopes, not independent age-policy sign-off. Pricing, localization, privacy labels, screenshots, review notes and exact-candidate QA remain incomplete. The 02:45 remote handoff reported a PhotoTidy archive waiting at codesign for one-time Keychain access; this checkout did not recheck that process, and no signed app or package is verified.
- No app has been uploaded or submitted. WorkspaceFlow MAS eligibility remains unresolved. All applicable G01–G15 release gates remain unknown.
- A signed archive and exact-candidate QA evidence are required before binary upload or review submission. Keep the guarded upload path in force.

These drafts are based on current product/design documentation. ASC metadata is editable draft data, not product approval or release authorization.

## Privacy declaration — current (2026-12-19)

Every app now sends first-party usage telemetry through `Sources/TelemetryKit`, the only shared module that uses `URLSession`; every app links it. Every sandboxed app has `com.apple.security.network.client` for telemetry only (VoiceLocal also uses it for its optional model download). QuietWeb's Safari content-blocker extensions have no network access and no telemetry. Each privacy manifest declares tracking false and two collected types, Product Interaction and Device ID, both not linked, not tracking, purpose Analytics. The App Privacy answer is "Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID)", with nothing used to track. Suggested listing line: "Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings." See [TELEMETRY.md](TELEMETRY.md). The privacy policy page linked below must say the same before any listing uses this answer.

## Privacy declaration preflight — 2026-12-08 (superseded)

Superseded by the section above. At the time, a static source scan found no `URLSession`, `URLRequest`, `NWConnection`, third-party analytics SDK, or network-client entitlement references in the app sources. All 17 app/extension privacy manifests declare tracking false, zero collected data types, zero tracking domains and zero required-reason API types. These checks are source evidence only; they do not verify runtime network behavior or complete App Store Connect privacy answers. No privacy declaration was changed. Apple defines collection in terms of transmitting data off device and says on-device-only processing is not collection; the exact app behavior still requires runtime review before using that declaration. See [Apple's App Privacy Details](https://developer.apple.com/app-store/app-privacy-details/).

## Common support and privacy URLs

- **Support:** [Mac app support](https://cjs.vn/mac-app-support/)
- **Privacy policy:** [Mac app privacy](https://cjs.vn/mac-app-privacy/)
- Both routes returned HTTP 200 on 2026-12-07; cjs.vn main contains commit `b2fffb04ad4f4b56c083c3d3ba953cb1375553fc` with these pages. Authenticated ASC readback on 2026-12-08 confirmed the canonical support/privacy URLs on the 14 commercial records.
