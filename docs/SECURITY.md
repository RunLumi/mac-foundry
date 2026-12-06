# Security and privacy contract

Default sandbox: user-selected file read/write only; no outbound network, microphone, screen capture, accessibility, Full Disk Access or app groups unless a product justifies them. Request permissions only at point of use. Separate app data, keychain items and entitlements. Developer ID distribution does not waive privacy obligations.

Never send client content, filenames, OCR, audio, prompts, identifiers or document metadata to analytics, crash reporting, remote models or support by default. No hidden fallback. No telemetry by default. Scrub logs and use synthetic fixtures. Document exactly what remains on disk, including autosaves, caches, model files, backups and temporary exports; do not promise secure deletion on APFS/SSD. Use per-job temporary directories, clean on cancellation and launch recovery, and keep original files unchanged.

## High-consequence exports

Redaction is NOT an overlay. Output must remove or reconstruct sensitive content, hidden text, annotations, metadata, attachments, form fields, incremental history and other channels; support conservative raster reconstruction as a separately verified mode. Independently re-open and inspect output, search/extract text, review renders, reject malformed/unsupported files and fail closed. No claim of true redaction until adversarial fixtures and independent review pass.

Print preflight: compare to printer-specific profiles and standards; report limitations and ambiguous cases; no blind color conversions or destructive fixes. Validate with real printer fixtures and domain review.

Clinical/mediation: explicit recording consent, human review of drafts, supported formats, no diagnosis claims, retention controls, applicable jurisdiction and vendor/legal review. Local processing alone is not HIPAA compliance. Do not record without consent.

## Release gates

Threat model each app; audit third-party licenses, SBOM, entitlements, privacy manifest, sandbox behavior, offline mode and dependency vulnerabilities. Verify signed release build on a clean Mac; no real client data in CI.
