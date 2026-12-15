# WorkspaceFlow icon

## Concepts reviewed

1. **Arranged windows** — one large foreground window and two differently sized windows share a measured layout. Selected because it communicates a saved spatial arrangement without showing a success state.
2. **Window cascade** — three offset windows form a familiar stack. Rejected because it reads like a generic document pile and makes the saved layout harder to distinguish.
3. **Display map** — three windows sit inside one large monitor frame. Rejected because it implies multi-display support, which the current app does not provide.

Selected: **Arranged windows**. The warm edge tab marks a saved snapshot. It is not a checkmark, restore arrow, or guarantee that another application will accept its window position.

## Source and export

- Editable renderer: `render_icon.py`, using procedural shapes and Pillow 12.3.0; no third-party art, fonts or trademarks.
- Rebuild: `python3 Apps/WorkspaceFlow/brand/render_icon.py`.
- The renderer writes a 1024 × 1024 RGB master, concept board, size review, and ten PNGs referenced by `Resources/Assets.xcassets/AppIcon.appiconset/Contents.json`.
- The shared size/catalog helper is `scripts/mac_icon_assets.py`. Pillow is a design-time renderer dependency only; it is not linked into or shipped with the application.

## Review status

The selected master, three-concept board and 16–1024 px size review were visually inspected. The arranged-window silhouette remains identifiable at 32 px; at 16 px the smaller windows compress into a compact cluster, so system rendering still needs review. The compiled AppIcon, Finder, Dock, application switcher, dark/system-masked appearances and independent design review are pending.

No runtime UI, restoration success, multi-display support, accessibility, or release acceptance is claimed by this icon work.
