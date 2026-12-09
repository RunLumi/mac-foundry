# Typecase release evidence

Build/commit: uncommitted working tree on branch `foundry/build-top-five` (2026-12-08); unsigned Debug build only
OS, hardware and distribution: macOS 27.2 (Darwin 27.2.0), Apple silicon (arm64), Xcode 27.2, Swift 6.4.2; not distributed
Reviewer/date: none (agent-run checks only, 2026-12-08)

Record a link or reproducible command and observed outcome for each gate in [release gates](../../docs/RELEASE-GATES.md). Unknown blocks commercial release.

| Gate | Status | Evidence / limitation |
|---|---|---|
| G01 | unknown | Engine test `neverModifiesFontFiles` confirms scanning leaves the hash and modification date unchanged. No app-level check. |
| G02 | unknown | Engine distinguishes covered / not covered / unknown and per-file activation outcomes; the UI has not been reviewed by a person. |
| G03 | unknown | Library saves atomically (`saveLoadRoundTrip`); force-quit during a scan not tested. |
| G04 | unknown | Engine tests `cancellationMidScanKeepsOnlyFinishedFiles` and `cancellationBeforeStartScansNothing` pass. UI cancel not exercised. |
| G05 | unknown | Not tested. |
| G06 | unknown | Accessibility labels added in code; no Accessibility Inspector or VoiceOver pass. |
| G07 | unknown | Not tested. |
| G08 | unknown | Engine tests cover a corrupt .otf, a missing folder and a missing file at activation. Large, locked and volume-loss cases not tested. |
| G09 | unknown | Only a synthetic search benchmark (below). No scan benchmark on a large real library. |
| G10 | unknown | Entitlements are app sandbox + user-selected read-write only; no network code. The Debug build is unsigned, so the sandbox was not active in it. |
| G11 | unknown | PDF re-opened with PDFKit and text checked in tests; the demo page was rendered and looked at once. Not an independent parser. |
| G12 | not applicable | First version; library schema version 1. |
| G13 | unknown | Not reviewed. |
| G14 | unknown | No legal or domain review of the licence model. Notices say it is record-keeping, not legal advice. |
| G15 | unknown | Not signed or notarized. |

## Primary workflow

2026-12-08, engine level plus a Debug build. Not a UI walkthrough.

- `swift test --scratch-path <scratch> --filter FoundryFontsTests`: **28 tests in 7 suites passed** (the coverage matrix test runs 11 argument cases). Covered: scan with a .ttf and a 2-face .ttc copied from `/System/Library/Fonts/Supplemental` into a temp folder (hidden folders and `.bundle` contents skipped), corrupt file and missing folder reported, files unchanged, progress, cancellation mid-scan and before start, duplicate vs conflict, clash with the installed system font, family gaps, process-scope activation and deactivation, per-file CoreText errors, coverage matrix and intended use, PDF content and multi-page flow, CSV round trip through `CSVTable`, store round trip, newer-schema refusal, bookmarks following a renamed folder, merge after a cancelled scan, filters, and 10k-face search. No font files are committed.
- 10k synthetic faces (Debug build, this Mac): index build 0.055–0.094 s; status map plus four searches 0.17–0.26 s across runs. The test bound is 2 s and 1 s. Measured once per run, not p95.
- Demo report: `FOUNDRY_DEMO_OUTPUT=<folder> swift test --filter demoCoverageReport` writes `Typecase coverage report (synthetic).pdf` and `.csv`. Page 1 was rendered to PNG and checked by eye: 4 fonts (1 covered, 1 not covered, 2 unknown), licence references and the disclaimer present, file names only.
- `python3 scripts/foundry.py build Typecase`: **BUILD SUCCEEDED** (unsigned Debug, no compiler warnings in Typecase or FoundryFonts sources). The app was **not launched**; no screenshots exist.

## CoreText activation findings (observed 2026-12-08)

- `.process` scope (tests and a command-line probe): `CTFontManagerRegisterFontURLs` called its handler synchronously, with `done == true`, before returning. Registering a copy of a system font (`AndaleMono`) made `CTFontCreateWithName` resolve to the copy; unregistering restored the system file. Errors per file: 101 file not found, 105 already registered, 201 not registered (on unregister). The URLs in errors can differ from the input URLs by symlinks (`/tmp` vs `/private/tmp`), so the engine compares canonical paths.
- `.session` scope, unsandboxed probe: worked, but a copy of an installed system font did **not** override it. The system file still answered to the name. The app tells the user this can happen.
- `.session` scope from a **sandboxed** process: a throwaway probe app outside the repo (ad-hoc signed, bundle `com.runlumi.typecase-probe`, entitlements = app sandbox + user-selected read-write, the same as Typecase) registered a font it could read (a system-path font, and a font in its own container). Another, unsandboxed process then resolved that font by PostScript name, so other apps saw it. The registration also **outlived the probe after `kill -9`**, and a different process could unregister it. A file the sandbox could not read failed with error 102 (insufficient permissions).
- **Not verified:** session registration of a font in a folder the user chose through the open panel (security-scoped bookmark) in the signed, sandboxed Typecase app, and whether it still works after Typecase stops accessing that scope or relaunches. This is the case real users hit. The Debug build was unsigned, so it was not sandboxed. Until this is tested, activation is a demo feature. No extra entitlement was added.
- `CTFontManagerCopyRegisteredFontDescriptors` is unavailable on macOS. Typecase therefore reports activation truthfully from the per-file results plus a PostScript-name resolution check, not from a registry listing.

## User validation

None. No buyer has seen this build.

## Score

Not scored until hard gates pass.

## Release decision

BLOCKED pending applicable evidence. Do not store customer data here.

## Runtime snapshot (2026-12-08, unsigned Debug build)

Method: the Debug app was launched with synthetic demo inputs passed in environment variables (`#if DEBUG` hooks only) and `FOUNDRY_SNAPSHOT_DIR` (FoundryUI `DebugSnapshot`), in light appearance at the default window size. The app drew its own view hierarchy; this is not a screen capture. System materials (sidebar, selection highlight) and some PDFView content are not drawn faithfully, so those areas are **not visually verified**. Nothing was clicked by hand. Keyboard-only use, VoiceOver, dark appearance and small-window layouts are **not tested**.

Observed: with a throwaway store (`FOUNDRY_STORE_DIR`), a demo folder of 4 system font files (Arial.ttf, Georgia.ttf, Didot.ttc, Futura.ttc) scanned to 10 faces. Each table row rendered its specimen in its own face without activation, with family, style, PostScript name and file plus face index. The status strip read "4 of 4 font files scanned · 10 faces". Not exercised: projects, activation, licences, coverage export.
