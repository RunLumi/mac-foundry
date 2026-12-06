# ArchiveFlow release evidence

Integrated local source commit `55fdbcfd8838341870c7f19ae2f56ac554f27670`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 32 tests; all 15 app targets built locally. Main executable SHA-256 `e2e655e98553bcc907878c8319f57f057779501d8f812c263a05e48a0520bd8e` at `/private/tmp/mac-foundry-pr5-derived/ArchiveFlow/Build/Products/Debug/ArchiveFlow.app/Contents/MacOS/ArchiveFlow`. Nine ZIPPayloadTests passed, covering external ZIP interoperability and malformed/special/oversized entries. Hosted run `47632027411` passed on remote PR head `fb28bf7` (macOS 15 / Xcode 16.4). It predates local source `55fdbcfd`; it does not validate the changes recorded here. Fresh hosted CI is pending.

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

Hosted run `47632027411` passed on remote PR head `fb28bf7` (macOS 15 / Xcode 16.4). It predates local source `55fdbcfd`; it does not validate the changes recorded here. Fresh hosted CI is pending.
## Local integrated PR-head verification — 2026-12-06

Source commit: `55fdbcfd8838341870c7f19ae2f56ac554f27670` on local `codex/pr5-share-ready`; remote PR head `fb28bf7` has not yet received these changes. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). The app was built in Debug with code signing disabled.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- No separate app XCTest target. Shared tests passed 32/32, including ZIPPayloadTests (9) and UtilityFilesTests (4).
- Unsigned app build: passed. Executable SHA-256: `2222dc1d9d8be5b3d717a69a8996f0fded921270a40b15aad0dadf41447628a4`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-55fdb/ArchiveFlow/Build/Products/Debug/ArchiveFlow.app/Contents/MacOS/ArchiveFlow`.

This checkpoint records build and synthetic unit-test evidence only. It does not pass any release hard gate. Signed sandbox behavior, runtime UX, manual accessibility, performance and customer acceptance remain unverified where applicable.

## Exact local PR-head verification — 2026-12-06

Source commit: `55fdbcfd8838341870c7f19ae2f56ac554f27670` on local `codex/pr5-share-ready`; remote PR head `fb28bf7fec65fcb30e7ebd1c287365c8bc42287b` has not yet received these commits. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- No app-specific XCTest target; shared ZIPPayloadTests passed 9/9 and UtilityFilesTests 4/4.
- Unsigned app build: passed. Executable SHA-256: `2222dc1d9d8be5b3d717a69a8996f0fded921270a40b15aad0dadf41447628a4`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-55fdb/ArchiveFlow/Build/Products/Debug/ArchiveFlow.app/Contents/MacOS/ArchiveFlow`.

This records compile and synthetic-test results only. It does not pass a release hard gate. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.
