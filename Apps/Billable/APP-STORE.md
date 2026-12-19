# Billable: App Store Connect listing (draft)

| Field | Value |
|---|---|
| Name (≤30) | Billable: Time to Invoice |
| Subtitle (≤30) | Invoices from time exports |
| Bundle ID | com.runlumi.billable |
| Primary / secondary category | Business / Finance |
| Price | $39.99 one-time (founder approved 2026-12-08; was the hypothesis in PRODUCT.md / the validation brief) |
| Age rating | 4+ |
| App Privacy | Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID). Not used to track. Since 2026-12-19 (TelemetryKit); see [docs/TELEMETRY.md](../../docs/TELEMETRY.md). |
| Export compliance | `ITSAppUsesNonExemptEncryption = NO` |
| Support URL / Privacy policy URL | https://cjs.vn/mac-app-support / https://cjs.vn/mac-app-privacy |
| Copyright | 2026 Cloudjet Solutions Pte. Ltd. |

## Promotional text (≤170)
Bring the CSV export from your time tracker and get a correct invoice PDF in about a minute, with a warning before you bill the same hours twice.

## Description
Billable turns tracked hours into an invoice. It doesn't track time; it works with the export you already have.

• Import a CSV time export; columns are detected automatically and can be reassigned
• Unreadable or ambiguous rows are listed with the reason, never guessed
• Rates per client and project, rounding to 6, 10 or 15 minutes, discount and one tax line
• Group by project, by description or one line per entry
• A live invoice preview, then a multi-page PDF, a CSV of lines and a JSON snapshot
• Every issued entry is remembered, so billing it again asks for confirmation

Your time data and invoices stay on your Mac: no account, no cloud. Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings › Privacy.

Billable is not tax or legal advice; check the invoice requirements where you work. It does not send invoices, take payments or handle multiple currencies.

## Keywords (≤100)
invoice,timesheet,billing,freelance,consultant,hours,csv,toggl,clockify,harvest,rate,client

Note: naming other products in keywords can draw a review rejection (guideline 2.3.7). Remove toggl, clockify and harvest if the founder prefers the safe route.

## Review notes
No sign-in. Drop any CSV with date, project and duration columns, open Settings (⌘,) to enter a business name, then Issue (⌘↩).

## Screenshots
`screenshots/1.png` (1440×900): the real window with synthetic data, made with the Debug snapshot hook and `scripts/compose_screenshot.swift`.
