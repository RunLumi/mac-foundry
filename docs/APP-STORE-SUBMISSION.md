# Mac App Store submission: founder checklist

Covers Legal Binder, Redline, Form Merge, Billable and Typecase ([decision 0003](../strategy/decisions/0003-prepare-mac-app-store-submission.md)). Engineering has done the parts that need no Apple account. Every step below needs the founder's Apple account or judgement.

## Discovery gate (2026-12-10)

Before submitting any app, run `python3 scripts/discovery.py --release <App>` and review the [offline discovery standard](../strategy/OFFLINE-DISCOVERY.md), including paid production gate, actual Mac-specific search intent, truthful local/offline claims, localized metadata and public product page. A prepared archive, draft listing or account record is not a launch approval.

## Done in the repo

| Item | State |
|---|---|
| App Sandbox, user-selected files only; Typecase also has app-scoped bookmarks | Set in each `App.entitlements`; checked with `codesign` on the archives |
| Hardened runtime | On |
| Icon | Generated placeholder art (`scripts/make_app_icons.swift`); replace with designed icons when available |
| Category | Legal Binder and Billable: Business. Redline and Form Merge: Productivity. Typecase: Graphics & Design |
| Export compliance | `ITSAppUsesNonExemptEncryption = NO` (no encryption beyond the OS) |
| Privacy manifest | `PrivacyInfo.xcprivacy`: no tracking; collected types Product Interaction and Device ID, not linked, not tracking, purpose Analytics (first-party telemetry, see [TELEMETRY.md](TELEMETRY.md)); no required-reason APIs |
| Network | `com.apple.security.network.client` for first-party telemetry only; off switch in Settings |
| Debug-only demo hooks | Compiled out of Release (no `FOUNDRY_` strings in the archived binaries) |
| Release archive | `scripts/foundry.py archive <App> --team <TEAM>` archived all five on 2026-12-08 |
| Listing text | `Apps/<App>/APP-STORE.md` (name, subtitle, description, keywords, review notes) |

## Founder steps, in order

1. ~~**Choose the seller.**~~ Done 2026-12-08: the founder confirmed team `7MBXZKYSY4` (CLOUDJET SOLUTIONS PTE. LTD.) as the seller. Its name is shown on every listing.
2. **Sign Xcode in** to that team: Xcode > Settings > Accounts. Without this, export fails with `No Accounts` (seen 2026-12-08).
3. **Create certificates** if they don't exist yet: "Apple Distribution" (or "3rd Party Mac Developer Application") and **"Mac Installer Distribution"**. The installer certificate is missing on this Mac, and the upload package needs it. Xcode > Settings > Accounts > Manage Certificates can create both.
4. **Create five app records** in App Store Connect (My Apps > + > New App, platform macOS) with bundle IDs `com.runlumi.legalbinder`, `.redline`, `.formmerge`, `.billable`, `.typecase`. The archive step already registered the IDs under team 7MBXZKYSY4.
5. **Fill in each listing** from `Apps/<App>/APP-STORE.md`. Supply a support URL, a privacy policy URL and the copyright line. Set the price (the hypotheses are in each file). App Privacy: "Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID)"; nothing used to track. Before archiving, write the telemetry configuration (see [APP-STORE-UPLOAD.md](APP-STORE-UPLOAD.md)).
6. **Screenshots** (see below): at least one per app.
7. **Check the remaining release gates** in each `Apps/<App>/RELEASE.md`. Hand walkthroughs, keyboard and VoiceOver use, and checking output in Acrobat are not done yet. Typecase session activation passed in a signed sandboxed build on 2026-12-08, and so did reopening a folder from its saved bookmark after relaunch (see below).
8. **Archive and upload:** `python3 scripts/foundry.py archive <App> --team <TEAM>`, then open the archive in Xcode's Organizer and choose Distribute App > App Store Connect. Or run `python3 scripts/foundry.py export <App> --team <TEAM>` and upload the `.pkg` with Transporter.
9. **Submit for Review** in App Store Connect, one app at a time. Answer review questions honestly. The listings make no court-rule, redaction, tax or licensing claims.

## Screenshots

Each app has `Apps/<App>/screenshots/1.png` (1440×900, synthetic data). To remake one:

1. Build Debug (`python3 scripts/foundry.py build <App>`) and run the binary with the demo variables plus `FOUNDRY_SNAPSHOT_DIR=<dir> FOUNDRY_WINDOW_SIZE=1180x700`. The Debug-only snapshot hook activates the window, captures it as the window server draws it (an app may capture its own windows without Screen Recording permission), writes `<window title>.png` and quits. Each app's `#if DEBUG` loader lists its `FOUNDRY_DEMO_*` variables; Billable also needs `FOUNDRY_STORE_DIR` pointing at a store with rates, or the invoice shows $0.00.
2. Frame it: `swift scripts/compose_screenshot.swift <capture.png> Apps/<App>/screenshots/1.png 1440x900 "<caption>"`. The output is opaque RGB, as App Store Connect requires.

Use synthetic data only. Never capture a real client's document.

## Typecase activation check (before pressing Release)

**Result, 2026-12-08:** passed. A signed, sandboxed Debug build (team 7MBXZKYSY4, `com.apple.security.app-sandbox` on) activated 4 of 4 font files for the login session and deactivated 4 of 4, exit 0. The fonts (copies of Arial, Didot, Futura and Georgia from `build/demo-inputs/typecase`) were placed inside the Debug app bundle and the app re-signed, because macOS blocks writing into the app's container. This covers session activation under the sandbox; it does not cover a folder chosen in the Open panel and reopened from its security-scoped bookmark after relaunch. Do that once by hand:

Build a signed, sandboxed Debug copy:

```bash
cd Apps/Typecase && xcodebuild -project Typecase.xcodeproj -scheme Typecase -configuration Debug -destination generic/platform=macOS -derivedDataPath /Volumes/SSD/mac-foundry-build/Typecase-SignedDebug -allowProvisioningUpdates DEVELOPMENT_TEAM=7MBXZKYSY4 build
```

Open it, add a folder of fonts you own with the Add Fonts button (folder icon in the toolbar), quit, then run it again with `FOUNDRY_DEMO_ACTIVATE=1`. It activates every face from the bookmarked folder in a temporary project, prints each file's outcome, deactivates, and exits 0 only if every file activated.

## Automated accessibility audit

Each of the five apps has a `<App>UITests` target that launches it with the Debug demo inputs and runs Xcode's `performAccessibilityAudit()` (`qa/UITests/AccessibilityAuditTests.swift`). It needs Automation Mode (`automationmodetool enable-automationmode-without-authentication`, once per Mac). From `Apps/<App>`, for example Redline:

```bash
TEST_RUNNER_FOUNDRY_DEMO_ORIGINAL=$PWD/../../build/demo-inputs/redline/original.pdf TEST_RUNNER_FOUNDRY_DEMO_REVISED=$PWD/../../build/demo-inputs/redline/revised.docx xcodebuild test -project Redline.xcodeproj -scheme Redline -destination platform=macOS -allowProvisioningUpdates DEVELOPMENT_TEAM=7MBXZKYSY4 ENABLE_APP_SANDBOX=NO CODE_SIGN_ENTITLEMENTS=
```

The `TEST_RUNNER_` variables go in xcodebuild's environment, not after it as build settings. The sandbox is switched off for the test build only, so the app can read the demo files by path.

What the gate checks, and what it does not:

- It fails on missing descriptions, roles, hit regions, clipped text, Dynamic Type and actions in the apps' own views. It skips findings on elements SwiftUI, AppKit or PDFKit create (layout groups, tables, outlines, menu pickers, slider thumbs, PDF form widgets).
- Contrast is reported, not gated: on macOS the audit failed plain black text on white paper. Measure the flagged texts in the attached screenshot with `swift scripts/measure_contrast.swift <screenshot.png> <test log>`.
- It audits three screens per app: the demo workspace in light and in dark (via the Debug `FOUNDRY_APPEARANCE` hook), and the empty first-launch state. It is not a VoiceOver walkthrough.
- `DEVELOPMENT_TEAM=7MBXZKYSY4 scripts/run_accessibility_audits.sh <out dir> [App ...]` runs all three for each app, saves the logs and one screenshot per variant, and deletes its build folders afterwards. Keep the Mac idle while it runs: a window in front of the app spoils the screenshot and the contrast reading.
- Result on 2026-12-08: all five pass in light, dark and empty states. In dark mode no app text measured below the system baseline.

Result on 2026-12-08, after the fixes in this change: all five pass. Fixed: Legal Binder's footer note used tertiary grey (1.8:1); Form Merge drew status text in green, orange or red (2.2:1, now the symbol carries the colour); Redline's margin notes and Billable's invoice totals had no role; Redline's compared text had an unnamed container. Left as is: standard secondary-grey captions measure about 2.5–3.1:1 at 1× on sidebars and grey rows, the system style other Mac apps use.

These fixes are not in the 1.0 builds now in review.

## Typecase folder reopen check

`Apps/Typecase/UITests/FolderReopenTests.swift` chooses a font folder in the real Open panel and quits. It then relaunches the app and rescans the library through the saved bookmark. Run it from `Apps/Typecase`, with the store in a new folder inside the app's container:

```bash
TEST_RUNNER_FOUNDRY_REOPEN_FOLDER=$(cd ../../build/demo-inputs/typecase && pwd -P) TEST_RUNNER_FOUNDRY_STORE_DIR=$HOME/Library/Containers/com.runlumi.typecase/Data/tmp/reopen-$(date +%s) xcodebuild test -project Typecase.xcodeproj -scheme Typecase -destination platform=macOS -only-testing:TypecaseUITests/FolderReopenTests -allowProvisioningUpdates DEVELOPMENT_TEAM=7MBXZKYSY4
```

Xcode's test build adds a read-only exception for the whole disk, so a passing UI test does not prove the bookmark works on its own. To prove it, copy the built app and re-sign the copy with `App.entitlements` and the Apple Development identity. Then launch it with the same `FOUNDRY_STORE_DIR` and `FOUNDRY_DEMO_ACTIVATE=1`.

Result on 2026-12-08:
- The UI test found 10 faces, and 10 again after relaunch and rescan.
- The re-signed copy, with no test exceptions, restored the folder with no warnings and activated, then deactivated, 4 of 4 files (exit 0).
- Control: the same copy given the folder only by path, without a bookmark, was refused ("couldn't be opened", no faces, exit 1).
