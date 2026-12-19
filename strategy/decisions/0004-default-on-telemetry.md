# 0004: First-party usage telemetry in every app, on by default

Date: 2026-12-19 · Decider: founder · Status: accepted

## Context

AGENTS.md prohibited telemetry ("No new spend, outreach, payments, telemetry, store submission or public deployment") until the founder decided otherwise. A first-party telemetry service exists (`telemetry.runlumi.app`, ingest `POST /v1/ingest`, protocol in the telemetry repository's `docs/FACTORY.md` and `sdk/NATIVE.md`), and this repository has a tested client, `TelemetryKit`. Without usage data the portfolio cannot tell which apps are opened, kept or abandoned.

On 2026-12-19 the founder asked: "setup telemetry for game-foundry, app-foundry, windows-foundry, mac-foundry, update the agents.md to mandatory auto setup telemetry for new app so that we can have analytics". Offered the choice, the founder picked:

- telemetry **on by default**, with an opt-out switch in each app's Settings;
- wired into **all existing apps and every new one**;
- changes land as pull requests, merged when CI is green, with the CI secrets set.

## Decision

- Every Mac Foundry app links `TelemetryKit`, starts it at launch and shows "Share anonymous usage statistics" in Settings, on by default. `scripts/foundry.py new` wires it into every new app; there is no flag to skip it.
- Only lifecycle events (first open, session start and end, active day) and events and enumerated values each app declares in its allowlist are sent. Never content, file names, text, hardware or advertising ids. First-party service only; no third-party analytics SDKs.
- Every sandboxed app gets `com.apple.security.network.client` for this. QuietWeb's Safari content-blocker extensions do not; they keep no network access.
- Privacy manifests, App Store privacy answers ("Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID)"; not used to track), listings and in-app text say so.
- Release builds get the endpoint, ingestion key and key id from GitHub Actions secrets `TELEMETRY_ENDPOINT`, `TELEMETRY_KEY`, `TELEMETRY_KID` (or the same variables locally) through `scripts/telemetry_config.py`. A build without them sends and stores nothing.
- This replaces the telemetry clause of the AGENTS.md prohibition. The other prohibitions (spend, outreach, payments, store submission, public deployment) are unchanged.

## Alternatives considered

- **Opt-in** (the earlier preview): far less data, since few users open Settings. Rejected by the founder.
- **A third-party analytics SDK**: faster, but sends data to another company and needs tracking disclosures. Rejected; the service is first-party.

## Consequences

- Apps that answered "Data Not Collected" in App Store Connect must change that answer, and the linked privacy policy, before a build with configured telemetry is submitted. The answers published for builds already in review are not changed by this repository.
- "No network" and "nothing leaves your Mac" claims become false and were rewritten to "your files never leave your Mac" where that is what they meant. Historical logs and release evidence keep what was true when they were written, with a dated note.
- App Review sees a network entitlement on apps that previously had none. The G10 release gate now checks the telemetry disclosure, the switch and the label.
- The service has hard caps (100 newly discovered app and environment pairs a day, 1000 in total, 20,000 events per app, environment and day). This portfolio uses one app id per app and `production` only for release builds: 23 production pairs, plus up to 23 `development` pairs from configured Debug builds.
- The ingestion key ships inside every app and can be extracted, so events cannot be proven genuine. Numbers are directional, not audited.

## Review

Review after the first month of production data, or sooner if App Review objects, the service nears its caps, or users ask for it to be off by default.
