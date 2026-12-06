# ShareReady release evidence

Current local source commit `2efda127616e009c3d874bc741841dbbdce0ef07`; Apple Silicon Mac mini, macOS 27.2.1 (26B131), Xcode 27.2 (27B52). On this source, `swift test` passed 30 tests, the ShareReady XCTest target passed 2 tests, and an unsigned Debug build of ShareReady passed. The synthetic PDF tests verify output reopen, two-page count, media-box geometry, byte ceiling and unchanged source hash; malformed input is rejected. They do not compare each rendered output page with the source or establish PDF fidelity.

Earlier portfolio validation remains recorded for source commit `2b6d411ce0481113b59c5da2529bdf9b561ca08a`: all 15 apps built unsigned and 14 app-specific tests across four apps passed. Hosted CI at run `47630445194` passed on its then-current PR head, before this PDF preview change; this new commit has not yet received hosted CI. No screenshot or human visual review of this new preview was obtained. A prior capture attempt on the same host failed for both the ShareReady window and a bounded screen region; no visual acceptance is claimed.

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

Primary acceptance: Use synthetic image, PDF and video fixtures. Independently check image decoding/orientation; every PDF page's appearance against the source and geometry; video playback, audio and duration; exact byte budgets; and unchanged source hashes. Test alpha, malformed and oversized inputs, cancellation, crash recovery and existing-destination refusal. The PDF preview plus synthetic structural checks do not establish page-render fidelity; no video preview/tests or crash-recovery checks were added here. Keep all hard gates unknown, including G03, G08 and G11.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

## Current revision
Image-to-JPEG, image-only PDF (up to 30 pages) and lossy short MP4 (up to 5 minutes) compression with actual output byte limit and basic readback. PDF loses interactive/text structures; not redaction. Video presets may fail to meet limit; no partial video accepted based on duration check. Temporary files removed on normal completion, abrupt recovery pending.
Required evidence: Verify image quality/orientation, PDF page appearance/geometry and video playback/audio/duration independently; exact byte budget and unchanged source for each; test permission, disk and cancellation.
No exact-build gate is upgraded by this source change.

## Hosted CI — 2026-12-06

[Run 47630445194](https://github.com/RunLumi/mac-foundry/actions/runs/47630445194) passed on PR #5 head `9fd7f147b37aa37c1bcb3777c2a9d3d85f7a1d8f`, using macOS 15 / Xcode 16.4. It passed shared package tests, the scaffold build, all 15 app builds, and 14 app-specific tests across ClipFlow (5), ScreenText (2), VoiceLocal (3) and WorkspaceFlow (4). Builds were unsigned. This CI result does not establish release gates, signed runtime behavior, accessibility, visual review or customer acceptance.

## Local integrated PR-head verification — 2026-12-06

Source commit: `55fdbcfd8838341870c7f19ae2f56ac554f27670` on local `codex/pr5-share-ready`; remote PR head `fb28bf7` has not yet received these changes. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). The app was built in Debug with code signing disabled.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- App-specific PDFBudgetTests passed 2/2. They check reopen, page count, geometry, byte ceiling and source hash; rendered fidelity, actual preview UX, image/video output quality and accessibility remain unverified.
- Unsigned app build: passed. Executable SHA-256: `edc3277a831f38d24a92badd5bd2387a14ba97da1a5d7f68a0da45bd9367d768`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-55fdb/ShareReady/Build/Products/Debug/ShareReady.app/Contents/MacOS/ShareReady`.

This checkpoint records build and synthetic unit-test evidence only. It does not pass any release hard gate. Signed sandbox behavior, runtime UX, manual accessibility, performance and customer acceptance remain unverified where applicable.

## Exact local PR-head verification — 2026-12-06

Source commit: `55fdbcfd8838341870c7f19ae2f56ac554f27670` on local `codex/pr5-share-ready`; remote PR head `fb28bf7fec65fcb30e7ebd1c287365c8bc42287b` has not yet received these commits. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- PDFBudgetTests passed 2/2. They check reopen, page count, page geometry, byte ceiling and unchanged source hash; visual fidelity and runtime page review remain unverified.
- Unsigned app build: passed. Executable SHA-256: `edc3277a831f38d24a92badd5bd2387a14ba97da1a5d7f68a0da45bd9367d768`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-55fdb/ShareReady/Build/Products/Debug/ShareReady.app/Contents/MacOS/ShareReady`.

This records compile and synthetic-test results only. It does not pass a release hard gate. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.
