# mac-improve run 2026-12-16 02:40 +07 — WorkspaceFlow

**Why WorkspaceFlow.** Last app without an improve pass. Direct-distribution preview only; Mac App Store draft remains on hold and unchanged.

## Shipped
- Layout menu sharing tested command state with controls: Check permission (⇧⌘P), Request Accessibility, Capture windows (⇧⌘C), Restore snapshot (⇧⌘R), Open layout (⌘O), Save layout (⌘S), Clear (⇧⌘⌫).
- 25-key nine-language host UI String Catalog (title/buttons/notice/table/empty/confirmation/job phases); WindowAccess outcomes/errors remain English.
- `WorkspaceFlowPresentation` state/actions model plus Localization and state tests.
- Concise ten-locale listing drafts appended to STORE-LISTING.md (direct distribution only; not synced).

## Results (Mac mini, macOS 27.2.1, Xcode 27.3)
- Tests 10/10 passed via direct XCTest-host injection because screen locked; no skips. Coverage 257/550 app lines (46.7%).
- Release BUILD SUCCEEDED; Debug TEST BUILD SUCCEEDED; nine `.lproj`, 25 catalog keys compiled no missing/extra. Host hash in RELEASE-EVIDENCE.md.
- UI audits/walkthrough not run: CGSSessionScreenIsLocked = true. No screenshots. Real Accessibility capture/restore, signed Developer ID notarization and hardware multi-display testing remain unverified.

## Gates
No gate passed. G02/G05 shell commands/state covered; G06 VoiceOver/audit not run; G10 direct-distribution Accessibility entitlement unchanged; G13 core host catalog complete but not native-reviewed; G15 notarization still open.
