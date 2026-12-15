# ScreenText icon

## Concepts reviewed

1. **Paper crop:** four crop brackets frame one clear text line on a still-image surface. The selected mark follows the app's image-to-text job without implying translation, layout reconstruction or verified OCR.
2. **Open aperture:** one text line sits inside a circular focus window. It is legible, but the lens is a common scanner metaphor and does not distinguish the source from the output.
3. **Lifted text line:** several source lines give way to one darker output line. It communicates conversion, but the stack adds detail that weakens at Dock sizes.

Selected: **Paper crop**. Its corner marks and single line remain visible in monochrome and at 16 px. The icon contains no words, app UI, AI symbol or claim about recognition accuracy. `icon-concepts.png` compares the silhouettes; `screentext-icon-master.png` is the selected 1024 × 1024 source export.

## Source and export

- Editable source: `render_icon.py`, using procedural shapes with Pillow. The shared macOS size/catalog export is `scripts/mac_icon_assets.py`.
- Rebuild: `python3 Apps/ScreenText/brand/render_icon.py` from the repository root.
- The renderer writes the App Store master and ten macOS asset-catalog sizes to `Resources/Assets.xcassets/AppIcon.appiconset`.
- Pillow is a design-time dependency only; it is not linked into or shipped with the app. No third-party art, fonts or trademarks are used.
- `icon-size-review.png` shows 16, 32, 64, 128, 256, 512 and 1024 px sizes; sizes above 128 px are reduced to a 128 px preview for comparison.

## Review status

The selected master is RGB, 1024 × 1024, square and text-free. The concept board and small/large size review were inspected. The review image does not simulate the system mask, signed Finder/Dock rendering or dark, clear and tinted variants.

The exact icon commit aec586c passed XcodeGen and catalog dimension checks. Its local xcodebuild attempt stopped before compilation when Xcode could not write shared Swift caches; see [RELEASE-EVIDENCE.md](../RELEASE-EVIDENCE.md). Finder, Dock, application switcher, macOS 15+, appearance variants and independent design review remain open. This icon does not establish OCR accuracy or product readiness.

## Hosted build validation — 2026-12-07

PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c passed Mac Foundry CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359), including this app target and its AppIcon catalog. This confirms compile/package evidence only; it does not verify Finder/Dock, appearance variants or independent design review.
