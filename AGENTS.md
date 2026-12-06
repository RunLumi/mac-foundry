# Mac Foundry agent contract

Outcome: independently profitable, trustworthy native professional tools. First prove a buyer's painful job, then ship the narrowest reliable solution.

- Read the app's PRODUCT.md, DESIGN.md and docs/SECURITY.md before changes.
- Swift 6 strict concurrency, SwiftUI first; AppKit when native behavior demands it. SPM modules with explicit ownership. Never add dependencies, entitlements or services silently.
- Build an app-specific vertical slice before generalizing. Extract shared code only when two products actually need it.
- Keep sensitive inputs, OCR, model prompts, logs and temporary files local. Do not overwrite originals. Never commit customer data, credentials or certificates.
- Every feature has cancellation, bounded memory, errors, accessibility and offline tests appropriate to its risk. Use synthetic fixtures.
- Redaction, preflight and clinical notes are high-consequence workflows: no unsupported compliance claims, destructive silent fixes or unchecked AI output. Require verified export and human approval.
- Each app has independent bundle ID, SKU, versions, permissions and distribution. Do not release, sign with production credentials or submit to stores without authorization.
- Run swift test and the app build. Report actual results and missing checks; do not call scaffolding production-ready.
- Prefer small PRs with real tests, benchmark evidence and clear rollback. No placeholder features marketed as working.
