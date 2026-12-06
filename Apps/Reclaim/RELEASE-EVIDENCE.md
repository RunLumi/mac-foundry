# Reclaim release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `a5aba7ba2ad326c339058507b148f52759cd8e0383f88efb64a7830b0101ae7f` at `/private/tmp/mac-foundry-pr5-derived/Reclaim/Build/Products/Debug/Reclaim.app/Contents/MacOS/Reclaim`. Four UtilityFilesTests passed for scan bounds, exclusions, filters, logical totals and CSV quoting; no real-volume scan was performed.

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

Primary acceptance: Synthetic tests cover hidden/package/symlink exclusions, bounded scan, type/name/minimum-size filters, logical-byte totals and CSV quoting of commas, quotes, newlines and formula-like basenames. CSV keeps absolute paths unchanged. These checks do not establish full-volume accuracy, physical allocated bytes or recoverable space; no real-volume, cancellation UI or visual review was performed. Keep G08/G09/G11 unknown.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

## Current revision
Local package and app-build evidence is recorded above. Release gates remain unknown; synthetic coverage does not establish real disk accounting.

## Hosted CI — 2026-12-06

Hosted run [47642084897](https://github.com/RunLumi/mac-foundry/actions/runs/47642084897) passed on remote PR head `bed9c37` (macOS 15 / Xcode 16.4), including shared tests, scaffold, all app builds and app-specific XCTest. This is engineering validation only; release gates remain unknown.
