# mac-improve run 2026-12-18 22:38 — PrintPreflight

This was an unattended cycle: Opus designed, reviewed and integrated; Haiku implemented the logic and translations.

**Store state.** At 22:37 +07, `asc_status.py` found no rejected versions and no unresolved review messages. Redline 1.0.3 (5) is WAITING_FOR_REVIEW (1.0.2 on sale). Every other store app is WAITING_FOR_REVIEW. There were no open mac-improve PRs.

**Why PrintPreflight.** Its last pass (2026-12-15 04:39) was the oldest among the store apps. 0.1.0 (3) has been in review since 2026-12-12, so this run improves and merges only. Print Preflight is a high-consequence (preflight) app, so its next submission waits for the founder anyway; see the [release queue](../release-queue.md).

## Ideas ([full spec](../../Apps/PrintPreflight/docs/improvements/ideas-20261218-2238.md))

| # | Idea | Result |
|---|---|---|
| 1 | Measured bleed per edge: app-side `PageGeometry` reads the trim, bleed and media boxes of one page and reports bleed on each edge in mm, plus the short edges. `FindingLocator` maps a finding label back to its file inside the current selection (refuses `..`, `.`, empty or absolute parts). Shared engine unchanged | Shipped |
| 2 | Issue-to-geometry inspector (DESIGN.md signature interaction): select a page finding and a 280 pt inspector draws media (dotted), bleed (dashed) and trim (solid) to scale with the short edge marked, beside trim size, the four edge values with a symbol and the word "short", the requirement and a fallback-box note. No artwork is drawn; the caption says so. VoiceOver reads it as one sentence | Shipped |
| 3 | Proof ▸ Next Warning ⌘] / Previous Warning ⌘[ (warnings only, wrapping, in on-screen order), Proof ▸ Copy Finding ⇧⌘C and Edit ▸ Copy ⌘C on the list copy the finding's report line | Shipped |
| 4 | Review PDF a client can read: criteria line "Minimum bleed: 3 mm · Target trim: A4 (210 × 297 mm)" / "any size", a "Made: yyyy-MM-dd HH:mm" line, and a default file name with the job reference and date (unsafe characters removed, 80-character cap) | Shipped |
| 5 | Six more languages (zh-Hant, nl, pl, tr, sv, id): 75 keys × 15 languages; 0.1.1 listing drafts for 16 locales in `STORE-LISTING.md`, What's New updated | Shipped in source and STORE-LISTING.md; not pushed to App Store Connect (0.1.0 in review; founder approval needed) |

## Review notes (Opus)
- **Boundary agreement with the engine.** Haiku's first `shortEdges` used a 0.001 mm tolerance. A fixture with exactly 3 mm bleed comes back from the PDF round trip a hair short on two edges, and the engine's `BleedCheck.meets` (exact comparison) then warns. With the tolerance, the inspector would have shown no short edge for a page the engine warns about. `shortEdges` now compares in points with no tolerance, exactly like the engine, and a short value is rounded *down* to hundredths ("2.99 mm (short)"), so it never reads as the requirement. `testExactBoundaryAgreesWithTheEngine` pins this. The engine's own behaviour at the exact boundary is a possible false positive; it is shared code and was left unchanged (next idea below).
- The inspector loads geometry off the main actor (`Task.detached`) inside `.task(id:)`, so a new selection replaces the old read; results are dropped if the task was cancelled.
- `GeometryDetails` is split out from the inspector so its body and the Canvas are exercised by off-screen `ImageRenderer` tests (no window is shown).
- Stepping uses the visible order (`FindingGroups.group(…, hideInfo:)`), so hidden info rows are never selected.
- `reportName` is computed when the report is made, so the date is the export date.
- The review PDF stays English and locale-independent ("." decimals).

## Files changed
- **Sources (Apps/PrintPreflight):** `App.swift`, `PreflightReviewReport.swift`, `ProofCommands.swift`, `ProofViews.swift`; new `PageGeometry.swift`, `FindingLocator.swift`, `GeometryInspector.swift`, `WarningStepper.swift`, `ReportCriteria.swift`.
- **Tests:** `LocalizationTests.swift`, `PreflightReviewReportTests.swift`, `ProofCommandsTests.swift`; new `PageGeometryTests`, `FindingLocatorTests`, `GeometryDiagramTests`, `GeometryViewTests`, `WarningStepperTests`, `ReportCriteriaTests`.
- **Resources:** `Localizable.xcstrings` (53 → 75 keys, 9 → 15 languages).
- **Docs:** `STORE-LISTING.md`, `DESIGN.md`, `PRODUCT.md`, `RELEASE-EVIDENCE.md`, the ideas doc, this log, SESSION-LOG and the release queue.
- Shared modules are unchanged.

## Commands and results (Mac mini, macOS 27.2.1, Xcode 27.2)
- **Repo-root `swift test`** (`--scratch-path /Volumes/SSD/mac-foundry-build/improve/PrintPreflight/20261218-2238/spm`, base `fc105b0`; no shared module changed): exit 0, 0 errors; the known DocumentGapTests Vision/e5rt failure did not occur.
- **Unit tests, baseline** (`origin/main` `fc105b0`, same command with `-enableCodeCoverage YES`): TEST SUCCEEDED; PrintPreflight.app coverage **68.15% (428/628)**.
- **Unit tests, final** (`xcodegen generate && xcodebuild test -project PrintPreflight.xcodeproj -scheme PrintPreflight -destination platform=macOS -derivedDataPath /Volumes/SSD/mac-foundry-build/improve/PrintPreflight/20261218-2238/dd -skip-testing:PrintPreflightUITests -enableCodeCoverage YES CODE_SIGNING_ALLOWED=NO`): **Executed 96 tests, with 0 failures, TEST SUCCEEDED** (34 before). PrintPreflight.app coverage **75.59% (892/1180)**. Uncovered lines are mainly `App.swift` workspace view glue (drop, importer/exporter callbacks, pasteboard) and the inspector's async load path.
- **Release build** (`xcodebuild build … -configuration Release CODE_SIGNING_ALLOWED=NO`, DerivedData on the SSD): BUILD SUCCEEDED, no warnings from PrintPreflight sources, 15 `.lproj` folders.
- **Catalog audit** (`SWIFT_EMIT_LOC_STRINGS=YES` build): 75 extracted keys = 75 catalog keys, none stale; every key translated in all 15 languages with matching placeholders (`LocalizationTests`).
- **Network APIs:** `grep -rnE "URLSession|NWConnection|https?://" Apps/PrintPreflight/Sources`: no matches.
- **UI tests / accessibility audit / screenshots:** **not run (Mac in use)** — `idle-guard.sh 300` reported `BUSY: input 63s ago`.

## Gates / QA moved
Unit-level evidence only; nothing is marked passed.
- **DESIGN.md signature interaction (issue-to-geometry):** first implementation, unit- and render-tested; not reviewed on screen.
- **G02:** measured value per edge shown, short edges named in words.
- **G05:** warning stepping and copy reachable from the menu with shortcuts; no keyboard walkthrough run.
- **G06:** inspector reads as one VoiceOver sentence (tested); no audit, no manual VoiceOver.
- **G08/G01:** source PDFs are only read (SHA-256 unchanged in tests); review PDF names the date and exact criteria.
- **G13:** 15 languages, not native-reviewed.

## Not verified
- UI walkthrough, accessibility audit, light/dark screenshots (Mac in use).
- The inspector at the 760 × 500 minimum window in German and French (list width ~440 pt), Increase Contrast, manual VoiceOver and Full Keyboard Access.
- Inspector access to files inside a dropped or picked folder in the signed, sandboxed build (security scope of the folder URL).
- Native prepress review of the 15 translations and 16 listing drafts.
- Physical-device QA on other Macs and independent review: not run (founder waiver 2026-12-12). Printer-domain review: not run.

## Next suggested idea
- Engine boundary: decide (with FoundryDocuments tests for every dependent app) whether `BleedCheck.meets` should allow a sub-micron tolerance so an exactly-3 mm bleed written by common tools does not warn.
- Page thumbnail behind the boxes (neutral, untinted) with a toggle, still captioned "artwork not checked".
- Localize engine findings through a shared catalog.
