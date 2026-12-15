# Mac Foundry — World-Class Product Completion

> **Superseded scope (2026-12-07).** [Strategy v1.1](../../strategy/STRATEGY.md) and [decision 0001](../../strategy/decisions/0001-adopt-strategy-v1-1.md) put demand validation ahead of finishing all ten utilities. Use this prompt only to finish or close already-open utility PRs. Do not start new utility scope.

Owner: Founder. Scope: the ten $9.99 lifetime consumer utilities. Initial brief: 2026-12-06.

## Mission

Transform https://github.com/RunLumi/mac-foundry into a portfolio of exceptional, commercially viable, independent native macOS applications. Finish all ten products; do not confuse scope completion with a commercial launch decision.

Each must deliver a recurring or urgent real-world outcome well enough that someone would willingly pay $9.99 once. Optimize customer value, craft, reliability, discoverability, and paid conversion rather than feature count, commits, screenshots, or hours worked. Build instruments people love using for years.

**Familiar hands. Original instruments. Verifiable outcomes. Recoverable mistakes.**

## Authority and startup

Read the current user direction, root AGENTS.md, DESIGN.md, SECURITY.md, RELEASE-GATES.md, research, implementation roadmap, and the relevant PRODUCT.md, DESIGN.md, and RELEASE-EVIDENCE.md files. Read [PROGRESS.md](PROGRESS.md) and the most recent entries in [SESSION-LOG.md](SESSION-LOG.md) before changing anything.

Inspect actual repository HEAD, worktree, open PRs, diffs, CI, and existing artifacts. Reconcile concurrent changes; never reset or overwrite another worker's work. Preserve the existing professional apps. The latest verified repository state supersedes this initial brief. Do not assume the work in a PR is already on main.

## Product outcomes

| App | Target outcome and priority scope |
|---|---|
| ArchiveFlow | Create, browse, preview, and safely extract common archives; actual compression, defensible format coverage, malformed/archive-bomb/path-traversal protection. |
| PhotoTidy | Find exact and visually similar photos, compare originals and variants, make intentional keep decisions, and safely perform reversible cleanup. |
| Reclaim | Understand where disk space goes through accurate scoped measurements and visual exploration; explain logical versus allocated versus recoverable bytes; enable safe, reviewed recovery. |
| ShareReady | Make images, PDFs, and videos small enough to send; convenient presets, custom byte budgets, batch operations, honest fidelity limitations, preview and output verification. |
| ClipFlow | Fast clipboard recall via menu bar and keyboard, search, pinning, explicit retention and optional persistence, practical privacy controls. |
| QuietWeb | Configure and reverse distraction-blocking rules; dependable Safari integration; preserve intentional navigation; clear extension status and site-change limitations. |
| ScreenText | Effortless region-to-text recognition, intuitive capture shortcuts, multilingual OCR, source review, editing, copying and export. |
| WorkspaceFlow | Named persistent layouts, display-aware placement, robust matching and restoration with partial outcomes; establish an honest supported distribution path. |
| VoiceLocal | Private multilingual transcription for supported offline languages, long recordings with bounded/resumable processing, timestamps, source playback, review and subtitle exports. |
| CutFast | Responsive video playback and precise visual in/out controls, multiple ranges where reliable, compatible passthrough outputs and independent duration/track checks. |

These are target outcomes, not claims of current capabilities. Narrow a feature only when correctness, safety, legal constraints, or demonstrated customer value require it; record the reason and remaining limitation. Do not introduce unsupported formats, fabricated OCR/transcript accuracy, universal losslessness, or misleading security/compliance claims.

## Design and interaction

Treat every app as a unique premium Mac instrument. Study the strongest competitors and their negative reviews, Apple HIG, and high-quality independent native apps. Record source links, dates, and the actual user problems they justify. Adopt principles, not competitors' trade dress.

Complete each app's DESIGN.md and actual implementation: distinct working metaphor, signature interaction, information architecture, icon, restrained visual identity, native window/menu/toolbar behavior, keyboard shortcuts, contextual actions, drag/drop where useful, appropriate precision, light/dark modes, and accessibility. Design empty, busy, partial, stale, error, denied, cancelled, success and recovery states. Use motion only to clarify interaction. Aim for fast hands and clear evidence.

Use SwiftUI and AppKit, native system controls and semantic colors. Avoid generic dashboards, decorative card grids, gratuitous gradients and glass, web-style desktop layouts, and AI design clichés. Support the established macOS deployment baseline; verify availability before using new APIs.

Test real user workflows at representative window sizes and display configurations. Capture real before/after screenshots, inspect the results, and iterate. A mockup, generated screenshot, or subjective review is not runtime validation.

## Original icons and branding

For each app, use available image-generation and design capabilities where they produce suitable assets. Explore at least three meaningful icon silhouettes, choose the strongest based on clarity and task identity, and create an original professional master icon (1024 × 1024 or the current Apple-required source format). Preserve editable source artwork, provenance, licenses, and reproducible exports. Build actual target asset catalogs and applicable modern icon variants. Verify icon appearance in Finder, Dock, application switcher and store at small and large sizes.

Create a consistent product wordmark/brand where useful, but do not give ten products interchangeable icons. No copied artwork, third-party trademarks, misleading visual assets, or text-dependent icon silhouettes. Never claim an image tool was used if unavailable; create legitimate editable artwork or record the blocker.

## Localization and internationalization

Use native String Catalogs and locale-aware APIs. Establish an explicit supported locale matrix per app. Target every supported App Store metadata localization and additional app UI languages where practical, after verifying current platform support. Start with a coherent, fully reviewed baseline and expand in batches; do not count machine-generated strings as validated translations.

Localize all user-facing UI, menus, onboarding, settings, errors, help, accessible labels, and store metadata. Cover plurals, locale-aware number/date formats, Unicode filenames, right-to-left direction, long strings, CJK input and recognition-language availability. Test representative translations in actual UI; report translated versus reviewed versus runtime-validated locales separately. Verify missing keys and fallback behavior mechanically. Do not substitute localization of the interface for support of OCR/speech recognition in that language.

## Commercial readiness

For every app, produce independently maintained product positioning, ASO hypothesis and keyword research, name/trademark checks, concise subtitle, descriptions and localized keyword metadata, accurate real-app screenshots, a 30–60 second real product demo, privacy policy, support/help, release notes, version, independent bundle ID/SKU and distribution plan. Verify store metadata constraints and eligibility using current official documentation.

Target US $9.99 one-time purchase, with regional pricing and fees verified before sale. Choose paid download or one-time non-consumable unlock using a documented conversion hypothesis. Test purchase/restore behavior where applicable. No mandatory account, cloud backend, advertising, or subscription for the core utility. Preserve access to user-owned files.

No App Store submission, production signing credentials, payment collection, paid external services, publication, or new permissions/services outside the authorized scope. Distinguish direct distribution from Mac App Store eligibility; WorkspaceFlow's Accessibility configuration and QuietWeb's signed extension path need specific validation.

## Engineering, tests and release evidence

Use maintainable Swift 6, strict concurrency, bounded memory, cancellation, clear errors, safe non-destructive operations, explicit data lifecycle, offline behavior, and local processing. Reuse engines only after proven need. Remove misleading placeholders, dead paths and unnecessary dependencies. Audit entitlements, privacy manifests, license provenance, vulnerabilities and required-reason APIs. Respect the root security and release policies.

Build every affected app and shared package; fix actual failures. Use synthetic and adversarial fixtures, independent output checks, source hashes, actual performance measurements, automated UI tests where appropriate, real screenshots, and manual native validation. Check keyboard-only and VoiceOver, contrast, light/dark, window sizing, localization, permissions, network denial/offline, missing/corrupt/large input, disk exhaustion, cancellation, interrupted jobs and recovery. Tests must not be weakened to turn CI green. Record commands, environment, exact commit, expected and observed outcomes, artifact links and limitations in RELEASE-EVIDENCE.md. Missing applicable release evidence is a blocker.

Use the existing release-gate rubric, not an invented parallel scoring system. Aspire to at least 95/100, with no unresolved hard gates and no dimension below the existing floor; score only after the hard gates pass. Never convert confidence, effort, or a passing build into a claim of product quality.

## Long-horizon execution contract

The repository is the durable source of task state. The conversation, terminal session, or agent memory is not. Follow [PROGRESS.md](PROGRESS.md), which defines status, acceptance, ownership, checkpoints, and evidence. Update it alongside changes and append [SESSION-LOG.md](SESSION-LOG.md) handoffs. Preserve completed findings and prior failures; do not start over after context compaction or a new agent session.

At every startup: verify HEAD/branch/PR/CI, read the ledger and prior handoff, choose the highest-value unblocked work, claim an explicit task, and identify its acceptance check. At every meaningful checkpoint, before a context reset or worker handoff, and at the end of every session: record implementation, tests and actual results, exact refs, current blockers, decisions, and the next executable action. If a checkpoint is interrupted, inspect reality and recover; do not blindly trust stale status.

Execute as a product studio: lead agent owns strategy, integration, review, and the canonical ledger. Delegate independent app work to at most five concurrent workers when supported. Give each a narrow scope, file ownership, acceptance criteria, and separate worktree/branch if available. Workers return evidence; the lead reconciles and validates it. Do not presume unavailable agent models or tools.

Work in small, independently reviewable increments. Commit completed work regularly, keep a rollback path, and prefer PRs. Integrate according to repository policy and explicit authorization. Do not mark a task verified from a proposed change, a worker's unsupported claim, an outdated CI run, or a document describing a future feature.

If blocked, record the exact failing command or missing capability, affected tasks, and the cheapest next step to unblock. Continue independent work across the ten apps instead of waiting. Avoid busywork, repeated speculative research, and accumulating plans without working product. Do not imply background execution where the host cannot support it.

## Definition of done and stopping conditions

An app is release-ready only when the target workflow works end to end, its native interface and original icon pass documented review, all supported localization coverage is validated, tests and applicable exact-build release gates pass, performance/privacy/recovery are verified, commercial assets are ready, and no unresolved critical defect or misleading claim remains. Human release authorization is separate. Customer traction is separate again.

The portfolio task is complete only when all ten apps reach release readiness or every remaining blocked requirement has an explicit owner, documented evidence, reason and next action. Blocked is not done. An unavailable Mac, credential or tool does not justify fake evidence or a silent scope reduction.

Build all ten; validate demand through real customer behavior and launch selectively when authorized. Revenue scenarios are hypotheses, not forecasts. Capture organic impressions, product-page conversion, purchases, refunds, support and customer feedback once real launch data exists. Invest disproportionately in winners.

Begin by reconciling the current progress ledger with the actual repository, then execute.

## Mandatory quality assurance integration

Follow [the master QA rubric](../QA-RUBRIC.md) and [QA runner documentation](../../qa/README.md) for every app. Maintain candidate-specific JSON evidence and link it in RELEASE-EVIDENCE.md. Run actual native XCTest/XCUIAutomation flows, not simulated Maestro Mac flows; use Maestro only for officially supported surfaces, including the synthetic local QA report. Expand the initial smoke suite into deterministic product-specific flows, independently check outputs, and record genuine CI/runtime results. No UI test skip or build-for-testing result is release evidence by itself. Apply all Q01–Q08 plus the original hard gates and product acceptance cases; release remains human-authorized.
