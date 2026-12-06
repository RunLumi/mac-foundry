# Reclaim release evidence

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

Primary acceptance: Compare ranked sizes to synthetic fixtures including hidden files and links; check ordering, cancellation and source hashes; do not present summed bytes as recoverable disk space.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

## Current revision
Selected-folder logical-size analysis with file-extension summary, size/type filters and explicit CSV export. No automatic deletion, allocated-space or recoverable-space claim. Paths in CSV are sensitive; export only on request.
Required evidence: Compare counts, byte sums and filtering to independent synthetic fixtures; inspect CSV escaping and formula-injection handling; test large scopes.
No exact-build gate is upgraded by this source change.
