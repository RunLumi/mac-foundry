# Opt-in usage telemetry (TelemetryKit)

**Status: engineering preview. Not approved for any shipping app.** This module exists so a decision can be made on real code. No app links it, no app has the network entitlement because of it, and nothing here changes a release claim. Using it in a shipped app needs a founder decision first, because it contradicts several existing statements (see [Conflicts with current docs](#conflicts-with-current-docs)).

The backend is the private "factory" telemetry service (telemetry repo: `docs/FACTORY.md`, `sdk/NATIVE.md`). Its own docs call the client preview-grade and not certified.

## The rule this module follows

Telemetry is off. It stays off until the user turns on **Share usage statistics** in an app's Settings. A build that has no endpoint and key has no telemetry at all: the controller is inert, nothing is stored, nothing is sent and the toggle renders nothing.

Compiled in only by choice: an app gets `TelemetryKit` only if its `project.yml` lists it. `scripts/tests/test_telemetry_wiring.py` fails if any committed app does so by accident.

## What is sent

Only when the user has opted in. Encrypted (AES-256-GCM) over HTTPS to `POST /v1/ingest`.

| Field | Value |
|---|---|
| App id | `Bundle.main.bundleIdentifier`, lowercase |
| Environment | `production`, `staging` or `development` (Debug builds default to `development`) |
| Platform | `macos` |
| App version | `CFBundleShortVersionString`, if it is a plain token |
| macOS version | `major.minor` only |
| Device | the constant `mac` (no model identifier) |
| Locale | language and region, for example `en-US` |
| CPU architecture | `arm64` or `x86_64` |
| SDK version | `swift-0.1.0` |
| Install id | random UUID, made when the user opts in, erased when they opt out |
| Session id | random UUID per foreground session |
| Event id | random UUID per event, kept on retry so the service can de-duplicate |
| Events | `first_open`, `session_start`, `active_day`, `session_end` (with `duration_seconds`), `telemetry_queue_loss` (with `dropped_count`), plus events the app declares |

The service also derives an approximate country from the request. Per its docs it does not store the IP address or user agent in its factory tables. Transit still exposes the IP to the network path and to Cloudflare, as for any request.

### Never sent

Files, file names, paths, document metadata, OCR or audio text, prompts, window titles, user text, account data, hardware ids, advertising ids, serial numbers, hostnames, usernames.

This is enforced by construction, not by review, in `TelemetryPolicy`:

- An event name is sent only if the app declared it. Names that look like lifecycle or revenue events are reserved.
- Property keys come from a fixed list (`feature`, `level`, `duration_seconds`, `duration_ms`, `error_code`, `source`, `result`, `reason`, `step`, `dropped_count`). Revenue keys are excluded.
- A **string** value is sent only if the app listed that exact value for that key. A file name or a sentence can never be on that list by accident, because the list is source code.
- Numbers must be finite and within 1e12, booleans are fine, at most eight properties per event.

## Use in a new app

```sh
python3 scripts/foundry.py new MyApp --bundle-id com.runlumi.myapp --telemetry
```

Without `--telemetry` the scaffold is unchanged: no dependency, no entitlement, no code. With it, the script:

1. adds the `TelemetryKit` product to `project.yml` and a partial `Telemetry-Info.plist` that Xcode merges into the generated Info.plist (custom `INFOPLIST_KEY_` names are ignored by Xcode, so a real plist is needed);
2. adds `com.apple.security.network.client` to `App.entitlements`;
3. adds `Sources/Telemetry.swift` with an empty policy, `Telemetry.xcconfig`, `Telemetry-Info.plist` and `Telemetry.local.xcconfig.example`;
4. mounts `TelemetryConsentSettings` in a `Settings` scene and starts the controller when the first window appears;
5. declares the collected data types in `PrivacyInfo.xcprivacy` (Product Interaction, Device ID, linked: no, tracking: no, purpose: analytics).

Then, per app:

- Declare the events and enumerated values in `Telemetry.swift`. Call `TelemetryRuntime.controller.track("export_done", properties: ["feature": "pdf_export"])` where the event happens. It returns at once.
- Update that app's PRODUCT.md, DESIGN.md, store privacy answers and release evidence. They currently say "no telemetry" or "Data Not Collected".
- Re-run the app's tests, accessibility audit and the G10 privacy gate with the network entitlement present.

## Use in an existing app

Do by hand what the script does, for that one app: the same five items above. Existing apps are intentionally untouched.

## Build configuration

The endpoint, ingestion key and key id are never committed. Put them in `Apps/<App>/Telemetry.local.xcconfig` (gitignored; start from the `.example`), or set `FOUNDRY_TELEMETRY_ENDPOINT`, `FOUNDRY_TELEMETRY_KEY`, `FOUNDRY_TELEMETRY_KEY_ID`, `FOUNDRY_TELEMETRY_ENVIRONMENT` in an Xcode scheme or CI environment. Info.plist values win, per field.

- Use a **bare host** (`telemetry.runlumi.app`). `.xcconfig` treats `//` as a comment, so `https://host` is cut off. An `https://` origin is accepted when it comes from the environment or a plist.
- `http://`, credentials, paths and queries are rejected. A malformed value means no telemetry, not a fallback.
- The ingestion key is **not** a secret from users: it ships in the app and can be extracted. It cannot prove an event is genuine. The operator/admin token must never appear in an app, a script argument or a log.
- When any value is missing or invalid the build has no telemetry and no error is shown.

## The network entitlement

A sandboxed Mac app sends nothing without `com.apple.security.network.client`. These apps ship without it and **must not gain it** unless telemetry is deliberately adopted for that app (this branch adds it to none of them).

<!-- needs-network-entitlement -->
- ArchiveFlow
- Billable
- ClipFlow
- CutFast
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
<!-- /needs-network-entitlement -->

Notes:

- **VoiceLocal** already has the entitlement, for its explicit model download. Adding telemetry there adds no entitlement but still changes its "no tracking" and "no audio transmission" wording review.
- **WorkspaceFlow** is not sandboxed (`ENABLE_APP_SANDBOX: NO`, no entitlements file). It needs no entitlement, but its direct-distribution review applies.
- **QuietWeb**: only the host app would carry telemetry. The two Safari content-blocker extensions must never get the entitlement; their docs state no network access.
- Adding the entitlement changes what App Review and the G10 gate see. It is the capability that matters, not the toggle.

`scripts/tests/test_telemetry_wiring.py` keeps this list equal to the apps that are sandboxed and lack the entitlement, and fails if any app other than VoiceLocal gains it.

## Behavior reference

- **Consent first.** The saved choice is read before the client is touched. Not asked and denied both mean off. Opting in creates an install id and queues `first_open`. Opting out cancels any in-flight request, erases the queue and the install id, stops the timers and listeners, and records the choice. Opting in again is a new install.
- **Lifecycle.** App activation starts a session, deactivation or termination ends it. A 60-second heartbeat emits `active_day` if the UTC date changes while a session stays open. A session never closed (crash, force quit, power loss) is ended on the next launch at its last heartbeat. A hard kill can delay `session_end`; it does not lose it.
- **Queue.** Persisted as one JSON file in the app's Application Support folder (its container, when sandboxed), mode 0700, excluded from backups. At most 500 events and 256 KiB, oldest dropped first, with a `telemetry_queue_loss` count. Events older than 7 days minus one hour are pruned, so the service never has to reject them.
- **Sending.** Batches of at most 25 events and 16 KiB of clear text, sent from a low-priority task on an ephemeral `URLSession` (no cookies, no cache, no credentials, 10 s timeout, does not wait for connectivity). App logic never awaits it. `202` removes the batch, `400/413/415` drops it, `429` honors `Retry-After` (seconds or HTTP date, capped at one day, default one minute), everything else backs off 2^n seconds up to one hour, plus jitter. Event ids are stable across retries.
- **Not a background `URLSession`.** NATIVE.md asks for background sending with jitter. This module uses a normal session on a low-priority task. A true background session survives the process, which makes opt-out and the 7-day bound harder to honor; the cost is that a send in progress at quit is retried next launch.
- **Deleting data on the server.** The operator can erase one install with `POST /v1/delete-install`, which needs the install id and the admin token. The app exposes the id only through `installationIDForPrivacy()` for an explicit user privacy action. Never log it or attach it to support.

## What is verified, and what is not

Verified here (macOS, Swift 6.4.2): the envelope reproduces the service's published AES-GCM vector byte for byte and opens with an independent CryptoKit decryptor; all queue, retry, consent and lifecycle rules above are unit-tested with a fake transport and clock; the scaffold wiring and the "nothing is wired by default" guards run as Python tests.

Not verified:

- Any request to the live service from a real build, and automatic app discovery in its dashboard.
- Behavior of a signed, sandboxed build with and without the entitlement (the unit tests run unsandboxed).
- Real-device lifecycle: App Nap, sleep and wake, Cmd-Q, logout, force quit.
- Info.plist substitution from `.xcconfig` is checked on a scaffolded app build only (see the branch report), not on a signed archive.
- Offline recovery and opt-out against the real service, and server-side de-duplication of retried batches.
- The consent wording, the privacy-manifest categories and the App Store privacy answers. These are drafts for a human decision, not legal or store-policy sign-off.
- Accessibility of the consent toggle (VoiceOver, Increase Contrast). It is a standard `Toggle` with a text label, and has not been audited.

## Conflicts with current docs

Enabling telemetry in any app makes these statements false for that app. None was edited on this branch.

- `AGENTS.md:16`: "No new spend, outreach, payments, telemetry, store submission or public deployment." This forbids the work itself. It needs an explicit founder decision.
- `README.md:58`: "No shared backend, account, telemetry, network entitlement or customer document upload by default." Still true by default. False for an opted-in app, which has an entitlement.
- `docs/SECURITY.md:3`: "no outbound network ... unless a product justifies them". `docs/SECURITY.md:5`: "Never send ... identifiers ... to analytics" and "No telemetry by default". The random install id is an identifier. Off by default holds; the identifier clause needs a decision.
- `docs/APP-STORE-LISTINGS.md:59` and `docs/execution/APP-PRIVACY-DRAFT.md:14`: static scans found no `URLSession`. `Sources/TelemetryKit` now contains one. It is not linked by any app.
- Per-app statements that must be revisited before an app opts in: `Apps/Redline/DESIGN.md:41`, `Apps/Typecase/PRODUCT.md:21`, `Apps/Parity/PRODUCT.md:23`, `Apps/Traverse/PRODUCT.md:22`, `Apps/QuietWeb/DESIGN.md:11` (host app only), and "Data Not Collected" in `Apps/Billable/APP-STORE.md:11`, `Apps/FormMerge/APP-STORE.md:11`, `Apps/LegalBinder/APP-STORE.md:13`, `Apps/Redline/APP-STORE.md:11`, `Apps/Typecase/APP-STORE.md:11`, `Apps/IssueSheet/APP-STORE-SUBMISSION.md:23,62`, `Apps/Parity/APP-STORE-SUBMISSION.md:25,68`, `Apps/Traverse/APP-STORE-SUBMISSION.md:24,63`.
- `docs/RELEASE-GATES.md` G10 (privacy truth) must be re-run for any opted-in app with the entitlement present.

## Gaps and decisions for the founder

- Approve or reject telemetry at all (AGENTS.md:16).
- Which install-id and consent wording is acceptable, and whether Apple's "Device ID" category applies to a random per-install UUID. The template declares it conservatively.
- Whether sandboxed apps should carry a network entitlement just for usage counts.
- Server side: the factory service has no native pilot, no scaled-rollup or cost validation, and a shared extractable key. Its own FACTORY.md lists these as open.
