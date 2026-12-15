# Stage Cue

Status: engineering preview; not released, paid or clinically/legal validated.

Buyer: Live event AV operators.
Price: proposed for parking outside the initial wedge (decision 0001 §B, pending founder confirmation); any future price follows strategy §7.
Packaging: one app, free tier plus in-app Pro unlock; safety and review controls never gated. See [pricing model](../../docs/PRICING-MODEL.md).

## Implemented scope
CSV run of show, operator controls, selected-cue reordering and a monotonic countdown in a separate confidence-monitor window. External-display output remains a preview capability and is not verified.

## Validation
Interview 10–20 qualified buyers; show the real app with synthetic inputs; ask for a paid pilot. Do not use real sensitive files before security review. Require five independent paid commitments or reframe the wedge. See RELEASE.md for feature gates.

Implementation update (mac-improve 20261216-0150): added the Show menu with transport/blackout/monitor/CSV shortcuts, localized host chrome/editor/monitor/accessibility copy in nine languages, and VoiceOver cue-row/timer sentences. Timer, reorder and CSV rules are unchanged; actual external-display output, live-event hardware validation, signed runtime and local-language review remain unverified.
