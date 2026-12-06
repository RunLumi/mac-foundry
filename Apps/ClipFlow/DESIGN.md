# ClipFlow — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: Clipboard index and reading pane.
- Signature: Open the menu-bar index, find a recent copy, and put it back on the clipboard with one action. The full window provides the larger reading and selection workspace.
- Icon direction: two overlapping text slips held by a warm-metal clip on a deep teal field. Three concepts and selection rationale are recorded in [brand/ICON.md](brand/ICON.md); renderer and 1024 px master are in `brand/`. The macOS AppIcon set is integrated. Finder, Dock, app-switcher, system-mask, appearance and App Store render checks remain open.
- Layout: A compact menu-bar index supports immediate search, pin filtering, copy-back, pause and clear; the main window adds a searchable list and reading pane. A visible menu-bar indicator remains while a capture session runs. No dashboard or account wall. Keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: Capture starts only on explicit user action and is process-scoped: closing the main window does not stop it, while the menu-bar indicator remains visible. Capture auto-pauses after 15 minutes. Up to 100 entries of 32,768 characters each and 20 pins are held in RAM until clear or app quit. No launch agent, cloud, images, files, persistence, global shortcut or reliable password detection. Known concealed/transient markers are skipped; other secrets may still be captured. Pause and clear remain separate explicit actions.
- Evidence: Synthetic tests cover opt-in, initial clipboard exclusion, deduplication, marker exclusion, search, pinning, copy-back, pause, clear, main-window close and timeout. File/network inspection and live menu-bar visual/accessibility review remain outstanding. Test light/dark, VoiceOver, keyboard, window sizing, focus and actual memory/latency on real Mac before release.

Icon artwork and target AppIcon assets are present. Localized String Catalogs and captured runtime design review remain outstanding; Finder/Dock/App Store appearance and dark/clear/tinted checks are still open. No visual acceptance is claimed.
