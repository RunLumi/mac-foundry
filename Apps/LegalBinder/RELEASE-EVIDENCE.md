# LegalBinder release evidence

Current local source commit `96360cb3e533bbbe46f72f90085c5327e1791ec3`; Apple Silicon, macOS 27.2.1 (26B131), Xcode 27.2 (27B52), local ad-hoc Debug build. Shared `swift test` passes 36/36 and the Legal Binder app build passes. No production-signed runtime or legal-domain review is recorded.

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

A local app build was not run: only 349 MiB remained on the data volume, and the earlier ScreenText build stopped before compilation because shared Swift caches were not writable. Hosted Mac Foundry CI run 47673843359 passed shared tests, all 15 app builds and app-specific unit tests on PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c, including this icon source. This is compile and unit-test evidence only; native runtime and hard release gates remain open. The icon does not imply secure redaction or legal approval. Finder/Dock/system appearance and independent review remain open.

## Hosted build validation — 2026-12-07

Icon source commit: cf9253e8dfca5518bcd9b4b7c34ecf9f01922c81. Hosted Mac Foundry CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359) passed on PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c: shared tests, smoke build, all 15 app builds and app-specific unit tests. This includes the AppIcon catalog and target setting. It is engineering build/test evidence only; no hard release gate passed. Native UI, signed distribution, system appearance and independent icon review remain unverified.

## Latest hosted build/test validation — 2026-12-07

Mac Foundry CI run [47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404) on PR head `b6dcd3af002d67b593b15f4c56f0f7393cf98caf` passed shared package tests, the smoke build, all 15 app builds and the workflow's app-specific unit-test step. This app's target is included. This is compile and synthetic unit-test evidence only; it does not pass any product-specific hard release gate. Signed runtime, accessibility, privacy, recovery, domain assurance, localization, listing readiness and independent review remain open as applicable.


## Hosted CI — exact source b6dcd3a (2026-12-06)

- Source SHA: b6dcd3af002d67b593b15f4c56f0f7393cf98caf; PR test merge ref: c8e38b59204e7f101b4ce1bf1a90d54fb8110d31. Current PR head before this evidence-only update was c74344ebde3e1540a5cfbef7a63be4586af43583. The comparison contains documentation/listing/icon-source-note/upload-tool changes only; app source and project settings are unchanged from the tested source.
- [Mac Foundry CI run 47682942404](https://github.com/RunLumi/mac-foundry/actions/runs/47682942404): macOS 15.8.2 arm64, Xcode 16.4, Swift 6.1.2. The shared Swift package tests, smoke build, all committed app builds, and app-specific unit-test steps passed. The full workflow run is the evidence for this app’s build/test target; it is not signed App Store distribution evidence.
- [Release QA run 47682942412](https://github.com/RunLumi/mac-foundry/actions/runs/47682942412) passed QA validator tests and catalog checks; Native UI and Maestro were skipped. No candidate-specific QA JSON, signed package, manual accessibility review, or clean-Mac distribution check is established here.
- This is engineering CI evidence only. **No G01–G15 hard gate is passed by this CI result; all statuses above remain unchanged.**

## App Store provisioning profile — 2026-12-07

- App Store Connect API readback confirms an ACTIVE `MAC_APP_STORE` profile for bundle ID `com.runlumi.legalbinder`, expiring 2027-09-21 and linked to the existing team `MAC_APP_DISTRIBUTION` certificate. Profile backup is stored locally at `key-backup/profiles/com.runlumi.legalbinder.provisionprofile` with owner-only permissions; the folder is Git-ignored.
- The matching private signing identity is not installed in this Mac's Keychain. **No G01–G15 hard gate is passed by profile creation; the app remains unsigned and unsubmitted.**

## Synthetic exhibit assembly and bookmark verification — source `96360cb3e533bbbe46f72f90085c5327e1791ec3` (2026-12-08)

- Added two generated-PDF tests through the production `ExhibitEngine`: a text exhibit, a blank page, and a second text exhibit are scanned and assembled in order; the output is reopened to verify three pages, Bates labels `CASE-000042` through `CASE-000044`, bookmark labels/destinations, and exact source-byte preservation. A malformed synthetic PDF must be rejected without changing its bytes.
- The first run exposed two issues: the fixture passed `CASE` while expecting a hyphenated label, and PDFKit dropped `outlineRoot` when serializing the rendered document. The fixture now passes `CASE-`; the engine copies rendered pages into a fresh `PDFDocument` before adding outlines, then rejects output unless serialized page count, outline count, labels, destinations and Bates text all verify. The final shared suite passed **36/36**.
- XcodeGen generated `LegalBinder.xcodeproj`; the standalone local ad-hoc Debug build passed. Strict code-signature verification passed. Main executable SHA-256: `4d0fbc059ad5fe4a794649302861daa28f85477c00c6da396f8ee23adb27fb11`; artifact: `/private/tmp/mac-foundry-legalbinder-derived/Build/Products/Debug/LegalBinder.app/Contents/MacOS/LegalBinder`.
- A separate generated fixture output at `/private/tmp/mac-foundry-legalbinder-debug/output/binder.pdf` was inspected. `/Users/james/.cache/codex-runtimes/codex-primary-runtime/dependencies/bin/override/pdfinfo` independently reported three pages, 612 × 826 pt, and PDF 1.3. Rendered page images `page-0.png` through `page-2.png` were visually checked: alpha, blank, beta order and sequential Bates labels are visible. This does not validate complex source PDFs or a real legal workflow.
- Tests and `pdfinfo` used only generated files. No client data, app UI, secure redaction, domain review or independent PDF renderer test was used. The current hosted CI head predates source `96360cb`; no hosted result exists for it. All G01–G15 gates remain unknown.

Commands: `env TMPDIR=/private/tmp/mac-foundry-legalbinder-derived/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-legalbinder-derived/ModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-legalbinder-derived/ModuleCache swift test --disable-sandbox --manifest-cache=local --scratch-path /private/tmp/mac-foundry-legalbinder-results/shared-swift-scratch`; `xcodegen generate --spec project.yml`; and `env TMPDIR=/private/tmp/mac-foundry-legalbinder-derived/tmp CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-legalbinder-derived/ModuleCache SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-legalbinder-derived/ModuleCache xcodebuild -quiet -project LegalBinder.xcodeproj -scheme LegalBinder -configuration Debug -destination 'platform=macOS' -derivedDataPath /private/tmp/mac-foundry-legalbinder-derived -packageCachePath /private/tmp/mac-foundry-legalbinder-derived/PackageCache -clonedSourcePackagesDirPath /private/tmp/mac-foundry-legalbinder-derived/SourcePackages CODE_SIGN_IDENTITY=- build`.

Apple documents [`PDFDocument.outlineRoot`](https://developer.apple.com/documentation/pdfkit/pdfdocument/outlineroot) as the document outline root and states that saving writes the outline tree to the PDF. The added post-serialization checks make this observable in the generated output.
