# QuietWeb — design contract

Inherits [root DESIGN](../../DESIGN.md) and [security](../../docs/SECURITY.md). Native SwiftUI, macOS 15+, semantic colors, resizable utility window. Persona: a Safari user who wants less feed pull without surrendering intentional navigation. Promise: quiet, explicit, reversible.

- **Working metaphor:** a small rule-pack control and status console.
- **Signature interaction:** choose the YouTube or Social shortcuts pack, check Safari's reported enable state, and request a reload. The app says clearly that an enabled extension is not proof its page selectors still match.
- **Icon direction:** a quiet Safari-like window with the search bar retained and a recommendation shelf deliberately left empty. The silhouette does not imply a whole-site block. Three concepts and the chosen icon are documented in [brand/ICON.md](brand/ICON.md).
- **Current packs:** YouTube home recommendations, Shorts shelf/navigation, and related-video panel; Instagram Reels/Explore links; X/Twitter Explore/trending links; Reddit Popular/All links. The two packs are separate Safari content-blocker extensions and can be enabled independently.
- **Layout:** one compact settings window with a segmented pack selector, Safari-reported state, check/reload actions, a short list of current targets, and a persistent limitation note. No dashboard, browsing feed, timer, or account UI.
- **States:** enabled, not enabled, unknown/error, checking, reload accepted, and reload failed. “Enabled” describes Safari's extension state only. Never present it as proof of selector effectiveness.
- **Data and privacy:** bundled static JSON rules use CSS hiding only. No browsing history, page content, network access, analytics, or app group. Safari must enable each extension separately. No general ad blocking, network interception, cross-browser support, custom rules, or whole-site block.
- **Limitations:** selectors depend on site markup and may stop matching after an update. The host app can request a reload but cannot establish that a given page element was hidden.
- **Acceptance:** static tests cover valid JSON shape, scoped domains, CSS-only actions, extension IDs, Safari extension manifests, and sandbox entitlements. They do not prove Safari accepts or applies the lists. Runtime acceptance requires a signed clean-Mac install, enabling each pack, checking status/reload, testing representative pages and unaffected navigation, then disabling and confirming recovery.

Icon artwork and target AppIcon assets are present. Localized String Catalogs, Finder/Dock/App Store appearance review, system icon appearance checks, captured runtime design review, and signed Safari enforcement evidence remain outstanding. No visual or runtime acceptance is claimed by this document.
