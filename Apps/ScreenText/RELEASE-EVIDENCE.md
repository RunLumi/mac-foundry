# ScreenText release evidence

Local source commit `2b6d411ce0481113b59c5da2529bdf9b561ca08a`; Apple Silicon Mac mini, macOS 27.2.1, Xcode 27.2 (27B52). Unsigned Debug build; the ScreenText XCTest target passed 2 preview tests for malformed input, decoding and the 1600 px cap. Shared `swift test` passed 30 tests; all 15 app targets built. No native OCR-accuracy or UI review is recorded; Screen Recording capture failed on this host.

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

Primary acceptance: Recognize a synthetic screenshot with known text, compare character errors, verify the 1600 px-capped source preview is decodable and orientation-correct, test malformed and oversized images and cancellation. Verify only explicit copy/export leaves the window. The current local preview tests do not establish OCR accuracy or visual/UI acceptance.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

## Hosted CI — 2026-12-06

[Run 47630445194](https://github.com/RunLumi/mac-foundry/actions/runs/47630445194) passed on PR #5 head `9fd7f147b37aa37c1bcb3777c2a9d3d85f7a1d8f`, using macOS 15 / Xcode 16.4. It passed shared package tests, the scaffold build, all 15 app builds, and 14 app-specific tests across ClipFlow (5), ScreenText (2), VoiceLocal (3) and WorkspaceFlow (4). Builds were unsigned. This CI result does not establish release gates, signed runtime behavior, accessibility, visual review or customer acceptance.
