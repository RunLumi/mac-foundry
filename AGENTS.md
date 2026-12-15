# Mac Foundry agent contract

Outcome: independently profitable, trustworthy native professional tools. First prove a buyer's painful job, then ship the narrowest reliable solution.

- Read root DESIGN.md, the app's PRODUCT.md and DESIGN.md, and docs/SECURITY.md before changes. Root DESIGN.md is the studio-wide desktop design contract.
- Each app must have a distinct working metaphor, signature interaction, icon and task-specific layout; reuse native interaction semantics, not a generic dashboard. Follow the root design evidence, accessibility and release gates. Never claim visual or runtime validation without actual evidence.
- Swift 6 strict concurrency, SwiftUI first; AppKit when native behavior demands it. SPM modules with explicit ownership. Never add dependencies, entitlements or services silently.
- Build an app-specific vertical slice before generalizing. Extract shared code only when two products actually need it.
- Keep sensitive inputs, OCR, model prompts, logs and temporary files local. Do not overwrite originals. Never commit customer data, credentials or certificates.
- Every feature has cancellation, bounded memory, errors, accessibility and offline tests appropriate to its risk. Use synthetic fixtures.
- Redaction, preflight and clinical notes are high-consequence workflows: no unsupported compliance claims, destructive silent fixes or unchecked AI output. Require verified export and human approval.
- Each app has independent bundle ID, SKU, versions, permissions and distribution. Always auto-release each app immediately after review passes and all applicable hard release gates have recorded evidence; do not pause for additional release authorization. Keep signing credentials scoped to the release pipeline and never committed. Never release past failed or unknown hard gates.
- Read docs/research/MAC-APP-EXCELLENCE-2026-12-06.md for evidence and docs/EXCELLENCE-ROADMAP.md for priorities. Keep the skill gradient, recoverability, explicit data lifecycle, and independent artifact checks central. Share engines, not generic product experiences.
- Apply docs/RELEASE-GATES.md and record exact-build evidence in each app's RELEASE-EVIDENCE.md. Unknown applicable hard gates block release; a successful CI build alone does not pass them. Do not mark any gate passed without evidence.
- Run swift test and the app build. Report actual results and missing checks; do not call scaffolding production-ready.
- Prefer small PRs with real tests, benchmark evidence and clear rollback. No placeholder features marketed as working.
- For every game, keep upgrading localization toward more than 30 languages for both in-game content and store metadata (title, description, keywords), aiming to support every language each game can reasonably support. Verify localized text renders correctly and never ship unchecked machine translation as final copy.

## Browser use

- For interactive website work, use Codex's built-in browser. Do not use TinyFish.
- Open the target site in the built-in browser and let the user sign in there when needed. Never ask for passwords, session cookies or authentication tokens in chat.
- If built-in browser controls are unavailable, use the site's API when it supports the task and the user authorized the change. Otherwise stop the browser-dependent step and report the exact blocker and required user action; do not switch to another browser automation service.

## Long-horizon lifetime utility completion

For work on the ten lifetime utilities, read [docs/execution/MASTER-PROMPT.md](docs/execution/MASTER-PROMPT.md), [docs/execution/PROGRESS.md](docs/execution/PROGRESS.md), and the latest [docs/execution/SESSION-LOG.md](docs/execution/SESSION-LOG.md) entry before beginning. Reconcile against actual Git/PR/CI state. Follow the checkpoint and ownership protocol: claim scoped work, update ledger and exact-build evidence at meaningful checkpoints and before handoff/context loss, append observed results and failures, and leave a specific next executable action. No false completion, repeated planning in place of implementation, or unverified release claims. The lead integrates at most five concurrent workers and preserves unrelated work. Existing DESIGN.md, SECURITY.md and hard release gates remain authoritative.
