# ArchiveFlow icon

## Concepts reviewed

1. **Sealed pouch:** warm archive folio with a centered zipper rail and metal slider. The zipper survives at small sizes and directly expresses the product's archive format.
2. **Bundled files:** three offset sheets gathered by a clasp. It communicates bundling, but the clasp can read as a generic document binder.
3. **Archive case:** broad horizontal case with a central latch. It has a strong silhouette, but reads as storage or luggage before it reads as ZIP.

Selected: **Sealed pouch**. The icon stays text-free, has a clear silhouette against dark and light surroundings, and preserves the app's documented zipper-line direction. `icon-concepts.png` is the comparison board; `archiveflow-icon-master.png` is the selected 1024 × 1024 source export.

## Source and export

- Editable source: `render_icon.py`, using procedural vector-like shapes with Pillow 12.3.0; shared macOS size/catalog export is in `scripts/mac_icon_assets.py`. No third-party art, fonts, trademarks or copied product assets are used.
- Rebuild: `python3 Apps/ArchiveFlow/brand/render_icon.py`.
- The renderer writes the App Store 1024 px image plus every macOS asset-catalog size and `Contents.json` under `Resources/Assets.xcassets/AppIcon.appiconset`.
- Pillow is a design-time renderer dependency only; it is not linked into or shipped with the app.
- `icon-size-review.png` compares small and large exports. It does not simulate Finder's exact system mask or the app's signed Dock/Finder appearance.

## Review status

The exported square master is 1024 × 1024 RGB with no alpha channel and contains no text. Visual inspection covered the three concepts, the master, and previews at 16, 32, 64, 128, 256, 512 and 1024 px. The 16 px zipper is reduced to a dark seam and slider, while the pouch silhouette remains intact.

ArchiveFlow built unsigned in Debug on macOS 27.2.1 / Xcode 27.2 (27B52). `CFBundleIconName` is `AppIcon`; the compiled `Assets.car` contains 10 AppIcon renditions from 16 × 16 through 1024 × 1024. Xcode produced `Contents/Resources/AppIcon.icns`; its extracted 256 px representation was visually inspected and matches the selected master.

Still required before ICON can be marked verified: inspect the actual Finder, Dock, application switcher and App Store rendering on macOS 15+; review available dark, clear and tinted appearances; obtain independent design review. This artwork is not a product-readiness or release approval.
