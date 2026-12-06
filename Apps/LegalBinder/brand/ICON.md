# LegalBinder icon

## Concepts reviewed

1. **Indexed exhibit stack:** offset paper sheets with one clear blue index tab. It communicates ordered evidence without using legal stamps or suggesting a court endorsement.
2. **Single folio tab:** one page with a prominent index marker. It is simple, but less clearly signals a binder or ordered packet.
3. **Corner folio:** a page corner and side tab establish a document object, but the folded corner reads like a generic file.

Selected: **Indexed exhibit stack**. The paper stack and single tab remain distinguishable at 16 px. The icon makes no claim about secure redaction, legal compliance, court approval or review completion. `icon-concepts.png` compares the silhouettes; `legalbinder-icon-master.png` is the selected 1024 × 1024 source export.

## Source and export

- Editable source: `render_icon.py`, using procedural shapes with Pillow. Shared macOS size/catalog export is in `scripts/mac_icon_assets.py`.
- Rebuild from the repository root: `python3 Apps/LegalBinder/brand/render_icon.py`.
- The renderer writes the App Store master and ten macOS AppIcon sizes to `Resources/Assets.xcassets/AppIcon.appiconset`.
- Pillow is a design-time dependency only; it is not shipped with the app. No third-party art, font or trademark is used.
- `icon-size-review.png` covers 16, 32, 64, 128, 256, 512 and 1024 px; sizes above 128 px are downsampled for the comparison board.

## Review status

The selected master is RGB, 1024 × 1024, square and text-free. The concept board and size review were visually inspected. Source commit cf9253e passed XcodeGen and catalog dimension checks; local app build was not attempted with low disk. Hosted CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359) confirms app target and asset catalog compilation. Actual Finder/Dock/application-switcher rendering, macOS 15+ behavior, dark/clear/tinted variants and independent review remain open. The icon does not establish PDF safety, evidence accuracy or any redaction guarantee.

## Hosted build validation — 2026-12-07

PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c passed Mac Foundry CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359), including this app target and its AppIcon catalog. This confirms compile/package evidence only; it does not verify Finder/Dock, appearance variants or independent design review.
