# CutFast icon

## Concepts reviewed

1. **Bracketed frame:** two warm trim brackets frame a short film strip. It matches the app's range-selection job and preserves one unmistakable interval.
2. **Selected segment:** a colored center frame marks the selected portion in a perforated strip. It reads well, but the selection fill carries most of the meaning.
3. **Open trim gate:** a central frame sits between two horizontal rails. It is distinctive, but can read as a machine part before it reads as video trimming.

Selected: **Bracketed frame**. The film body and opposing handles remain distinct at 16 px. The icon does not imply frame-accurate cuts, re-encoding, multi-cut editing or universal format support. `icon-concepts.png` compares the three silhouettes; `cutfast-icon-master.png` is the selected 1024 × 1024 source export.

## Source and export

- Editable source: `render_icon.py`, using procedural shapes with Pillow. The shared macOS size/catalog export is `scripts/mac_icon_assets.py`.
- Rebuild from the repository root: `python3 Apps/CutFast/brand/render_icon.py`.
- The renderer writes the App Store master and ten macOS AppIcon sizes to `Resources/Assets.xcassets/AppIcon.appiconset`.
- Pillow is a design-time dependency only; it is not shipped with the app. No third-party art, font or trademark is used.
- `icon-size-review.png` covers 16, 32, 64, 128, 256, 512 and 1024 px; sizes above 128 px are downsampled for the comparison board.

## Review status

The selected master is RGB, 1024 × 1024, square and text-free. The concept board and size review were visually inspected. Local Xcode build, actual Finder/Dock/application-switcher rendering, macOS 15+ behavior, dark/clear/tinted variants and independent review remain open. This icon does not prove an exported clip's compatibility or quality.

## Hosted build validation — 2026-12-07

PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c passed Mac Foundry CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359), including this app target and its AppIcon catalog. This confirms compile/package evidence only; it does not verify Finder/Dock, appearance variants or independent design review.
