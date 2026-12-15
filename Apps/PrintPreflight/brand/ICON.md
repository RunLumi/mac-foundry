# PrintPreflight icon

## Concepts reviewed

1. **Registration page:** outer crosshairs mark a page's registration points; a smaller inset frame shows the trim area. It expresses the proofing job without claiming that a page is ready for press.
2. **Measurement ruler:** one page edge carries measured ticks and a selected issue region. It is precise, but the scale dominates the identity.
3. **Offset crop marks:** corner guides surround abstract page content. It is clear at small sizes, but too close to a generic scan/crop tool.

Selected: **Registration page**. Outer crosshairs sit beyond a distinct inset trim frame. The icon is color-neutral about page content and does not indicate a passed preflight or PDF/X validation. `icon-concepts.png` compares the silhouettes; `printpreflight-icon-master.png` is the selected 1024 × 1024 source export.

## Source and export

- Editable source: `render_icon.py`, using procedural shapes with Pillow. Shared macOS size/catalog export is in `scripts/mac_icon_assets.py`.
- Rebuild from the repository root: `python3 Apps/PrintPreflight/brand/render_icon.py`.
- The renderer writes the App Store master and ten macOS AppIcon sizes to `Resources/Assets.xcassets/AppIcon.appiconset`.
- Pillow is a design-time dependency only; it is not shipped with the app. No third-party art, font or trademark is used.
- `icon-size-review.png` covers 16, 32, 64, 128, 256, 512 and 1024 px; sizes above 128 px are downsampled for the comparison board.

## Review status

The selected master is RGB, 1024 × 1024, square and text-free. The concept board and size review were visually inspected. Source commit c184f06 passed XcodeGen and catalog dimension checks; local app build was not attempted with low disk. Hosted CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359) confirms app target and asset catalog compilation. Actual Finder/Dock/application-switcher rendering, macOS 15+ behavior, dark/clear/tinted variants and independent review remain open. The icon does not prove geometry analysis, color accuracy, ink coverage, PDF/X compliance or press readiness.

## Hosted build validation — 2026-12-07

PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c passed Mac Foundry CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359), including this app target and its AppIcon catalog. This confirms compile/package evidence only; it does not verify Finder/Dock, appearance variants or independent design review.
