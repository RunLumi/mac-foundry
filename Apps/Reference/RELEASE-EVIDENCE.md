# Reference release evidence

Build/commit: unknown
OS, hardware and distribution: unknown
Reviewer/date: unknown

Record a link or reproducible command and observed outcome for each gate in [release gates](../../docs/RELEASE-GATES.md). Unknown blocks commercial release.

| Gate | Status | Evidence / limitation |
|---|---|---|
| G01 | unknown | Not validated |
| G02 | unknown | Not validated |
| G03 | unknown | Not validated |
| G04 | unknown | Not validated |
| G05 | unknown | Not validated |
| G06 | unknown | Not validated |
| G07 | unknown | Not validated |
| G08 | unknown | Not validated |
| G09 | unknown | Not validated |
| G10 | unknown | Not validated |
| G11 | unknown | Not validated |
| G12 | unknown | Not validated |
| G13 | unknown | Not validated |
| G14 | unknown | Not validated |
| G15 | unknown | Not validated |

## Primary workflow
Synthetic fixture, expected artifact, independent verification, actual time/error observations:

## User validation
Sample, target segment, unassisted completion, baseline comparator, repeated jobs, paid conversion, retention, refunds/support (record actual observations only):

## Score
Not scored until hard gates pass.

## Release decision
BLOCKED pending applicable evidence. Do not store customer data here.

## App Store profile prepared — 2026-12-08

App Store Connect now has an ACTIVE `MAC_APP_STORE` profile for `com.runlumi.macfoundry.reference`. The CMS payload decodes, its application identifier matches the bundle ID, and its distribution certificate matches an installed Mac App Distribution identity. The owner-only profile backup is in ignored `key-backup/profiles/`; the installed profile is mode 600.

This is signing setup only. Reference remains an internal smoke-test app under its product contract. No exact candidate, public listing assets, signed app, native workflow or applicable G01–G15 gate is verified. No app was uploaded or submitted.

## Age-rating declaration — 2026-12-08

The App Store Connect age declaration now has all content-frequency answers set to `NONE` and capability flags set to `false`; ASC readback calculates `FOUR_PLUS`. Reference only opens user-selected PDFs and performs first-page OCR locally. This draft classification does not make the internal smoke-test app release-ready or pass any G01–G15 gate.
