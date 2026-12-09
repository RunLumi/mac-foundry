# Stage Cue icon

## Concepts reviewed

1. **Aperture and time arc:** a muted violet stage opening frames one amber time arc and a single cue marker. It reflects the operator's timer and the app's stage metaphor without claiming a connected audience screen.
2. **Confidence monitor:** a screen carries one time arc and cue marker. The meaning is direct, but it resembles a generic monitor before a stage instrument.
3. **Cue spotlight:** a single highlighted cue sits in a spotlight. It has a strong silhouette, but says little about timing.

Selected: **Aperture and time arc**. It stays legible at 16 px and uses violet for brand, not state. The icon contains no text, timer digits or unverified status. `icon-concepts.png` compares the silhouettes; `stagecue-icon-master.png` is the selected 1024 × 1024 source export.

## Source and export

- Editable source: `render_icon.py`, using procedural shapes with Pillow. Shared macOS size/catalog export is in `scripts/mac_icon_assets.py`.
- Rebuild from the repository root: `python3 Apps/StageCue/brand/render_icon.py`.
- The renderer writes the App Store master and ten macOS AppIcon sizes to `Resources/Assets.xcassets/AppIcon.appiconset`.
- Pillow is a design-time dependency only; it is not shipped with the app. No third-party art, font or trademark is used.
- `icon-size-review.png` covers 16, 32, 64, 128, 256, 512 and 1024 px; sizes above 128 px are downsampled for the comparison board.

## Review status

The selected master is RGB, 1024 × 1024, square and text-free. The concept board and size review were visually inspected. Source commit 4bc3aa6 passed XcodeGen and catalog dimension checks; local app build was not attempted with low disk. Hosted CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359) confirms app target and asset catalog compilation. Actual Finder/Dock/application-switcher rendering, macOS 15+ behavior, dark/clear/tinted variants and independent review remain open. This icon does not demonstrate timer accuracy, blackout safety or output connectivity.

## Hosted build validation — 2026-12-07

PR head cb2cafc6b5998fef916fa766dfd95bcb8cdf826c passed Mac Foundry CI run [47673843359](https://github.com/RunLumi/mac-foundry/actions/runs/47673843359), including this app target and its AppIcon catalog. This confirms compile/package evidence only; it does not verify Finder/Dock, appearance variants or independent design review.
