# Usage telemetry (TelemetryKit)

Every Mac Foundry app sends anonymous usage statistics to our own server, on by default, with a switch in Settings to turn it off. Founder decision: [0004](../strategy/decisions/0005-default-on-telemetry.md), 2026-12-19. The agent rule is in [AGENTS.md](../AGENTS.md#telemetry-how-to-set-it-up-the-right-way).

The backend is the first-party "factory" telemetry service at `https://telemetry.runlumi.app` (telemetry repository: `docs/FACTORY.md`, `sdk/NATIVE.md`). Its own docs call the native clients preview-grade.

## The rule

- **On by default.** A build that carries an endpoint and ingestion key starts telemetry on first launch with no prompt.
- **Off switch.** Every app's Settings (⌘,) has **Share anonymous usage statistics**, on by default. Billable shows it as a **Privacy** tab in its existing Settings window. Turning it off is saved, stops sending, cancels a request in flight and erases the unsent queue and the install id. Turning it back on starts a new install.
- **No configuration, no telemetry.** A build without endpoint and key stores and sends nothing, and the switch shows "This build does not send usage statistics."
- **Not during tests.** A process XCTest is injected into (unit tests hosted by the app) gets an inert controller. UI tests launch the app separately; CI has no configuration, so they send nothing. A developer with a local configuration sends `development` events from Debug runs.
- **Coarse only.** Lifecycle events plus each app's allowlisted events. Never content. First-party service only, no third-party analytics SDKs.

## What is sent

Encrypted (AES-256-GCM) over HTTPS to `POST /v1/ingest`.

| Field | Value |
|---|---|
| App id | `Bundle.main.bundleIdentifier`, lowercase. One per app. |
| Environment | `production` for Release builds, `development` for Debug builds |
| Platform | `macos` |
| App version | `CFBundleShortVersionString`, if it is a plain token |
| macOS version | `major.minor` only |
| Device | the constant `mac` (no model identifier) |
| Locale | language and region, for example `en-US` |
| CPU architecture | `arm64` or `x86_64` |
| SDK version | `swift-0.1.0` |
| Install id | random UUID, made on first launch with telemetry on, erased when the user turns it off |
| Session id | random UUID per foreground session |
| Event id | random UUID per event, kept on retry so the service can de-duplicate |
| Events | `first_open`, `session_start`, `active_day`, `session_end` (with `duration_seconds`), `telemetry_queue_loss` (with `dropped_count`), plus events the app declares |

Every app currently declares no events of its own: it sends lifecycle events only. The service derives an approximate country from the request. Per its docs it does not store the IP address or user agent in its factory tables. Transit still exposes the IP to the network path and to Cloudflare, as for any request.

### Never sent

Files, file names, paths, document content or metadata, OCR or audio text, transcripts, prompts, clipboard contents, browsing history, window titles, user text, account data, hardware ids, advertising ids, serial numbers, hostnames, usernames.

This is enforced by construction in `TelemetryPolicy`, not by review:

- An event name is sent only if the app declared it. Names that look like lifecycle or revenue events are reserved.
- Property keys come from a fixed list (`feature`, `level`, `duration_seconds`, `duration_ms`, `error_code`, `source`, `result`, `reason`, `step`, `dropped_count`). Revenue keys are excluded.
- A **string** value is sent only if the app listed that exact value for that key. A file name or a sentence cannot be on that list by accident, because the list is source code.
- Numbers must be finite and within 1e12, booleans are fine, at most eight properties per event.

### Privacy declarations

| Where | What it says |
|---|---|
| Settings switch | `TelemetryDisclosure` in `Sources/TelemetryKit/TelemetryConsentView.swift`, translated into the 20 locales the apps ship (`Sources/TelemetryKit/Resources/*.lproj`) |
| App privacy manifest | `NSPrivacyTracking` false. Collected: Product Interaction and Device ID, not linked, not tracking, purpose Analytics |
| TelemetryKit privacy manifest | the same collected types, plus UserDefaults access with reason `CA92.1` (the saved switch) |
| App Store privacy label | **Data Not Linked to You:** Usage Data (Product Interaction), Identifiers (Device ID). Nothing used to track you |
| Listing sentence | "Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings." |

Still true for every app: no ads, no account, no third-party analytics, no user content uploaded, and the app works fully offline. Telemetry queues locally, and a network failure never affects the app.

## Wiring

`python3 scripts/foundry.py new` wires every new app; there is no flag to skip it. For an existing app, `python3 scripts/foundry_telemetry.py wire <App>` does the project-file part. Both:

1. add the `TelemetryKit` product to the app target in `project.yml`, and `configFiles` pointing at `Telemetry.xcconfig`;
2. carry the four `FoundryTelemetry*` keys into the built Info.plist: through `Telemetry-Info.plist` (`INFOPLIST_FILE`), or by adding them to the app's own plist when it already has one (Draw, IssueSheet, Traverse). Custom `INFOPLIST_KEY_` names are ignored by Xcode, so a real plist is needed;
3. add `Sources/Telemetry.swift` (or `Sources/UI/Telemetry.swift`) with the app's `TelemetryPolicy` and `TelemetrySettingsPane`;
4. add `com.apple.security.network.client` to `App.entitlements` when the app is sandboxed;
5. declare the collected data types in `Resources/PrivacyInfo.xcprivacy`.

The App itself calls `TelemetryRuntime.start()` in `init()` and adds `Settings { TelemetrySettingsPane() }` (the scaffold does this; existing apps were edited by hand). To add an event, declare it and its enumerated values in `Telemetry.swift`, call `TelemetryRuntime.controller.track("export_done", properties: ["feature": "pdf_export"])`, and update the app's listing and docs in the same pull request.

`scripts/tests/test_telemetry_wiring.py` fails when any app lacks the dependency, the start call, the Settings pane, the Info.plist keys, the privacy manifest entries or (when sandboxed) the entitlement; when a Safari extension gains network access or telemetry; when the list below drifts from the real entitlements; when a locale an app ships has no translation of the switch; and when a workflow other than the release build reads the telemetry secrets.

## The network entitlement

A sandboxed Mac app sends nothing without `com.apple.security.network.client`. These apps have it:

<!-- network-entitlement -->
- ArchiveFlow
- Billable
- ClipFlow
- CueSheet
- CutFast
- Draw
- FormMerge
- IssueSheet
- LegalBinder
- Parity
- PhotoTidy
- PrintPreflight
- PrivateScribe
- QuietWeb
- Reclaim
- Redline
- Reference
- ScreenText
- ShareReady
- StageCue
- Traverse
- Typecase
- VoiceLocal
<!-- /network-entitlement -->

- 21 of them gained it on 2026-12-19 for telemetry only. **CueSheet**, an unreleased engineering preview (decision 0004), was wired the same day when it was first committed. **VoiceLocal** already had it for its explicit model download.
- **WorkspaceFlow** is not sandboxed (`ENABLE_APP_SANDBOX: NO`, no entitlements file). It needs no entitlement; its direct-distribution review applies.
- **QuietWeb**: only the host app has the entitlement and telemetry. Its two Safari content-blocker extensions (`Blocker`, `SocialBlocker`) have no network access, link nothing from TelemetryKit and keep an empty collected-data list.

## Build configuration

The endpoint, ingestion key and key id are never committed and never printed.

**Release CI.** `.github/workflows/release-build.yml` (manual dispatch only, so pull requests never see the secrets) reads three GitHub Actions secrets, writes the repository-wide `Telemetry.local.xcconfig` with `scripts/telemetry_config.py write`, builds unsigned Release apps and checks each built Info.plist with `scripts/telemetry_config.py verify`, which reports only whether the keys are present.

| Secret | Format |
|---|---|
| `TELEMETRY_ENDPOINT` | The service **base URL**: `https://telemetry.runlumi.app`. A bare host or the full ingest URL `https://telemetry.runlumi.app/v1/ingest` is accepted and normalized to the bare host. https only; no port, credentials, path or query. |
| `TELEMETRY_KEY` | The 32-byte AES-256 **ingestion key as base64url** (43 characters, no padding; padding and standard `+`/`/` base64 are accepted and converted). Not the admin token. |
| `TELEMETRY_KID` | The key id the service maps to that key in `FACTORY_KEYS`, for example `v1` (1 to 32 of `A-Z a-z 0-9 _ -`). |

The environment is not configurable from CI: Release builds report `production`, Debug builds `development`.

**Local release.** Signing and upload stay on the founder's Mac. Before `python3 scripts/foundry.py archive <App> --team …`, run `python3 scripts/telemetry_config.py write` with the same three variables in the environment. `archive` refuses to build without configuration unless `--without-telemetry` is passed. `python3 scripts/telemetry_config.py check [App]` says whether a configuration is present.

How the values reach the app: every app's committed `Telemetry.xcconfig` includes `../../Telemetry.local.xcconfig` (repository-wide, written by the script) and then an optional per-app `Telemetry.local.xcconfig`. Both names match `*.local.xcconfig` in `.gitignore`. To configure one app by hand, copy [`Telemetry.local.xcconfig.example`](../Telemetry.local.xcconfig.example) next to its `Telemetry.xcconfig`.

- The xcconfig holds a **bare host**, because `.xcconfig` treats `//` as a comment and would cut `https://host`. The script normalizes this.
- A malformed value means no telemetry, not a fallback.
- The ingestion key is **not** a secret from users: it ships in the app and can be extracted. It cannot prove an event is genuine. The admin token must never appear in an app, a script argument or a log.

## Service capacity

The service caps newly discovered app and environment pairs at 100 a day and 1000 in total, and accepted events at 20,000 per app, environment and day. This portfolio uses one app id per app (its bundle id):

- `production`: 23 pairs, one per app, from Release builds.
- `development`: up to 23 more, only from Debug builds run with a local configuration.

So at most 46 pairs, well inside both caps.

## Behavior reference

- **Consent first.** The saved choice is read before the client is touched. No choice on file means on; only an explicit "off" stops collection. Starting with telemetry on creates an install id and queues `first_open`. Turning it off cancels any in-flight request, erases the queue and the install id, stops the timers and listeners, and records the choice. Turning it on again is a new install. The default is never written on the user's behalf.
- **Lifecycle.** App activation starts a session, deactivation or termination ends it. A 60-second heartbeat emits `active_day` if the UTC date changes while a session stays open. A session never closed (crash, force quit, power loss) is ended on the next launch at its last heartbeat. A hard kill can delay `session_end`; it does not lose it.
- **Queue.** Persisted as one JSON file in the app's Application Support folder (its container, when sandboxed), mode 0700, excluded from backups. At most 500 events and 256 KiB, oldest dropped first, with a `telemetry_queue_loss` count. Events older than 7 days minus one hour are pruned, so the service never has to reject them.
- **Sending.** Batches of at most 25 events and 16 KiB of clear text, sent from a low-priority task on an ephemeral `URLSession` (no cookies, no cache, no credentials, 10 s timeout, does not wait for connectivity). App logic never awaits it. `202` removes the batch, `400/413/415` drops it, `429` honors `Retry-After` (seconds or HTTP date, capped at one day, default one minute), everything else backs off 2^n seconds up to one hour, plus jitter. Event ids are stable across retries.
- **Not a background `URLSession`.** NATIVE.md asks for background sending with jitter. This module uses a normal session on a low-priority task. A true background session survives the process, which makes opt-out and the 7-day bound harder to honor; the cost is that a send in progress at quit is retried next launch.
- **Deleting data on the server.** The operator can erase one install with `POST /v1/delete-install`, which needs the install id and the admin token. The app exposes the id only through `installationIDForPrivacy()` for an explicit user privacy action. Never log it or attach it to support.

## What is verified, and what is not

Verified here (macOS, Swift 6): the envelope reproduces the service's published AES-GCM vector byte for byte and opens with an independent CryptoKit decryptor; the default-on, opt-out, queue, retry and lifecycle rules above are unit-tested with a fake transport and clock; every translation of the switch is checked for completeness; the wiring, entitlement and extension guards run as Python tests; unsigned Debug builds of the apps compile with TelemetryKit linked and carry the Info.plist keys and the localized resource bundle.

Not verified:

- Any request to the live service from a real build, and automatic app discovery in its dashboard.
- A signed, sandboxed build with the new entitlement, including App Review's response to it.
- Real-device lifecycle: App Nap, sleep and wake, Cmd-Q, logout, force quit.
- The release workflow itself, which needs the three secrets set in the repository.
- Offline recovery and opt-out against the real service, and server-side de-duplication of retried batches.
- Legal or store-policy sign-off on the wording, the privacy-manifest categories and the App Store answers.
- Accessibility of the Settings pane (VoiceOver, Increase Contrast). It is a standard `Toggle` with a text label, and has not been audited.

## Before the first release with telemetry

- Change each app's App Privacy answers in App Store Connect from "Data Not Collected" to the label above. The answers published for earlier builds still say "Data Not Collected".
- Update the privacy policy page linked from the listings.
- Update the public site facts in `site-mac-apps/src/data/facts/*.json`. They were left unchanged on purpose: merging a change there deploys the public site, and the live store builds do not send telemetry yet.
- Re-run the G10 privacy gate ([RELEASE-GATES.md](RELEASE-GATES.md)) on the signed build.
