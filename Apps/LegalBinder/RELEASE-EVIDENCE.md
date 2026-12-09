# LegalBinder release evidence

Build: unsigned Debug build recorded below; worktree source ref 59939487a8e6644620f3292930eeed9d422df205
OS, hardware and distribution: macOS 27.2.1 / arm64; unsigned Debug only.
Reviewer/date: automated build record 2026-12-07; no human UI/domain review.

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

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 50cbb982ddde723fea18d488e33a4548b74106463f5c8280cf4d45a6402b5dfe.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build LegalBinder (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.legalbinder version 0.1.0 (1); executable SHA-256 cb82f8c53cff930da1961731f922453e116ae3172805d2a52b77b8b5edc8bcf8; app bundle tree SHA-256 991d65acc0a90eb3f27e9a4fc6f1644bcf1d213206cd7892c32a8d015615c3e6.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `50cbb982ddde723fea18d488e33a4548b74106463f5c8280cf4d45a6402b5dfe`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build LegalBinder` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.legalbinder` version `0.1.0 (1)`; executable SHA-256 `cb82f8c53cff930da1961731f922453e116ae3172805d2a52b77b8b5edc8bcf8`; app-tree SHA-256 `4098f12efa596b8ff0884488ca2184e7fbb6de93b69b3c6d3743b8ce7a384297`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store candidate and upload — 2026-12-08
- App Store Connect version readback: `1.0`, `MAC_OS`, version ID `d7ef6af7-8d01-4ef7-b4b4-4465464ec283`. The first `0.1.0 (1)` package was rejected because it did not match the existing store version.
- Corrected product: `com.runlumi.legalbinder` version `1.0 (1)`, archived with command-line overrides `MARKETING_VERSION=1.0 CURRENT_PROJECT_VERSION=1`; the dirty project file was not changed by this override. Project SHA-256: `7a25346b0f22141ae25fea98eec9df1a0bb8889b3c6287c2df1e69afeb05f2c7`.
- Signing profile: `Mac Foundry com.runlumi.legalbinder App Store 6XHCFMB9N9`, UUID `56739f0a-dc0b-40e6-9ab8-b3fb2b55b3e8`, Team ID `7MBXZKYSY4`. App and package signature checks passed.
- Corrected package: `/private/tmp/mac-foundry-signed-candidates/LegalBinder-1.0-export/LegalBinder.pkg`, 741,740 bytes; SHA-256 `ac956fb71e01a6e679e5e195a9fd63aedaa92c4b7d51972f9b35132e70a02240`; MD5 `f8f3d7a22bac29adc0895b611dab12f4`.
- Transporter accepted the corrected `1.0 (1)` transfer; build `f654e36b-37e9-4c4c-ae58-75b83ad15c96` is `VALID` but is not attached to the current version. API readback shows build `2` (`d01a125b-3072-4c18-81eb-0cd69d4c944b`) is `VALID` and attached.
- App Review: version `1.0` is `WAITING_FOR_REVIEW`; submission `0378aa92-b665-4ee9-86e7-59e4ecb5c474` was submitted `2026-12-08T08:40:44.82Z`. App Store Connect identifies the submitter as a `USER` actor. Codex did not call a review-submission endpoint and did not alter or cancel the submission. No public release is confirmed.
- Limits: runtime and G01–G15 evidence remain open; release remains blocked.

### App Review rejection readback — 2026-12-09
- Read-only App Store Connect API readback: version `1.0` (`d7ef6af7-8d01-4ef7-b4b4-4465464ec283`) is `REJECTED`; submission `0378aa92-b665-4ee9-86e7-59e4ecb5c474` is `UNRESOLVED_ISSUES`; its item is `REJECTED`.
- The API response did not include the App Review message. Codex's built-in Browser opened the submission and read **Guideline 2.1 — Information Needed — New App Submission**. Apple requests a physical-Mac launch-to-workflow recording and details about purpose/audience, setup, external services, regional differences, regulated or third-party material, and IAP. The submission does not cite a code defect.
- App Review's existing Notes field already gives a short no-sign-in workflow. It does not contain all requested information. No reply or Notes edit has been sent or saved.
- Screen recording remains blocked in this session: permission is granted, but app-window capture failed and a full-screen capture showed black. No substitute or mock recording was created.
- Release remains blocked. Do not resubmit until the cited issue is fixed and applicable release gates pass.
