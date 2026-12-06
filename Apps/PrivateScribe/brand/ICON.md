# PrivateScribe icon

## Concepts reviewed

1. **Trace to note marks:** a continuous source line resolves into three structured note strokes on a neutral sheet. It signals human-reviewed drafting without depicting an AI assistant or medical symbol.
2. **Passage anchor:** a source mark connects to an editable note segment. It reads clearly, but could imply reliable source alignment that is not yet implemented.
3. **Reviewed sheet:** a quiet note page with one marked section. It is restrained, but less distinct from a generic note app.

Selected: **Trace to note marks**. A single path and three separate note strokes distinguish source from draft at small sizes. The icon contains no medical cross, diagnostic symbol, person, transcript text or verified-source badge. `icon-concepts.png` compares the silhouettes; `privatescribe-icon-master.png` is the selected 1024 × 1024 source export.

## Source and export

- Editable source: `render_icon.py`, using procedural shapes with Pillow. Shared macOS size/catalog export is in `scripts/mac_icon_assets.py`.
- Rebuild from the repository root: `python3 Apps/PrivateScribe/brand/render_icon.py`.
- The renderer writes the App Store master and ten macOS AppIcon sizes to `Resources/Assets.xcassets/AppIcon.appiconset`.
- Pillow is a design-time dependency only; it is not shipped with the app. No third-party art, font or trademark is used.
- `icon-size-review.png` covers 16, 32, 64, 128, 256, 512 and 1024 px; sizes above 128 px are downsampled for the comparison board.

## Review status

The selected master is RGB, 1024 × 1024, square and text-free. The concept board and size review were visually inspected. Source commit a871ebc passed XcodeGen and catalog dimension checks; local app build was not attempted with low disk. Hosted CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359) confirms app target and asset catalog compilation. Actual Finder/Dock/application-switcher rendering, macOS 15+ behavior, dark/clear/tinted variants and independent review remain open. The icon does not imply diagnosis, compliance, source alignment or transcription accuracy.

## Hosted build validation — 2026-12-07

PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c passed Mac Foundry CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359), including this app target and its AppIcon catalog. This confirms compile/package evidence only; it does not verify Finder/Dock, appearance variants or independent design review.
