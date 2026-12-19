# Traverse — App Store submission (staged, NOT submitted)

Nothing here has been entered in App Store Connect. No app record, bundle ID registration, in-app purchase, price, agreement, signing or upload has been done. Each step below needs the owner's explicit approval.

## Blocking before any submission

1. **StoreKit Pro unlock is not implemented.** The listing describes a free tier with a $29.99 Pro unlock. Either (a) authorise adding StoreKit and the in-app purchase capability, then implement the monthly report limit, purchase, Restore Purchases and revocation tests, or (b) change the listing to a paid-upfront app. Do not submit with a Pro claim that is not in the binary.
2. Every hard gate in [RELEASE-EVIDENCE.md](RELEASE-EVIDENCE.md) is unknown, notably signed sandbox behaviour, VoiceOver/keyboard audit and real-description accuracy.
3. Domain check: run at least 20 real (authorised, anonymised) descriptions from title examiners or landmen and record how many are Incomplete because of curves or unsupported formats.
4. Name: "Traverse" needs a trademark and App Store name check; the listing name below adds a descriptor.

## Listing

| Field | Value |
|---|---|
| Name (≤30) | Traverse: Deed Closure Check |
| Subtitle (≤30) | Plot legal descriptions |
| Bundle ID | com.runlumi.traverse |
| SKU | RUNLUMI-TRAVERSE-MAC |
| Version / build | 1.0.0 (1) |
| Primary / secondary category | Business / Productivity |
| Price | Free download; in-app purchase "Traverse Pro" $29.99 (owner chooses the price tier) |
| Age rating | 4+ |
| App Privacy | Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID). Not used to track. Since 2026-12-19 (TelemetryKit); see [docs/TELEMETRY.md](../../docs/TELEMETRY.md). |
| Export compliance | `ITSAppUsesNonExemptEncryption = NO` (SHA-256 is used only to fingerprint the description text in reports) |
| Support / privacy URLs | Portfolio defaults: https://cjs.vn/mac-app-support and https://cjs.vn/mac-app-privacy (owner to confirm) |
| Copyright | 2026 Cloudjet Solutions Pte. Ltd. |

### Promotional text (≤170)
Paste a metes-and-bounds description and see it drawn to scale. Traverse checks closure and area, and points to the call with the typo. Offline, on your Mac.

### Description
Traverse checks whether a legal description closes.

Paste a metes-and-bounds description, or import it from a text, RTF, Word or PDF file. Traverse underlines every call it reads and draws the parcel to scale as you type:

• Closure error, precision ratio and perimeter, judged against the precision you choose (1:2,500 to 1:20,000)
• Area in acres and square feet
• Commencement calls before the point of beginning are drawn dashed and left out of closure and area
• Bearings written as N 45°30'15" E, North 45 degrees 30 minutes East or N45-30-15E; distances in feet, meters, chains, rods or varas
• Walk the boundary call by call with ⌘] and ⌘[; the call lights up in the text and on the plat

When a description does not close, Traverse tries the common single-call typos (north for south, east for west, transposed digits, minutes and seconds swapped) and shows each change that would close it. Nothing changes until you choose Apply, and Undo puts it back.

Export a PDF closure report with the plat, the numbers and every call, or the calls and coordinates as CSV.

Free: every check, plat, typo search and CSV export, plus 3 PDF closure reports a month. Traverse Pro ($29.99, one-time): unlimited reports.

Your descriptions stay on your Mac. Imported files are only read, never changed. No account, and your files are never uploaded. Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings.

Traverse checks the arithmetic of the calls as written. It does not check monuments, the ground, adjoining tracts or record title, and it is not a survey. Curves are plotted only as chords, and a curve without a chord bearing and distance is reported rather than guessed. Scanned PDFs without a text layer cannot be read.

### Keywords (≤100)
metes and bounds,deed plotter,legal description,closure,title,landman,survey,bearing,acreage,plat

### In-app purchase (define in App Store Connect after approval)
- Type: Non-consumable. Reference name: Traverse Pro. Product ID: `com.runlumi.traverse.pro`.
- Display name: Traverse Pro. Description: Unlimited PDF closure reports.
- Price: $29.99. This is a hypothesis and differs from the portfolio's $9.99 lifetime-utility hypothesis. Family Sharing: owner decision.
- Review screenshot: the purchase sheet, once implemented.

## App Privacy answers (per docs/execution/APP-PRIVACY-DRAFT.md)
"Yes, we collect data from this app" (since 2026-12-19, TelemetryKit; see [docs/TELEMETRY.md](../../docs/TELEMETRY.md)): Usage Data › Product Interaction and Identifiers › Device ID, both not linked to the user, not used for tracking, purpose Analytics. Label: Data Not Linked to You. The only network use is these anonymous lifecycle events (first open, session start and end, active day) sent to our own server; on by default, off in Settings. No third-party analytics, crash reporting or accounts. Descriptions are saved only where the user saves them. Privacy manifest: tracking false; collected types Product Interaction and Device ID (not linked, not tracking, Analytics); no tracking domains; recheck required-reason API categories with TelemetryKit linked. Confirm with a signed-binary network-egress check (only the telemetry host) before publishing.

## Review notes (pre-empting Guideline 2.1 "Information Needed")
Earlier portfolio submissions (Legal Binder and four others, 2026-12-09) were returned under **Guideline 2.1 – Information Needed**. Apple asked for a screen recording on a physical device running the latest OS and seven details. Answer them up front in the Notes field:

- **Purpose and audience:** checks that a metes-and-bounds legal description (bearings and distances in a deed) returns to its point of beginning, draws it to scale and reports area. For title examiners, real-estate paralegals and attorneys, and landmen.
- **Setup / sign-in:** none. No account.
- **How to test:** Help ▸ Open Sample Description opens a synthetic description with one deliberate typo. The verdict reads "Does not close". The suggestion "Call 3, North and south swapped" appears under the plat; click Apply and the verdict changes to "Closes within 1:10,000". Press ⌘] to step through calls. File ▸ Export Closure Report… writes a PDF. We can attach the synthetic `Fixtures/` files (.traverse documents and a .txt).
- **External services:** only our own usage-statistics server (telemetry.runlumi.app): anonymous lifecycle events (first open, session start and end, active day), no document content. On by default; Settings (⌘,) turns it off. No other network connections.
- **Regional differences:** none. Numbers use US survey notation in every region.
- **Regulated or third-party material:** none. The app gives no legal or surveying advice and says so in the app and the report; only the synthetic sample is bundled.
- **In-app purchase:** Traverse Pro removes the limit of 3 PDF reports per month; Restore Purchases in the app menu (once implemented).
- **Screen recording:** attach a recording made on a physical Mac running the latest macOS that shows the sample, Apply, export, and the purchase flow. The 2026-12-09 attempt to record in an automated session failed (window capture black), so the owner must record it.

## Screenshots
Source captures (Debug demo hook, synthetic data, 1× display, 1180×760 window) in `DesignAssets/`:
- `open-light.png` / `open-dark.png`: typo found, call 3 selected. Caption: "Find the call that keeps a deed from closing".
- `closes-light.png` / `closes-dark.png`: closed parcel with area. Caption: "Closure, precision and acreage as you type".
- `incomplete-light.png` / `incomplete-dark.png`: unplotted curve and impossible bearing called out. Caption: "Never says closed when something was not checked".
- `empty-light.png` / `empty-dark.png`, `open-light-minimum.png` (860×540), `closes-dark-minimum.png`.

Store canvases (2880×1800) are not made yet. Recapture on a Retina display and compose with `scripts/compose_screenshot.swift`.

## Owner checklist (App Store Connect and release)
- [ ] Decide: implement the StoreKit Pro unlock (authorise the capability) or switch to paid upfront.
- [ ] Trademark and name check for "Traverse".
- [ ] Register bundle ID `com.runlumi.traverse` and create the macOS app record (name and SKU above).
- [ ] Create the in-app purchase and set its price; accept any pending agreements yourself.
- [ ] Confirm support and privacy URLs; complete App Privacy as "Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID)", not used to track.
- [ ] Recapture screenshots on Retina; record the 2.1 review video on a physical Mac.
- [ ] Archive and sign with your team: `python3 scripts/foundry.py archive Traverse --team <TEAM>`, then export and upload per docs/APP-STORE-UPLOAD.md.
- [ ] Fill the RELEASE-EVIDENCE.md hard gates on that exact build; human release approval.
- [ ] Submit for review.
