# Mac App Store listing preparation

All 14 commercial apps have an English (US) copy draft. These files are not uploaded or approved for submission. Reference is an internal smoke target and is not a public listing.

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

## Release state

- Current authenticated readback (2026-12-07): 15 MAC_OS 0.1.0 versions are in PREPARE_FOR_SUBMISSION with no builds. Fourteen commercial records have en-US names, synced subtitles/descriptions, canonical privacy/support URLs, and ACTIVE MAC_APP_STORE profiles linked to the existing MAC_APP_DISTRIBUTION certificate. The private signing identity is not installed locally. Keywords remain blank; pricing/category/screenshots/privacy labels/age rating/localization/review notes and candidate QA remain incomplete. Reference is internal-only and untouched; no version was submitted.
- Keywords remain blank; Apple Ads popularity and trademark/competitor checks are incomplete. Candidate terms remain unranked; Google search volume is not a substitute for Apple Ads popularity.
- Pricing, category, localization, privacy labels, age ratings, screenshots, review notes and candidate-specific gates remain open.
- A signed archive and exact-build QA evidence are required before an upload or review submission. WorkspaceFlow remains on hold until its Mac App Store route is resolved.

These drafts are based on current product/design documentation. Metadata is synced to editable App Store Connect records, but ASO decisions, exact-build review and remaining release gates still block submission.

## Common support and privacy URLs

- **Support:** [Mac app support](https://cjs.vn/mac-app-support/)
- **Privacy policy:** [Mac app privacy](https://cjs.vn/mac-app-privacy/)
- Both routes returned HTTP 200 on 2026-12-07; cjs.vn main contains commit `b2fffb04ad4f4b56c083c3d3ba953cb1375553fc` with these pages. The last App Store Connect readback was 2026-12-06; current records have not been re-read and no metadata was written in this task turn.
