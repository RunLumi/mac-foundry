# Issue Sheet — App Store submission (staged, NOT submitted)

Nothing here has been entered in App Store Connect. No app record, bundle ID registration, in-app purchase, price, agreement, signing or upload has been done. Each step below needs the owner's explicit approval.

## Blocking before any submission

1. **StoreKit Pro unlock is not implemented.** The listing below describes a free tier with a $29.99 Pro unlock. Either (a) authorize adding StoreKit + the in-app purchase capability, then implement limit, purchase, Restore Purchases and revocation tests, or (b) change the listing to a paid-upfront app. Do not submit with a Pro claim that is not in the binary.
2. All hard gates in [RELEASE-EVIDENCE.md](RELEASE-EVIDENCE.md) are unknown.
3. Real-practice validation of false "changed" findings (see [PRODUCT.md](PRODUCT.md)).

## Listing

| Field | Value |
|---|---|
| Name (≤30) | Issue Sheet: Drawing Register |
| Subtitle (≤30) | Transmittals that catch changes |
| Bundle ID | com.runlumi.issuesheet |
| SKU | RUNLUMI-ISSUESHEET-MAC |
| Version / build | 1.0.0 (1) |
| Primary / secondary category | Business / Productivity |
| Price | Free download; in-app purchase "Issue Sheet Pro" $29.99 (Tier to be chosen by owner) |
| Age rating | 4+ |
| App Privacy | Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID). Not used to track. Since 2026-12-19 (TelemetryKit); see [docs/TELEMETRY.md](../../docs/TELEMETRY.md). |
| Export compliance | `ITSAppUsesNonExemptEncryption = NO` (SHA-256 used only for file comparison) |
| Support / privacy URLs | Same as portfolio: https://cjs.vn/mac-app-support / https://cjs.vn/mac-app-privacy (owner to confirm) |
| Copyright | 2026 Cloudjet Solutions Pte. Ltd. |

### Promotional text (≤170)
Drop the drawings you're about to send. Issue Sheet checks every sheet against the last issue, updates the register and writes the transmittal. Offline, on your Mac.

### Description
Issue Sheet keeps your project's drawing issue sheet for you.

Drop this issue's PDFs (or DWG, DXF, IFC, RVT, PLN or VWX files) on the sheet. Issue Sheet reads the sheet number and revision from each filename and compares every file with everything you have issued before:

• Revised, reissued and new sheets, at a glance
• Sheets whose file changed but kept the same revision
• New revisions whose file is identical to the last one
• Revisions that go backwards, duplicate sheet numbers and unreadable filenames — fixed or removed before you can issue
• Accept a finding deliberately, and it is recorded in the register

Press Issue and the set becomes a dated column with its purpose and recipients. Export the transmittal and the full issue sheet as PDF, or the issue sheet as CSV for Excel or Numbers.

Works with Archicad, Vectorworks, Revit or any tool that exports files named like "A-101_C_Ground Floor Plan.pdf", "A101 rev C", "S-201 [P2]" or ISO 19650 names such as "PRJ-ARC-ZZ-00-DR-A-1001-C02".

Free: every check and export, up to 3 issues per register. Issue Sheet Pro ($29.99, one-time): unlimited issues.

Your drawings are only read, never moved, changed or uploaded. No account. Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings.

Issue Sheet compares file contents, not drawings: a tool that stamps the export time into every PDF will make unchanged sheets show as changed. It does not read title blocks, revision clouds or descriptions.

### Keywords (≤100)
drawing register,transmittal,architect,revision,issue sheet,archicad,vectorworks,pdf,construction

### In-app purchase (to define in App Store Connect after approval)
- Type: Non-consumable. Reference name: Issue Sheet Pro. Product ID: `com.runlumi.issuesheet.pro`.
- Display name: Issue Sheet Pro. Description: Unlimited issues in every register.
- Price: $29.99 (hypothesis; differs from the portfolio's $9.99 lifetime-utility hypothesis). Family Sharing: owner decision.
- Review screenshot: the purchase sheet, once implemented.

## App Privacy answers (per the portfolio App Privacy draft)
Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID); not used to track, purpose Analytics (since 2026-12-19, TelemetryKit; see [docs/TELEMETRY.md](../../docs/TELEMETRY.md)). The only network use is anonymous lifecycle events (first open, session start and end, active day) sent to our own server; on by default, off in Settings. No third-party analytics, crash reporting or accounts. Registers are saved only where the user saves them. Privacy manifest: no tracking; collected types Product Interaction and Device ID (not linked, not tracking, Analytics); recheck required-reason APIs with TelemetryKit linked (the app itself reads file sizes only).

## Review notes (pre-empting Guideline 2.1 "Information Needed")
The five earlier portfolio submissions were returned under Guideline 2.1 asking for a screen recording on a physical device and seven details. Answer them up front:

- **Purpose and audience:** keeps an architecture practice's drawing issue sheet and produces transmittals; for architects and designers who issue drawing sets.
- **Setup / sign-in:** none. No account.
- **How to test:** Help ▸ Open Sample Register shows a populated three-issue register. To try an issue: File ▸ New, then Issue ▸ Add Drawings… and choose any PDFs named like `A-101_A_Plan.pdf` (we can attach a zip of synthetic test drawings — the `Fixtures/` folder). Findings appear in the Next issue column; fix or Accept them in the inspector, then press Issue (⌘↩) and File ▸ Export Latest Transmittal PDF.
- **External services:** only our own usage-statistics server (telemetry.runlumi.app): anonymous lifecycle events (first open, session start and end, active day), no document content. On by default; Settings (⌘,) turns it off. No other network connections.
- **Regional differences:** none.
- **Regulated or third-party material:** none; no content is bundled other than the synthetic sample.
- **In-app purchase:** Issue Sheet Pro unlocks more than 3 issues per register; Restore Purchases in the app menu (once implemented).
- **Screen recording:** attach a recording made on a physical Mac running the latest macOS, showing the sample register, an issue from the fixtures, and the purchase flow.

## Screenshots
- `screenshots/1.png` (2880×1800): next issue with findings, light. Caption: "Every drawing checked against what you issued last time".
- `screenshots/2.png` (2880×1800): sample register with three issues, dark. Caption: "The issue sheet keeps itself".
- Source captures: `DesignAssets/` (Debug snapshot hook, synthetic data). Captured at 1× on a non-Retina display, so the window is small on the canvas; recapture on a Retina display before upload.

## Owner checklist (App Store Connect and release)
- [ ] Decide: implement StoreKit Pro unlock (authorize capability) or switch to paid upfront.
- [ ] Register bundle ID `com.runlumi.issuesheet` and create the macOS app record (name, SKU above).
- [ ] Create the in-app purchase and set its price; accept any pending agreements yourself.
- [ ] Confirm support and privacy URLs; complete App Privacy as "Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID)", not used to track.
- [ ] Recapture screenshots on Retina; record the 2.1 review video on a physical Mac.
- [ ] Archive and sign with your team: `python3 scripts/foundry.py archive IssueSheet --team <TEAM>`, then export/upload per docs/APP-STORE-UPLOAD.md.
- [ ] Fill RELEASE-EVIDENCE.md hard gates on that exact build; human release approval.
- [ ] Submit for review.
