# Second engineering preview

Changes: nested folder PDF batch handling, explicit box review and configurable trim targets; Legal Binder visual masking lab with image-only reconstruction from a fixed snapshot, manual masks, page review, and structural output checks; Private Scribe transcription timeouts, transcript review, stale draft invalidation and opt-in app-recording deletion after successful export; Stage Cue native cue editing, CSV round trip, time adjustment, warning threshold, next cue and display-sleep prevention during countdown.

## Release boundary
- Masking lab is experimental. It is NOT a certified redaction engine. Confirm coordinates/rotation and rendered output with independent adversarial tests before using client files. It loses searchable text, annotations, forms and signatures; unmarked pixels are retained. The separate binder output remains unredacted.
- Print checks still do not inspect artwork bleed, color, spot inks, embedded fonts, image DPI, ink coverage or PDF/X. Never assert print readiness.
- Scribe preview still requires long-session and clinical accuracy evaluation. Recognition may fail or be incomplete; the three-minute timeout is a preview guardrail, not a guarantee. Local model drafts are limited to short transcripts. Deleting an app-created file is not secure erasure; crashes may leave temporary files. Imported audio is never deleted.
- Stage Cue does not implement NDI, alpha compositing or automatic display routing. Test event resilience with real hardware.
- No pricing, payment, signing or store submission is configured. Run macOS CI and signed-device checks before release.
