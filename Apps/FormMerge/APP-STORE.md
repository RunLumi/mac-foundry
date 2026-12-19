# Form Merge: App Store Connect listing (draft)

| Field | Value |
|---|---|
| Name (≤30) | Form Merge: PDF Mail Merge |
| Subtitle (≤30) | Fill PDF forms from a CSV |
| Bundle ID | com.runlumi.formmerge |
| Primary / secondary category | Productivity / Business |
| Price | $29.99 one-time (founder approved 2026-12-08; was the hypothesis in PRODUCT.md / the validation brief) |
| Age rating | 4+ |
| App Privacy | Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID). Not used to track. Since 2026-12-19 (TelemetryKit); see [docs/TELEMETRY.md](../../docs/TELEMETRY.md). |
| Export compliance | `ITSAppUsesNonExemptEncryption = NO` |
| Support URL / Privacy policy URL | https://cjs.vn/mac-app-support / https://cjs.vn/mac-app-privacy |
| Copyright | 2026 Cloudjet Solutions Pte. Ltd. |

## Promotional text (≤170)
Fill a fillable PDF from a spreadsheet: one finished PDF per row, checked before a single file is written. Runs entirely on your Mac.

## Description
Form Merge fills an existing fillable PDF form with the rows of a CSV file.

• Columns are matched to form fields by name, and you can change any match
• Every row is checked first: missing values, checkbox and choice values the form doesn't accept, and text that's too long
• Preview the exact result for any row before you export
• One PDF per row, editable or flattened, or one combined PDF
• File names from your columns, e.g. "{Last name} enrolment"; existing files are never overwritten
• Progress, cancel at any time, and a CSV log of what was written

No account, and your files are never uploaded. Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings.

Form Merge works with standard AcroForm PDFs. It does not support XFA (dynamic) forms, run form scripts, recalculate calculated fields, apply signatures or send email. Export Numbers or Excel sheets as CSV first.

## Keywords (≤100)
mail merge,pdf form,fill,csv,spreadsheet,batch,certificate,acroform,fillable,bulk,generate

## Review notes
No sign-in. Choose a fillable PDF as the template and a CSV whose headers match its field names, choose an output folder (Choose Output Folder…), then press Merge.

## Screenshots
`screenshots/1.png` (1440×900): the real window with synthetic data, made with the Debug snapshot hook and `scripts/compose_screenshot.swift`.
