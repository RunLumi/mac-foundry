# PhotoTidy icon

## Concepts reviewed

1. **Offset review frames:** two overlapping photo prints, each with the same highlighted image corner. Selected: both candidates stay distinct and readable, while the corner marks signal comparison rather than deletion.
2. **Side-by-side match:** two equal frames with a shared center marker. It explains comparison clearly but looks like a comparison workspace rather than a photo utility.
3. **Corner stack:** a larger image with a smaller overlapping candidate and a matching-corner marker. It is compact but the smaller candidate loses equal visual weight.

Selected: **Offset review frames**. Both originals remain equally present. The thumbnail scenes are geometric shapes drawn for this icon; no customer or third-party images are included. The icon has no checkmark or delete metaphor.

## Source and export

- Editable source: `render_icon.py`, using procedural shapes and Pillow 12.3.0. The shared macOS size/catalog exporter is `scripts/mac_icon_assets.py`.
- Rebuild: `python3 Apps/PhotoTidy/brand/render_icon.py`.
- The renderer writes the App Store 1024 px image plus every macOS asset-catalog size and `Contents.json` under `Resources/Assets.xcassets/AppIcon.appiconset`.
- Pillow is a design-time renderer dependency only; it is not linked into or shipped with the app. No third-party art, fonts, or trademarks are used.

## Review status

The square master is 1024 × 1024 RGB with no alpha channel and contains no text. The three-concept board, selected master and size preview were visually inspected at 16, 32, 64, 128, 256, 512 and 1024 px. The two-frame silhouette remains visible in the 16 px preview.

Still required before ICON can be marked verified: inspect the built AppIcon, Finder, Dock, application switcher and App Store appearance on macOS 15+; review system-masked and available dark, clear and tinted appearances; obtain independent design review. This artwork is not product-readiness or release approval.
