# Print Preflight

Status: engineering preview; not released, paid or clinically/legal validated.

Buyer: Print shops and packaging designers.
Price: Specialist Core one-time hypothesis ($49.99–99.99), test rather than assume. Subscription only for maintained, recurring checks (strategy §9).
Packaging: one app, free tier plus in-app Pro unlock; safety and review controls never gated. See [pricing model](../../docs/PRICING-MODEL.md).

## Implemented scope
Batch PDF geometry checks and client review report. Not a PDF/X validator.

## Validation
Interview 10–20 qualified buyers; show the real app with synthetic inputs; ask for a paid pilot. Do not use real sensitive files before security review. Require five independent paid commitments or reframe the wedge. See RELEASE.md for feature gates.

## Changes in mac-improve 20261215-0439 (not user-validated)
Proof menu with shortcuts, Finder drop that adds to the batch, trim presets with an inline profile check, findings grouped by file with status words and VoiceOver sentences, a count line in the review PDF, and a nine-language interface (engine findings and the report stay English). See [ideas](docs/improvements/ideas-20261215-0439.md) and the [run log](../../docs/mac-improve-runs/20261215-0439-PrintPreflight.md).

## Changes in mac-improve 20261218-2238 (not user-validated)
Page-box inspector with measured bleed per edge (the issue-to-geometry interaction), warning stepping and copy, a readable review PDF criteria line with date and a job-named file, and six more languages (15 in all). See [ideas](docs/improvements/ideas-20261218-2238.md) and the [run log](../../docs/mac-improve-runs/20261218-2238-PrintPreflight.md).
