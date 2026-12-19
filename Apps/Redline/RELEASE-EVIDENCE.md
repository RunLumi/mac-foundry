# Redline release evidence

Build/commit: uncommitted working tree on branch `foundry/build-top-five` (base 2aae74a); unsigned Debug build only
OS, hardware and distribution: macOS 27.2.1, Xcode 27.2, Apple silicon (arm64); not distributed
Reviewer/date: none (agent-run checks only), 2026-12-08

Record a link or reproducible command and observed outcome for each gate in [release gates](../../docs/RELEASE-GATES.md). Unknown blocks commercial release.

| Gate | Status | Evidence / limitation |
|---|---|---|
| G01 | unknown | Engine test hashes both originals before and after a PDF ↔ DOCX compare (unchanged). The app was not exercised, so not passed. |
| G02 | unknown | Not validated |
| G03 | unknown | Not validated |
| G04 | unknown | Engine tests show compare and PDF render throw CancellationError when cancelled. App cancel path not exercised. |
| G05 | unknown | Not validated |
| G06 | unknown | Not validated |
| G07 | unknown | Not validated |
| G08 | unknown | Engine tests cover empty, unsupported, locked, text-less, damaged, non-UTF-8 and over-limit files. Missing/changed files, permissions, low disk and volume loss not tested. |
| G09 | unknown | Not validated |
| G10 | unknown | Not validated |
| G11 | unknown | Redline PDF re-opened with PDFKit (same Apple stack, not independent). One page rendered with `sips` and inspected visually. |
| G12 | unknown | Not validated |
| G13 | unknown | Not validated |
| G14 | unknown | Not validated |
| G15 | unknown | Not validated |

## Primary workflow
Synthetic fixture, expected artifact, independent verification, actual time/error observations:

2026-12-08, engine level only (not a UI walkthrough, not a signed build):

- Fixture: fictitious 9-paragraph services agreement and a revision with one replacement, one deletion, one inserted clause and one moved clause (`Tests/FoundryCompareTests/Fixtures.swift`). Regenerate the demo pair (PDF original, DOCX revision) and redline with `FOUNDRY_DEMO_OUTPUT=<folder> swift test --filter demoRedline`.
- Expected artifact: "4 changes: 1 insertions, 1 deletions, 1 replacements, 1 moves", words +14 / −9; cover with both SHA-256 hashes; redline body; change list on its own page; "Page n of N" footers.
- `swift test --scratch-path <own path> --filter FoundryCompareTests`: **37 tests, 37 passed, 0 failed** (run in the shared package). The three 20k-word performance tests each finished in under 0.3 s in that debug run; this is a sanity bound, not a G09 measurement.
- Defects found and fixed during this work: a wrapped line starting "Schedule A." was treated as a new clause; a paragraph split by a PDF page break was not recognised as a moved paragraph (now rejoined across the break).
- Visual check: page 1 of the demo redline converted with `sips` and inspected. Strikethrough, double underline, change marks, move notes, hashes and legend render as intended. Same rendering stack, not independent.
- `python3 scripts/foundry.py build Redline`: **BUILD SUCCEEDED** (unsigned Debug, `CODE_SIGNING_ALLOWED=NO`), no warnings from Redline or FoundryCompare sources. The app was not launched; no UI, keyboard, VoiceOver or screenshot evidence exists.

## User validation
Sample, target segment, unassisted completion, baseline comparator, repeated jobs, paid conversion, retention, refunds/support (record actual observations only):

## Score
Not scored until hard gates pass.

## Release decision
BLOCKED pending applicable evidence. Do not store customer data here.

## Candidate QA record

- Candidate version/build, source commit, artifact SHA-256: unknown
- Structured evidence JSON / local report: not generated
- Master QA Q01–Q08 / product cases: unknown
- Native XCUIAutomation tests / xcresult: unknown
- Critical/high defects and independent review: unknown

Use scripts/qa.py and docs/QA-RUBRIC.md; preserve exact candidate evidence. No applicable gate is marked passed by this template.

## Runtime snapshot (2026-12-08, unsigned Debug build)

Method: the Debug app was launched with synthetic demo inputs passed in environment variables (`#if DEBUG` hooks only) and `FOUNDRY_SNAPSHOT_DIR` (FoundryUI `DebugSnapshot`), in light appearance at the default window size. The app drew its own view hierarchy; this is not a screen capture. System materials (sidebar, selection highlight) and some PDFView content are not drawn faithfully, so those areas are **not visually verified**. Nothing was clicked by hand. Keyboard-only use, VoiceOver, dark appearance and small-window layouts are **not tested**.

Observed: original `MSA v1 (synthetic).pdf` vs revised `MSA v2 (synthetic).docx` compared to 4 changes (1 replacement, 1 deletion, 1 insertion, 1 moved paragraph, +14/−9 words). The galley shows strikethrough deletions, underlined insertions and bracketed change numbers; the margin notes list all four with locations; the first change is selected. To check on screen: contrast of the fixed red/blue change text on the system selection highlight.

## mac-improve run 2026-12-12 23:39 (branch `feat/mac-improve-Redline-20261212-2339`)

Changes: two-file drop / Choose Both Versions… (⌥⌘O); Copy Change List (⇧⌘C); "Change n of N" status, VoiceOver announcements on step and on finished compare, Reduce Motion for galley scroll; export re-hashes both sources and refuses if missing or changed, and checks the rendered PDF opens with pages. See [ideas](docs/improvements/ideas-20261212-2339.md) and [run log](../../docs/mac-improve-runs/20261212-2339-Redline.md).

- `swift test` (repo root, own scratch path): exit 0, 111 test cases passed, 0 failed.
- `xcodebuild test … -skip-testing:RedlineUITests CODE_SIGNING_ALLOWED=NO`: **Executed 71 tests, 0 failures, TEST SUCCEEDED** (28 new: 16 pair-drop/export-guard, 12 change-list/navigation).
- Release build (`-configuration Release`, unsigned): BUILD SUCCEEDED, no warnings in Redline sources.
- Gate movement (unit-level evidence only, none marked passed): G01/G08/G11 gain tests that an export is refused when a source is modified or deleted after Compare and that source bytes are unchanged by export; G05 gains a menu path for choosing both files; G06 gains Reduce Motion handling and announcements (no VoiceOver walkthrough).
- Not run: UI walkthrough / screenshots, VoiceOver and Full Keyboard Access by hand, physical-device QA on other Macs and independent review (not run, founder waiver 2026-12-12).

## Candidate 1.0.1 (3) — 2026-12-13 (mac-improve release step)

- Source: `origin/main` 50fec09 (PR #47) plus this bump (MARKETING_VERSION 1.0.1, CURRENT_PROJECT_VERSION 3).
- Redline unit tests at the release commit: Executed 71 tests, 0 failures, TEST SUCCEEDED. Repo `swift test`: exit 0 (run on PR #47 content).
- `xcodebuild archive -configuration Release DEVELOPMENT_TEAM=7MBXZKYSY4`: ARCHIVE SUCCEEDED; archive reports 1.0.1 (3).
- Signed for the Mac App Store with `sign-mas.sh` steps (identity 011AACAA…, Xcode-managed profile "Mac Team Store Provisioning Profile: com.runlumi.redline", expires 2027-12-07); `codesign --verify --strict --deep` passed; entitlements: app-sandbox, files.user-selected.read-write only. `Redline.pkg` SHA-256 `927f206e61043194147c0080b0a3d2576facebaada84356bed30b8e006c05a11`, installer signature checked with pkgutil.
- iTMSTransporter upload: "1 package was uploaded successfully"; build 3 processing state VALID; usesNonExemptEncryption false; attached to version 1.0.1 (release type MANUAL).
- Listing: description, What's New and review notes updated to match this build; screenshot carried over from 1.0 (still shows the current window layout; the status line now also shows the change position).
- Physical-device QA on other Macs and independent review: not run (founder waiver 2026-12-12). UI walkthrough, manual VoiceOver/keyboard: not run.
- Publication approval: founder's standing authorization of 2026-12-12 for the mac-improve cycle. Release to sale stays with the founder (MANUAL).
- App Review: submitted 2026-12-13 00:48 +07, submission `7ec37f17-e5c7-4153-bf50-fa06204b9c5c`, state WAITING_FOR_REVIEW.

## mac-improve run 2026-12-16 10:38 (branch `feat/mac-improve-Redline-20261216-1038`)

Changes: change-kind filter (⌘1–⌘5, margin-note picker, filtered stepping, stable numbers); same-file guard; contrast-safe inks with Increase Contrast variants; nine-language interface (100 keys); 1.0.2 listing and nine localized listings. See [ideas](docs/improvements/ideas-20261216-1038.md) and [run log](../../docs/mac-improve-runs/20261216-1038-Redline.md).

- `swift test` (repo root, own scratch path): exit 0, 111 test cases passed, 0 failed.
- `xcodebuild test … -skip-testing:RedlineUITests CODE_SIGNING_ALLOWED=NO`: **Executed 111 tests, 0 failures, TEST SUCCEEDED** (40 new).
- Release build (unsigned): BUILD SUCCEEDED; nine `.lproj` folders in the app.
- Gate movement (unit-level evidence only, none marked passed): G02/G05 filter and same-file refusal; G06 computed ink contrast; G13 catalog completeness and placeholder parity (translations not native-reviewed).
- Not run: UI walkthrough, accessibility audit and screenshots (Mac in use: idle-guard BUSY), on-screen contrast and Increase Contrast, VoiceOver/Full Keyboard Access by hand, physical-device QA on other Macs and independent review (not run, founder waiver 2026-12-12).

## Candidate 1.0.2 (4) — 2026-12-16 (mac-improve release step)

- Source: `origin/main` b7e8230 (PR #78) plus this bump (MARKETING_VERSION 1.0.2, CURRENT_PROJECT_VERSION 4; highest uploaded build was 3).
- Redline unit tests at the bump commit: Executed 111 tests, 0 failures. Repo `swift test` on the PR #78 content: exit 0, 111 passed.
- `xcodebuild archive -configuration Release DEVELOPMENT_TEAM=7MBXZKYSY4`: ARCHIVE SUCCEEDED; archive reports 1.0.2 (4).
- Signed with a run-local copy of `sign-mas.sh` whose profile folder symlinks the Xcode-managed "Mac Team Store Provisioning Profile: com.runlumi.redline" (identity 011AACAA…); `codesign --verify --strict --deep` passed; entitlements: app-sandbox, files.user-selected.read-write only; installer signature checked with pkgutil. `Redline.pkg` SHA-256 `64bcb43afc6ee876f1a2835349eb6bb65d13ee5c796302cc908c38971b97c0a7`.
- Physical-device QA on other Macs and independent review: not run (founder waiver 2026-12-12). UI walkthrough, accessibility audit, manual VoiceOver/keyboard: not run (Mac in use).
- Publication approval: founder's standing authorization of 2026-12-12 for the mac-improve cycle. Release to sale stays with the founder (MANUAL).
- iTMSTransporter upload: "1 package was uploaded successfully"; build 4 processing state VALID; usesNonExemptEncryption false; attached to version 1.0.2 (created 2026-12-16 via the API, release type MANUAL). `origin/main` 19b4c80 (PR #79) has the same Apps/Redline content as the archived commit.
- Listing: en-US description, promotional text, keywords, What's New and review notes from APP-STORE.md; nine localized version and app-info localizations (de-DE, es-ES, fr-FR, it, ja, ko, pt-BR, zh-Hans, vi; machine-drafted, not native-reviewed). Screenshot carried over from 1.0.1 (does not show the new filter picker; recapture queued). `asc_ready.py`: all fields present.
- App Review: submitted 2026-12-16 14:26 +07, submission `e03106e7-9699-4366-b68d-640a518687c9`, state WAITING_FOR_REVIEW.

## mac-improve run 2026-12-17 22:38 (branch `feat/mac-improve-Redline-20261217-2238`)

Changes: Find in changes (⌘F); Copy Selected Change (⌥⌘C) and note shortcut menu; slip size/date with a non-blocking order warning and Swap; Compare Again after a source-changed/missing export refusal; six more languages (110 keys × 15) and 1.0.3 listings for 16 locales. See [ideas](docs/improvements/ideas-20261217-2238.md) and [run log](../../docs/mac-improve-runs/20261217-2238-Redline.md).

- `swift test` (repo root, own scratch path): exit 0, 138 test cases passed, 0 failed.
- `xcodebuild test … -skip-testing:RedlineUITests CODE_SIGNING_ALLOWED=NO -enableCodeCoverage YES`: **Executed 146 tests, 0 failures, TEST SUCCEEDED** (35 new). Redline.app line coverage 90.94 % → 91.97 %.
- Release build (unsigned): BUILD SUCCEEDED; 15 `.lproj` folders.
- Gate movement (unit-level evidence only, none marked passed): G02/G05 search and single-change copy; G08/G11 order check and recompare recovery; G13 catalog completeness (not native-reviewed).
- Not run: UI walkthrough, accessibility audit and screenshots (screen locked), VoiceOver/Full Keyboard Access by hand, physical-device QA on other Macs and independent review (not run, founder waiver 2026-12-12).

## Candidate 1.0.3 (5) — 2026-12-17 (mac-improve release step)

- Source: `origin/main` 728139a (PR #93) plus this bump (MARKETING_VERSION 1.0.3, CURRENT_PROJECT_VERSION 5; highest uploaded build was 4).
- Redline unit tests at the bump commit: **Executed 146 tests, 0 failures**. Repo `swift test` on the PR #93 content: exit 0, 138 passed.
- `xcodebuild archive -configuration Release DEVELOPMENT_TEAM=7MBXZKYSY4`: ARCHIVE SUCCEEDED; archive reports 1.0.3 (5).
- Signed with a run-local copy of `sign-mas.sh` whose profile folder symlinks the Xcode-managed "Mac Team Store Provisioning Profile: com.runlumi.redline" (expires 2027-12-07); `codesign --verify --strict --deep` passed; entitlements: app-sandbox and files.user-selected.read-write only; installer signature checked with pkgutil. `Redline.pkg` SHA-256 `354293fe2f4ebdbbf59c87069a2f750bc16563ac3c6cac252cfec1676958c990`.
- iTMSTransporter upload: "1 package was uploaded successfully"; build 5 VALID; usesNonExemptEncryption false (from Info.plist); attached to version 1.0.3, created 2026-12-17 via the API with release type **AFTER_APPROVAL** (founder instruction 2026-12-17).
- Listing: en-US description, promotional text, keywords and What's New 1.0.3 from APP-STORE.md; 15 localized version listings (de-DE, es-ES, fr-FR, it, ja, ko, pt-BR, zh-Hans, vi, and new zh-Hant, nl-NL, pl, tr, sv, id) and app-info names/subtitles; support URL set on the six new locales; review notes updated with the ⌘F and ⌥⌘C steps. Machine-drafted translations, not native-reviewed. Screenshot carried over from 1.0.1 (it shows nothing the build lacks but not the new search field or slip captions; recapture queued). `asc_ready.py`: all fields present.
- App Privacy "Data Not Collected" unchanged: no network APIs, analytics or accounts in `Apps/Redline/Sources`.
- Physical-device QA on other Macs and independent review: not run (founder waiver 2026-12-12). UI walkthrough, accessibility audit, manual VoiceOver/keyboard: not run (screen locked).
- Publication approval: founder's standing authorization of 2026-12-12 for the mac-improve cycle; release type AFTER_APPROVAL, so an approved build goes on sale without a separate release step.
- App Review: submitted 2026-12-17 23:13 +07, submission `92def247-5dce-48bc-aa65-70b2296e055a`, state WAITING_FOR_REVIEW.

## mac-improve run 2026-12-19 10:39 (branch `feat/mac-improve-Redline-20261219-1039`)

Changes: Go to Change (⌘L); Export Change List as CSV (⇧⌘E, formula-like cells neutralised); Copy Shown Changes (⇧⌥⌘C); slip shortcut menu (Show in Finder, Open in Default App, Remove File); four more languages (da, fi, nb, cs; 132 keys × 19) and 1.0.4 listings for 20 locales. See [ideas](docs/improvements/ideas-20261219-1039.md) and [run log](../../docs/mac-improve-runs/20261219-1039-Redline.md).

- `swift test` (repo root, own scratch path): exit 0, 111 test cases passed, 0 failed.
- `xcodebuild test … -skip-testing:RedlineUITests CODE_SIGNING_ALLOWED=NO -enableCodeCoverage YES` (DerivedData on the internal disk): **Executed 196 tests, 0 failures, TEST SUCCEEDED** (50 new). Redline.app line coverage 91.97 % → 92.15 %.
- Release build (unsigned): BUILD SUCCEEDED; 20 `.lproj` folders.
- Gate movement (unit-level evidence only, none marked passed): G02/G05 Go to Change and shown-change copy; G08 non-destructive CSV export with injection guard; G13 catalog completeness for 19 locales (not native-reviewed).
- Not run: accessibility audit (UI test runner hung before establishing connection), UI walkthrough and screenshots, VoiceOver/Full Keyboard Access by hand, the CSV save panel and the slip menu on screen, physical-device QA on other Macs and independent review (not run, founder waiver 2026-12-12).

## Candidate 1.0.4 (6) — 2026-12-19 (mac-improve release step)

- Source: `origin/main` 4df2ec4 (PR #104) plus the bump feb2d17 (PR #105: MARKETING_VERSION 1.0.4, CURRENT_PROJECT_VERSION 6; highest uploaded build was 5).
- Redline unit tests at the bump commit (DerivedData on the internal disk): **Executed 196 tests, 0 failures**. Repo `swift test` on the PR #104 content: exit 0, 111 passed, 0 failed (shared code unchanged by the bump).
- `xcodebuild archive -configuration Release DEVELOPMENT_TEAM=7MBXZKYSY4`: ARCHIVE SUCCEEDED; archive reports 1.0.4 (6); 20 `.lproj` folders.
- Signed with a run-local copy of `sign-mas.sh` whose profile folder symlinks the Xcode-managed "Mac Team Store Provisioning Profile: com.runlumi.redline" (expires 2027-12-07); `codesign --verify --strict --deep` passed; entitlements: app-sandbox and files.user-selected.read-write only; installer signature checked with pkgutil. `Redline.pkg` SHA-256 `a2642f186634538a69b4043f0798a981bba52683a9a0ebfe1263eca30e567d54`.
- iTMSTransporter upload: "1 package was uploaded successfully"; build 6 VALID; usesNonExemptEncryption false (from Info.plist); attached to version 1.0.4, created 2026-12-19 via the API with release type **AFTER_APPROVAL**.
- Listing: en-US description, promotional text, keywords and What's New 1.0.4 from APP-STORE.md; 15 existing localized listings updated (description bullets, language list, What's New 1.0.4); new version localizations da, fi, no, cs with support URL, and their app-info names/subtitles and privacy URL. Machine-drafted translations, not native-reviewed. Review notes updated with ⌘L and ⇧⌘E steps. Screenshot carried over from 1.0.1 (it shows nothing the build lacks, but not the new commands; recapture queued). `asc_ready.py`: all fields present.
- App Privacy "Data Not Collected" unchanged: no network APIs, analytics or accounts in `Apps/Redline/Sources` or the shared modules it links (grep for URLSession/NWConnection/URLRequest/http: none).
- Physical-device QA on other Macs and independent review: not run (founder waiver 2026-12-12). Accessibility audit: not run (UI test runner hung before establishing connection). Manual VoiceOver/keyboard check of the new sheet, CSV save panel and slip menu: not run.
- Publication approval: founder's standing authorization of 2026-12-12 for the mac-improve cycle; release type AFTER_APPROVAL (founder instruction 2026-12-17), so an approved build goes on sale without a separate release step.
- App Review: submitted 2026-12-19 11:04 +07, submission `f263c7d9-76ab-42f3-b393-defc3db1ee46`, state WAITING_FOR_REVIEW.


## Telemetry

2026-12-19: TelemetryKit added (on by default, Settings switch, network.client entitlement). The evidence above predates it; the next build must re-run the G10 privacy gate.
