# PhotoTidy release evidence

Unsigned Debug and signed App Store Connect build evidence are recorded below. The signed build passed Apple's processing, but macOS runtime and UI review remain unverified.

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

Primary acceptance: Scan synthetic exact and near-duplicate fixtures; only identical bytes group. Symlinks excluded, no source mutation, duplicate groups and byte counts match independent hashes.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.

### Local unsigned Debug build evidence — 2026-12-07
- Source: worktree HEAD 59939487a8e6644620f3292930eeed9d422df205; this shared checkout had uncommitted app project/release/test edits. App project.yml SHA-256: 40f0227eea803a1b50a768d16def6a1ccc96a32bd9640652ad219f240c8a3fb8.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Swift 6.4.2.
- Command: python3 scripts/foundry.py build PhotoTidy (XcodeGen + Debug; CODE_SIGNING_ALLOWED=NO). Result: PASS.
- Product: com.runlumi.phototidy version 0.1.0 (1); executable SHA-256 619c4f4a7dc53f0c0c22f08987fd0d8b084aaa853964f2804dd4252470eb906d; app bundle tree SHA-256 014fb8bd101f08a0a0dba1493f25c404454bc2f5d8e65240b46150217f1296cb.
- Shared tests: python3 scripts/foundry.py test passed 17 tests on this worktree. No app-specific XCTest or UI test was run in this checkpoint.
- Limits: unsigned compile evidence only. No signed app launch, installer package verification, runtime/UI/accessibility/privacy/performance/domain review or App Store upload. G01-G15 remain unknown; release remains blocked.

### Local unsigned Debug build evidence — 2026-12-08 (current shared worktree)
- Build inputs: starting HEAD `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; `project.yml` SHA-256 `40f0227eea803a1b50a768d16def6a1ccc96a32bd9640652ad219f240c8a3fb8`; shared `Sources/FoundryCore/UtilityFiles.swift` SHA-256 `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`. Shared test source SHA-256 `f8fff6651fa6494cdf621152b674d5a8bf434883bfab579ee3608d0e014fe74b`.
- Environment: macOS 27.2.1, arm64, Xcode 27.2 (27B52), Apple Swift version 6.4.2 (swiftlang-6.4.2.1.9 clang-2100.4.1.1).
- Command: `python3 scripts/foundry.py build PhotoTidy` (XcodeGen, Debug, `CODE_SIGNING_ALLOWED=NO`). Result: **PASS**.
- Product: `com.runlumi.phototidy` version `0.1.0 (1)`; executable SHA-256 `619c4f4a7dc53f0c0c22f08987fd0d8b084aaa853964f2804dd4252470eb906d`; app-tree SHA-256 `4a7e7d664394792c44427516c95d3e66147ee0f7e4b10ece7866e46909d2e4c3`.
- Shared suite: 17/17 tests passed on this worktree, including valid PNG duplicates and corrupt `.png` rejection; exact cache and scratch-path command is recorded in `docs/execution/SESSION-LOG.md`.
- Limits: unsigned compile and shared tests only. No launch/runtime, signed sandbox/network, accessibility, performance, domain review, screenshots, clean-Mac check, or App Store upload. G01–G15 remain unknown; release remains blocked.

### Signed Mac App Store build — 2026-12-08
- Source ref: `41e246de54aec8ba353985f902b3d307260918a9` plus the then-current shared worktree. `Apps/PhotoTidy/project.yml` SHA-256: `d4cf7d8fe85b6f38ab0df132dce540e8fe138f63c52c9be2aa0011d2bfdf803e`; `Sources/FoundryCore/UtilityFiles.swift` SHA-256: `4d1ecf861f22f0b83b470b7926749dc1e5740e90414c6f66361316846018fcba`.
- Product: `com.runlumi.phototidy`, version `0.1.0 (2)`, universal `x86_64 arm64`. Archived executable SHA-256: `68eb1d6129fde6c2f562db50bbea5958b819c10ca26ddde7a91f8e1fe3f3eb23`.
- App signing: Team ID `7MBXZKYSY4`, Mac App Distribution identity; embedded App Store profile `Mac Foundry com.runlumi.phototidy App Store 6XHCFMB9N9`, UUID `9914e1ba-cc76-431a-9197-dde082f17988`, expiration `2027-12-07`.
- Installer signing: `3rd Party Mac Developer Installer: CLOUDJET SOLUTIONS PTE. LTD. (7MBXZKYSY4)`. `codesign --verify --deep --strict` and `pkgutil --check-signature` both passed for this candidate on macOS 27.2.1 arm64 / Xcode 27.2 (27B52).
- Package: `/private/tmp/mac-foundry-signed-candidates/PhotoTidy-export2/PhotoTidy.pkg`, 453,813 bytes; SHA-256 `3a6be17edbe63d058597f3519af9424b9c14c321fcd6af08945f9ea8df44d128`; MD5 `9af4bc80e23e46aaa19e1fb7b0892601`. App Store Connect's uploaded-file record reports the same MD5 and size.
- App Store Connect: app record `6843599211`; version `d2f01a7a-c092-45b1-a072-faa25989b051`; build upload `665dc4ad-e15e-4f52-b507-ff54b3c0f835`; uploaded file `c810b5e0-37af-49f7-94ac-d46f10a24bcd`. Fresh API readback: upload `COMPLETE`, build `VALID`, build number `2`, attached to the `0.1.0` `MAC_OS` version in `PREPARE_FOR_SUBMISSION`.
- Limits: no App Review submission or public release. The exact candidate has not been launched or tested on a clean Mac; runtime, accessibility, privacy, performance, screenshots and all applicable G01–G15 product gates remain unknown. Release remains blocked.
