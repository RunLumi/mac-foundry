# LegalBinder release evidence

Local source commit `2b6d411ce0481113b59c5da2529bdf9b561ca08a`; Apple Silicon Mac mini, macOS 27.2.1, Xcode 27.2 (27B52), unsigned Debug. Shared `swift test` passed 30 tests and all 15 app targets built. No signed runtime or independent PDF renderer review is recorded.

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

Synthetic raster-mask text check, source commit `2b6d411ce0481113b59c5da2529bdf9b561ca08a`: `swift test` passed the one-page `imageOnlyMaskRemovesSearchableText` fixture. It reopens the exported PDF with PDFKit and asserts that the page has no extractable text or annotations. This does not cover hidden streams, metadata, attachments, malformed inputs, pixel-placement accuracy, or independent rendering; G11 and G14 remain unknown.

## User validation
Sample, target segment, unassisted completion, baseline comparator, repeated jobs, paid conversion, retention, refunds/support (record actual observations only):

## Score
Not scored until hard gates pass.

## Release decision
BLOCKED pending applicable evidence. Do not store customer data here.

## App icon slice — 2026-12-06

Source commit: cf9253e8dfca5518bcd9b4b7c34ecf9f01922c81. Three editable icon concepts were rendered with Pillow 12.3.0. The selected indexed-exhibit-stack master is RGB, 1024 × 1024 and text-free. A manifest check confirmed all 10 AppIcon images exist at their declared pixel sizes. xcodegen generate --spec Apps/LegalBinder/project.yml passed; the target names AppIcon in its XcodeGen settings.

A local app build was not run: only 349 MiB remained on the data volume, and the earlier ScreenText build stopped before compilation because shared Swift caches were not writable. The latest hosted checks predate this source. No LegalBinder build, runtime or hard-gate pass is claimed until CI covers this commit. The icon does not imply secure redaction or legal approval. Finder/Dock/system appearance and independent review remain open.
