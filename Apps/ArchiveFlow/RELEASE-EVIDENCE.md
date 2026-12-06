# ArchiveFlow release evidence

Build, OS, hardware, reviewer: unknown. Source implementation only; no macOS runtime, signed build or UI review evidence yet.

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

Primary acceptance: Create a ZIP from two synthetic files; independently run unzip -t and compare extracted bytes. Reject duplicate names, malformed directory and oversized input; confirm originals and existing destinations unchanged.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

## Current revision
Bounded ZIP32 STORE/DEFLATE creation, central directory preview and CRC-checked extraction of flat regular files into a new folder. Rejects path traversal, nested paths, special files, duplicate names, encrypted/unsupported entries, oversized expanded data. No RAR/7z, ZIP64, directory archives, encryption or claims of untrusted archive safety beyond these checks.
Required evidence: Test with independent unzip, corrupt CRCs, traversal, symlinks, ambiguous Unicode names and expanded-size caps; verify no overwrite and cancellation.
No exact-build gate is upgraded by this source change.
