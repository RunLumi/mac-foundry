# ArchiveFlow release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `e2e655e98553bcc907878c8319f57f057779501d8f812c263a05e48a0520bd8e` at `/private/tmp/mac-foundry-pr5-derived/ArchiveFlow/Build/Products/Debug/ArchiveFlow.app/Contents/MacOS/ArchiveFlow`. Nine ZIPPayloadTests passed, covering external ZIP interoperability and malformed/special/oversized entries.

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

Primary acceptance: Tests include a system-produced deflated ZIP and independently run `unzip -t` on writer output. Synthetic adversarial cases cover CRC mismatch, symlink/FIFO metadata, case/Unicode collisions, local/central mismatch, invalid offsets, overlapping records and declared expanded-size limit; rejected archives leave the output directory empty. This corpus does not prove safety for every ZIP feature or archive bomb, and no extraction UI workflow, cancellation/runtime, signed build or visual review was tested. Keep G08/G11 unknown.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

## Current revision
Local package and app-build evidence is recorded above. Release gates remain unknown; no exact-build gate is upgraded by these synthetic tests.

## Hosted CI — 2026-12-06

Hosted run [47642084897](https://github.com/RunLumi/mac-foundry/actions/runs/47642084897) passed on remote PR head `bed9c37` (macOS 15 / Xcode 16.4), including shared tests, scaffold, all app builds and app-specific XCTest. This is engineering validation only; release gates remain unknown.
