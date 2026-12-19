# Release gates (mandatory)

All are initially **unknown** unless evidence is recorded for the exact build and scope. CI compile/test success is not commercial approval. Each product maintains its evidence file from [template](../templates/App/RELEASE-EVIDENCE.md). Mark pass, fail, unknown, or justified not-applicable; unknown applicable hard gates block commercial release. Do not use an automated check as a substitute for human/domain review.

| ID | Hard gate | Required evidence |
|---|---|---|
| G01 | Source safety | Before/after hashes, no silent overwrite, undo or explicit derivative |
| G02 | Truthful states | Unchecked, partial, failed, reviewed and verified distinguished; stale approval invalidation |
| G03 | Crash recovery | Force quit during long work; recover state or accurately report loss |
| G04 | Cancellation | Prompt acknowledgement; cancellation, partial state and no invalid published output |
| G05 | Keyboard | Core job completed keyboard-only; menu discovery and focus tested |
| G06 | Accessibility | Automated audits plus manual VoiceOver / Full Keyboard Access; no blocking issue |
| G07 | Window resilience | Minimum/default size, light/dark, multiple windows/displays as relevant |
| G08 | File resilience | Missing/changed/locked/malformed/large files, permission, low disk, volume loss |
| G09 | Performance | Hardware/OS/fixture-specific trace; latency and memory budget |
| G10 | Privacy truth | Signed sandbox/entitlement and network/filesystem checks; retention and model boundary. Telemetry: listing and in-app text disclose it; Settings > "Share anonymous usage statistics" is on by default and turning it off stops sending and erases the queue and install ID; `network.client` is used only for telemetry (or a documented product need); observed traffic goes only to the telemetry endpoint and carries no content; `PrivacyInfo.xcprivacy` (tracking false; Product Interaction and Device ID, not linked, Analytics) matches the App Store label; Safari extensions have no network entitlement. See [TELEMETRY.md](TELEMETRY.md) |
| G11 | Export verification | Independent parser/application and domain render/content checks |
| G12 | Upgrade safety | Migration from prior production data; justified N/A for first release only |
| G13 | Supportability | Actionable errors and content-free diagnostics; recovery documentation |
| G14 | Domain assurance | Product risk review, fixture corpus, no unsupported redaction/compliance/print/court/live claims |
| G15 | Distribution | Signed/notarized or MAS release verification on clean Mac, license/privacy review |

Score only after hard gates: 30 correctness/recovery, 20 task effectiveness, 15 expert efficiency, 10 performance, 10 accessibility, 10 hierarchy/domain identity, 5 delight. Existing root 90/100 ambition remains; no dimension below 3/4. Unknown evidence is not a numerical pass.

Research-derived thresholds are internal hypotheses, not Apple standards. See [root design](../DESIGN.md) and [research](research/MAC-APP-EXCELLENCE-2026-12-06.md).

## Commercial discovery gate (2026-12-10)

The additional [discovery standard](../strategy/OFFLINE-DISCOVERY.md) is mandatory before commercial release: `python3 scripts/discovery.py --release <App>`. Reviewed intent and competition evidence, offline test and exceptions, claim trace, applicable metadata/localization, public product page and decision thresholds must be recorded. Real QA CLI checks also report discovery blockers; this does not change the seven quality dimensions or paid production gate. No authorization from a structural pass.

## Operational QA

[QA-RUBRIC.md](QA-RUBRIC.md) extends these mandatory gates with Q01–Q08, three required app-specific cases, a machine-readable exact-candidate checklist, severity rules and explicit review. The seven weights and dimension floor are unchanged. The lifetime utility track targets 95/100; other products retain the 90/100 ambition. An unknown applicable gate, unresolved critical/high defect or missing independent review blocks release regardless of score. Run the structured validator and preserve the original evidence; a schema pass cannot authenticate the claims.
