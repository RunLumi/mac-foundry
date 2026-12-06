# Mac Foundry — append-only execution journal

This file is the short durable handoff history. See [PROGRESS.md](PROGRESS.md) for canonical current state and [MASTER-PROMPT.md](MASTER-PROMPT.md) for the mission. Append entries; correct mistakes with a new entry rather than deleting history. Record actual outcomes, not planned work as accomplished work.

## 2026-12-06 — Initialize long-horizon execution

- Objective: complete the ten $9.99 utility apps to independently verifiable premium Mac quality.
- Repository baseline inspected: main 23bdddea55c4c6c25fbc77de7e9ecc47c626ce24; PR #4 merged; baseline main CI run 47623237105 succeeded.
- Concurrent work: PR #5 head 19bda12c35ea614ea75e0bf5b8f4da0bc9009089 open/unmerged; CI run 47623846627 in progress when checked.
- Completed: persist the world-class completion master prompt, canonical workstream ledger, checkpoint rules, and agent entrypoint. This is project infrastructure, not app implementation or release evidence.
- Decision: use a six-stream evidence-based board per app plus app-local release gates; no invented completion percentages. Keep existing release authority and professional products intact. Initial status deliberately conservative.
- Blockers: no verified signed runtime, visual, full localization, icon or store release evidence established in this session. PR #5 result needs fresh inspection.
- Next executable action: inspect latest main and PR #5, retrieve CI jobs/results for the actual head, resolve/reconcile any failures and parallel changes, and claim the first scoped task in PROGRESS.md.
- Alternate unblocked action: audit one app's real icon/localization assets against its target config and record missing evidence without overwriting concurrent edits.

## Entry template (copy for new sessions)

### YYYY-MM-DD HH:MM TZ — task ID / concise outcome
- Agent / owner:
- Starting and ending refs (branch, source commit, PR; link when available):
- Objective and acceptance criterion:
- Completed changes and durable artifacts:
- Actual validation (commands, hardware/OS, result, evidence; include failures and not-run checks):
- Status changes in PROGRESS.md:
- Decisions (context, alternatives, choice, why, impact, revisit trigger):
- Open blockers / risks (owner, exact missing capability or error):
- Next executable action:
- Alternate unblocked action:
- Handoff / uncommitted work / rollback:

### 2026-12-06 17:58 +07:00 — Validate local PR #5 integration checkpoint
- Owner: Codex lead. Worktree `/private/tmp/mac-foundry-pr5`, branch `codex/pr5-share-ready`, source HEAD `55fdbcf8838341870c7f19ae2f56ac554f27670`; remote PR #5 is open/draft at `fb28bf7fec65fcb30e7ebd1c287365c8bc42287b`. Remote hosted run `47632027411` passed on the older remote head.
- Local validation on exact app-code commit `55fdbc`, Apple Silicon / macOS 27.2.1 / Xcode 27.2 (27B52): `python3 scripts/foundry.py test` passed 32 tests; all seven app-specific XCTest targets passed 26 tests; all 15 apps built unsigned in Debug. Executable hashes and test limitations are recorded in the ten utility `RELEASE-EVIDENCE.md` files.
- Build recovery: the first all-app sweep encountered exits in PrivateScribe/QuietWeb and then system-temp exhaustion. Removed only generated PR build/test caches, recovering about 3.6 GB; reran PrivateScribe and QuietWeb with external DerivedData, then the seven targets skipped during the disk failure. All 15 target builds then passed. Xcode logged benign AppIntents metadata skips; XCTest app launches logged `linkd.autoShortcut` service-connection warnings, but tests passed.
- Local delta includes CutFast descriptor-relative stale-temp cleanup, QuietWeb static rule-pack tests/docs, ShareReady image-only PDF page review, and PhotoTidy synthetic scan tests. No real Safari enforcement, AVFoundation force-quit recovery, PDF visual-fidelity review, OCR accuracy corpus, speech-recognition hardware test, or Accessibility restore test was performed. All applicable release gates remain unknown.
- App Store Connect readback currently verifies 15 macOS `0.1.0` draft records with the cjs.vn privacy/support URLs; no build is attached and no record is submitted. No usable Apple Distribution identity is installed locally. Reference remains an internal test target; WorkspaceFlow Mac App Store eligibility is unestablished.
- Concurrent PhotoTidy and ShareReady design/product documentation edits were present in the PR worktree. They were reviewed against the implementation, retained, and not reverted. The separate checkpoint worktree’s app-name/store-document edits remain untouched.
- Next action: commit the verified per-app evidence and ledger update, push to the existing draft PR branch, then inspect the fresh hosted CI result. Keep the PR draft and all App Store records unsubmitted while product gates remain open.

### 2026-12-06 18:25 +07:00 — Align App Store display names and revalidate exact local tree
- Owner: Codex lead. Local PR branch `codex/pr5-share-ready` is at `6df2b60a11957bb5915a38b78a1864803e09782b`; remote PR #5 is still open/draft at `bed9c37b4bd60abfe469fe0dacb3f5acda984308`. Hosted run `47642084897` passed on the remote head, not the newer local commit.
- Aligned ten XcodeGen display names to App Store Connect's accepted names. Built app Info.plists were read back; all 15 display names match their store records. Ten affected targets rebuilt unsigned after the change; the other five project specs were unchanged and already built at the same source state.
- After the project-name commit, `python3 scripts/foundry.py test` passed 32/32. All seven app XCTest targets passed 26/26: ClipFlow 5, CutFast 8, QuietWeb 2, ScreenText 2, ShareReady 2, VoiceLocal 3, WorkspaceFlow 4. VoiceLocal and WorkspaceFlow were rerun with TMPDIR/DerivedData on the external volume after the first retry encountered a full system temp volume; both passed.
- Exact local status: all 15 unsigned Debug builds pass; binary SHA-256 values and per-app synthetic test limits are recorded in each utility RELEASE-EVIDENCE.md. App XTests produced `linkd.autoShortcut` service warnings on this host; the tests still passed. Builds produced the standard AppIntents metadata-skip warning for targets without AppIntents.
- Concurrent PhotoTidy/ShareReady documentation edits were present in the PR worktree. They were compared with current code and retained. No user files, app data, certificates, or production signing identities were modified.
- Release gates remain unknown. No signed sandbox/runtime, real Safari enforcement, force-quit video recovery, PDF visual-fidelity review, real photo-accuracy corpus, OCR/speech accuracy, Accessibility restore, or customer-domain validation occurred. App Store Connect still has 15 drafts, no builds and no review submissions; privacy/support URLs are set. Reference is internal and WorkspaceFlow MAS eligibility remains unestablished.
- Next action: push the local display-name/evidence checkpoint to the existing draft PR, poll fresh CI, and keep the PR and App Store records unsubmitted while gates remain open.

### 2026-12-06 18:32 +07:00 — Checkpoint exact build metadata and local evidence
- The App Store display-name implementation is source commit `6df2b60a11957bb5915a38b78a1864803e09782b`; local PR branch HEAD is now `d2d9c93`, an evidence-only checkpoint. The executable hashes were re-read from DerivedData after display-name alignment and match the per-app evidence records.
- `swift test` and all seven app XCTest targets passed after the name alignment; unsigned Debug builds are recorded for all 15 apps. `CFBundleDisplayName` matches all 15 App Store titles. No hard release gate was upgraded; the builds are unsigned and product/runtime acceptance remains open.
- The remote PR is still `bed9c37` with successful CI `47642084897`; `d2d9c93` is local and awaits push/hosted validation.
- Next action: push the validated local PR branch, including the exact app-code source and evidence-only documentation checkpoints, then poll its CI run. Keep it unmerged and keep App Store records in draft until all release gates pass.


### 2026-12-06 18:44 +07:00 — Reconcile concurrent PR #5 update
- Owner: Codex lead. PR worktree `/private/tmp/mac-foundry-pr5`, branch `codex/pr5-share-ready`, local HEAD `1264816`; remote PR #5 had advanced to `ad07f03043f5ab479ca9b2180fffc11718251012` while local display-name/evidence commits remained unpushed.
- Resolved ten release-evidence conflicts by retaining remote `ad07f03` as the base, updating the hosted CI reference to successful run `47643945808`, and restoring the local exact-build verification sections for source commit `6df2b60`. All hard-gate statuses remain unknown. The portfolio outstanding-scope table from the remote side was retained and its stale release authorization statement was updated to reflect the user's current publish goal and actual blockers.
- `git diff --check` passed before ledger edits. No tests or app builds were rerun because source files are unchanged; this step changes only release evidence and coordination docs.
- App Store Connect still has 15 draft records with privacy/support URLs, no attached builds and no review submissions. Release submission remains blocked by open hard gates, listing assets/metadata and signing capability; pricing is not established.
- Next action: stage and commit this merge reconciliation, push the existing PR branch without force, then read back the remote PR head and fresh hosted CI. Keep the PR draft and App Store records unsubmitted until the exact-build hard gates and listing requirements are verified.

### 2026-12-06 18:56 +07:00 — Verify pushed PR merge commit
- Owner: Codex lead. PR #5 remains open/draft. Remote head is merge commit `7382af4256c0ba0d235f9f851e1e32df16056b82`.
- Hosted CI run `47645537762` completed successfully on that exact head: shared tests, scaffold build, all 15 app builds, and app-specific unit tests passed on macOS 15 / Xcode 16.4. This verifies engineering build/test status only; it does not pass any product release gate.
- Updated all ten utility RELEASE-EVIDENCE.md files plus the portfolio and execution ledger to point to the exact hosted run. No app source changed after the previously recorded local tests/builds.
- API access check: four `.p8` files are present under the standard local private-key directory, but no issuer ID is configured in the inspected environment or `.appstoreconnect` folder. `security find-identity -v -p codesigning` reports zero valid identities; the local certificate file is an iPhone Distribution certificate, and no local provisioning profile for a `com.runlumi` app was found. TinyFish Browser inspection did not start because the wallet is negative; no browser actions or charges occurred.
- App Store Connect remains 15 draft records with privacy/support URLs, no uploaded builds or review submissions. Pricing and listing assets are unresolved; hard gates remain unknown; Reference is internal-only and WorkspaceFlow Mac App Store eligibility remains unestablished.
- Next action: obtain an authorized Mac App Store signing identity and provisioning path, resolve product-specific listing decisions and hard gates, then upload only verified signed builds through the documented API. Do not submit the incomplete portfolio.


### 2026-12-06 18:57 +07:00 — Correct latest ledger summary
- Review found the top-level latest-reconciliation block still pointed to remote head `bed9c37` / run `47642084897`, despite the exact-head evidence below being updated. Replaced that block with current PR merge commit `7382af4` and passing run `47645537762`; retained the older baseline as historical context.
- `git diff --check` passed. Documentation-only; no app source changed and no tests/builds were rerun.
- Next action: commit and push this ledger correction to PR #5, read back the remote head and status, then work on product-specific release gates and signing. Keep all records in draft.


### 2026-12-06 19:10 +07:00 — Verify latest hosted PR CI
- Remote PR #5 head `6fea3c46558d041c6c543939d6a698d8bdab6135` remained open/draft. CI run `47646624649` completed successfully on GitHub test merge ref `9cdb05707abbb6b9be96e039c70ed47edb52085c` for that head.
- Hosted CI passed shared tests, scaffold build, all 15 app builds and app-specific tests on macOS 15 / Xcode 16.4. It is engineering evidence only; no hard release gate was passed.
- Updated all ten utility evidence files, the portfolio and the latest-reconciliation ledger to point to this run. The follow-up checkpoint changes documentation only; app source and the previously tested exact local builds are unchanged.
- Next action: continue once the App Store API Issuer ID is supplied or Browser access is funded; then establish Mac App Store signing/provisioning, complete metadata and product-specific gates. Keep app records unsubmitted.


### 2026-12-06 19:21 +07:00 — Claim AF-ICON-01
- Owner: Codex lead. Worktree `/private/tmp/mac-foundry-pr5`, branch `codex/pr5-share-ready`, starting HEAD `8bd605a624567725fe0809237aeede43addb31f4`; main checkout remains untouched.
- Scope: create three original ArchiveFlow icon silhouettes, select one, preserve editable source/provenance, export the 1024 px master plus macOS asset-catalog variants, and inspect small/large previews. Product contract: archive workbench; selected direction should communicate a sealed archive with a zipper line.
- Current release evidence: all 15 app icons/store listings are absent from the repository; all 15 apps have 15/15 release gates unknown. ArchiveFlow's app icon is an unimplemented concept, not an asset. Do not claim visual or App Store acceptance without rendered artifact review.
- Hosted PR run `47647888700` is live: all app builds passed; app-specific tests are still running. This work is independent of that run.
- Next action: create the three concept source shapes and icon master, render variants using a reproducible local process, integrate the asset catalog and app icon build setting, then check the built app resources. Do not submit or sign without a valid identity and cleared release gates.


### 2026-12-06 19:36 +07:00 — Integrate ArchiveFlow App Store icon
- Owner: Codex lead. Worktree `/private/tmp/mac-foundry-pr5`, branch `codex/pr5-share-ready`, starting HEAD `8bd605a624567725fe0809237aeede43addb31f4`; separate main checkout left untouched.
- Created three silhouettes (sealed zipper pouch, bundled sheets, archive case) and selected the sealed pouch from the ArchiveFlow design direction. Editable Pillow 12.3.0 renderer, concept board, 1024 × 1024 RGB master, seven-size review and macOS `AppIcon.appiconset` are in `Apps/ArchiveFlow/brand/` and `Resources/Assets.xcassets/`. The app target names `AppIcon` in XcodeGen.
- Build attempts: `python3 scripts/foundry.py build ArchiveFlow` first failed before compilation because the sandbox could not access the host's shared SwiftPM/Clang caches. Re-ran the unsigned Debug build with Xcode using worktree DerivedData/cache paths and approved cache access; build succeeded on macOS 27.2.1 / Xcode 27.2 (27B52).
- Built bundle verification: `CFBundleIconName=AppIcon`; `Assets.car` contains 10 icon renditions at 16, 32, 64, 128, 256, 512 and 1024 px; `Contents/Resources/AppIcon.icns` exists and the extracted 256 px image was visually inspected. Main executable SHA-256: `19bfd0f7021787e171845922261ba664b736c93d6f045902c1fffaf69255e845`.
- Export cleanup: a first renderer run left six obsolete, unreferenced PNGs after the filename scheme changed. Updated the renderer to replace its own generated PNGs before export; the final asset catalog has exactly 10 PNGs and all 10 are referenced once by `Contents.json`. Rebuilt and rechecked the compiled catalog after cleanup.
- This verifies asset-catalog compilation and a raster preview only. Finder/Dock/app-switcher behavior, macOS dark/clear/tinted appearances and independent human design review remain outstanding. No app release gate was passed.
- No product code changed; shared/app tests were not rerun. Prior tests at app-code commit `6df2b60` remain relevant to logic; the icon project setting has only this app's build verification.
- Next action: commit this source/artwork slice, update ArchiveFlow RELEASE-EVIDENCE.md with the source SHA, push the branch and poll fresh CI. Keep all App Store records unsubmitted.


### 2026-12-06 19:40 +07:00 — Commit and fingerprint ArchiveFlow icon slice
- Source/artwork commit: `347d445b7ea9bde528dc1d0aff7743f01376752b` on `codex/pr5-share-ready`, one commit ahead of remote PR head `8bd605a`.
- Local unsigned Debug build succeeded on Apple Silicon macOS 27.2.1 / Xcode 27.2 (27B52). The build used a worktree DerivedData path; the normal sandboxed attempt failed before compilation because shared SwiftPM/Clang caches are outside its writable roots, and the retried build succeeded after cache access was approved.
- `CFBundleIconName=AppIcon`; app bundle includes `Assets.car` and `AppIcon.icns`. `assetutil` found ten icon renditions at 16, 32, 64, 128, 256, 512 and 1024 px; `Contents.json` references exactly ten PNG files with no unreferenced outputs. The extracted 256 px AppIcon.icns was inspected.
- Executable SHA-256: `19bfd0f7021787e171845922261ba664b736c93d6f045902c1fffaf69255e845`. No app logic changed; shared/app tests were not rerun. Hard release gates remain unknown.
- Next action: add this exact build record to ArchiveFlow RELEASE-EVIDENCE.md, push the checkpoint, then read back PR/CI state. Continue the remaining 14 icons and store assets without making release claims.
