# Pricing and packaging model

Decision 2026-12-08. Applies to every commercial app in this repo; Reference is internal and excluded. Prices come from [STRATEGY.md §7](../strategy/STRATEGY.md#7-pricing-architecture) and stay hypotheses; this file fixes the packaging, not the price. It implements the strategy's "free download with a permanent paid unlock" option and keeps its customer entitlement contract. See also [PRODUCTS.md](PRODUCTS.md), [EXCELLENCE-ROADMAP.md](EXCELLENCE-ROADMAP.md#pricing-experiment) and [LIFETIME-UTILITY-PORTFOLIO.md](LIFETIME-UTILITY-PORTFOLIO.md); the lifetime utilities are parked by [decision 0001](../strategy/decisions/0001-adopt-strategy-v1-1.md).

## Decision

One binary per product: a free download with a permanent Pro (Core) unlock inside the same app. Do not ship separate Free and Pro apps. Pro is a one-time purchase by default; an optional Plus subscription is only for a proven recurring service and never removes purchased Core features.

Why not two apps:
- Sandboxed apps cannot share containers, so a Free-to-Pro move strands the user's settings and work behind an export/import step.
- Every extra binary needs its own bundle ID, signing, review, RELEASE-EVIDENCE.md and release gates, roughly doubling release cost.
- Ratings and search rank split across two listings, and near-duplicate apps risk App Store review rejection.
- Downloads measure curiosity. Demand is proved by payment: limit reached, trial started, paid conversion, retention.

Exception: a separate free app is allowed only when it does a genuinely different, smaller job and feeds a paid product (for example a one-shot OCR tool that leads to ScreenText). It is then its own product with its own PRODUCT.md and release gates.

## Free tier rules

1. The free tier completes the real job end to end, with a volume or scope limit (count per month, file size, single item instead of batch, or a time-limited full trial). A free user must get a correct, usable result.
2. Charge for what grows with serious or professional use: batch, automation and Shortcuts, larger limits, saved presets, team or multi-project workflows. Build these only after users ask for them; do not pre-build premium features to fill a Pro tier.
3. Never gate safety. Verification, human approval, preflight findings, consent controls, privacy protections, cancellation and error reporting are identical in free and Pro. High-consequence apps (Legal Binder, Print Preflight, Private Scribe) must not produce a weaker or less checked output on the free tier.
4. Never lock user-owned artifacts. Files, exports and data the user created stay readable and exportable after a trial ends, a Plus subscription lapses or a limit is reached (strategy §7 entitlement contract).
5. No watermarks or degraded output as the free limit for professional deliverables; limit volume instead.
6. State the limit before the user starts work, not after they finish it.

## Unlock mechanism by distribution

| Distribution | Unlock | Notes |
|---|---|---|
| Mac App Store, small utilities | StoreKit non-consumable Core unlock (strategy: $9.99–14.99) | Restore Purchases required; Family Sharing decision per app |
| Mac App Store, professional and specialist apps | StoreKit non-consumable Core unlock (strategy: $29.99 default, specialist $49.99–99.99); optional auto-renewable Plus only for a recurring service | Cancelling Plus never removes Core |
| Developer ID (WorkspaceFlow) | Trial, then a permanent license key from a merchant-of-record provider, verified locally | Provider choice is a new service: requires explicit approval before adding |

Entitlement checks run locally and fail open to the free tier, never to a broken app. No account is required for the free tier. Adding StoreKit, in-app purchase capability, a license provider or any network call is a change to entitlements/services and needs explicit authorization per [AGENTS.md](../AGENTS.md); none is configured today.

## Measure

Per app, record in its RELEASE-EVIDENCE.md or launch notes (gates in [RELEASE-GATES.md](RELEASE-GATES.md)), with real counts only:
- activation (first completed job), second real job
- free-limit reached, paywall viewed, trial started
- paid conversion, refunds, 30-day retained payers, renewal
- support requests that mention the limit or the price

Raise, lower or move a limit based on these numbers, not on download counts.

## Per-app free/Pro split (hypotheses to test)

| App | Free | Pro |
|---|---|---|
| [ArchiveFlow](../Apps/ArchiveFlow/PRODUCT.md) | ZIP up to a small file count | full 500-file cap, later compression/extraction |
| [ClipFlow](../Apps/ClipFlow/PRODUCT.md) | short session history | full 100-entry history, later opt-in persistence |
| [CutFast](../Apps/CutFast/PRODUCT.md) | limited exports per month | unlimited exports |
| [PhotoTidy](../Apps/PhotoTidy/PRODUCT.md) | scan one folder up to a file cap | unlimited scan size |
| [QuietWeb](../Apps/QuietWeb/PRODUCT.md) | core homepage/Shorts rules | additional rule sets |
| [Reclaim](../Apps/Reclaim/PRODUCT.md) | ranked list with a result cap | full results |
| [ScreenText](../Apps/ScreenText/PRODUCT.md) | limited images per day | unlimited, later batch |
| [ShareReady](../Apps/ShareReady/PRODUCT.md) | single image | batch and saved size presets |
| [VoiceLocal](../Apps/VoiceLocal/PRODUCT.md) | short clips | full 180-second limit, later long-file chunking |
| [WorkspaceFlow](../Apps/WorkspaceFlow/PRODUCT.md) | one snapshot | multiple snapshots, later saved layouts |
| [Legal Binder](../Apps/LegalBinder/PRODUCT.md) | full binder with page or exhibit cap, all review flags | unlimited binders, batch, saved templates |
| [Print Preflight](../Apps/PrintPreflight/PRODUCT.md) | all checks on single PDFs | batch runs and saved client report templates |
| [Private Scribe](../Apps/PrivateScribe/PRODUCT.md) | all safety and consent controls, limited sessions per month | unlimited sessions |
| [Stage Cue](../Apps/StageCue/PRODUCT.md) | single show, full confidence monitor | multiple shows, saved templates |

Revise each row from user evidence before implementation. Never market a Pro feature that is not implemented and tested.
