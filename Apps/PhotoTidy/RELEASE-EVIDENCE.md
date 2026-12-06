# PhotoTidy release evidence

Local source commit `5253fd4a5db2c74d8b823b244b3aa23a829b30d0`; Apple Silicon Mac mini, macOS 27.2.1, Xcode 27.2 (27B52), unsigned Debug. `swift test` passed 32 tests; focused PhotoSimilarity tests passed 3; the PhotoTidy app build passed. Executable SHA-256: `7f91be69cfd60cd22672b7f335d883dcc506b37249f6f666620ed32e6bff40c6` at `/private/tmp/mac-foundry-pr5-derived/PhotoTidy/Build/Products/Debug/PhotoTidy.app/Contents/MacOS/PhotoTidy`. No macOS UI, signed build or visual review evidence yet.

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

Primary acceptance: Exact duplicates and bounded dHash visual-candidate pairs are tested separately. Synthetic tests verify exact copy, JPEG re-encode, EXIF-restored orientation, corrupt input, pair cap and unchanged source hashes. At threshold 6, the resized fixture did not match; it matched at threshold 10. Raw quarter-turn and horizontal-stripe fixtures did not match at either threshold. These synthetic findings are not precision/recall evidence for real photo libraries.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

## Current revision
Exact byte duplicates plus separate, bounded dHash visual candidate pairs with in-memory thumbnails (up to 1,000 images, 500 displayed pairs). Similarity is heuristic, not a deletion recommendation. No Photos library changes or automated deletion.
Required evidence: Test exact and perceptual candidates on a labeled image corpus, measure false matches, skipped files and source hashes; review thumbnail orientation and accessibility.
No exact-build gate is upgraded by this source change.

## Hosted CI — 2026-12-06

[Run 47630445194](https://github.com/RunLumi/mac-foundry/actions/runs/47630445194) passed on PR #5 head `9fd7f147b37aa37c1bcb3777c2a9d3d85f7a1d8f`, using macOS 15 / Xcode 16.4. It passed shared package tests, the scaffold build, all 15 app builds, and 14 app-specific tests across ClipFlow (5), ScreenText (2), VoiceLocal (3) and WorkspaceFlow (4). PhotoTidy's scan tests were added after this run and are not covered by it. Builds were unsigned. This CI result does not establish release gates, signed runtime behavior, accessibility, visual review or customer acceptance.

## Synthetic visual-scan checks

On source commit `5253fd4a5db2c74d8b823b244b3aa23a829b30d0`, focused scan tests passed 3/3 and the full shared suite passed 32/32. Tests use small synthetic patterns for exact copies, JPEG re-encoding, a 2× resize, EXIF orientation restoration, a raw quarter-turn, horizontal stripes and corrupt bytes. The exact/re-encoded/orientation-restored variants paired at threshold 6. The resize did not pair at 6 but did at 10; the raw quarter-turn and stripe pattern did not pair at either threshold. Corrupt bytes were skipped; 33 identical images yielded 500 pairs with truncation reported; file hashes were unchanged. This is synthetic behavior evidence only, not a labeled real-world corpus or a false-positive/recall estimate. All release gates remain unknown.

## Local integrated PR-head verification — 2026-12-06

Source commit: `55fdbcfd8838341870c7f19ae2f56ac554f27670` on local `codex/pr5-share-ready`; remote PR head `fb28bf7` has not yet received these changes. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). The app was built in Debug with code signing disabled.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- PhotoSimilarityTests passed 3/3 within the shared 32-test suite. Results are synthetic only; the documented resize/rotation misses and real-world precision/recall remain unresolved.
- Unsigned app build: passed. Executable SHA-256: `3147fc2c1a95f0d1de3caed155b0a98b15ef5344db39e0ac5724d62b4d7b8d09`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-55fdb/PhotoTidy/Build/Products/Debug/PhotoTidy.app/Contents/MacOS/PhotoTidy`.

This checkpoint records build and synthetic unit-test evidence only. It does not pass any release hard gate. Signed sandbox behavior, runtime UX, manual accessibility, performance and customer acceptance remain unverified where applicable.

## Exact local PR-head verification — 2026-12-06

Source commit: `55fdbcfd8838341870c7f19ae2f56ac554f27670` on local `codex/pr5-share-ready`; remote PR head `fb28bf7fec65fcb30e7ebd1c287365c8bc42287b` has not yet received these commits. Environment: Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Build configuration: Debug, code signing disabled.

- Shared `python3 scripts/foundry.py test`: 32 passed, 0 failed.
- PhotoSimilarityTests passed 3/3. Synthetic results show resizing only matched at Broad and rotation misses; no representative labeled corpus or precision/recall estimate exists.
- Unsigned app build: passed. Executable SHA-256: `3147fc2c1a95f0d1de3caed155b0a98b15ef5344db39e0ac5724d62b4d7b8d09`. Artifact: `/Volumes/SANDISK-Data/mac-foundry/DerivedData/pr5-55fdb/PhotoTidy/Build/Products/Debug/PhotoTidy.app/Contents/MacOS/PhotoTidy`.

This records compile and synthetic-test results only. It does not pass a release hard gate. Signed sandbox behavior, actual UI, manual accessibility, performance, and customer/domain acceptance remain unverified where applicable.
