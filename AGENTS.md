# Mac Foundry agent contract

Outcome: independently profitable, trustworthy native professional tools. First prove a buyer's painful job, then ship the narrowest reliable solution.

- Read root DESIGN.md, the app's PRODUCT.md and DESIGN.md, and docs/SECURITY.md before changes. Root DESIGN.md is the studio-wide desktop design contract.
- Each app must have a distinct working metaphor, signature interaction, icon and task-specific layout; reuse native interaction semantics, not a generic dashboard. Follow the root design evidence, accessibility and release gates. Never claim visual or runtime validation without actual evidence.
- Swift 6 strict concurrency, SwiftUI first; AppKit when native behavior demands it. SPM modules with explicit ownership. Never add dependencies, entitlements or services silently.
- Build an app-specific vertical slice before generalizing. Extract shared code only when two products actually need it.
- Keep sensitive inputs, OCR, model prompts, logs and temporary files local. Do not overwrite originals. Never commit customer data, credentials or certificates.
- Every feature has cancellation, bounded memory, errors, accessibility and offline tests appropriate to its risk. Use synthetic fixtures.
- Redaction, preflight and clinical notes are high-consequence workflows: no unsupported compliance claims, destructive silent fixes or unchecked AI output. Require verified export and human approval.
- Each app has independent bundle ID, SKU, versions, permissions and distribution. Do not release, sign with production credentials or submit to stores without authorization.
- Read docs/research/MAC-APP-EXCELLENCE-2026-12-06.md for evidence and docs/EXCELLENCE-ROADMAP.md for priorities. Keep the skill gradient, recoverability, explicit data lifecycle, and independent artifact checks central. Share engines, not generic product experiences.
- Apply docs/RELEASE-GATES.md and record exact-build evidence in each app's RELEASE-EVIDENCE.md. Unknown applicable hard gates block release; a successful CI build alone does not pass them. Do not mark any gate passed without evidence.
- Run swift test and the app build. Report actual results and missing checks; do not call scaffolding production-ready.
- Prefer small PRs with real tests, benchmark evidence and clear rollback. No placeholder features marketed as working.
