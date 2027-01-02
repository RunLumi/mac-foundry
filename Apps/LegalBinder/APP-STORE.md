# Legal Binder: App Store Connect listing (draft)

Everything below is a draft for the founder to review in App Store Connect. Fields marked **Founder** need a decision or a real URL; none is invented here.

| Field | Value |
|---|---|
| Name (≤30) | Legal Binder |
| Subtitle (≤30) | Exhibit stamps & Bates binders |
| Bundle ID | com.runlumi.legalbinder |
| Primary / secondary category | Business / Productivity |
| Price | $59.99 one-time (founder approved 2026-12-08; was the hypothesis in PRODUCT.md / the validation brief) |
| Age rating | 4+ (no objectionable content, no web access, no user-generated content) |
| App Privacy | Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID). Not used to track. Since 2026-12-19 (TelemetryKit); see [docs/TELEMETRY.md](../../docs/TELEMETRY.md). |
| Export compliance | `ITSAppUsesNonExemptEncryption = NO` is set in Info.plist |
| Support URL / Privacy policy URL | https://cjs.vn/mac-app-support / https://cjs.vn/mac-app-privacy |
| Copyright | 2026 Cloudjet Solutions Pte. Ltd. |

## Promotional text (≤170)
Turn a folder of PDFs into one Bates-numbered exhibit binder with labels, an index page and bookmarks. Everything runs on your Mac.

## Description
Legal Binder assembles exhibit PDFs into a single binder, ready to review.

• Bates numbers on every page, with your prefix and starting number
• Exhibit labels (A, B, C or 1, 2, 3) stamped in an added margin, never over the page content
• An optional index page listing each exhibit's Bates range
• Bookmarks for every exhibit
• A review ledger that flags text that may be sensitive, and pages with no text layer, so you can check them before building

Your files never leave your Mac. Legal Binder has no account and no cloud, and it never changes your original PDFs. Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings.

Important: Legal Binder does not redact. Text flags are a review aid, not a guarantee, and scanned pages need OCR before their text can be checked. Pages are redrawn, so form fields, annotations, links and signatures are not kept. Check your court's rules for exhibit format.

## Keywords (≤100, comma-separated, no spaces wasted)
pdf,numbering,sticker,label,lawyer,litigation,paralegal,discovery,trial,court,evidence,index

English subtitle and keywords changed on 2027-01-02 for the version after 1.0 (live subtitle: "Bates exhibit binders"). The keywords no longer repeat words from the name and subtitle. The live description is shorter than the one above; push the one in STORE-LISTING.md with the next version.

## Review notes
No sign-in. To try it: Add Exhibits… (⌘O), choose two or more PDFs, press ⌘R to scan, tick each flag as reviewed, tick the acknowledgement and press Build Exhibit PDF.

## Screenshots
`screenshots/1.png` (1440×900): the real window with synthetic data, made with the Debug snapshot hook and `scripts/compose_screenshot.swift`.
