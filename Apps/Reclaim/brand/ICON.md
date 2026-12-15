# Reclaim icon

## Concepts reviewed

1. **Measured platter:** a four-segment storage disk with a central hub and one amber slice highlighted in place. Selected: it communicates storage composition without a trash, broom or deleted-space claim.
2. **Storage stack:** layered volume blocks with one highlighted slab. It suggests storage but reads like a file cabinet at small sizes.
3. **Capacity ring:** a segmented annular gauge around a hub. It is clean but looks like a generic dashboard metric.

Selected: **Measured platter**. The highlight stays inside the disk. This matters because Reclaim currently measures logical file sizes in a selected folder; it does not delete files or measure allocated/recoverable bytes.

## Source and export

- Editable source: `render_icon.py`, using procedural shapes and Pillow 12.3.0. The shared macOS size/catalog exporter is `scripts/mac_icon_assets.py`.
- Rebuild: `python3 Apps/Reclaim/brand/render_icon.py`.
- The renderer writes the App Store 1024 px image plus every macOS asset-catalog size and `Contents.json` under `Resources/Assets.xcassets/AppIcon.appiconset`.
- Pillow is a design-time renderer dependency only; it is not linked into or shipped with the app. No third-party art, fonts, or trademarks are used.

## Review status

The square master is 1024 × 1024 RGB with no alpha channel and contains no text. The concept board, master and size preview were visually inspected at 16, 32, 64, 128, 256, 512 and 1024 px. The highlighted sector stays inside the platter at the smallest previews.

Still required before ICON can be marked verified: inspect the built AppIcon; review Finder, Dock, application switcher and App Store appearance on macOS 15+; review system-masked and available dark, clear and tinted appearances; obtain independent design review. This art is not a claim of deletion or recovered space and is not release approval.
