# CueSheet release evidence

Status: engineering preview, not a release candidate. Not in the App Store pipeline (no app record, bundle registration, price or submission; queued for the founder). Built before the production gate by founder decision 0004.

| Gate | Status | Evidence / limitation |
|---|---|---|
| G01–G15 | unknown | Not validated. Unit tests and builds pass no release gate on their own. |

## Runs

Entries below record only what was actually run.

### 2026-12-19, slice 1 (branch `feat/next-mac-app-20261219-1639`, merged with `origin/main` 9865d39)

- `xcodegen generate && xcodebuild test -project CueSheet.xcodeproj -scheme CueSheet -destination platform=macOS -derivedDataPath /Volumes/SSD/mac-foundry-build/improve/CueSheet/nma/dd -skip-testing:CueSheetUITests CODE_SIGNING_ALLOWED=NO -enableCodeCoverage YES`: **94 tests, 0 failures, TEST SUCCEEDED**.
- Coverage (`xcrun xccov view --report --only-targets`): CueSheet.app 72.25 % (1401/1939, includes linked FoundryCore files the app does not exercise). Engine: Timecode, CueSheetExport and CueSheetValidation 100 %; CueSheetPDF 98.0 %; MarkerImport 94.0 %; CueSheetModel 84.4 %; SheetStore 95.1 %. Uncovered: LedgerView, LedgerCells and CreditsEditor (0 %, SwiftUI table and sheet bodies), ContentView 69.6 % (save-panel and drop closures).
- `xcodebuild build -configuration Release … CODE_SIGNING_ALLOWED=NO`: BUILD SUCCEEDED (run by the implementing agent on the same tree; not re-run after the docs-only changes).
- Repo guards: `python3 -m unittest discover -s scripts/tests` 22/22 OK (telemetry wiring included); `qa/tests` 10/10 OK after adding the rubric entry; `strategy/tests` 36/36 OK; `scripts/discovery.py` PASS (structure only).
- **Not run:** CueSheetUITests and the accessibility audit (`idle-guard.sh 300` reported BUSY: Mac in use); visual review in light, dark and Increase Contrast; VoiceOver; drag and drop; save panel; opening the CSV in Numbers or Excel; signed sandboxed build; any check against a real DAW export or a recipient's cue-sheet template. No PRO or production-company acceptance is claimed.

### 2026-12-20, slice 2 saved projects (branch `feat/next-mac-app-20261220-0439`, from `origin/main` b9bdca6)

- `xcodegen generate && xcodebuild test … -derivedDataPath /Volumes/SSD/mac-foundry-build/improve/CueSheet/20261220-0439/dd -enableCodeCoverage YES -skip-testing:CueSheetUITests CODE_SIGNING_ALLOWED=NO` with 16 fixture-reading tests skipped: **101 tests, 0 failures, TEST SUCCEEDED**. New: CueSheetProjectTests 13, SheetStoreProjectTests 10.
- **Not run: the 16 tests that read `Fixtures/` (12 in SheetStoreTests, 4 in MarkerImportTests).** The hosted test app hangs on the first fixture read. The same tests hang the same way on unchanged `b9bdca6`, so this is environmental, not caused by this change. It is consistent with a pending removable-volume access prompt that cannot be answered while the screen is locked (`CGSSessionScreenIsLocked = true`). The prompt was not clicked. These tests passed on 2026-12-19 (94/94).
- Coverage (xccov), same 16 tests skipped on both trees: CueSheet.app **65.78 %** (1438/2186) vs `b9bdca6` **64.05 %** (1242/1939).
- `xcodebuild build -configuration Release … CODE_SIGNING_ALLOWED=NO`: BUILD SUCCEEDED, no warnings from CueSheet sources.
- Root `swift test`: exit 0 (run on the same base in the ScreenText worktree this run). `python3 -m unittest discover -s scripts/tests`: 22/22 OK.
- **Not run:** CueSheetUITests and accessibility audit (screen locked); save/open panels, the replace confirmation, drop of a `.cuesheet` file and the title/subtitle on screen; a signed sandboxed build reopening a project after relaunch.

### 2026-12-20, accessibility audit fix (branch `fix/cuesheet-a11y-20261220-0439`)

- Main CI smoke (run 50512207173, commit b9bdca6) failed CueSheet's accessibility audit in all three states with the same 3 issues: the two share meters had no valid role, and the toolbar frame-rate pop-up had no title. Fix: the meters expose a native progress indicator through `accessibilityRepresentation`, keeping their label, value and identifier; the picker gets an explicit accessibility label.
- Local: 101/101 unit tests (same 16 fixture tests not run, as above), build-for-testing and Release build succeeded. The audit itself was **not run locally** (screen locked); the CI smoke run on the merge commit is the check.

### 2026-12-20, main CI after accessibility fix

- Exact merged commit: `381b5b564fafbc490f95c3912165670062822a34` (PR [#121](https://github.com/RunLumi/mac-foundry/pull/121), merged 2026-12-19 22:26:07 UTC).
- [Mac Foundry CI run 50547719384](https://github.com/RunLumi/mac-foundry/actions/runs/50547719384) completed successfully on `macos-15` at 2026-12-19 23:35:10 UTC. Its shared package tests, scaffold build, all committed app builds, and all app-specific unit-test targets passed.
- [Foundry Release QA run 50547719261](https://github.com/RunLumi/mac-foundry/actions/runs/50547719261) and [Strategy ledger run 50547719300](https://github.com/RunLumi/mac-foundry/actions/runs/50547719300) also passed.
- PR #121's `native-ui` and `maestro-web` checks were skipped. The hosted unit-test/build pass does not establish on-screen interaction quality, signed-build behavior, telemetry configuration, recipient acceptance, or any release gate. The local UI suite and accessibility review remain unverified; G01–G15 remain unknown.

### 2026-12-20, slice 3 data safety (branch `feat/next-mac-app-20261220-1039`, from `origin/main` 381b5b5)

- `xcodegen generate && xcodebuild test … -derivedDataPath /Volumes/SSD/mac-foundry-build/improve/CueSheet/20261220-1039/dd -enableCodeCoverage YES -skip-testing:CueSheetUITests CODE_SIGNING_ALLOWED=NO` with the same 16 fixture-reading tests skipped: **119 tests, 0 failures, TEST SUCCEEDED** (was 101). New: QuitGuardTests 11, SheetStoreProjectTests +7.
- Coverage (xccov), same skips: CueSheet.app **65.78 %** (1517/2306), level with the last recorded figure. `QuitGuard.swift` 59 %: the remaining lines are the NSAlert and NSSavePanel glue; every quit branch runs through `QuitFlow` with injected answers. `SheetStore+Project.swift` 100 %.
- `xcodebuild build -configuration Release … CODE_SIGNING_ALLOWED=NO`: BUILD SUCCEEDED, no warnings from CueSheet sources.
- Root `swift test`: exit 0 (same base, run in the ShareReady worktree this run).
- **Not run:** the 16 fixture tests (hosted app hangs reading `/Volumes/SSD`; screen locked, `CGSSessionScreenIsLocked = true`); CueSheetUITests and the accessibility audit; the quit alert, save panel and import confirmation on screen; ⌘Q in a signed sandboxed build.

### 2026-12-27, XCTest actor-isolated lifecycle fix

- Exact code commit: `c1b216fa2caef6e1ff51cc66a945d706e29d217a` (based on `origin/main` `7ab78857cea95723119c80a73f329f10535db17b`).
- Main CI run [52053325333](https://github.com/RunLumi/mac-foundry/actions/runs/52053325333), after PR [#144](https://github.com/RunLumi/mac-foundry/pull/144), failed while compiling `RecentProjectsTests.swift`: synchronous XCTest setup and teardown accessed `@MainActor` state from nonisolated overrides. The test fixture now uses XCTest's asynchronous setup and teardown methods.
- Toolchain: Xcode 27.3 (27C47), Swift 6.4.4.
- `xcodebuild -project CueSheet.xcodeproj -scheme CueSheet -configuration Debug -destination 'platform=macOS' -derivedDataPath /Volumes/SSD/mac-foundry-build/cuesheet-ci-fix-20261227/dd CODE_SIGNING_ALLOWED=NO -only-testing:CueSheetTests/RecentProjectsStoreTests test`: **9 tests, 0 failures, TEST SUCCEEDED** on the exact code commit.
- Full scheme `xcodebuild test` was also attempted with the same derived-data path. It did not finish: Xcode waited for a test worker to materialize during `MarkerImportTests`; the run was interrupted after 130 seconds. This is not a full-suite pass. The targeted test result is `/Volumes/SSD/mac-foundry-build/cuesheet-ci-fix-20261227/dd/Logs/Test/Test-CueSheet-2026.12.27_12-16-41-+0700.xcresult`.
