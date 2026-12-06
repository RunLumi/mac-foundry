# QuietWeb release evidence

Build and Safari runtime evidence are recorded separately. A source build or JSON test is not proof that Safari compiled or applied either rule list.

## Current evidence

- Source contains two embedded Safari content-blocker targets with distinct bundle identifiers and static rule files.
- No clean-Mac signed install, Safari enable/disable cycle, Safari rule compilation result, selector match, page-behavior check, VoiceOver review, or signed release build is recorded yet.
- The host status API reports only whether Safari says an extension is enabled. It does not report selector effectiveness.

## Release gates

All gates remain unknown pending exact-build evidence. No gate is passed by a JSON test or unsigned build.

| Gate | Status | Evidence |
|---|---|---|
| G01 | unknown | No source transformation; Safari behavior not inspected |
| G02 | unknown | Host distinguishes reported state from selector behavior in copy; runtime review pending |
| G03 | unknown | No long-running job; first-release rationale and app recovery review pending |
| G04 | unknown | No long-running job; cancellation applicability review pending |
| G05 | unknown | Keyboard-only review pending |
| G06 | unknown | Automated and manual accessibility review pending |
| G07 | unknown | Window/appearance review pending |
| G08 | unknown | Safari/site-change and disconnected-state recovery not tested |
| G09 | unknown | No measured runtime workload |
| G10 | unknown | Static entitlements show sandbox only; runtime network/filesystem inspection pending |
| G11 | unknown | No exported artifact |
| G12 | unknown | First release; migration rationale not reviewed |
| G13 | unknown | Safari error/recovery and supportability review pending |
| G14 | unknown | Rule behavior and selector safety need Safari review |
| G15 | unknown | Signed host and both embedded extensions have not been verified on a clean Mac |

## Primary acceptance

1. Build the host and both embedded extension targets with distinct identifiers.
2. Parse both rule files and verify the scoped domains, rule fields, CSS-only actions, extension manifests, and sandbox entitlements.
3. On a clean Mac, install a signed test build, enable each pack separately in Safari, check reported status, request reload, and inspect representative pages. Confirm search, video playback, and ordinary navigation remain usable. Disable each pack and confirm recovery.
4. Record build/toolchain, signature type, macOS/Safari version, sites/pages checked, expected and observed effects, and any selectors that failed.

Static tests can establish item 2 only. Items 1, 3, and 4 remain release blockers until evidence is recorded.
