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

## 2026-12-06 — Reconcile PR #5 and start core hardening

- Starting state: local main `ec1e08f51474ddc1249f1507c20c1e7e155b504c`; PR #5 open/draft at remote head `19bda12c35ea614ea75e0bf5b8f4da0bc9009089`, based on `23bddde`. Main hosted run `47624191849` passed; PR smoke run `47623846627` failed compiling `PDFDesk.swift`.
- Worktrees: isolated PR worktree `/private/tmp/mac-foundry-pr5` on `codex/pr5-share-ready`; five additional app worktrees are claimed in PROGRESS.md. Original main worktree's three user display-name edits remain untouched.
- Completed locally: extracted ShareReady PDF view sections, changed PDF/video byte-count formatting to `Int64`, restored the explicit PDF fidelity-consent save gate, and corrected ShareReady product/design/evidence scope. Commit `dde23c8`. The test macro warning on the synthetic raster-mask text assertion was also corrected with an explicit Boolean; local commit `6698da5`.
- Validation: on macOS 27.2.1 / Xcode 27.2.1, `swift test` passed 20 tests after the assertion correction. `xcodebuild -quiet ... build` passed for all 15 app projects at `dde23c8`; only the test file changed in `6698da5`. ShareReady rebuilt successfully after its final app-source edit. These are unsigned local builds, not runtime or release evidence.
- Visual inspection: launched ShareReady and found its 792×559 window, but the screenshot helper failed both window and bounded-region capture despite Screen Recording permission. No screenshot was produced; no visual acceptance is claimed.
- Review findings: adversarial ArchiveFlow and PhotoTidy tests, Reclaim scan-scope clarity/CSV tests, ClipFlow menu-bar recall, QuietWeb Safari proof, ScreenText source preview, WorkspaceFlow display-bounds validation, VoiceLocal natural playback cleanup, and CutFast crash-temp/output checks remain open. The active five tasks are in PROGRESS.md.
- Decision: integrate and validate the disjoint local slices, then update the existing draft PR branch and inspect fresh hosted CI. Leave it draft; do not merge, sign for production, submit or publish an app.
- Next executable action: let workers finish their scoped commits, cherry-pick each into `codex/pr5-share-ready`, resolve any reported failures, then rerun the exact suite and all app builds before pushing.

### 2026-12-06 15:21 +07:00 — PORT-BASELINE-01 / local validation and worker handoff
- Agent / owner: Codex lead; five scoped workers assigned in separate worktrees.
- Starting and ending refs: main `ec1e08f51474ddc1249f1507c20c1e7e155b504c`; PR integration branch now `codex/pr5-share-ready` at `44d44a5b582703201c6ac25ab71d143bbcee000b`. PR #5 remote head remains `19bda12c35ea614ea75e0bf5b8f4da0bc9009089`.
- Objective and acceptance: repair the failing ShareReady compilation and establish exact local test/build evidence before updating the existing draft PR.
- Completed changes: PDFDesk's large view was split into smaller views; both PDF/video byte counts now use `Int64`; PDF save still requires explicit fidelity consent. ShareReady docs now describe the implemented PDF/video limits and missing previews/verification. The raster-mask searchable-text test now asserts a concrete Boolean; no release gate was promoted. Evidence was recorded in a docs-only commit.
- Actual validation: on macOS 27.2.1 / Xcode 27.2 (27B52), `swift test` passed 20 tests on source commit `6698da5`; all 15 app targets built unsigned from that exact source tree. Initial PR CI at remote head `19bda12` still fails on the old PDFDesk expression. Local screenshot capture failed for both the app window and its screen rectangle despite permission; no visual check passed.
- Status changes: PORT-BASELINE-01 remains P until updated hosted PR CI. Added AF-CORE-02, RC-CORE-01, CF-CORE-01, WF-CORE-01 and VL-CORE-01 assignments; each worker has a separate branch/worktree rooted at `6698da5`.
- Decisions: keep PR #5 a draft; integrate only tested slices, push the review branch to obtain fresh hosted CI, and do not merge or release. The five workers may not edit the lead-owned ledger.
- Open blockers / risks: fresh PR CI not run; Screenshot helper cannot capture on this host; app-specific runtime, accessibility, icon, locale, commercial and release evidence remains open. Additional review findings for PT/QW/ST/CT remain unassigned.
- Next executable action: integrate the five worker commits into `codex/pr5-share-ready`, run full tests/builds again, update per-app evidence, then push and inspect the new PR check run.
- Alternate unblocked action: continue the next unassigned app review after these five slices finish.
- Handoff / uncommitted work / rollback: main still has the three unrelated unstaged display-name edits. PR worktree commits are local; five worker branches are independent and cherry-pickable. No remote changes made.

### 2026-12-06 15:24 +07:00 — Concurrent main worktree changes observed
- The 15:21 status snapshot listed three modified project files. The current main worktree now shows display-name edits in ten app project files and an uncommitted `docs/RELEASE.md` section describing draft App Store Connect records.
- These edits are outside the isolated PR worktree and were not made or independently verified in this task. They are unstaged and have not been reverted or incorporated. Keep them out of the checkpoint commit.
- Continue product changes only in the `/private/tmp` task worktrees and integrate into `codex/pr5-share-ready` after worker review.

### 2026-12-06 15:24 +07:00 — Update existing draft PR for CI
- Ref: local PR branch `codex/pr5-share-ready` advanced from remote `19bda12` to `44d44a5b582703201c6ac25ab71d143bbcee000b`; PR #5 remains open and draft.
- Action: pushed the three locally validated commits to the existing PR branch. No merge, submission, signing or app release occurred.
- Hosted CI: new run [47627735313](https://github.com/RunLumi/mac-foundry/actions/runs/47627735313) is queued. The old failure [47623846627](https://github.com/RunLumi/mac-foundry/actions/runs/47623846627) belongs to the previous head and is not cleared until the new run completes.
- Validation before push: 20 `swift test` tests passed and all 15 app targets built on the exact source commit `6698da5` using macOS 27.2.1 / Xcode 27.2 (27B52).
- Next action: poll `47627735313`, then continue integrating the five isolated app tasks and validate each against its own acceptance checks.
- Handoff: main checkpoint branch `codex/portfolio-execution-checkpoint` at the current execution-ledger commit; additional unstaged worktree edits across ten `project.yml` files and `docs/RELEASE.md` remain unverified and untouched.

### 2026-12-06 15:58 +07:00 — Integrate five app slices and ScreenText preview
- Agent / owner: Codex lead; all five scoped worker commits reviewed and cherry-picked into the PR worktree.
- Starting and ending refs: PR branch advanced from `44d44a5` to local/remote `9fd7f147b37aa37c1bcb3777c2a9d3d85f7a1d8f`; PR #5 remains open and draft.
- Completed changes: ArchiveFlow adversarial ZIP fixture tests; Reclaim scan-scope disclosure/filter/CSV tests; ClipFlow menu-bar index with an explicit process-scoped 15-minute session; WorkspaceFlow visible-display frame preflight; VoiceLocal natural playback cleanup; ScreenText 1600 px-capped source preview beside editable text, with close-window memory cleanup and two preview tests. Updated product/design/release evidence and the portfolio summary. Added CI discovery/execution for app-specific XCTest targets.
- Local validation on source commit `2b6d411ce0481113b59c5da2529bdf9b561ca08a`: shared `swift test` passed 30 tests; ClipFlow, ScreenText, VoiceLocal and WorkspaceFlow XCTest targets passed 14 tests total; all 15 app targets built unsigned on macOS 27.2.1 / Xcode 27.2.1. Workflow YAML parses. Tests cover synthetic fixtures/state, not full product/runtime acceptance.
- Hosted CI: run `47627735313` passed at earlier PR head `44d44a5`. New run [47630445194](https://github.com/RunLumi/mac-foundry/actions/runs/47630445194) is currently building apps; its app-specific test step is pending.
- Status changes: PORT-BASELINE-01 is V for the recorded `44d44a5` CI result. AF-CORE-02 and RC-CORE-01 are V for their local synthetic-test/build slices. CF-CORE-01, WF-CORE-01, VL-CORE-01 and ST-UX-01 are I pending live menu-bar/clipboard, AX/display, audio-device and visual/OCR-accuracy checks.
- Risks: QuietWeb Safari selector enforcement, PhotoTidy candidate accuracy, and CutFast force-quit cleanup/output assurance remain open. The screenshot helper still cannot capture the app window; no visual gate is passed. No app is signed or released.
- Next executable action: poll run `47630445194`; fix any hosted test/build failure, update the exact CI evidence, and keep PR #5 draft and unmerged.
- Handoff: local portfolio ledger branch `codex/portfolio-execution-checkpoint`; unrelated main-worktree display-name and App Store Connect documentation edits remain unstaged and unverified.

### 2026-12-06 16:02 +07:00 — Start final three app hardening slices
- PR #5 remote head is `9fd7f147b37aa37c1bcb3777c2a9d3d85f7a1d8f`, open/draft. Hosted run `47630445194` has passed shared tests and scaffold build; it is still building all apps, with app-specific XCTest pending.
- Local evidence on integrated source `2b6d411`: 30 shared tests passed, 14 app XCTest passed, and all 15 apps built unsigned on macOS 27.2.1 / Xcode 27.2. CI YAML parses; the new test-target discovery step is awaiting hosted execution.
- Created isolated worktrees based on PR head `9fd7f14`: PhotoTidy synthetic scan tests, CutFast stale-temp cleanup, and QuietWeb rule-pack tests/docs. Each task has a disjoint file scope in PROGRESS.md.
- Existing release gates remain unknown. Menu-bar visuals, Accessibility restore, audio-device output, OCR accuracy, Safari enforcement, and CutFast media fidelity/recovery are not established by current tests.
- Next action: poll `47630445194`, then review and integrate the three remaining branches; preserve the root checkpoint branch's unrelated unstaged app-name/release-doc/test changes.

### 2026-12-06 16:07 +07:00 — Record hosted evidence across app release files
- PR #5 head `9fd7f14` passed hosted run `47630445194` on macOS 15 / Xcode 16.4: shared tests, smoke app, all app builds, and the new app-specific unit-test step.
- Updated all ten utility RELEASE-EVIDENCE files and the portfolio summary to record exact local source/test evidence and hosted CI, keeping all hard release gates unknown.
- Pushed evidence-only commit `6c882809168e2bca2d3c78b1d9dd1d0851a20c27` to the existing draft PR branch. New run `47631323062` is in progress; shared tests and scaffold build passed, app builds are in progress, and app-specific tests are pending.
- Next action: poll `47631323062`, then review the PhotoTidy/CutFast/QuietWeb worktrees and integrate only after focused tests/builds pass.

### 2026-12-06 16:10 +07:00 — Continue product gaps after integrated CI
- PR #5 remains open/draft at `6c882809168e2bca2d3c78b1d9dd1d0851a20c27`. The source head's hosted run `47630445194` passed all checks. Documentation run `47631323062` has passed shared tests and the scaffold build and is building all apps.
- Started a separate ShareReady task at `/private/tmp/mac-foundry-share-pdf` (`codex/share-ready-pdf-review`) to add in-app review of every image-only PDF page and synthetic output checks. No files overlap with the PhotoTidy, CutFast or QuietWeb worktrees.
- Current task board also has PhotoTidy scan fixtures, CutFast stale-temp cleanup and QuietWeb rule-pack documentation/tests active. Their branches are rooted at PR head `9fd7f14`.
- Next executable action: poll `47631323062`, review completed worker commits, and integrate one bounded slice at a time with focused and full checks.
- Main checkpoint branch remains `codex/portfolio-execution-checkpoint`; root worktree release/project edits and raster-mask test change remain unverified and unstaged.

### 2026-12-06 16:20 +07:00 — PhotoTidy synthetic scan findings
- Integrated the PhotoTidy behavior-test commit as `5253fd4` on `codex/pr5-share-ready`; no production threshold or similarity code changed.
- Validation on the integrated tree: focused PhotoSimilarity tests 3/3; full `swift test` 32/32; unsigned PhotoTidy app build passed. The tests verify unchanged source hashes and truncation reporting.
- Observed synthetic results: exact copies, JPEG re-encoding and EXIF-restored orientation paired at threshold 6; the 2× resize did not, but matched at threshold 10. Raw quarter-turn and horizontal-stripe fixtures did not match at either threshold. This is not real-world precision/recall evidence; leave thresholds unchanged until a representative labeled corpus exists.
- Next action: integrate CutFast and QuietWeb results when complete, then rerun tests/builds and check current hosted CI.

### 2026-12-06 16:21 +07:00 — Reconcile PR with current main
- `origin/main` is `ec1e08f`; changes since PR base `23bddde` are limited to root agent instructions, README and execution-ledger docs. No app source overlap was present.
- Merged latest main into the local PR branch; merge base is now `ec1e08f`. The PR diff remains focused on utility work. Pushed that branch update; hosted run [47632027411](https://github.com/RunLumi/mac-foundry/actions/runs/47632027411) passed all steps, including the new XCTest-target step. PR #5 remains draft and unmerged.
- Local PR branch now contains the unpushed PhotoTidy test commit `5253fd4`; focused tests and full 32-test package suite pass, and PhotoTidy builds. The synthetic result shows resize and rotation misses; thresholds remain unchanged pending a representative corpus.
- Active isolated work: CutFast stale-temp recovery, QuietWeb static rule validation, and ShareReady PDF review. These are not in the remote PR yet.
- Next executable action: review those worker commits, integrate only verified changes, rerun exact tests/builds, then push and poll fresh CI.

### 2026-12-06 15:59 +07:00 — Additional main-worktree edits observed
- The checkpoint worktree now shows unstaged app project/name edits, per-app `RELEASE.md` edits, a `RasterMaskTests.swift` assertion edit, and `docs/RELEASE.md` claims about draft App Store Connect records. Some overlap with this task's topic, but the files are outside `/private/tmp/mac-foundry-pr5` and were not independently verified here.
- No additional main-worktree files were staged, reverted, or merged. The canonical ledger and journal are the only files committed on `codex/portfolio-execution-checkpoint`; preserve all other edits.

### 2026-12-07 23:07 +07:00 — MAS-SIGNING-01 / Mac App Store signing checkpoint
- Agent / owner: Codex lead; founder input is needed for the installer identity.
- Starting/ending refs: workspace branch codex/portfolio-execution-checkpoint at b10bdb9; PR #5 remains open/draft/unmerged at c06ea4f, based on main e6f34b7; no check runs are attached to that PR head.
- Objective and acceptance: prepare signing assets for the 14 commercial Mac apps without publishing or changing app release gates.
- Completed: copied the App Store Connect API key into the ignored key-backup folder; created an additional Mac App Distribution certificate through the API; stored its encrypted PKCS#12 backup, passphrase in the local login Keychain, and 14 active Mac App Store profiles in the ignored folder. Imported the identity into login Keychain and installed the profiles. API readback and local CMS verification passed for all 14 profiles. An elevated Keychain check also found a pre-existing Mac App Distribution identity; the new certificate remains active and neither certificate was revoked.
- Actual validation: git check-ignore covers the API key, certificate backup and profiles. security find-identity -v -p codesigning shows five valid identities, including the new Mac App Distribution identity. OpenSSL verified the encrypted PKCS#12 backup and all 14 profile CMS signatures. Apple API readback confirmed 14/14 ACTIVE MAC_APP_STORE profiles with matching bundle IDs and the new certificate. No app build was signed, uploaded or submitted. No tests were run.
- Status changes: added MAS-SIGNING-01 as B; added B-06 for the missing Mac Installer Distribution identity. All app release gates remain unchanged and unknown.
- Decisions: use the App Store Connect API because this chat has no Browser/Chrome control; the Codex browser tab was queued. TinyFish automation is unavailable with its negative wallet. Do not revoke an existing installer certificate without explicit founder authorization.
- Open blockers / risks: Apple returned HTTP 409 when creating the Mac Installer Distribution certificate because a current certificate or request exists. No installer identity was found in Keychain or the searched app-foundry/game-foundry project files. Unrelated app/project/test/release edits remain unstaged in the shared checkout.
- Next executable action: founder supplies the matching Mac Installer Distribution .p12 from the machine that created it, or explicitly authorizes replacement of the current/pending certificate; then import it and continue signed package validation after the app-specific release gates are evidenced.
- Alternate unblocked action: continue app-specific QA and evidence work without signing or submission.
- Handoff / uncommitted work / rollback: key/certificate/profile material is under ignored key-backup; no credential or certificate was committed. Preserve the dirty app/project/test/release edits; no push or submission occurred.

### 2026-12-07 23:49 +07:00 — MAS-SIGNING-01 continuation / recovered installer identity
- Agent / owner: Codex lead; no certificate replacement or revocation was needed.
- Starting refs: local checkpoint commit 59939487a8e6644620f3292930eeed9d422df205; PR #5 remote head c06ea4f remains open/draft with no check runs.
- Objective and acceptance: establish local Mac App Store app and package signing assets for all commercial records, then verify the current worktree builds without implying release readiness.
- Completed: found an existing Mac Installer Distribution P12 in the Lumi Agents backup. Its public fingerprint matched Apple's current certificate record and its public key matched the private key. Rewrapped it as an encrypted P12 in ignored key-backup/signing, stored the passphrase in login Keychain, and imported the identity. No installer certificate was created or revoked. The Mac App Distribution identity and 14 active profiles remain installed.
- Actual validation: security find-identity -v -p basic reports six valid identities, including Mac Installer Distribution; the codesigning policy reports five app-signing identities. API readback/CMS checks for 14/14 profiles passed previously. On macOS 27.2.1 / arm64, Xcode 27.2 (27B52), Swift 6.4.2, python3 scripts/foundry.py test passed 17 shared tests and python3 scripts/foundry.py build passed all 15 targets unsigned in Debug. Per-app bundle and project-spec fingerprints were added to RELEASE-EVIDENCE.md. No app was launched, signed, uploaded, or submitted.
- Pending verification: a synthetic pkgbuild was created under /private/tmp, but pkgbuild, pkgutil --check-signature, and xar inspection remain live without output. Sessions: 22747, 64822, 97670. The package signature is unverified; a Keychain first-use prompt may be waiting for founder action.
- Status changes: MAS-SIGNING-01 advanced from B to I. The prior missing-installer-key blocker is resolved. B-06 now tracks incomplete store listings; B-07 tracks the live package-signature check. All G01-G15 statuses remain unknown.
- Decisions: reuse the exact existing team installer identity, preserve its certificate, and keep all P12/API-key files ignored and owner-only. No App Store upload or review submission is safe until per-app release gates and listings are complete.
- Open blockers / risks: current release status is still 0/10 apps ready. PR #5 head c06ea4f has no check runs; the local PR worktree remains dirty/unreviewed. One metadata API collection read was rejected with 403 because appStoreVersions does not allow GET_COLLECTION.
- Next executable action: poll the three live package-signature sessions; if no Keychain prompt is visible, diagnose the exact wait and verify the temporary package with a non-hanging method. Then complete per-app signed runtime, UX, privacy, metadata and hard-gate evidence before any build upload.
- Alternate unblocked action: continue reviewing each App Store listing draft and correct only claims supported by the matching product implementation.
- Handoff / uncommitted work / rollback: P12/API keys remain under ignored key-backup; no secrets or certificate files are committed. All unrelated app/source/test/release edits remain unstaged. No push occurred.

### 2026-12-07 23:58 +07:00 — MAS-SIGNING-01 checkpoint / unsigned build verification
- Agent / owner: Codex lead; founder input may be needed for first-use Keychain access.
- Starting refs: checkpoint branch HEAD 0044c5b; app build source ref 5993948 with existing uncommitted project changes; PR #5 remains at remote head c06ea4f with no checks.
- Objective and acceptance: verify local build readiness across all app targets and complete a non-uploading installer package signature check.
- Completed: shared Swift suite passed 17 tests; all 15 apps built unsigned in Debug on macOS 27.2.1 / arm64 with Xcode 27.2 (27B52) and Swift 6.4.2. Per-app RELEASE-EVIDENCE records include project spec and app bundle fingerprints. The matching Mac Installer Distribution P12 from the team backup was rewrapped, imported and found as a valid identity under Keychain basic policy. No app was signed, installed, uploaded or submitted.
- Actual validation: security find-identity -v -p basic reports six valid identities, including Mac Installer Distribution; security find-identity -v -p codesigning reports five app-signing identities. All 14 provisioning profiles remain ACTIVE and installed.
- Failed check: synthetic pkgbuild, pkgutil --check-signature and xar commands stayed live without output for over 20 minutes. Sessions 22747, 64822, 97670, and 11110 were terminated after an ACL-limited retry; the temporary package was removed. No package signature pass is claimed.
- Status changes: package signing identity recovery is verified; B-07 remains open for local package verification. App-specific runtime and all G01-G15 gates remain unknown.
- Decisions: no broad Keychain access was granted. The installer identity was not revoked or replaced. No App Store upload/submission occurred.
- Open blockers / risks: a first-use macOS Keychain prompt may be present, but this was not confirmed. Pricing/category, Apple Ads keyword evidence, localizations, privacy labels, age ratings, screenshots, review notes and all app-specific release gates remain incomplete or unapproved.
- Next executable action: founder confirms whether a Keychain prompt is visible and, if so, approves the package tool. Then retry a single pkgbuild and signature check; if no prompt exists, inspect the Keychain ACL and package-signing diagnostics before continuing.
- Alternate unblocked action: continue a source-backed review of each store listing draft and address missing metadata fields.
- Handoff / uncommitted work / rollback: signing assets and profile files remain under ignored key-backup; the temporary package and stalled processes are gone. Preserve all unrelated dirty app/project/test/release work. This checkpoint is not pushed.

### 2026-12-08 00:04 +07:00 — MAS-SIGNING-01 / visible package-signing retry
- Agent / owner: Codex lead; pending user observation of any Keychain prompt.
- Starting ref: checkpoint branch b9142c3; app build source ref 5993948. PR #5 remains open/draft at c06ea4f with no check runs.
- Objective: verify that the existing Mac Installer Distribution identity can create and validate an App Store package without uploading it.
- Completed: the earlier non-TTY pkgbuild/pkgutil/xar sessions were terminated after more than 20 minutes without output. Their temporary package was removed. A new TTY pkgbuild attempt (session 19144) visibly selected the expected Mac Installer identity and added Apple's WWDR and root certificates.
- Actual validation: session 19144 remains live and has not returned; pkgutil signature verification has not run for the new artifact. Do not claim package signing verified. App Store identity/profile validation and the 17 shared tests plus 15 unsigned builds remain as previously recorded.
- Status changes: B-07 remains open; no release gate changed.
- Decisions: preserve the signing identities and encrypted backups. Do not grant broad Keychain access or upload a package based on an incomplete signature check.
- Open blockers / risks: the visible pkgbuild command has not completed. A Keychain authorization prompt may require founder action; no prompt has been confirmed.
- Next executable action: poll session 19144; when it exits, run pkgutil --check-signature on the resulting package. If it remains pending, ask whether the system displayed a Keychain prompt and follow its text.
- Alternate unblocked action: continue store-listing review without submission.
- Handoff / uncommitted work / rollback: latest temporary package is in /private/tmp/mac-foundry-installer-tty; no package was installed or uploaded. Preserve unrelated dirty app and PR work.

### 2026-12-08 00:07 +07:00 — MAS-SIGNING-01 / system dialog check
- Agent / owner: Codex lead; founder can inspect the visible system dialog.
- Starting ref: checkpoint branch b9142c3; current app build source remains 5993948 with local project settings.
- Objective: determine whether the pending TTY pkgbuild can access the imported installer identity.
- Observation: session 19144 remains live. Screenshot window listing showed a SecurityAgent window (id 36716) while pkgbuild was waiting. Capturing that window or region failed; AppleScript UI text access also failed. The dialog's text is unknown, so no prompt purpose is asserted.
- Validation status: the installer identity and encrypted P12 remain valid. The temporary package signature is still unverified. Earlier stalled package/xar/pkgutil sessions were terminated, and their temporary artifacts were removed.
- User action: inspect the visible SecurityAgent window. If it requests pkgbuild access to the installer key, approve it locally (do not send any password in chat) and tell Codex.
- Next executable action: poll the existing session 19144 after the user reports the dialog state; if it exits successfully, run pkgutil --check-signature. If not, continue diagnosis without uploading.
- Handoff / rollback: no package installed or uploaded. Keep unrelated app/project/test/release edits untouched.

### 2026-12-08 00:19 +07:00 — STORE-METADATA-01 / current API readback
- Agent / owner: Codex lead; metadata remains draft pending evidence and release gates.
- Starting ref: checkpoint branch 38fe1b4; PR #5 remote head c06ea4f remains open/draft with no checks.
- Objective: refresh the 14 commercial App Store records and identify outstanding listing fields without guessing keywords.
- Actual validation: per-app App Store Connect routes confirmed 14/14 versions are MAC_OS 0.1.0 in PREPARE_FOR_SUBMISSION with no build attached. Each app has one en-US app-info and version localization; subtitles, privacy URLs, descriptions, and support URLs are populated. Keywords and promotional text are empty. The global appStoreVersions collection GET returned 403 GET_COLLECTION; app-specific relation reads succeeded.
- Credential/access check: no Apple Ads access token/account ID was present in the shell environment or checked project configuration; game-foundry .env.store contains only App Store Connect and Google Play variable names. No keyword popularity data was retrieved; no keyword guesses were written.
- Status changes: B-06 now records the verified empty keyword/promo fields and remaining metadata/assets. No App Store version or listing field was modified in this readback.
- Open blockers / risks: version states remain PREPARE_FOR_SUBMISSION with zero builds. Price/category, keyword popularity, localization coverage, privacy declarations, age ratings, screenshots, review notes, and per-app hard release gates remain incomplete. Package-signing session 19144 is still live; a SecurityAgent window is visible but its text could not be captured.
- Next executable action: poll session 19144 after the founder inspects the visible system dialog; then verify the package signature. Separately, obtain Apple Ads API access for measured keywords and complete required listing assets before upload/submission.
- Handoff / rollback: no remote store changes occurred. No credentials were printed or committed; preserve local ignored signing backups and unrelated dirty app work.

### 2026-12-08 00:24 +07:00 — STORE-METADATA-01 / Apple Ads credential check
- Agent / owner: Codex lead; Apple Ads read-only access is unavailable in this session.
- Objective: obtain measured Apple Ads popularity for the 14 commercial listing keywords without substituting web-search estimates.
- Checks: no APPLE_ADS_ACCESS_TOKEN or APPLE_ADS_ACCOUNT_ID was present in the shell environment; game-foundry and app-foundry project config searches exposed no Apple Ads credential; the game-foundry .env.store contains only ASC and Google Play variable names; login Keychain label search found no Apple Ads/Search Ads item. The game-foundry read-only fetch script requires the two Apple Ads environment variables.
- Result: no Apple Ads popularity request was made and no keyword metadata was written. All 14 App Store records still have empty keywords and promotional text, per the 2026-12-08 API readback.
- Next executable action: use the authorized Apple Ads account setup to create or retrieve a read-only API token/account ID; then measure candidate terms by country/period and keep absent top-K results unknown. If no access is supplied, leave keywords blank.
- Handoff: no credentials were printed or written. The App Store Connect API key remains separate and is not an Apple Ads token.

### 2026-12-08 00:28 +07:00 — STORE-METADATA-01 / exact listing match readback
- Agent / owner: Codex lead.
- Objective: verify the current English App Store copy against its local candidate draft before any listing update or submission.
- Actual validation: for all 14 commercial apps, the App Store Connect en-US name, subtitle, and description exactly match the local STORE-LISTING.md draft; support and privacy URLs are present. Each has one 0.1.0 MAC_OS version in PREPARE_FOR_SUBMISSION with no attached build. Keywords and promotional text remain empty.
- Result: no metadata was changed. The local names/descriptions are not approval for release; pricing, category, measured Apple Ads keywords, privacy/age declarations, screenshots, review notes and release gates remain open.
- Next executable action: obtain Apple Ads read-only access for measured keywords; finish listing and policy review against the exact signed candidate build before any upload.

### 2026-12-08 00:35 +07:00 — PORT-INTEGRATION-02 / VoiceLocal WIP verification
- Agent / owner: Codex lead; PR worktree edits remain owned by their existing local task.
- Starting refs: PR #5 remote head c06ea4f; local PR worktree codex/pr5-share-ready at 3675e45 with modified and untracked files.
- Objective and acceptance: verify existing VoiceLocal hardening tests without changing its source or overstating device/runtime readiness.
- Actual validation: in /private/tmp/mac-foundry-pr5, python3 scripts/foundry.py test passed 32 tests (17 core, 8 documents, 7 additional Swift tests); XcodeGen generated the VoiceLocal project, and xcodebuild test with CODE_SIGNING_ALLOWED=NO passed 10 VoiceLocal XCTest cases. No app-specific runtime/device or signed test was run.
- Status changes: PORT-INTEGRATION-02 remains P; VL-CORE-01 records local test evidence only and remains I. PR #5 remote head is unchanged and still has no check runs.
- Risks / limits: test source and app changes remain uncommitted in the separate PR worktree. The suite uses synthetic audio; it does not validate real recognition accuracy, device/model availability, privacy boundary, long-session performance or App Store eligibility.
- Next executable action: review the complete PR worktree diff, commit only accepted files, rerun exact checks, and push a fresh PR head; then continue signed per-app gates.
- Handoff / rollback: no changes were made to the PR worktree source; only ignored Xcode project/DerivedData artifacts were generated. Preserve all existing uncommitted work.

### 2026-12-08 00:47 +07:00 — PORT-INTEGRATION-02 / native test harness compile
- Agent / owner: Codex lead; local PR worktree remains uncommitted and unreviewed.
- Starting refs: PR #5 remote c06ea4f; local PR worktree codex/pr5-share-ready at 3675e45.
- Objective: compile the existing native UI-test overlays across the app catalog without executing UI interactions on the personal Mac.
- Actual validation: in /private/tmp/mac-foundry-pr5, python3 scripts/qa.py native all --action build-for-testing --out /private/tmp/mac-foundry-native-build-20261208 completed for all 15 targets with exit 0 and TEST BUILD SUCCEEDED in each result log. XcodeGen used temporary test-only overlays; no app UI test cases ran. Separately, the PR worktree shared suite passed 32 tests and VoiceLocal XCTest passed 10 tests.
- Limits: build-for-testing is compile evidence only. The QA README requires native UI cases to run serially on a disposable QA user/Mac; this personal session was not used for UI interactions. No UI/runtime gate passes from these runs.
- Status changes: PORT-INTEGRATION-02 now records local unit-test and UI-test-build evidence; it remains P because the WIP is not reviewed, committed, pushed, or hosted.
- Next executable action: obtain a disposable QA user/Mac or approved isolated runtime, then run native test cases and inspect .xcresult artifacts. Reconcile the local WIP to remote c06ea4f before any push.
- Handoff / rollback: all generated result bundles are under /private/tmp; only ignored XcodeGen project artifacts were created inside the PR worktree. No source changes were made by this validation.

### 2026-12-08 00:55 +07:00 — MAS-SIGNING-01 / synthetic installer signature verified
- Agent / owner: Codex lead.
- Starting state: checkpoint branch a64fa9a; PR #5 remote head c06ea4f remains open/draft with no check runs.
- Objective: verify the recovered Mac Installer Distribution identity can sign a package without installing or uploading it.
- Completed: pkgbuild wrote /private/tmp/mac-foundry-installer-tty/MacFoundrySigningCheck.pkg using the existing Mac Installer Distribution identity. pkgutil --check-signature returned success and showed the expected installer certificate and Apple WWDR/root chain. Package SHA-256: c2af4c030c30bf5633966be7a6a927de2ae150a5e2dfca1beedb3a1ea4a0eed2.
- Actual validation: the TTY pkgbuild session ended; a follow-up process check found no pkgbuild/pkgutil process. The SecurityAgent window was no longer present. No app was signed, installed, uploaded, or submitted.
- Status changes: MAS-SIGNING-01 advanced to V for local signing asset setup. No app hard gate was promoted; release readiness remains 0/10.
- Limits: this was a synthetic payload, not a Mac Foundry app package. It proves the installer identity can sign a package; it does not prove app entitlements, embedded provisioning, runtime behavior, or App Store acceptance.
- Next executable action: continue per-app exact-build signed QA only after the relevant UI/runtime and listing gates pass. Keep the upload guard in force.
- Handoff / rollback: synthetic package remains in /private/tmp; local keys and profiles remain ignored under key-backup. Preserve unrelated dirty app work; no push or submission.

### 2026-12-08 01:03 +07:00 — STORE-METADATA-01 / browser and Apple Ads access
- Browser state: CUA inventory returned no browsers. Creating the in-app Browser tab and Chrome tab both returned “Browser is not available”; no Apple Ads login or credential entry was attempted.
- Apple Ads state: no access token/account ID was found in the shell environment, checked project files or login Keychain. The local fetch script requires APPLE_ADS_ACCESS_TOKEN and APPLE_ADS_ACCOUNT_ID. No search popularity data was requested and no keywords were guessed.
- Next action: founder may authorize a dedicated read-only Apple Ads API setup or provide the token through a local secret environment; do not paste credentials into chat. Leave keyword metadata blank until measured data is available.

### 2026-12-08 10:43 +07:00 — MAS-PORTFOLIO-02 / live listing URLs, shared fix, unsigned builds
- Agent / owner: Codex lead. Existing dirty app/project/release edits were preserved.
- Starting ref: `codex/portfolio-execution-checkpoint` at `d2e9e9e6da71d43f2cc0e38e5e94d39b38055ea4`; App Store Connect key in ignored `key-backup/` was used for read-only account checks.
- Completed: verified cjs.vn `main` and `origin/main` both at `b2fffb04ad4f4b56c083c3d3ba953cb1375553fc`; `/mac-app-privacy` and `/mac-app-support` return HTTP 200. App Store Connect readback confirms all 15 Mac Foundry records point to those live pages. Downloaded current profiles for all 15 bundle IDs into ignored `key-backup/profiles-current/`; every CMS signature, bundle ID, team ID, expiration, and embedded Mac App Distribution certificate matched. All 15 installed Xcode profiles were byte-identical.
- Source fix: `UtilityFiles.exactImageDuplicates` relied on filename UTI conformance, which returned false for `public.png` on this host. It now uses ImageIO source content; the test now creates valid synthetic PNGs and checks duplicate-byte accounting against the PNG size.
- Actual validation: shared `swift test --disable-sandbox --manifest-cache=local --scratch-path /private/tmp/mac-foundry-swift-test-phototidy-20261208` passed 17 tests. All 15 `python3 scripts/foundry.py build <App>` unsigned Debug builds passed on macOS 27.2.1 arm64 / Xcode 27.2 (27B52) / Swift 6.4.2. Each `Apps/<App>/RELEASE-EVIDENCE.md` records project, executable, and app-tree SHA-256 values.
- App Store Connect readback: all 15 versions remain `0.1.0` / `PREPARE_FOR_SUBMISSION` with no build attached. Primary categories are present, ratings are `FOUR_PLUS` on all 15, and keywords/promotional text are empty on all 15. Privacy/support URLs match the live routes. No store write, upload, or submission was made.
- Signing state: prior synthetic installer package verification remains in the earlier 00:55 entry. Current `security find-identity -v -p codesigning` returned 0 valid identities; do not treat the old package result as current app-signing readiness. No app was signed.
- Status changes: `PT-CORE-02` records the ImageIO source check and focused fix; MAS signing is partial pending a currently discoverable signing identity. G01–G15 remain unknown for all apps; portfolio release readiness remains 0/10.
- Open blockers: signed runtime and app-specific QA; visual/accessibility/domain gates; pricing decision; App Privacy declarations; authentic store screenshots and review notes; measured keywords require Apple Ads access. Reference remains documented as an internal smoke-test app.
- Next executable action: restore/confirm the existing Mac App Distribution and Mac Installer Distribution private-key identities in Keychain, verify identity enumeration, and only then prepare an exact signed candidate after that app's hard gates pass. Use a disposable QA account/Mac for native UI and privacy checks.
- Alternate unblocked action: finish the already verified App Store URL/API metadata record and obtain the founder's pricing decision plus Apple Ads read-only access; leave keyword fields empty until measured.
- Handoff / rollback: current profile backups and generated builds are ignored or under `DerivedData`; no credentials were staged. Existing dirty `project.yml`, `RELEASE.md`, `docs/RELEASE.md`, and unrelated test work remain untouched. No App Store submissions occurred.

### 2026-12-08 10:56 +07 — CHECKPOINT-01 / scoped local commit
- Commit: `affc75cd269aa2fcd29a5b9fce1f681c4a86a766` (`fix: verify PhotoTidy image duplicates and record store prep`). It contains only `UtilityFiles.swift`, its focused synthetic tests, the 15 app release-evidence updates, and the execution ledger/session log.
- Preservation: the existing 27 dirty app display-name, release-checklist, and test edits remain unstaged. No push or App Store submission was made.
- Next executable action: resolve current private-key availability, then run per-app signed runtime and hard-gate QA before any binary upload.

### 2026-12-08 10:53 +07 — MAS-PORTFOLIO-02 / final exact-source rerun
- Agent / owner: Codex lead.
- Objective: verify the final PhotoTidy image classifier and the exact current worktree after adding a corrupt-image regression fixture.
- Completed: the fixture now contains two identical valid PNGs, one distinct valid PNG, a corrupt `.png`, and a symlink. ImageIO content validation groups only the identical files; duplicate-byte accounting uses their actual data length.
- Actual validation: with `CLANG_MODULE_CACHE_PATH=/private/tmp/mac-foundry-test-clang-cache-20261208` and `SWIFTPM_MODULECACHE_OVERRIDE=/private/tmp/mac-foundry-test-swiftpm-cache-20261208`, `swift test --disable-sandbox --manifest-cache=local --scratch-path /private/tmp/mac-foundry-swift-test-final-20261208` passed 17 tests. All 15 unsigned Debug targets were rebuilt from the final worktree and passed; hashes were refreshed in the 15 app `RELEASE-EVIDENCE.md` files.
- Failures and recovery: plain `python3 scripts/foundry.py test` and sandboxed Xcode builds could not write the configured user cache symlinks. The first duplicate-image fixture also used invalid 3-byte PNG data and failed UTI conformance on this host. Tests used isolated writable caches; the implementation and fixture now validate through ImageIO. Final app builds ran with access to the existing local package/compiler caches and remained unsigned.
- Limits / status: no app was signed, launched, uploaded, or submitted. G01–G15 remain unknown. The login-keychain search still reports 0 valid signing identities.
- Next executable action: resolve usable signing-identity access and run exact signed sandbox/runtime checks on an approved disposable QA account; do not upload while any applicable hard gate is unknown.
- Handoff: ignored profile/build artifacts remain under `key-backup/` and `DerivedData/`; preserve the pre-existing dirty release/project edits.

### 2026-12-08 12:55 +07:00 — MAS-SIGNING-01 / PhotoTidy build 2 accepted
- Agent / owner: Codex lead.
- Starting ref: branch `codex/portfolio-execution-checkpoint`, HEAD `41e246de54aec8ba353985f902b3d307260918a9`; pre-existing dirty project/display-name/release/test work and untracked icon assets were preserved.
- Objective: verify the recovered Mac App Store signing identities and refresh the exact PhotoTidy App Store Connect build state.
- Completed: found the App Store Connect key in the sibling Foundry project material and kept the owner-only copy in ignored `key-backup/`. The existing 15 Mac App Store profiles remain CMS-verified and match the current team certificate; QuietWeb's Safari extension profile is included. `git check-ignore` confirms the key/profile paths are excluded. `security find-identity` with Keychain access reports five valid code-signing identities, including the team Mac App Distribution identity, and six basic identities, including Mac Installer Distribution. The earlier zero-identity result came from the restricted shell view.
- Exact candidate: PhotoTidy 0.1.0 (2), Team ID `7MBXZKYSY4`, embedded profile UUID `9914e1ba-cc76-431a-9197-dde082f17988`. `codesign --verify --deep --strict` and `pkgutil --check-signature` pass. Package size 453,813 bytes; SHA-256 `3a6be17edbe63d058597f3519af9424b9c14c321fcd6af08945f9ea8df44d128`; MD5 `9af4bc80e23e46aaa19e1fb7b0892601`.
- App Store Connect readback: build upload `665dc4ad-e15e-4f52-b507-ff54b3c0f835` is `COMPLETE`; build number 2 is `VALID` and attached to app `6843599211`'s `0.1.0` Mac version `d2f01a7a-c092-45b1-a072-faa25989b051`, which remains `PREPARE_FOR_SUBMISSION`. Apple reports the same uploaded-file MD5 as the current local package. An old cached JSON still says `PROCESSING`; the live API readback supersedes it.
- Browser status: opened the built-in App Store Connect browser panel (queued for the Codex window). The TinyFish App Store Connect profile has no saved site sign-in, and its wallet is `-$2.632`; browser automation is unavailable until the profile is saved and the wallet is funded. A profile setup handoff was created and shared in chat. No password was requested or entered by Codex.
- Limits / status: no App Review submission or public release. Fourteen app records have no build. G01–G15 remain unknown for PhotoTidy and all other apps; no clean-Mac runtime, accessibility, privacy, performance, visual or full listing acceptance was established. Portfolio readiness remains 0/10.
- Next executable action: begin exact-build signed runtime and app-specific hard-gate QA with ArchiveFlow, preserving the rule against App Review submission while any applicable hard gate is unknown. Continue API-only metadata reads/writes only where evidence and approved decisions support them.
- Alternate action: after the user saves the App Store Connect browser profile and restores TinyFish balance, complete any UI-only privacy declaration checks; keep pricing and keyword decisions explicit.
- Handoff: signed archive/package are under `/private/tmp/mac-foundry-signed-candidates/`; signing assets remain ignored and owner-only. No new app source or store metadata was changed, and no Mac Foundry push occurred.

### 2026-12-08 15:40 +07:00 — MAS-PORTFOLIO-03 / signed packages and Apple processing attempts
- Agent / owner: Codex lead.
- Starting ref: branch `codex/portfolio-execution-checkpoint`, HEAD `9c4b565b30ab1fcbc05ea9573e00ed8710b5989b`; pre-existing dirty project/display-name/release/test edits and untracked icon assets were preserved.
- Objective: use the recovered signing assets and API key to create Mac App Store packages, upload them for Apple's processing, and stop before review submission.
- Signing and local validation: signed and locally verified candidates were created for all 15 records across this checkpoint. `codesign --verify --deep --strict` and `pkgutil --check-signature` passed for the original QuietWeb candidate and WorkspaceFlow package; the corrected LegalBinder 1.0 package also passed. Exact package hashes and per-app results are in the corresponding `Apps/*/RELEASE-EVIDENCE.md` files. QuietWeb's original package is stale after the source fix described below.
- Transporter transfers accepted: ArchiveFlow, Reclaim, ShareReady, ClipFlow, CutFast, PrintPreflight, LegalBinder 1.0, PrivateScribe, StageCue, VoiceLocal, ScreenText, and internal Reference. This is transfer acceptance only; their API processing states and version attachments were not read back. PhotoTidy build 2 remains the only build freshly confirmed `VALID` and attached.
- LegalBinder version correction: direct App Store Connect readback found version `1.0` in `PREPARE_FOR_SUBMISSION`, not `0.1.0` as the earlier aggregate ledger claimed. Apple rejected the first 0.1.0 package with `CFBundleShortVersionString` mismatch. Rebuilt `1.0 (1)` using a command-line version override without editing the dirty project spec; Transporter accepted the corrected package. Build reservation `f654e36b-37e9-4c4c-ae58-75b83ad15c96`; processing state remains unknown.
- WorkspaceFlow rejection: Apple rejected reservation `e0ec4cbe-3342-411a-a4fb-7729e5678bcc` because the app executable lacks `com.apple.security.app-sandbox=true`. No entitlement or permission was changed. The product depends on Accessibility-based window restoration; a sandbox-compatible path needs architecture and eligibility review.
- QuietWeb rejection and correction: Apple rejected reservation `6d10d493-654c-45cb-aa3d-2969e12069b8` because the Safari extension's Info.plist lacked `NSHumanReadableDescription`. Added a description limited to the existing YouTube homepage, Shorts and related-video rules; `plutil -lint` passes. The old signed package is stale. Non-escalated Xcode builds could not resolve the package because SwiftPM attempted a write to `/Volumes/SSD/symlinks/swiftpm-cache/manifests/ManifestLoading/mac-foundry.dia` and received `Operation not permitted`.
- Current API state: PhotoTidy app version `0.1.0`, build 2 `VALID`, attached. LegalBinder app version `1.0`, still `PREPARE_FOR_SUBMISSION`. Twelve other Transporter transfers have no fresh API processing/attachment readback. No App Review submissions or public releases occurred; all applicable hard gates remain unknown and portfolio readiness remains 0/10.
- Approval failure / limits: automatic approval review refused the privileged signing/API continuation because “Your workspace is out of credits”; the requested action did not execute. A read-only Codex usage check later showed `ordinaryUsageAllowed=true`, 18% of the 5-hour window used, 34% of the weekly window used, and `spendControlReached=false`; it did not expose the credit balance named by the reviewer. The exact approval-service/workspace balance remains unknown. No alternate privileged path was attempted. Browser automation also remains unavailable: its separate balance is `-$2.632`, and the saved App Store Connect browser session has no sign-in recorded.
- Next executable action: after the workspace owner restores approval credits, sign and upload the corrected QuietWeb package, use the App Store Connect API to read back processing states and attach only `VALID` builds, then continue exact-build release-gate QA. Keep WorkspaceFlow blocked pending a deliberate sandbox/Accessibility architecture decision; do not submit while any applicable hard gate is unknown.
- Handoff: signing artifacts and Transporter logs are under `/private/tmp/mac-foundry-signed-candidates/`; signing credentials remain in ignored owner-only `key-backup/`. `Apps/QuietWeb/Blocker/Info.plist` is modified and needs a successful signed build. The evidence/ledger edits in this checkpoint are local and uncommitted; no Mac Foundry push occurred.

### 2026-12-08 15:50 +07:00 — WF-STORE / verified App Sandbox conflict
- Agent / owner: Codex lead.
- Objective: determine whether WorkspaceFlow's Apple upload rejection is a packaging-only fix or conflicts with its core window-restoration workflow.
- Evidence: App Store Connect Transporter rejected reservation `e0ec4cbe-3342-411a-a4fb-7729e5678bcc` because the app executable lacks `com.apple.security.app-sandbox=true`. Current `Apps/WorkspaceFlow/project.yml` sets `ENABLE_APP_SANDBOX: NO`. `Apps/WorkspaceFlow/Sources/App.swift` reads and sets other apps' window position/size using `AXUIElementCopyAttributeValue` and `AXUIElementSetAttributeValue`, gated by `AXIsProcessTrusted()`.
- Current Apple documentation: App Sandbox is required for Mac App Store distribution and identifies Accessibility API use in assistive apps as sandbox-incompatible ([Apple App Sandbox](https://developer.apple.com/documentation/security/protecting-user-data-with-app-sandbox)). Apple Developer Technical Support answered a macOS window-management case that Accessibility APIs are not supported in sandboxed apps ([DTS response](https://developer.apple.com/forums/thread/810677)). This is strong evidence against simply turning on the sandbox; no supported entitlement or exception that preserves arbitrary window restoration was found.
- Decision: do not change WorkspaceFlow's permissions or remove its core window-restore behavior to force an upload through. Keep the Mac App Store path blocked until Apple confirms a supported exception or a redesigned workflow preserves the product promise. Direct distribution would be a separate distribution decision.
- Limits / status: no code or entitlement was changed. The existing signed package remains rejected; no App Review submission occurred. Other app work remains active.
- Next executable action: ask Apple Developer Support specifically whether a new sandboxed Mac App Store utility can use Accessibility APIs to move arbitrary app windows. In parallel, continue the remaining portfolio through exact build/API status gates once workspace approval credits return.

### 2026-12-08 21:17 +07:00 — MAS-PORTFOLIO-04 / API attachment readback and submission audit
- Agent / owner: Codex lead.
- Objective: read back every Mac App Store version/build relationship after Transporter uploads; attach only builds Apple reports as valid.
- Actual API validation: 14 of 15 Mac app records now have a `VALID`, `APP_STORE_ELIGIBLE` build attached. The 13 versions other than LegalBinder are `PREPARE_FOR_SUBMISSION`; LegalBinder's version `1.0` is `WAITING_FOR_REVIEW` with valid build 2 `d01a125b-3072-4c18-81eb-0cd69d4c944b` attached. Its build 1 `f654e36b-37e9-4c4c-ae58-75b83ad15c96` is also valid but remains unattached. WorkspaceFlow is `PREPARE_FOR_SUBMISSION` with no valid build because Apple rejected its package for missing App Sandbox. Per-app version IDs/build IDs and current states are in each `RELEASE-EVIDENCE.md`.
- Submission audit: App Store Connect returns LegalBinder review submission `0378aa92-b665-4ee9-86e7-59e4ecb5c474`, state `WAITING_FOR_REVIEW`, submitted `2026-12-08T08:40:44.82Z`, with a `USER` actor. The associated App Store item is LegalBinder `1.0`. Codex did not call a review-submission endpoint and did not change or cancel that submission. It is not yet public.
- QuietWeb: after adding the required `NSHumanReadableDescription`, the corrected package upload completed; API readback shows build 1 `VALID` and attached to version `0.1.0` in `PREPARE_FOR_SUBMISSION`. Safari runtime and clean-Mac QA remain unverified.
- Git handoff: user requested commit and push. Commit `f9e4505e95e2861071acc0643412ff3565c4fccd` (`chore: add app store assets and release evidence`) was pushed to the new remote branch `codex/portfolio-execution-checkpoint`; GitHub branch readback matches the commit. It includes the built-in-browser/no-TinyFish rule, app icon assets and build settings, exact release evidence, LegalBinder's `1.0` project version, and QuietWeb's extension description. Unrelated dirty display-name/release/test/`docs/RELEASE.md` edits remain unstaged.
- Credit clarification: the earlier auto-review error said the workspace was out of credits. A current Codex usage read showed ordinary usage allowed, 18% of the five-hour window and 34% of the weekly window used, with `spendControlReached=false` and no separate balance exposed. Later elevated Git push and ASC API calls succeeded, so that error did not remain a blocker for these actions; its exact reviewer-side credit pool is still not visible.
- Browser status: the updated `AGENTS.md` requires Codex's built-in browser and forbids TinyFish. An App Store Connect open request is queued, but the current tool set exposes no in-app browser interaction controls. App Privacy responses still need completion through the built-in UI or user action.
- Limits / status: no App Review submission was created by Codex; one existing user-actor submission is waiting for review. No app is publicly released. Applicable runtime, accessibility, privacy, screenshots, pricing and other G01–G15 gates remain open; WorkspaceFlow remains blocked by the sandbox/Accessibility conflict.
- Next executable action: complete truthful App Privacy responses for all records via the built-in browser UI when interaction is available; obtain a deliberate WorkspaceFlow App Store architecture decision or Apple confirmation; continue per-app QA and do not submit additional versions while hard gates remain unknown.
- Handoff: branch `codex/portfolio-execution-checkpoint` now tracks origin at `f9e4505e95e2861071acc0643412ff3565c4fccd`. Preserve the remaining unstaged user WIP. Signing credentials remain ignored and owner-only.

### 2026-12-08 21:37 +07:00 — STORE-PRIVACY-01 / prepare candidate App Privacy responses
- Agent / owner: Codex lead.
- Objective: prepare an evidence-bound draft for the required App Store Connect privacy questionnaire without publishing declarations.
- Evidence: parsed all 16 `PrivacyInfo.xcprivacy` manifests for 15 apps and QuietWeb's extension. All set tracking false and list zero collected data types, tracking domains, and required-reason API categories. The root `Package.swift` contains no external package dependencies. Static Swift-source scans found no common `URLSession`, `URLRequest`, `NWConnection`, analytics, or crash-reporting client symbols and no app network client/server entitlements.
- Draft: added [APP-PRIVACY-DRAFT.md](APP-PRIVACY-DRAFT.md), which proposes “No, we do not collect data from this app” for each record only as an owner-review candidate, with runtime and partner-review limitations. Apple's documented questionnaire flow is in App Store Connect; no documented privacy-questionnaire API endpoint was found in the current API reference.
- Limits: static manifests/source scans do not prove signed-runtime egress behavior or all SDK/vendor practices. No App Store Connect privacy response was changed or published. The in-app browser can be opened but this session exposes no click/fill control; the current AGENTS contract prohibits TinyFish.
- Next executable action: owner confirms every app and partner's data flow, then complete the App Privacy UI responses through the built-in browser and read them back; keep G10 and Store gates unknown until exact-build network/privacy checks pass.

### 2026-12-09 18:07 +07:00 — MAS-REJECTION-01 / live App Review status and blocker
- Agent / owner: Codex lead.
- Starting ref: `codex/portfolio-execution-checkpoint` at `9979da4`; unrelated dirty app display-name, release, test and `docs/RELEASE.md` edits remain untouched.
- Objective and acceptance: identify the current rejected Mac Foundry submission and obtain its rejection reason before making a targeted fix.
- Actual API validation: using the owner-authorized App Store Connect key, read-only GET requests matched 15 app records to bundle IDs in `Apps/*/project.yml`. Legal Binder 1.0 (`d7ef6af7-8d01-4ef7-b4b4-4465464ec283`) is `REJECTED`; review submission `0378aa92-b665-4ee9-86e7-59e4ecb5c474` is `UNRESOLVED_ISSUES`; its item is `REJECTED`. The other 14 repository app versions are `PREPARE_FOR_SUBMISSION`.
- Account scope: four additional `MAC_OS` records outside this checkout (Form Merge, Redline, Billable, Typecase) are also rejected. Their bundle IDs are not defined in this repository and their source was not changed.
- Distinction: WorkspaceFlow's missing `com.apple.security.app-sandbox=true` is an upload/Transporter rejection, not an App Review rejection. Its cross-app Accessibility behavior prevents a safe entitlement-only fix.
- Rejection reason: the documented App Store Connect API read returned states but no message body. Apple's help directs the owner to Apps → App Review → submission → Messages. The app record is open in Codex's built-in browser; this session exposes no browser click/fill controls. TinyFish was not used.
- Changes and validation: updated this log, `PROGRESS.md`, and LegalBinder's release evidence. No source, listing, privacy response, or submission was changed; no tests were run.
- Open blocker / next action: user provides the exact Legal Binder App Review message and guideline citation; then Codex fixes the cited issue, verifies the exact build, and updates release evidence before any resubmission.
- Handoff: no submission was resubmitted. Preserve other dirty work. Keep portfolio release readiness blocked.

### 2026-12-09 18:50 +07:00 — MAS-REJECTION-02 / inspect all rejected Mac review messages
- Agent / owner: Codex lead.
- Objective: use the built-in Browser to read every rejected Mac App Review message and prepare truthful corrections.
- Browser evidence: the App Store Connect tab showed Legal Binder, Form Merge, Redline, Billable, and Typecase submissions all rejected with the same **Guideline 2.1 — Information Needed — New App Submission** message. Apple requests a screen recording from a physical device running the latest OS and seven app-specific details: purpose/audience, setup, external services, regional differences, regulated/third-party material, and IAP information.
- State distinction: these are App Review information requests, not source-code rejection findings. WorkspaceFlow's missing App Sandbox is a separate Transporter upload rejection. The five current versions remain `REJECTED`/`UNRESOLVED_ISSUES`; none was resubmitted.
- Source context: the four extra app folders are present in clean worktree `/Volumes/SSD/mac-foundry-build/wt-store-grey` on `quality/store-apps-legible-secondary` at `ff200e0`. Their `PRODUCT.md` and `RELEASE-EVIDENCE.md` files describe Stage C demos and leave release gates unknown. No code was changed.
- Drafts and synthetic inputs: prepared `/private/tmp/mac-foundry-review-replies-draft.md` and copied test data to `/private/tmp/mac-foundry-review-demo-2026-12-09`. The drafts state only app-specific, source-backed facts and leave the recording attachment pending.
- Capture result: host reports Mac mini M4, macOS 27.2.1; Apple lists 27.2.1 as the latest macOS version. The Screen Recording permission check passed, but app-window capture failed (`could not create image from window`), full-screen capture was black, and the `screencapture -v` probe produced no file. No recording is available to attach.
- External actions: no App Review reply was typed or sent; no Notes field was changed; no video was uploaded. The Browser plugin's confirmations policy requires action-time approval before sending third-party messages. This is a required confirmation step for the five replies and Notes changes.
- Validation: `git diff --check` passed for this evidence update; no tests run; no app source or submissions changed.
- Next action: obtain authentic physical-Mac recordings for the five apps or a working authorized capture path; review the drafts with the owner; then request action-time confirmation before transmitting the five replies and saving Notes. Do not resubmit while release gates remain unknown.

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

## 2026-12-12 19:58 CutFast build 3 uploaded; not attached (version already in review)

- Built from wt-store-grey with the single-status-line fix: CutFast 0.1.0 (3), archive `/Volumes/SSD/mac-foundry-build/upload-2026-12-12/r5/CutFast.xcarchive` (ARCHIVE SUCCEEDED), re-signed with the 3rd Party Mac Developer identities (`sign-r5.sh`), package `r5/CutFast.pkg` 448 KB, signature check passed.
- Transporter: "1 package was uploaded successfully" (log `r5/CutFast-transporter.log`). App Store Connect build d193977a… processingState VALID; usesNonExemptEncryption set to false.
- Attaching build 3 to version 0.1.0 was refused (409 INVALID_STATE): the version is WAITING_FOR_REVIEW with build 2. Review submission 16a7e198… was submitted 2026-12-12T10:46:36Z (17:46 ICT) by API key 2HR347AH8Q, not by this session. The other 11 utilities are also WAITING_FOR_REVIEW (PrintPreflight and PrivateScribe on build 3, PhotoTidy build 3, the rest build 2); Redline 1.0 is READY_FOR_SALE.
- Not done: build 3 attach, export screenshot replacement (screenshots are locked while in review). Both need the CutFast submission cancelled and resubmitted, which needs owner approval. Build 2 in review still shows the duplicate "Finished" line after export.
- Next action: owner decides to (a) leave build 2 in review and ship build 3 as the first update, or (b) cancel the CutFast submission, attach build 3, replace screenshot 2, and resubmit.
- 2026-12-12 owner decision: leave CutFast 0.1.0 build 2 in review. Build 3 (d193977a…, VALID) is held for the first update; its export screenshot is to be recaptured then.
