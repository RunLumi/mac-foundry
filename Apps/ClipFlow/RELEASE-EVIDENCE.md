# ClipFlow release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `8626131892573d32316e23d360268412df242972db3775aa171eed6a50ef55dd` at `/private/tmp/mac-foundry-pr5-derived/ClipFlow/Build/Products/Debug/ClipFlow.app/Contents/MacOS/ClipFlow`. Five ClipHistoryTests passed with a synthetic pasteboard; live clipboard privacy, menu-bar accessibility and UI behavior were not inspected. Hosted run `47632027411` passed on remote PR head `fb28bf7` (macOS 15 / Xcode 16.4). It predates local source `55fdbcfd`; it does not validate the changes recorded here. Fresh hosted CI is pending.

| Gate | Status | Evidence |
|---|---|---|
| G01 | unknown | Pending exact-build validation |
| G02 | unknown | Pending exact-build validation |
| G03 | unknown | Pending exact-build validation |
| G04 | unknown | Pending exact-build validation |
| G05 | unknown | Pending exact-build validation |
| G06 | unknown | Pending exact-build validation |
| G07 | unknown | Pending exact-build validation |
| G08 | unknown | Pending exact-build validation |
| G09 | unknown | Pending exact-build validation |
| G10 | unknown | Pending exact-build validation |
| G11 | unknown | Pending exact-build validation |
| G12 | unknown | Pending exact-build validation |
| G13 | unknown | Pending exact-build validation |
| G14 | unknown | Pending exact-build validation |
| G15 | unknown | Pending exact-build validation |

Primary acceptance: Synthetic tests cover explicit opt-in, exclusion of pre-existing clipboard content, marker exclusion, deduplication, search, pinned filter, copy-back, pause, clear, continued process-scoped capture after main-window close and 15-minute auto-pause. They do not verify real pasteboard privacy markers, OS-level files/network, or menu-bar accessibility. Inspect those behaviors on a real Mac; keep G05/G06/G10/G15 unknown.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

## Hosted CI — 2026-12-06

Hosted run `47632027411` passed on remote PR head `fb28bf7` (macOS 15 / Xcode 16.4). It predates local source `55fdbcfd`; it does not validate the changes recorded here. Fresh hosted CI is pending.

## Current local PR-head verification — 2026-12-06

Source commit: `6df2b60a11957bb5915a38b78a1864803e09782b` on local `codex/pr5-share-ready`; remote PR head `bed9c37b4bd60abfe469fe0dacb3f5acda984308` has not received this name-alignment/evidence update. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled. The generated Info.plist display name is `ClipFlow for Mac`, matching the App Store record.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- ClipHistoryTests passed 5/5. They cover session state and pasteboard rules, not live menu-bar/VoiceOver behavior.
- Unsigned app build: passed. Executable SHA-256: `b3130382ff023140b6499b2ebab34c83d563de8eb21ab0b2b21aaa5ba8562c81`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-6df2b60/ClipFlow/Build/Products/Debug/ClipFlow.app/Contents/MacOS/ClipFlow`.

This is compile and synthetic unit-test evidence only. No hard release gate is passed by this checkpoint. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.
