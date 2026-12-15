# ClipFlow icon

## Concepts reviewed

1. **Clipped text slips:** two overlapping text slips held by a small binder clip. Selected: it represents recent copy history and keeps the ephemeral working set tangible.
2. **Menu index:** a clipped slip beside a compact index rail. It explains the menu-bar route but makes the icon feel like a list app.
3. **Copy-back slips:** two slips with a small return arrow. It shows recall but obscures the clipped-paper silhouette at small sizes.

Selected: **Clipped text slips**. The icon contains no lock or cloud symbol; it makes no security or persistence claim. The temporary in-memory behavior remains explicit in the app.

## Source and export

- Editable source: `render_icon.py`, using procedural shapes and Pillow 12.3.0. The shared macOS size/catalog exporter is `scripts/mac_icon_assets.py`.
- Rebuild: `python3 Apps/ClipFlow/brand/render_icon.py`.
- The renderer writes the App Store 1024 px image plus every macOS asset-catalog size and `Contents.json` under `Resources/Assets.xcassets/AppIcon.appiconset`.
- Pillow is a design-time renderer dependency only; it is not linked into or shipped with the app. No third-party art, fonts, or trademarks are used.

## Review status

The square master is 1024 × 1024 RGB with no alpha channel and contains no text. The concept board, selected master and size preview were visually inspected at 16, 32, 64, 128, 256, 512 and 1024 px. At 16 px the two slips remain distinct and the clip stays visible.

Still required before ICON can be marked verified: build and inspect the AppIcon; review Finder, Dock, application switcher and App Store appearance on macOS 15+; review system-masked and available dark, clear and tinted appearances; obtain independent design review. This art is not a privacy or release approval.
