# ScreenText release evidence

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

Primary acceptance: Recognize a synthetic screenshot with known text, compare character errors, verify the 1600 px-capped source preview is decodable and orientation-correct, test malformed and oversized images and cancellation. Verify only explicit copy/export leaves the window. The current local preview tests do not establish OCR accuracy or visual/UI acceptance.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.
