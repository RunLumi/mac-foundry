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
