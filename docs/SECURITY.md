# Security and privacy contract

Default sandbox: user-selected file read/write plus `com.apple.security.network.client`, which every sandboxed app has for first-party telemetry only (VoiceLocal also uses it for its optional model download). No microphone, screen capture, accessibility, Full Disk Access, app groups or other network use unless a product justifies them. Safari content-blocker extensions get no network access. Request permissions only at point of use. Separate app data, keychain items and entitlements. Developer ID distribution does not waive privacy obligations.

Telemetry ([detail](TELEMETRY.md), [decision 0004](../strategy/decisions/0005-default-on-telemetry.md)): every app sends anonymous usage statistics through `TelemetryKit` to our own server, telemetry.runlumi.app. It is on by default with no prompt, and Settings > "Share anonymous usage statistics" turns it off. Turning it off persists, stops sending, cancels in-flight sends and erases the unsent queue and the install ID. Only lifecycle events (first open, session start, session end with duration, active day) and each app's allowlisted coarse events are sent, with coarse metadata (app ID, app version, macOS major.minor, language/region, CPU architecture, a random session ID). The only identifier is a random install ID made on the Mac. Events are encrypted (AES-256-GCM) over HTTPS; the server derives an approximate country and does not store the IP address or user agent. A build without telemetry configuration stores and sends nothing. A network failure never affects the app.

Never send client content, files, filenames, paths, OCR or audio text, user text, prompts, clipboard, window titles, browsing history, document metadata, account data, hardware IDs, serial numbers or advertising IDs to telemetry, crash reporting, remote models or support. No third-party analytics or crash SDKs. No hidden fallback. Scrub logs and use synthetic fixtures. Document exactly what remains on disk, including autosaves, caches, model files, backups and temporary exports; do not promise secure deletion on APFS/SSD. Use per-job temporary directories, clean on cancellation and launch recovery, and keep original files unchanged.

## High-consequence exports

Redaction is NOT an overlay. Output must remove or reconstruct sensitive content, hidden text, annotations, metadata, attachments, form fields, incremental history and other channels; support conservative raster reconstruction as a separately verified mode. Independently re-open and inspect output, search/extract text, review renders, reject malformed/unsupported files and fail closed. No claim of true redaction until adversarial fixtures and independent review pass.

Print preflight: compare to printer-specific profiles and standards; report limitations and ambiguous cases; no blind color conversions or destructive fixes. Validate with real printer fixtures and domain review.

Clinical/mediation: explicit recording consent, human review of drafts, supported formats, no diagnosis claims, retention controls, applicable jurisdiction and vendor/legal review. Local processing alone is not HIPAA compliance. Do not record without consent.

## Release gates

Threat model each app; audit third-party licenses, SBOM, entitlements, privacy manifest, telemetry payload and off switch, sandbox behavior, offline mode and dependency vulnerabilities. Verify signed release build on a clean Mac; no real client data in CI.
