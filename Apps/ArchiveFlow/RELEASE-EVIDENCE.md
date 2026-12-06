# ArchiveFlow release evidence

Local source commit `2b6d411ce0481113b59c5da2529bdf9b561ca08a`; Apple Silicon Mac mini, macOS 27.2.1, Xcode 27.2 (27B52), unsigned Debug. `swift test` passed 30 tests, including nine ZIP payload cases; all 15 app targets built. No signed runtime, ArchiveFlow workflow UI run or screenshot review is recorded.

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

[Run 47630445194](https://github.com/RunLumi/mac-foundry/actions/runs/47630445194) passed on PR #5 head `9fd7f147b37aa37c1bcb3777c2a9d3d85f7a1d8f`, using macOS 15 / Xcode 16.4. It passed shared package tests, the scaffold build, all 15 app builds, and 14 app-specific tests across ClipFlow (5), ScreenText (2), VoiceLocal (3) and WorkspaceFlow (4). Builds were unsigned. This CI result does not establish release gates, signed runtime behavior, accessibility, visual review or customer acceptance.
