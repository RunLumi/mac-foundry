# WorkspaceFlow — Mac App Store listing draft

**Status:** English (US) copy and primary category synced to App Store Connect on 2026-12-08; no build attached; not submitted.
**Locale:** en-US.  
**Source:** [PRODUCT.md](PRODUCT.md) and [DESIGN.md](DESIGN.md).  
**Primary App Store category:** Productivity (`PRODUCTIVITY`), mapped from `LSApplicationCategoryType` and read back on 2026-12-08.
**Age rating:** 4+ (`FOUR_PLUS` read back from ASC on 2026-12-08); draft declaration, review before submission.
**Name check:** Authenticated App Store Connect readback on 2026-12-08 matched the en-US name, subtitle, description, support URL and privacy URL to this draft.
**Distribution hold:** The current cross-app Accessibility design has no established Mac App Store route. Do not upload this listing until the route or a sandbox-compatible design is resolved.

## Customer-facing copy

**App name (13/30 characters):** WorkspaceFlow

**Subtitle (24/30 characters):** Save and restore layouts

**Promotional text:** Not set. No current promotion is approved.

**Description (533/4000 characters):**

Save a session snapshot of eligible windows from running Mac apps and review matches before restoring positions. Restore supports up to 20 apps and 60 windows on displays with the same geometry.

WorkspaceFlow requires Accessibility permission. Some apps reject window moves; untitled, ambiguous, minimized, fullscreen, closed, or unsupported windows are skipped. It does not launch apps, move Spaces, or restore fullscreen windows. Exported layout files include app identifiers, window titles, and geometry; treat them as sensitive.


## Support and privacy URLs

- **Support URL:** https://cjs.vn/mac-app-support/
- **Privacy policy URL:** https://cjs.vn/mac-app-privacy/
- Both public pages returned HTTP 200 on 2026-12-07. The source pages are in cjs.vn commit `b2fffb04ad4f4b56c083c3d3ba953cb1375553fc`. This verifies page availability; it does not verify the current App Store Connect record.

## Fields still open

**Keywords (100-byte field):** Not ready. Apple Ads popularity and trademark/competitor checks are incomplete. Do not upload candidate terms as final keywords.

**Unranked candidate terms for research only:** window layouts, window restore, save workspace, window position, window arrange

**Primary category:** Not approved. Confirm the category in App Store Connect and align it with the Xcode category.

**Price and availability:** Not approved. The price in PRODUCT.md is a hypothesis, not a release decision.

**Screenshots and previews:** Not captured. Use actual candidate-build screens after native QA; concept art is not a product screenshot.

**Privacy labels and age rating:** Not completed against the exact candidate build. Privacy label answer since 2026-12-19 (TelemetryKit): Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID); not used to track. See [docs/TELEMETRY.md](../../docs/TELEMETRY.md).

**App Review notes:** Not ready. Add verified, app-specific test steps and limitations before submission.

This draft records copy only. It does not authorize publication.

## Localized listing drafts (not native-reviewed, not synced; direct distribution only)

Drafted by mac-improve 20261216-0240-WorkspaceFlow. Do not upload: WorkspaceFlow is a Developer ID direct-distribution preview; Mac App Store eligibility is unresolved.

- **en-US:** WorkspaceFlow — Capture eligible window positions and sizes on your current displays, review the list, then explicitly restore matching windows. Requires Accessibility permission; JSON exports include sensitive titles and geometry. 25 UI strings localized in de, es, fr, it, ja, ko, pt-BR, vi and zh-Hans.
- **de-DE:** WorkspaceFlow — Geeignete Fensterpositionen und -größen auf aktuellen Displays erfassen, prüfen und passende Fenster ausdrücklich wiederherstellen. Bedienungshilfen erforderlich; JSON-Exporte enthalten sensible Titel und Geometrie.
- **es-ES:** WorkspaceFlow — Capture posiciones y tamaños de ventanas elegibles en sus pantallas actuales, revíselos y restaure explícitamente las ventanas coincidentes. Requiere Accesibilidad; el JSON incluye títulos y geometría sensibles.
- **fr-FR:** WorkspaceFlow — Capturez positions et tailles des fenêtres éligibles sur vos écrans, vérifiez la liste, puis restaurez explicitement les fenêtres correspondantes. Accessibilité requise ; le JSON contient titres et géométrie sensibles.
- **it:** WorkspaceFlow — Acquisisci posizioni e dimensioni delle finestre idonee sugli schermi attuali, controlla l’elenco e ripristina esplicitamente le finestre corrispondenti. Accessibilità richiesta; il JSON contiene titoli e geometria sensibili.
- **ja:** WorkspaceFlow — 現在のディスプレイ上の対象ウインドウの位置とサイズをキャプチャし、確認後に一致するウインドウを明示的に復元します。アクセシビリティ許可が必要。JSON には機密のタイトルとジオメトリが含まれます。
- **ko:** WorkspaceFlow — 현재 디스플레이의 대상 창 위치와 크기를 캡처하고 검토한 뒤 일치하는 창을 명시적으로 복원합니다. 손쉬운 사용 권한이 필요하며 JSON에는 민감한 제목과 위치 정보가 포함됩니다.
- **pt-BR:** WorkspaceFlow — Capture posições e tamanhos de janelas elegíveis nas telas atuais, revise a lista e restaure explicitamente as janelas correspondentes. Requer Acessibilidade; o JSON inclui títulos e geometria sensíveis.
- **vi:** WorkspaceFlow — Chụp vị trí và kích thước cửa sổ đủ điều kiện trên màn hình hiện tại, xem lại rồi khôi phục rõ ràng các cửa sổ khớp. Cần quyền Trợ năng; JSON chứa tiêu đề và hình học nhạy cảm.
- **zh-Hans:** WorkspaceFlow — 捕获当前显示器上符合条件的窗口位置和大小，检查列表后明确恢复匹配的窗口。需要辅助功能权限；JSON 包含敏感的标题和几何信息。
