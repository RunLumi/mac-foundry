# Mac App Store submission: founder checklist

Covers Legal Binder, Redline, Form Merge, Billable and Typecase ([decision 0003](../strategy/decisions/0003-prepare-mac-app-store-submission.md)). Engineering has done the parts that need no Apple account. Every step below needs the founder's Apple account or judgement.

## Done in the repo

| Item | State |
|---|---|
| App Sandbox, user-selected files only; Typecase also has app-scoped bookmarks | Set in each `App.entitlements`; checked with `codesign` on the archives |
| Hardened runtime | On |
| Icon | Generated placeholder art (`scripts/make_app_icons.swift`); replace with designed icons when available |
| Category | Legal Binder and Billable: Business. Redline and Form Merge: Productivity. Typecase: Graphics & Design |
| Export compliance | `ITSAppUsesNonExemptEncryption = NO` (no encryption beyond the OS) |
| Privacy manifest | `PrivacyInfo.xcprivacy`: no tracking, no data collected, no required-reason APIs |
| Debug-only demo hooks | Compiled out of Release (no `FOUNDRY_` strings in the archived binaries) |
| Release archive | `scripts/foundry.py archive <App> --team <TEAM>` archived all five on 2026-12-08 |
| Listing text | `Apps/<App>/APP-STORE.md` (name, subtitle, description, keywords, review notes) |

## Founder steps, in order

1. ~~**Choose the seller.**~~ Done 2026-12-08: the founder confirmed team `7MBXZKYSY4` (CLOUDJET SOLUTIONS PTE. LTD.) as the seller. Its name is shown on every listing.
2. **Sign Xcode in** to that team: Xcode > Settings > Accounts. Without this, export fails with `No Accounts` (seen 2026-12-08).
3. **Create certificates** if they don't exist yet: "Apple Distribution" (or "3rd Party Mac Developer Application") and **"Mac Installer Distribution"**. The installer certificate is missing on this Mac, and the upload package needs it. Xcode > Settings > Accounts > Manage Certificates can create both.
4. **Create five app records** in App Store Connect (My Apps > + > New App, platform macOS) with bundle IDs `com.runlumi.legalbinder`, `.redline`, `.formmerge`, `.billable`, `.typecase`. The archive step already registered the IDs under team 7MBXZKYSY4.
5. **Fill in each listing** from `Apps/<App>/APP-STORE.md`. Supply a support URL, a privacy policy URL and the copyright line. Set the price (the hypotheses are in each file). App Privacy: "Data Not Collected".
6. **Screenshots** (see below): at least one per app.
7. **Check the remaining release gates** in each `Apps/<App>/RELEASE.md`. Hand walkthroughs, keyboard and VoiceOver use, and checking output in Acrobat are not done yet. Typecase activation has never been run from a signed sandboxed build, so test it before you submit.
8. **Archive and upload:** `python3 scripts/foundry.py archive <App> --team <TEAM>`, then open the archive in Xcode's Organizer and choose Distribute App > App Store Connect. Or run `python3 scripts/foundry.py export <App> --team <TEAM>` and upload the `.pkg` with Transporter.
9. **Submit for Review** in App Store Connect, one app at a time. Answer review questions honestly. The listings make no court-rule, redaction, tax or licensing claims.

## Screenshots

The app's built-in debug snapshot can't draw sidebars or PDF pages, so it is not good enough for the store. Capture the real window instead:

1. Build Debug and open the app with synthetic data, e.g. `FOUNDRY_DEMO_INPUT=<folder of synthetic PDFs> DerivedData/LegalBinder/Build/Products/Debug/LegalBinder.app/Contents/MacOS/LegalBinder`. Each app's `#if DEBUG` loader lists its variables (`FOUNDRY_DEMO_*`, `FOUNDRY_STORE_DIR`).
2. Size the window to about 1440×900, then press ⌘⇧4, Space and click the window.
3. Frame the capture: `swift scripts/compose_screenshot.swift capture.png Apps/<App>/screenshots/1.png` (2880×1800).

Use synthetic data only. Never capture a real client's document. Set Billable's rates first, so the invoice doesn't show $0.00.
