# App Store Privacy Answers — Draft

**Status:** Internal candidate only. Nothing in this file has been entered or published in App Store Connect. Confirm the complete data flow and third-party components before using these answers.

## Candidate response

On 2026-12-19 the owner decided every app ships first-party usage telemetry, on by default with an off switch in Settings ([decision 0004](../../strategy/decisions/0004-default-on-telemetry.md), [TELEMETRY.md](../TELEMETRY.md)). The earlier candidate, "No, we do not collect data from this app", is no longer true.

For each app record, the candidate answer is: **"Yes, we collect data from this app."** Data types: **Usage Data > Product Interaction** and **Identifiers > Device ID**. For each: purpose Analytics, not linked to the user's identity, not used for tracking. The resulting label is "Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID)", with nothing used to track. See [Apple's App Privacy details](https://developer.apple.com/app-store/app-privacy-details/).

The candidate applies to every app record, including ArchiveFlow, ClipFlow, CutFast, LegalBinder, PhotoTidy, PrintPreflight, PrivateScribe, QuietWeb, Reclaim, Reference, ScreenText, ShareReady, StageCue, VoiceLocal, and WorkspaceFlow. QuietWeb's Safari content-blocker extensions send nothing; the host app sends the telemetry.

## Evidence and limits

- Each app's `PrivacyInfo.xcprivacy` declares tracking false, no tracking domains, and two collected types, Product Interaction and Device ID, both linked false, tracking false, purpose Analytics. The QuietWeb extensions collect nothing.
- What is sent: lifecycle events (first open, session start, session end with duration, active day) and each app's allowlisted coarse events, with app ID, app version, macOS major.minor, language/region, CPU architecture, the constant device "mac", a random install ID and a random session ID. It goes encrypted (AES-256-GCM) over HTTPS to our own server, telemetry.runlumi.app. The server derives an approximate country and does not store the IP address or user agent. No content, file names, paths, user text, hardware IDs or advertising IDs are sent.
- The install ID is a random UUID made on the Mac and erased when the user turns telemetry off. It is the Device ID answer.
- The root Swift package has no external package dependencies and no third-party analytics or crash-reporting SDKs. `Sources/TelemetryKit` is the only shared module that uses `URLSession`. Every sandboxed app has `com.apple.security.network.client` for telemetry (VoiceLocal also uses it for its optional model download); the QuietWeb extensions have no network entitlement.
- These checks are static. They do not prove runtime network behavior, discover every embedded binary, or independently confirm all service-provider practices. The signed binaries have not passed clean-Mac network-egress testing. Review every bundled component before publishing these answers.

## App Store Connect action

Apple's documented flow is in App Store Connect: open **App Privacy**, choose whether the app or its partners collect data, answer any data-type questions, and save or publish the response. See [Manage app privacy](https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy/). This is a draft for that review; no App Store Connect data was changed here.
