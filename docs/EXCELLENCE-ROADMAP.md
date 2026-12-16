# Excellence execution roadmap

Source: [December 6 research playbook](research/MAC-APP-EXCELLENCE-2026-12-06.md). Design authority: [DESIGN.md](../DESIGN.md). Security: [SECURITY.md](SECURITY.md). Release gates: [RELEASE-GATES.md](RELEASE-GATES.md).

## Offline-first priorities

The [strategy](../strategy/STRATEGY.md) and [discovery plan](../strategy/OFFLINE-DISCOVERY.md) govern this roadmap. Keep at most one product active. Treat the examples below as candidates. Before production, require a score of at least 70 and three independent paid commitments. Keep unvalidated work within the approved demo scope.

1. Validate a recurring professional task with a buyer who cannot upload files or cannot rely on connectivity. Compare time, errors and repeat use with their current tool.
2. Prove the complete local workflow on a signed Mac build. For example, Stage Cue must run a saved show through the final cue without network access. For a file tool, independently open and check the output and verify unchanged originals.
3. Record the result in the app's RELEASE-EVIDENCE.md. Narrow or stop if local execution does not improve the buyer's outcome. Keep optional services outside the one-time Core purchase.

## Offline release checks

- [ ] Use a signed, sandboxed build with a fresh user profile. Disconnect networking, relaunch after setup and exercise the primary task with local inputs. Revoke file access and verify safe reselection.
- [ ] Interrupt a save or processing job. Verify a recoverable project, unchanged source files and independently readable output where applicable. Test missing models or cloud-only files without automatic uploads.
- [ ] Reconnect with optional services disabled. Inspect outbound requests during launch, use and recovery. Check for delayed uploads and unexpected endpoints. Record build, OS, hardware, setup, fixture, expected and observed results, network evidence and blockers in RELEASE-EVIDENCE.md. Retest failures before release.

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
