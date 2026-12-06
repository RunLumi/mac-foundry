# Reclaim release evidence

Local source commit `3c67b6f804ac7f6cb0bb91a963876c8eb99fc7be`; Apple Silicon Mac mini, macOS 27.2.1, Xcode 27.2 (27B52), unsigned Debug. `swift test` passed 30 tests, including four `UtilityFilesTests`; all 15 app targets built. No real-volume scan, signed runtime, screenshot or visual review is recorded.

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
