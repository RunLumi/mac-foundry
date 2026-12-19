# Excellence execution roadmap

Source: [December 6 research playbook](research/MAC-APP-EXCELLENCE-2026-12-06.md). Design authority: [DESIGN.md](../DESIGN.md). Security: [SECURITY.md](SECURITY.md). Release gates: [RELEASE-GATES.md](RELEASE-GATES.md).

## Long-tail portfolio plan

Target **500 distinct maintained experiences across four Foundries** over a provisional 24–36 months. Track experiences, supported binaries and store listings separately. Count each standalone experience or substantive suite activity once. Exclude suite shells, ports, localizations, reskins and prototypes. Keep stable IDs and a parent listing for every activity.

| Portfolio | Planning allocation |
| --- | ---: |
| Game Foundry | 250 (100 card and board, 100 word and logic, 50 other accessible games for older adults) |
| App Foundry | 150 (100 everyday utilities, 50 professional and field tools) |
| Mac Foundry | 50 |
| Windows Foundry | 50 |

Revisit the mix at **100, 250 and 500** maintained experiences. Start with 60% of effort on distinct search opportunities, 25% on proven winners and 15% on premium professional experiments. Treat these as adjustable budgets. Protect maintenance time first and retain existing product gates.

### Next release cycle

- [ ] Week 1. Inventory each listing, audience, closest sibling, distinct interaction, release owner and annual upkeep. Classify as standalone, suite candidate, existing feature or hold. Review the highest-overlap group first.
- [ ] Week 2. Prototype a shared document workspace for related PDF actions. Evaluate whether FormMerge and LegalBinder serve sufficiently different buyers to stay independent. Preserve live listings while evaluating the alternative.
- [ ] Before every release. Attach the [design, artwork and review evidence](../AGENTS.md#product-specific-design-and-store-art) to the release record. Require a product-specific design brief, comparison captures, localized asset review and a working native review flow or documented channel exception. Mark gaps pending and block release until resolved.
- [ ] Monthly. Track hours per binary, store submissions and rejections, repeat use, organic acquisition, ratings and revenue after support costs. Compare both activity-level engagement and listing-level reach. Do not count the same person twice when reporting unique MAU. If deduplication is unavailable, report summed title MAU explicitly.

### First ASO experiments

These are proposals for review. Confirm current listings before editing. Localize for actual search language in each market.

| Product | Candidate or baseline | Test |
| --- | --- | --- |
| FormMerge | “FormMerge: PDF Mail Merge” | Show CSV to filled PDF in the first screenshot. Test “Fill PDFs offline on Mac” in the subtitle. |
| VoiceLocal | “Offline Voice Transcriber” | Compare with a task-led title only after local model setup and transcript export are verified. |

### First 90 days and checkpoint decisions

1. **Days 1–30.** Inventory live listings with first availability date, territory, channel, title history and primary intent. Separate launch days 1–7 and 8–14 from days 15–30. Include zero-download days. Keep incomplete windows pending.
2. **Days 31–60.** Compare two full weeks before and after one approved metadata change in one locale, using an unchanged comparable listing to check seasonal effects. Record search impressions, first-time organic downloads, conversion and completion of the core task. Separate paid, browse and referral traffic where available. Treat aggregate lifts as directional evidence. They cannot identify the exact query.
3. **Days 61–90.** Compare mature D7 and D30 return, lifetime revenue estimates per download, actual net proceeds, support hours and contribution after maintenance. Mark unavailable metrics unknown. Retain title changes only when acquisition improves without material loss of activation or retention. Revert harmful changes and extend inconclusive trials.

At each checkpoint report mean and median daily organic first downloads per title in days 15–30 (16 days), by release cohort, store and category. Below 0.3 on average, pause that category and diagnose visibility. From 0.3 to under 1, improve listings. From 1 to under 3, continue limited trials. At 3 or more across two mature cohorts, consider expansion if the median also improves and expected contribution covers upkeep. At 5 or more, prioritize proven titles. Check for displaced installs in sibling products. Judge low-volume professional tools by paid demand and contribution as well. At 500, review what to maintain, combine or retire.

## Offline-first priorities

The [strategy](../strategy/STRATEGY.md) and [discovery plan](../strategy/OFFLINE-DISCOVERY.md) govern this roadmap. Keep at most one product active. Treat the examples below as candidates. Before production, require a score of at least 70 and three independent paid commitments. Keep unvalidated work within the approved demo scope.

1. Validate a recurring professional task with a buyer who cannot upload files or cannot rely on connectivity. Compare time, errors and repeat use with their current tool.
2. Prove the complete local workflow on a signed Mac build. For example, Stage Cue must run a saved show through the final cue without network access. For a file tool, independently open and check the output and verify unchanged originals.
3. Record the result in the app's RELEASE-EVIDENCE.md. Narrow or stop if local execution does not improve the buyer's outcome. Keep optional services outside the one-time Core purchase.

## Offline release checks

- [ ] Use a signed, sandboxed build with a fresh user profile. Disconnect networking, relaunch after setup and exercise the primary task with local inputs. Revoke file access and verify safe reselection.
- [ ] Interrupt a save or processing job. Verify a recoverable project, unchanged source files and independently readable output where applicable. Test missing models or cloud-only files without automatic uploads.
- [ ] Reconnect with optional services disabled. Inspect outbound requests during launch, use and recovery. Check for delayed uploads and unexpected endpoints. Usage telemetry to the first-party telemetry endpoint is expected; verify it carries only the documented fields ([TELEMETRY.md](TELEMETRY.md)) and stops when the Settings switch is off. Record build, OS, hardware, setup, fixture, expected and observed results, network evidence and blockers in RELEASE-EVIDENCE.md. Retest failures before release.

## Scope and priority

Do not expand four interfaces simultaneously for feature count. First deliver one narrow, repeatable, independently checked outcome each. Keep public claims scoped to evidence. Stage Cue is the earliest low-domain-liability pilot candidate; Legal Binder assembly next. Print and Scribe need domain validation. This order is a hypothesis, not customer evidence.

| Product | First dependable workflow | Later only after evidence |
|---|---|---|
| Print Preflight | Effective geometry vs explicit job profile, stale-state invalidation, review export and source checks | Artwork bleed, fonts, DPI, separations, ink coverage, PDF/X; safe fixes |
| Legal Binder | Review order/numbering, unchanged inputs, unredacted binder with page and outline checks | OCR, evidence navigator, separately verified redaction |
| Private Scribe | Consent, local recording/import, explicit transcript review, editable draft, safe export and recoverable audio | Segmented/resumable long-session engines, evidence links, validated domain templates |
| Stage Cue | Run-of-show edit, monotonic countdown, safe transport, next cue, separate confidence window | External-display routing and failure handling, licensed NDI/OBS integration |

## 7/30/90-day gates

7 days: with outreach approval, recruit ~5 operators for the selected candidate, focus on one initial pilot; compare incumbent time/errors on the same synthetic or authorized task. Target 4/5 unassisted completion, zero critical misunderstanding. Offer a real paid founding purchase only within safe early-access scope. Record counts; no invented traction. Stop or narrow if no repeat need or paid intent crosses into actual commitment.

30 days: one dependable vertical slice for the gated product, synthetic adversarial fixture corpus, independent exports, crash/cancellation and file/permission recovery, keyboard/a11y, runtime measurements on actual Macs. Do not claim latest SDK or OS coverage from a deployment target.

90 days: choose the product with strongest paid repeated use and demonstrated economic value. Measure trial completion, second real job, paid conversion, 30-day retained payers, refunds, support burden and actual renewal. Delay platform abstractions until proven reuse.

## Pricing experiment

Use one-time Core under strategy §7. Consider a subscription only for genuinely recurring service after the §9 gate. Explain ownership after expiry and what updates include. Do not gate access to user-owned existing artifacts. Do not deploy payment or collect money without authorized launch setup. Packaging (free tier plus in-app Pro unlock, one binary per product) is fixed in [PRICING-MODEL.md](PRICING-MODEL.md).

## Evidence record

For every change link commit, fixture, OS/hardware, build result, expected/observed behavior, limitations, and next test. Never count a documentation change or green compile as proof of customer love or release readiness.
