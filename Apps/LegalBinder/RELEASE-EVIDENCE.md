# LegalBinder release evidence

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

Synthetic raster-mask text check, source commit `6698da57a372fcea3f1819b9e4fdba1cc4699cf9`: `swift test` passed the one-page `imageOnlyMaskRemovesSearchableText` fixture. It reopens the exported PDF with PDFKit and asserts that the page has no extractable text or annotations. This does not cover hidden streams, metadata, attachments, malformed inputs, pixel-placement accuracy, or independent rendering; G11 and G14 remain unknown.

## User validation
Sample, target segment, unassisted completion, baseline comparator, repeated jobs, paid conversion, retention, refunds/support (record actual observations only):

## Score
Not scored until hard gates pass.

## Release decision
BLOCKED pending applicable evidence. Do not store customer data here.
