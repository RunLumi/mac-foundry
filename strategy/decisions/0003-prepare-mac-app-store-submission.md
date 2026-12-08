# 0003: Prepare the top five apps for Mac App Store submission

Date: 2026-12-08 · Decider: founder · Status: accepted

## Context

[Decision 0002](0002-build-top-five-before-gate.md) built Legal Binder, Redline, Form Merge, Billable and Typecase as Stage C demos and kept store submission behind the production gate (score ≥ 70 and ≥ 3 independent paid commitments). On 2026-12-08 no niche passes the gate; [evidence.json](../evidence.json) shows 0 commitments. Asked what "publish" should mean, the founder chose the Mac App Store.

## Decision

- Prepare all five for the Mac App Store: signed, sandboxed Release archives, an icon, export-compliance and category settings, and a listing draft per app (`Apps/<App>/APP-STORE.md`).
- **Submission stays a founder act.** The founder signs in to App Store Connect, creates the records, sets prices, checks the remaining release gates for each app and presses Submit for Review. Nothing in this repo uploads or submits.
- This overrides 0001 §A and 0002 for store submission only. It does not count as demand evidence, and the "one product in active launch development" limit still applies to further feature work.

## Consequences

- Store listings can go up before buyers validate the offer. Reviews and refunds from a weak product are public and slow to recover from; the founder accepts that risk.
- App Store review may reject apps that read as demos or betas (guideline 2.2) or are thin (4.2). Each listing describes only what the build does.
- The seller name shown on the store is the developer team's legal entity. The only Mac App Store team on this Mac is 7MBXZKYSY4 (CLOUDJET SOLUTIONS PTE. LTD.). The founder confirmed on 2026-12-08 that it is the seller for all five apps.
