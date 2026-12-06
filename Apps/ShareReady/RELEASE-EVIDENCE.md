# ShareReady release evidence

Source commit `6698da57a372fcea3f1819b9e4fdba1cc4699cf9`; Apple Silicon, macOS 27.2.1, Xcode 27.2 (27B52). Debug build with `CODE_SIGNING_ALLOWED=NO`; not signed or release-tested. On this source tree, `swift test` passed 20 tests and the ShareReady target built with XcodeGen/Xcodebuild. The app launched, but Screen Recording capture failed for both the app window and its bounded region; no screenshot or visual acceptance is available.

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

Primary acceptance: Use synthetic image, PDF and video fixtures. Independently check image decoding/orientation; every PDF page's appearance and geometry; video playback, audio and duration; exact byte budgets; and unchanged source hashes. Test alpha, malformed and oversized inputs, cancellation, crash recovery and existing-destination refusal. Current PDF and video readbacks do not establish those independent checks; keep G03, G08 and G11 unknown.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

## Current revision
Image-to-JPEG, image-only PDF (up to 30 pages) and lossy short MP4 (up to 5 minutes) compression with actual output byte limit and basic readback. PDF loses interactive/text structures; not redaction. Video presets may fail to meet limit; no partial video accepted based on duration check. Temporary files removed on normal completion, abrupt recovery pending.
Required evidence: Verify image quality/orientation, PDF page appearance/geometry and video playback/audio/duration independently; exact byte budget and unchanged source for each; test permission, disk and cancellation.
No exact-build gate is upgraded by this source change.
