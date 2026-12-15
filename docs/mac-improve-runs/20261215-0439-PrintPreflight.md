# mac-improve run 2026-12-15 04:39 — PrintPreflight

This was an unattended cycle: Opus designed and reviewed, Haiku implemented.

**Store state.** At 04:38 +07, `asc_status.py` found no rejected versions and no unresolved review messages. Redline 1.0.1 is READY_FOR_SALE. Every other store app is WAITING_FOR_REVIEW. There were no open mac-improve PRs.

**Why PrintPreflight.** It comes first alphabetically among the store apps never improved. Its 0.1.0 (build 3) has been in review since 2026-12-12, so this run improves and merges only. Print Preflight is a high-consequence (preflight) app, so any submission waits for the founder anyway. The release is queued in the [release queue](../release-queue.md).

## Ideas ([full spec](../../Apps/PrintPreflight/docs/improvements/ideas-20261215-0439.md))

| # | Idea | Result |
|---|---|---|
| 1 | A Proof menu: Add PDFs or Folders… ⌘O, Inspect ⌘R, Cancel Inspection ⌘., Export Review PDF… ⌘E, Clear Selection ⇧⌘⌫. The menu and the window buttons share one tested `ProofCommandState`, so a command is never enabled when its button is not (Inspect needs files, no running job and a valid profile) | Shipped |
| 2 | Drop PDFs or folders from Finder to add them to the batch. Duplicates are ignored. Packages and other files are refused by name ("Not added: logo.png. Drop PDFs or folders."). Capped at 1000 items, refused while inspecting, and adding clears stale findings. Dashed outline while hovering, no animation. A Clear button empties the batch. The picker still replaces the batch, as before | Shipped |
| 3 | A trim preset menu (Any size, A4, A5, A6, US Letter, US Legal, Business card 85 × 55, Custom) fills the width and height fields. A sentence under the fields explains an out-of-range bleed or trim, or a trim with only one side set, and Inspect stays disabled. `ProfileCheck` mirrors the engine's own limits, so the generic "Invalid or unsupported input" alert can no longer appear from the profile | Shipped |
| 4 | Findings grouped by file ("Flyer A4 no bleed.pdf — Warnings: 2 · To review: 2"). Each row shows a symbol plus the word Warning, Review or Info (the word in primary text; only the symbol is tinted), and the page on its own line. VoiceOver reads each row as one sentence. The footer reads "Files: 3 · Warnings: 3 · To review: 7", and the review PDF gains a "Files · Warnings · To review" line. Counts use a "Label: N" form so no language shows "1 warnings" | Shipped |
| 5 | String Catalog with 53 keys in de, es, fr, it, ja, ko, pt-BR, vi and zh-Hans, with prepress terms per language. `STORE-LISTING.md` has 0.1.1 drafts for ten locales. Engine findings (shared FoundryDocuments) and the review PDF stay English, and the listing says so | Shipped in source and STORE-LISTING.md. Not pushed to App Store Connect (0.1.0 in review; founder approval needed) |

## Files changed
- **Sources:** `Apps/PrintPreflight/Sources/{App,PreflightReviewReport}.swift`. New `Sources/{ProofCommands,ProofViews,FileSelection,TrimProfile,FindingGroups,BundleToken}.swift`.
- **Resources:** new `Resources/Localizable.xcstrings`.
- **Tests:** `Tests/PreflightReviewReportTests.swift` (one assertion added). New `Tests/{ProofCommands,FileSelection,TrimProfile,FindingGroups,Localization}Tests.swift`.
- **Project:** `project.yml` (`developmentLanguage: en`).
- **Docs:** `STORE-LISTING.md`, `DESIGN.md`, `PRODUCT.md`, `RELEASE-EVIDENCE.md`, the ideas doc, this log, SESSION-LOG and the release queue.
- Shared modules are unchanged.

## Commands and results (Mac mini, macOS 27.2.1, Xcode 27.2)
- **Repo-root `swift test`** (`--scratch-path /Volumes/SSD/mac-foundry-build/improve/PrintPreflight/20261215-0439/spm`, base `324d87a`; no shared module changed later): exit 0. Swift Testing runs passed (27, 45, 29, 41, 16 and 62 tests), and the XCTest runs had 0 failures. The known DocumentGapTests Vision/e5rt failure did not occur.
- **Unit tests** (`xcodegen generate && xcodebuild test -project PrintPreflight.xcodeproj -scheme PrintPreflight -destination platform=macOS -derivedDataPath $TMPDIR/pp-dd-final -skip-testing:PrintPreflightUITests CODE_SIGNING_ALLOWED=NO`):
  - Baseline: 1 test.
  - Final: **Executed 34 tests, with 0 failures, TEST SUCCEEDED**.
- **Release build** (`xcodebuild build … -configuration Release CODE_SIGNING_ALLOWED=NO`, DerivedData on the SSD): BUILD SUCCEEDED. No warnings came from PrintPreflight sources. The app ships nine `.lproj` folders, with English as the development language.
- **UI test target:** compiles (`build-for-testing`, Haiku run).
- **Catalog audit** (Haiku run, `SWIFT_EMIT_LOC_STRINGS=YES`): 53 extracted keys and 53 catalog keys, with an empty diff both ways. Placeholder parity is checked in `LocalizationTests`.
- **Network APIs:** `grep -rnE "URLSession|NWConnection|https?://" Apps/PrintPreflight/Sources` found no matches.
- **UI tests:** **not run effectively (screen locked)**. `idle-guard.sh 300` passed (idle 19326 s), but the console session reported `CGSSessionScreenIsLocked = true`. All 4 UI tests (3 accessibility audits and the walkthrough) failed after about 60 s each with "Failed to activate application … (current state: Running Background)". This is environmental. No audit result and no screenshots exist. A lesson was added to the automation README. Synthetic walkthrough fixtures were generated under the run folder and deleted at cleanup.

## Review notes (Opus)
- The menu and the buttons share one `ProofCommandState`. The geometry fields stay disabled while inspecting, so the stale-result clearing still covers every criterion change.
- The report summary first read "Summary: 1 files…", and the header and footer read "1 warnings". All three became "Label: N" forms, which read correctly in every language and need no plural tables.
- Group identity uses the group's position, not the file label, because two job folders can share a name.
- The engine message is shown with `Text(verbatim:)`, because it is English data from the shared engine, not a UI key.
- The walkthrough's English lookups still hold: every label it queries is unchanged, and finding text is found through `label CONTAINS` on the row's VoiceOver sentence.
- Choosing "Custom" in the preset menu leaves the fields as they are, so the menu shows the matching preset again. This is accepted: Custom only means "type your own".

## Gates / QA moved
Unit-level evidence only:
- **G02:** the profile problem is stated before running, and status is shown as a symbol and a word, not colour alone.
- **G05:** every core command is in the Proof menu with a shortcut. No keyboard-only walkthrough was run.
- **G06:** the VoiceOver row sentences are unit-tested. There was no audit (screen locked) and no manual VoiceOver.
- **G08:** drop refusals are given by name and in words.
- **G13:** all catalog keys are translated in nine languages; not native-reviewed.

Nothing is marked passed.

## Not verified
- UI walkthrough, accessibility audit and light/dark screenshots (screen locked).
- Manual VoiceOver, Full Keyboard Access, and whether the menu shortcuts reach the window while a text field has focus.
- Finder drop in the signed, sandboxed build.
- German and French layout at the 760 × 500 minimum. The trim row is now wider because of the preset menu.
- Native prepress review of the translations.
- Physical-device QA on other Macs and independent review: not run (founder waiver 2026-12-12).
- Printer-domain review (unchanged).

## Next suggested idea
- DESIGN.md's signature interaction, issue-to-geometry: select a bleed warning and show the page with its trim and bleed boxes drawn and the short edge measured.
- Per-edge bleed measurements in the engine message ("left 3.5 mm, top 0 mm"), in one PR with FoundryDocuments tests.
- Localize the engine findings and report through a shared catalog, tested across every dependent app.
