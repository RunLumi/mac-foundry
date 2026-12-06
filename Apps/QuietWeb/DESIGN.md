# QuietWeb — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI/AppKit, macOS 15+, semantic colors, resizable workspace. Persona: Mac user doing one urgent task; emotional promise: clear, composed, in control.

- Working metaphor: A simple focus control and status console.
- Signature: Enable a built-in Safari content blocker and see whether Safari reports it enabled.
- Icon direction (concept only, not an asset): A quiet browser window with a single clear horizontal line.
- Layout: task object dominates; native lists, inspector or output preview as appropriate. Visible import/action, scope and status; no dashboard or account wall. Keyboard-operable controls, semantic labels, no color-only outcomes.
- States: empty, processing, cancelled, result needing review, failed, permission denied, stale when inputs change. Never label a result verified beyond actual checks.
- Source and data lifecycle: Static Safari content-blocker extension. Hides selected YouTube homepage, Shorts shelf, sidebar link and related-video elements via CSS rules; site changes may break selectors. No general ad blocking, cross-browser support, timers, custom rules or network interception. Safari must enable the extension explicitly. No mandatory account, analytics or cloud backend. User initiates access and export. No silent overwrite.
- Evidence: Install signed host and embedded extension on a clean Mac; enable in Safari settings; verify status and rule loading; check homepage, Shorts links and related videos with synthetic browsing, search and normal playback remain usable; disable and confirm recovery. No activity logging or network entitlement. Test light/dark, VoiceOver, keyboard, window resize, focus, cancellation and actual memory/latency on real Mac before release.

Icon alternatives, final visual assets, localized String Catalogs and captured runtime design review remain outstanding. No visual acceptance claimed.
