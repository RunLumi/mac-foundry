# Draw — App Store submission (staged, NOT submitted)

Nothing here has been entered in App Store Connect. No app record, bundle ID registration, in-app purchase, price, agreement, signing or upload has been done. Each step below needs the owner's explicit approval.

## Blocking before any submission

1. **Strategy gate.** Draw is a Stage C demonstration build with 0 paid commitments ([research note](../../docs/research/daily-ideas/2026-12-14-draw.md#strategy-gate)). AGENTS.md keeps launch work behind the production gate unless the founder overrides it for this app.
2. **StoreKit Pro unlock is not implemented.** The listing below describes a free tier with a $29.99 Pro unlock. Either (a) authorise StoreKit and the in-app purchase capability, then implement the monthly PDF limit, purchase, Restore Purchases and revocation tests, or (b) change the listing to a paid-upfront app. Do not submit with a Pro claim that is not in the binary.
3. Every hard gate in [RELEASE-EVIDENCE.md](RELEASE-EVIDENCE.md) is unknown: signed sandbox behaviour, the accessibility audit and VoiceOver/keyboard run, and screenshots of the running app are all missing.
4. Domain check: run at least 5 real (authorised, anonymised) job histories from subcontractors and compare Draw's carry-forward, retainage and amount due with their own numbers; ask which GCs accept a non-AIA layout.
5. **AIA wording.** The listing must not say or imply AIA affiliation, endorsement or a certified form. G702, G703 and G701 are AIA forms and are not reproduced. "G702/G703-style" appears only in keywords and descriptive text as a comparison of layout; the owner should decide whether to keep even that (guideline 2.3.7, third-party trademarks).
6. Name: "Draw" is a common word and needs a trademark and App Store name check; the listing name adds a descriptor.

## Listing

| Field | Value |
|---|---|
| Name (≤30) | Draw: Pay Applications |
| Subtitle (≤30) | Monthly progress billing |
| Bundle ID | com.runlumi.draw |
| SKU | RUNLUMI-DRAW-MAC |
| Version / build | 1.0.0 (1) |
| Primary / secondary category | Business / Finance |
| Price | Free download; in-app purchase "Draw Pro" $29.99 (owner chooses the price tier) |
| Age rating | 4+ |
| App Privacy | Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID). Not used to track. Since 2026-12-19 (TelemetryKit); see [docs/TELEMETRY.md](../../docs/TELEMETRY.md). |
| Export compliance | `ITSAppUsesNonExemptEncryption = NO` (no encryption used) |
| Support / privacy URLs | Portfolio defaults: https://cjs.vn/mac-app-support and https://cjs.vn/mac-app-privacy (owner to confirm) |
| Copyright | 2026 Cloudjet Solutions Pte. Ltd. |

### Promotional text (≤170)
Carry every month forward, apply retainage and see the amount due move as you bill. Draw stops an over-billed line before the application goes out. Your files stay local.

### Description
Draw prepares your monthly pay application.

Import the schedule of values from your spreadsheet as a CSV. Each month, enter what you billed on each line: a dollar amount, a percent complete to date, or drag the line's progress bar. Draw carries everything from earlier applications forward, applies retainage and shows the amount due on a running tape beside the sheet.

• Progress bar per line: work before this month, this month and stored materials at a glance
• Retainage, change orders and previous certificates calculated to the cent
• Checks that stop a line billed past its scheduled value, a change order billed before it is approved, and a schedule that does not add up to the contract
• A continuation sheet and a summary page as a PDF that Draw re-reads and verifies before it lets you save it
• CSV export of the same application
• Earlier applications stay read-only, so what you sent cannot change
• Undo for every edit; one document per job

Free: every calculation, every check, every application on any number of jobs, plus 3 PDF applications a month. Draw Pro ($29.99, one-time): unlimited PDF applications.

Your files stay on your Mac and are never uploaded. No account. Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings.

Draw checks arithmetic and consistency. It does not know your contract, lien or prompt-payment law, and a clean result does not mean the application will be paid. It prints its own layout and is not an AIA document.

### Keywords (≤100)
pay application,progress billing,retainage,schedule of values,subcontractor,contractor,continuation sheet,construction

(No competitor names or the AIA name in keywords: guideline 2.3.7 risk noted for Billable. "G702" and "G703" were left out for the same reason.)

### In-app purchase (define in App Store Connect after approval)
- Type: Non-consumable. Reference name: Draw Pro. Product ID: `com.runlumi.draw.pro`.
- Display name: Draw Pro. Description: Unlimited PDF pay applications.
- Price: $29.99. This is a hypothesis and differs from the portfolio's $9.99 lifetime-utility hypothesis. Family Sharing: owner decision.
- Review screenshot: the purchase sheet, once implemented.

## App Privacy answers (per docs/execution/APP-PRIVACY-DRAFT.md)
"Yes, we collect data from this app" (since 2026-12-19, TelemetryKit; see [docs/TELEMETRY.md](../../docs/TELEMETRY.md)): Usage Data › Product Interaction and Identifiers › Device ID, both not linked to the user, not used for tracking, purpose Analytics. Label: Data Not Linked to You. The only network use is these anonymous lifecycle events (first open, session start and end, active day) sent to our own server; on by default, off in Settings. No third-party analytics, crash reporting or accounts. The imported CSV is only read; job files and exports are saved only where the user chooses. Privacy manifest: tracking false; collected types Product Interaction and Device ID (not linked, not tracking, Analytics); no tracking domains; recheck required-reason API categories with TelemetryKit linked. Confirm with a signed-binary network-egress check (only the telemetry host) before publishing. macOS keeps its own recent-documents list and document autosave versions; Draw does not control them.

## Review notes (pre-empting Guideline 2.1 "Information Needed")
Five portfolio submissions (Legal Binder, Form Merge, Redline, Billable, Typecase, 2026-12-09) were returned under **Guideline 2.1 – Information Needed – New App Submission**: Apple asked for a launch-to-workflow screen recording on a physical Mac running the latest macOS plus details about purpose, setup, external services, regional differences and regulated material (see docs/execution/PROGRESS.md). Answer them up front in the Notes field, and avoid "preview" or "beta" wording in the UI and screenshots (guideline 2.2 risk):

- **Purpose and audience:** progress billing for contractors. Draw prepares the monthly payment application that a subcontractor sends to a general contractor: it carries earlier months forward, applies retainage and totals the amount due. For small subcontractors and their office staff.
- **Setup / sign-in:** none. No account.
- **How to test:** open a new document, then choose "Try the sample job" in the window (or Help ▸ Open Sample Job). Application 3 opens with "2 problems to fix before this can be sent": line 1 is billed past its scheduled value and line 14 is a change order billed before approval. Type `0` in line 1's "This period" cell (Tab moves between cells) and the problem clears; export stays blocked until line 14 is fixed in Application ▸ Edit Schedule of Values (⇧⌘L, tick Approved). Press ⌘[ to view Application 2, which is clean and read-only. File ▸ Export Application as PDF… (⌘E) writes the PDF once there are no open problems. The synthetic `Fixtures/riverside-schedule.csv` can be imported with ⌘I into an empty job.
- **External services:** only our own usage-statistics server (telemetry.runlumi.app): anonymous lifecycle events (first open, session start and end, active day), no document content. On by default; Settings (⌘,) turns it off. No other network connections.
- **Regional differences:** none. Amounts are shown in US dollars; no other currency or locale handling.
- **Regulated or third-party material:** none bundled. The sample job uses invented names. The app prints its own layout and is not affiliated with or endorsed by the American Institute of Architects; it does not reproduce AIA forms.
- **In-app purchase:** Draw Pro removes the limit of 3 PDF applications per month; Restore Purchases in the app menu (once implemented).
- **Screen recording:** attach a recording made on a physical Mac running the latest macOS that shows launching, the sample job, fixing line 1, the verdict changing, PDF export, and the purchase flow. Automated sessions could not record the screen on 2026-12-09, so the owner records it.

## Screenshots
Source renders (offscreen render of the real SwiftUI view, synthetic data, 1240×740 unless noted) in `DesignAssets/`:
- `problems-light.png` / `problems-dark.png`: Application 3 with two problems. Caption: "Stops an over-billed line before it goes out".
- `working-light.png` / `working-dark.png`: Application 2, clean. Caption: "Every month carried forward, to the cent".
- `result-light.png`: Application 3 after the fixes, amount due on the tape. Caption: "Know exactly what you are asking for".
- `empty-light.png` / `empty-dark.png`: first launch. Caption: "Your files stay on your Mac".
- `minimum-light.png` / `minimum-dark.png` (1180×540): layout evidence, not for the store.

These are not captures of the running app: they have no title bar or toolbar and show an inactive window (prominent buttons draw grey). Store canvases (2880×1800) are not made: capture the running app with an active window and compose with `scripts/compose_screenshot.swift`.

## Owner checklist (App Store Connect and release)
- [ ] Decide whether Draw leaves Stage C (strategy gate) and whether daily builds continue.
- [ ] Decide: implement the StoreKit Pro unlock (authorise the capability) or switch to paid upfront.
- [ ] Trademark and name check for "Draw"; decide on any "G702/G703" wording.
- [ ] Register bundle ID `com.runlumi.draw` and create the macOS app record (name and SKU above).
- [ ] Create the in-app purchase and set its price; accept any pending agreements yourself.
- [ ] Confirm support and privacy URLs; complete App Privacy as "Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID)", not used to track.
- [ ] Capture screenshots from the running app with an active window; record the 2.1 review video on a physical Mac.
- [ ] Archive and sign with your team: `python3 scripts/foundry.py archive Draw --team <TEAM>`, then export and upload per docs/APP-STORE-UPLOAD.md.
- [ ] Run `DrawUITests`, the accessibility audit and a VoiceOver and keyboard pass on that exact build; fill the RELEASE-EVIDENCE.md hard gates; human release approval.
- [ ] Submit for review.
