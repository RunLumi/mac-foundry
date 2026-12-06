# ShareReady icon

## Concepts reviewed

1. **Inward arrows:** a clean document squeezed between two arrows. Selected: the central paper remains the work object while the arrows signal byte-budget compression.
2. **Compressed pages:** layered pages pressed into one narrow sheet. It emphasizes transformation but can imply document conversion only.
3. **Budget window:** a document within a circular budget gauge. It conveys constraints but looks like a generic meter.

Selected: **Inward arrows**. The icon contains no numbers, quality stars, or “lossless” symbol. It does not promise every requested size is achievable or imply the source is overwritten.

## Source and export

- Editable source: `render_icon.py`, using procedural shapes and Pillow 12.3.0. The shared macOS size/catalog exporter is `scripts/mac_icon_assets.py`.
- Rebuild: `python3 Apps/ShareReady/brand/render_icon.py`.
- The renderer writes the App Store 1024 px image plus every macOS asset-catalog size and `Contents.json` under `Resources/Assets.xcassets/AppIcon.appiconset`.
- Pillow is a design-time renderer dependency only; it is not linked into or shipped with the app. No third-party art, fonts, or trademarks are used.

## Review status

The square master is 1024 × 1024 RGB with no alpha channel and contains no text. The concept board, selected master and size preview were visually inspected at 16, 32, 64, 128, 256, 512 and 1024 px. At 16 px the document and arrow direction remain distinct.

Still required before ICON can be marked verified: build and inspect the AppIcon; review Finder, Dock, application switcher and App Store appearance on macOS 15+; review system-masked and available dark, clear and tinted appearances; obtain independent design review. This artwork does not certify output quality and is not release approval.
