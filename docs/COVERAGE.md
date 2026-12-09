# Unit test coverage

Target: **100% line coverage** for every app and shared module ([AGENTS.md](../AGENTS.md#quality-bar-insanely-great-no-compromise)). This page records the measured baseline and the gap to close. Update it whenever coverage is re-measured.

**Measured:** 2026-12-08, `main` at d7c2712 plus the measurement script, macOS 27.2, Xcode 27.2 (Swift 6.4.2), Apple silicon. Line coverage from unit tests only; UI tests are not counted.

## How to measure

```bash
DEVELOPMENT_TEAM=<team> scripts/measure_coverage.sh <out dir> [App ...]
```

The script runs `swift test --enable-code-coverage` for the shared package, then each app's `<App>Tests` bundle with `xcodebuild -enableCodeCoverage YES`. It writes `<out dir>/coverage.tsv` and deletes each app's build data afterwards. Generate the Xcode projects first with `python3 scripts/foundry.py generate <App>`.

## Shared package (`swift test`)

| Module | Covered / executable lines | Coverage | Gap to 100% |
|---|---:|---:|---:|
| FoundryCompare | 1,082 / 1,120 | 96.6% | 38 lines |
| FoundryCore | 911 / 966 | 94.3% | 55 lines |
| FoundryFonts | 948 / 1,031 | 91.9% | 83 lines |
| FoundryInvoice | 1,345 / 1,463 | 91.9% | 118 lines |
| FoundryMerge | 824 / 910 | 90.5% | 86 lines |
| FoundryDocuments | 647 / 743 | 87.1% | 96 lines |
| FoundryUI | 14 / 413 | **3.4%** | 399 lines |
| FoundryAI | no test target | **0%** | whole module (26 source lines) |
| FoundryCommerce | no test target | **0%** | whole module (38 source lines) |

All package tests pass.

## Apps with a unit test target (`xcodebuild`)

Covers each app's own target only, not the shared package code it uses.

| App | Covered / executable lines | Coverage | Gap to 100% |
|---|---:|---:|---:|
| QuietWeb | 144 / 177 | 81.4% | 33 lines |
| StageCue | 380 / 555 | 68.5% | 175 lines |
| PrintPreflight | 153 / 229 | 66.8% | 76 lines |
| CutFast | 413 / 650 | 63.5% | 237 lines |
| ShareReady | 870 / 1,389 | 62.6% | 519 lines |
| ClipFlow | 403 / 688 | 58.6% | 285 lines |
| PrivateScribe | 294 / 508 | 57.9% | 214 lines |
| ScreenText | 207 / 378 | 54.8%* | 171 lines |
| PhotoTidy | 378 / 791 | 47.8% | 413 lines |
| WorkspaceFlow | 202 / 462 | 43.7% | 260 lines |
| VoiceLocal | 589 / 1,352 | 43.6% | 763 lines |
| Reclaim | 209 / 483 | 43.3% | 274 lines |

\* ScreenText's OCR accuracy tests failed on this machine with `unavailable`, after a Vision runtime error (`E5RT ... Code: 13`). Its number is therefore a lower bound. Re-measure on a Mac where Vision text recognition runs.

All other app tests pass.

## Apps that gained a unit test target (2026-12-08, second pass)

Measured with `scripts/measure_coverage.sh` on branch `test/store-app-units`. All tests pass.

| App | Tests | Covered / executable lines | Coverage | Gap to 100% |
|---|---:|---:|---:|---:|
| FormMerge | 50 | 1,178 / 1,229 | 95.9% | 51 lines |
| Billable | 88 | 1,941 / 2,039 | 95.2% | 98 lines |
| LegalBinder | 72 | 1,093 / 1,162 | 94.1% | 69 lines |
| Redline | 41 | 737 / 798 | 92.4% | 61 lines |
| ArchiveFlow | 30 | 168 / 189 | 88.9% | 21 lines |
| Reference | 17 | 118 / 156 | 75.6% | 38 lines |
| Typecase | 57 | 782 / 1,933 | **40.5%** | 1,151 lines |

What remains uncovered is mostly SwiftUI event glue (file pickers, save panels, drop targets, menu and toolbar actions) that only runs on real UI events and belongs to XCUITest, plus debug-only demo loaders. Typecase is the exception: its view code (sidebar, inspector, drawers, licence editor) still holds logic that should move into testable types.

Every app now has a unit test target.

## Wave 2 (2026-12-09)

Measured with `scripts/measure_coverage.sh` on branch `test/coverage-wave-2`. The run stopped partway because of agent usage limits. ShareReady and Typecase changes were incomplete, so they were left out.

| Target | Before | After |
|---|---:|---:|
| FoundryAI | 0% (no tests) | 100% |
| FoundryCore | 94.3% | 99.7% |
| FoundryCompare | 96.6% | 99.6% |
| FoundryDocuments | 87.1% | 98.7% |
| FoundryUI | 3.4% | 85.5% |
| FoundryCommerce | 0% (no tests) | 61.1% |
| QuietWeb | 81.4% | 98.4% |
| ClipFlow | 58.6% | 97.4% |
| VoiceLocal | 43.6% | 92.3% |
| StageCue | 68.5% | 91.7% |
| PrintPreflight | 66.8% | 89.3% |
| PrivateScribe | 57.9% | 88.7% |
| PhotoTidy | 47.8% | 60.7% |
| Reclaim | 43.3% | 58.3% |
| ScreenText | 54.8% | 56.1% (OCR tests now pass) |

Unchanged: FoundryFonts, FoundryInvoice, FoundryMerge, CutFast, ShareReady, WorkspaceFlow, Typecase, and the wave-1 apps.

Known issue: LegalBinder's off-screen view tests (`ViewTests`) passed on 2026-12-08 but now find no rendered text. Its code is unchanged, so treat these tests as unreliable until fixed.

## Biggest gaps, in priority order

1. **Typecase (40.5%).** Move view logic into testable types.
2. **FoundryUI (3.4%).** `UtilityJob` (cancellation, stale-result suppression, status text), `PasteboardTextCopy` and the workspace components are testable without UI.
3. **FoundryAI and FoundryCommerce:** add test targets.
4. **Apps under 50%:** Reclaim, VoiceLocal, WorkspaceFlow, PhotoTidy. Move logic out of SwiftUI view bodies into testable types, per AGENTS.md.
5. **Remaining package gaps:** FoundryDocuments, FoundryMerge, FoundryInvoice and FoundryFonts are 87–92%; FoundryCompare and FoundryCore are close to the target.

The 100% target is not met by any module or app yet.
