# QuietWeb icon

## Concepts reviewed

1. **Quiet shelf:** a browser window keeps its search bar and main page while a recommendation shelf is intentionally empty. Selected: it expresses distraction reduction with intentional navigation still available.
2. **Separate rule packs:** two small, independent rule cards with Safari-reported states. It is more descriptive of settings, but reads like a control panel at small sizes.
3. **De-emphasized feed:** a browser pane with recommendation rows fading away. It is quiet, but the faded marks are less legible at Dock size.

Selected: **Quiet shelf**. The icon does not use a stop sign, blocked-site badge or whole-window overlay; it avoids implying whole-site blocking or ad blocking.

## Source and export

- Editable source: `render_icon.py`, using procedural shapes and Pillow 12.3.0. The shared macOS size/catalog exporter is `scripts/mac_icon_assets.py`.
- Rebuild: `python3 Apps/QuietWeb/brand/render_icon.py`.
- The renderer writes the App Store 1024 px image plus every macOS asset-catalog size and `Contents.json` under `Resources/Assets.xcassets/AppIcon.appiconset`.
- Pillow is a design-time renderer dependency only; it is not linked into or shipped with the app. No third-party art, fonts, or trademarks are used.

## Review status

The square master is 1024 × 1024 RGB with no alpha channel and contains no text. The concept board, selected master and size preview were visually inspected at 16, 32, 64, 128, 256, 512 and 1024 px. Search and the empty shelf remain distinct at 16 px.

Still required before ICON can be marked verified: build and inspect the AppIcon; review Finder, Dock, application switcher and App Store appearance on macOS 15+; review system-masked and available dark, clear and tinted appearances; obtain independent design review. This artwork is not an enforcement or release claim.
