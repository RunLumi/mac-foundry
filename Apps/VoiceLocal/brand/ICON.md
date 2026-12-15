# VoiceLocal icon

## Concepts reviewed

1. **Wave to lines:** a short waveform sits above two transcript lines on a local transcription sheet. The mark communicates audio becoming editable text without implying accuracy or cloud processing.
2. **Listening mark:** sound arcs meet a simple page and two text lines. It reads as audio input, but the microphone symbol is more generic.
3. **Transcription ribbon:** a compact waveform resolves into lines along one horizontal ribbon. It is dynamic, but less clearly a transcript sheet.

Selected: **Wave to lines**. The short vertical bars and two horizontal output lines remain distinct at 16 px. The icon contains no microphone, text, AI symbol, claims of diarization or claims of recognition accuracy. `icon-concepts.png` compares the silhouettes; `voicelocal-icon-master.png` is the selected 1024 × 1024 source export.

## Source and export

- Editable source: `render_icon.py`, using procedural shapes with Pillow. The shared macOS size/catalog export is `scripts/mac_icon_assets.py`.
- Rebuild from the repository root: `python3 Apps/VoiceLocal/brand/render_icon.py`.
- The renderer writes the App Store master and ten macOS AppIcon sizes to `Resources/Assets.xcassets/AppIcon.appiconset`.
- Pillow is a design-time dependency only; it is not shipped with the app. No third-party art, font or trademark is used.
- `icon-size-review.png` covers 16, 32, 64, 128, 256, 512 and 1024 px; sizes above 128 px are downsampled for the comparison board.

## Review status

The selected master is RGB, 1024 × 1024, square and text-free. The concept board and size review were visually inspected. Source commit 99ac705 passed XcodeGen and catalog dimension checks; no local app build was attempted with low disk and the shared-cache write issue. Actual Finder/Dock/application-switcher rendering, macOS 15+ behavior, dark/clear/tinted variants and independent review remain open. This icon does not prove speech-recognition accuracy, device availability or offline execution.

## Hosted build validation — 2026-12-07

PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c passed Mac Foundry CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359), including this app target and its AppIcon catalog. This confirms compile/package evidence only; it does not verify Finder/Dock, appearance variants or independent design review.
