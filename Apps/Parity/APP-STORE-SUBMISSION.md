# Parity — App Store submission (staged, NOT submitted)

Nothing here has been entered in App Store Connect. No app record, bundle ID registration, in-app purchase, price, agreement, signing or upload has been done. Each step below needs the owner's explicit approval.

## Blocking before any submission

1. **Strategy gate.** Parity is a Stage C demonstration build with 0 paid commitments ([research note](../../docs/research/daily-ideas/2026-12-13-parity.md#strategy-gate)). AGENTS.md keeps launch work behind the production gate unless the founder overrides it for this app, as decision 0003 did for five others.
2. **StoreKit Pro unlock is not implemented.** The listing below describes a free tier with a $29.99 Pro unlock. Either (a) authorise StoreKit and the in-app purchase capability, then implement the monthly report limit, purchase, Restore Purchases and revocation tests, or (b) change the listing to a paid-upfront app. Do not submit with a Pro claim that is not in the binary.
3. Every hard gate in [RELEASE-EVIDENCE.md](RELEASE-EVIDENCE.md) is unknown, notably signed sandbox behaviour, the accessibility audit and VoiceOver/keyboard run, and accuracy on real client files.
4. Domain check: run at least 10 real (authorised, anonymised) client XLIFF files from Trados, memoQ, Phrase and CafeTran and record false alarms per check.
5. Name: "Parity" needs a trademark and App Store name check; the listing name adds a descriptor.

## Listing

| Field | Value |
|---|---|
| Name (≤30) | Parity: Translation QA |
| Subtitle (≤30) | Check XLIFF before delivery |
| Bundle ID | com.runlumi.parity |
| SKU | RUNLUMI-PARITY-MAC |
| Version / build | 1.0.0 (1) |
| Primary / secondary category | Business / Productivity |
| Price | Free download; in-app purchase "Parity Pro" $29.99 (owner chooses the price tier) |
| Age rating | 4+ |
| App Privacy | Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID). Not used to track. Since 2026-12-19 (TelemetryKit); see [docs/TELEMETRY.md](../../docs/TELEMETRY.md). |
| Export compliance | `ITSAppUsesNonExemptEncryption = NO` (no encryption used) |
| Support / privacy URLs | Portfolio defaults: https://cjs.vn/mac-app-support and https://cjs.vn/mac-app-privacy (owner to confirm) |
| Copyright | 2026 Cloudjet Solutions Pte. Ltd. |

### Promotional text (≤170)
Drop your bilingual files and see every wrong number, lost tag and untranslated segment before the client does. Checked on your Mac; your files are never uploaded.

### Description
Parity checks a translation before you deliver it.

Drop one or more bilingual XLIFF files — .xlf, .xliff, and the XLIFF-based .sdlxliff and .mqxliff files that CAT tools export. Parity reads them, runs ten checks and shows only the segments that need your attention, source above target, with the problem marked in both:

• Numbers: every number copied, in any notation (1,250 = 1.250 = 1 250)
• Tags: every inline tag kept, in any order
• Untranslated: missing and empty targets
• Links and email addresses copied exactly
• Terminology: required terms from your glossary (CSV or tab-separated)
• Consistency: the same sentence translated two ways, or two sentences translated the same way, across all files
• Target same as source, end punctuation and spaces

Walk the findings with ⌘] and ⌘[. Mark false alarms "Not an error" with ⌘K (Undo puts them back). Fix the rest in your CAT tool and press ⌘R to check again; your marks stay.

Export a PDF QA report to send with the delivery, or the findings as CSV.

Free: every check on any number of files, plus 3 PDF QA reports a month. Parity Pro ($29.99, one-time): unlimited reports.

Your files stay on your Mac. Parity only reads them; it never changes them. No account, and your files are never uploaded. Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings.

Parity checks the form of a translation, not its meaning: it does not check grammar, spelling or style.

### Keywords (≤100)
xliff,translation,translator,qa,quality,localization,sdlxliff,mqxliff,terminology,glossary,proof

(No competitor or CAT-tool brand names in keywords: guideline 2.3.7 risk noted for Billable.)

### In-app purchase (define in App Store Connect after approval)
- Type: Non-consumable. Reference name: Parity Pro. Product ID: `com.runlumi.parity.pro`.
- Display name: Parity Pro. Description: Unlimited PDF QA reports.
- Price: $29.99. This is a hypothesis and differs from the portfolio's $9.99 lifetime-utility hypothesis. Family Sharing: owner decision.
- Review screenshot: the purchase sheet, once implemented.

## App Privacy answers (per docs/execution/APP-PRIVACY-DRAFT.md)
"Yes, we collect data from this app" (since 2026-12-19, TelemetryKit; see [docs/TELEMETRY.md](../../docs/TELEMETRY.md)): Usage Data › Product Interaction and Identifiers › Device ID, both not linked to the user, not used for tracking, purpose Analytics. Label: Data Not Linked to You. The only network use is these anonymous lifecycle events (first open, session start and end, active day) sent to our own server; on by default, off in Settings. No third-party analytics, crash reporting or accounts. Files are only read; reports are saved only where the user saves them. Privacy manifest: tracking false; collected types Product Interaction and Device ID (not linked, not tracking, Analytics); no tracking domains; no required-reason API categories declared by the app — confirm that the file-size check (`URLResourceValues.fileSize`) needs no required-reason declaration, recheck with TelemetryKit linked, and confirm with a signed-binary network-egress check (only the telemetry host) before publishing.

## Review notes (pre-empting Guideline 2.1 "Information Needed")
Five portfolio submissions (Legal Binder, Form Merge, Redline, Billable, Typecase, 2026-12-09) were returned under **Guideline 2.1 – Information Needed – New App Submission**: Apple asked for a launch-to-workflow screen recording on a physical Mac running the latest macOS plus details about purpose, setup, external services, regional differences and regulated material. Answer them up front in the Notes field, and avoid "preview" or "beta" wording in the UI and screenshots (guideline 2.2 risk noted for Private Scribe and Print Preflight):

- **Purpose and audience:** quality checks for translators. Parity reads bilingual XLIFF files exported from translation tools and lists segments where numbers, tags, links, terminology or consistency differ between the source and the translation. For freelance translators and translation agencies.
- **Setup / sign-in:** none. No account.
- **How to test:** Help ▸ Open Sample Project opens a synthetic English–German brochure with a sample glossary. The verdict reads "4 errors to fix". Press ⌘] to select the first finding (segment 2, numbers 1,250 and 1.205 marked), then ⌘K to mark it "Not an error": the verdict changes to "3 errors to fix"; ⌘Z restores it. File ▸ Export QA Report… writes a PDF. We can attach the synthetic `Fixtures/` files.
- **External services:** only our own usage-statistics server (telemetry.runlumi.app): anonymous lifecycle events (first open, session start and end, active day), no document content. On by default; Settings (⌘,) turns it off. No other network connections.
- **Regional differences:** none.
- **Regulated or third-party material:** none. Only the synthetic sample is bundled; the app does not translate or judge meaning.
- **In-app purchase:** Parity Pro removes the limit of 3 PDF reports per month; Restore Purchases in the app menu (once implemented).
- **Screen recording:** attach a recording made on a physical Mac running the latest macOS that shows Open Sample Project, ⌘] ⌘K ⌘Z, export, and the purchase flow. Automated sessions could not record the screen on 2026-12-09, so the owner records it.

## Screenshots
Source captures (Debug self-snapshot hook, synthetic data, Retina, 1120×740 window unless noted) in `DesignAssets/`:
- `findings-light.png` / `findings-dark.png`: the proof sheet with number, tag, link and untranslated findings. Caption: "Every wrong number and lost tag, marked in both languages".
- `filtered-numbers-light.png`: Numbers filter across two files. Caption: "Filter by check across every file in the job".
- `ready-light.png` / `ready-dark.png`: clean file, "Ready to deliver". Caption: "Know when it is ready to deliver".
- `empty-light.png` / `empty-dark.png`: drop target. Caption: "Checked on your Mac. Your files are never uploaded."
- `minimum-light.png` / `minimum-dark.png` (780×480), `error-alert-light.png`, `error-window-light.png`: layout and error evidence, not for the store.

Captures are drawn by the app itself (layout evidence, not pixel-exact screen captures) and some show an inactive window (grey traffic lights). Store canvases (2880×1800) are not made yet: recapture with the window active and compose with `scripts/compose_screenshot.swift`.

## Owner checklist (App Store Connect and release)
- [ ] Decide whether Parity leaves Stage C (strategy gate) and whether daily builds continue.
- [ ] Decide: implement the StoreKit Pro unlock (authorise the capability) or switch to paid upfront.
- [ ] Trademark and name check for "Parity".
- [ ] Register bundle ID `com.runlumi.parity` and create the macOS app record (name and SKU above).
- [ ] Create the in-app purchase and set its price; accept any pending agreements yourself.
- [ ] Confirm support and privacy URLs; complete App Privacy as "Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID)", not used to track.
- [ ] Recapture screenshots on an active window; record the 2.1 review video on a physical Mac.
- [ ] Archive and sign with your team: `python3 scripts/foundry.py archive Parity --team <TEAM>`, then export and upload per docs/APP-STORE-UPLOAD.md.
- [ ] Fill the RELEASE-EVIDENCE.md hard gates on that exact build; human release approval.
- [ ] Submit for review.
