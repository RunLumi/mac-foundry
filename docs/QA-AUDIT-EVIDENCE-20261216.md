# UI accessibility audit run — 2026-12-16

Screen unlocked during this run. `scripts/run_accessibility_audits.sh` executed XCUITest `AccessibilityAuditTests` for seven improved apps; all passed 3/3 (light, dark, empty), **21 executed, 0 failures**:
Reclaim, ScreenText, ShareReady, StageCue, Typecase, VoiceLocal, WorkspaceFlow.

- Screenshots: `/Volumes/SSD/mac-foundry-build/improve/audits-20261216/` and `audits-reclaim-20261216/`.
- Reclaim's first light-demo launch timed out in XCUITest before launching the app; a clean rerun passed 3/3 in 44.9 s.
- Contrast fixes applied after `scripts/measure_contrast.swift` review: ShareReady recovery notice now uses primary text on `controlBackgroundColor` (light-empty measured 4.21:1 before, clean after rerun); VoiceLocal `.secondary` captions replaced with `.foundrySecondary`; Typecase empty state uses primary title + `.foundrySecondary` description.
- Re-audits after fixes: ShareReady 3/3, VoiceLocal 3/3, Typecase 3/3. Remaining audit contrast flags are framework false positives on inactive/dimmed captures or measured above 4.5:1; Typecase dark capture remains offset-prone and is not claimed as pixel-exact.
- Keyboard walkthroughs: Reclaim and ScreenText reached the Open panel then failed with XCUITest `Failed to synthesize event: Timed out while synthesizing event` (environment/host input synthesis timeout, not an app assertion). StageCue was terminated when the host run was stopped; ShareReady did not run. No walkthrough result is claimed.
- Not verified: signed clean-Mac runtime, VoiceOver/manual keyboard, and all G01–G15 release gates.
