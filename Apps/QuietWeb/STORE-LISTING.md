# QuietWeb for Mac — Mac App Store listing draft

**Status:** English (US) copy and primary category synced to App Store Connect on 2026-12-08; no build attached; not submitted.
**Locale:** en-US.  
**Source:** [PRODUCT.md](PRODUCT.md) and [DESIGN.md](DESIGN.md).  
**Primary App Store category:** Productivity (`PRODUCTIVITY`), mapped from `LSApplicationCategoryType` and read back on 2026-12-08.
**Age rating:** 4+ (`FOUR_PLUS` read back from ASC on 2026-12-08); draft declaration, review before submission.
**Name check:** Authenticated App Store Connect readback on 2026-12-08 matched the en-US name, subtitle, description, support URL and privacy URL to this draft.

## Customer-facing copy

**App name (16/30 characters):** QuietWeb for Mac

**Subtitle (26/30 characters):** Hide selected Safari feeds

**Promotional text:** Not set. No current promotion is approved.

**Description (482/4000 characters):**

Choose the YouTube or Social shortcuts pack, then enable it in Safari. The bundled content blockers hide selected recommendation and discovery links using CSS rules. Check Safari's reported extension status and request a rule reload from the app.

These rules do not block entire sites, general ads, network requests, or video playback. Page changes can stop selectors from matching. An enabled extension does not prove the rules still work. QuietWeb does not read browsing history.


## Support and privacy URLs

- **Support URL:** https://cjs.vn/mac-app-support/
- **Privacy policy URL:** https://cjs.vn/mac-app-privacy/
- Both public pages returned HTTP 200 on 2026-12-07. The source pages are in cjs.vn commit `b2fffb04ad4f4b56c083c3d3ba953cb1375553fc`. This verifies page availability; it does not verify the current App Store Connect record.

## Fields still open

**Keywords (100-byte field):** Not ready. Apple Ads popularity and trademark/competitor checks are incomplete. Do not upload candidate terms as final keywords.

**Unranked candidate terms for research only:** Safari blocker, feed blocker, content blocker, hide recommendations, shorts

**Primary category:** Not approved. Confirm the category in App Store Connect and align it with the Xcode category.

**Price and availability:** Not approved. The price in PRODUCT.md is a hypothesis, not a release decision.

**Screenshots and previews:** Not captured. Use actual candidate-build screens after native QA; concept art is not a product screenshot.

**Privacy labels and age rating:** Not completed against the exact candidate build. Privacy label answer since 2026-12-19 (TelemetryKit): Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID); not used to track. See [docs/TELEMETRY.md](../../docs/TELEMETRY.md).

**App Review notes:** Not ready. Add verified, app-specific test steps and limitations before submission.

This draft records copy only. It does not authorize publication.

## Next version (0.1.1) — localized listing drafts (not native-reviewed)

Drafted by the mac-improve run 20261215-QuietWeb. The six new locales (zh-Hant, nl-NL, pl, tr, sv, id) and the feature lines in What's New were added by mac-improve run 20261219-0438. Both are still machine-drafted and not native-reviewed. Not pushed to App Store Connect; 0.1.0 is in review. Translations are machine-drafted and must be checked by a native speaker before upload.

Counts: name and subtitle in characters (limit 30); promotional text in characters (limit 170); keywords in UTF-8 bytes (limit 100); description and What's New in characters (description limit 4000).

### en-US

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (26/30): Hide selected Safari feeds
- **Promotional text** (159/170): Choose YouTube or Social shortcuts, enable the pack in Safari, and hide selected recommendation links with bundled CSS rules. Check Safari's status and reload.
- **Keywords** (95/100 bytes): Safari content blocker,hide recommendations,hide Shorts,feed blocker,social focus,quiet web,Mac
- **Description** (482/4000):

  Choose the YouTube or Social shortcuts pack, then enable it in Safari. The bundled content blockers hide selected recommendation and discovery links using CSS rules. Check Safari's reported extension status and request a rule reload from the app.

  These rules do not block entire sites, general ads, network requests, or video playback. Page changes can stop selectors from matching. An enabled extension does not prove the rules still work. QuietWeb does not read browsing history.

- **What's New** (751/4000):

  - Rule Pack menu with keyboard shortcuts: YouTube (⌘1), Social shortcuts (⌘2), Check status (⌘R) and Reload rules (⇧⌘R).
  - Safari extension status is shown with a symbol and a word, with VoiceOver labels and a spoken status sentence.
  - Instructions name the selected extension.
  - Open in Safari Settings (⌥⌘,) asks Safari to open the extension's settings pane.
  - Packs in Safari shows the state Safari reports for each rule pack.
  - QuietWeb checks the Safari state again when you return from Safari.
  - Safari's extension descriptions are now localized.
  - Interface available in German, Spanish, French, Italian, Japanese, Korean, Portuguese (Brazil), Vietnamese, Simplified Chinese, Traditional Chinese, Dutch, Polish, Turkish, Swedish and Indonesian.

### de-DE

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (23/30): Safari-Feeds ausblenden
- **Promotional text** (160/170): Wählen Sie das YouTube- oder Social-Paket, aktivieren Sie es in Safari und blenden Sie ausgewählte Empfehlungen per CSS-Regeln aus. Status prüfen und neu laden.
- **Keywords** (93/100 bytes): Safari-Inhaltsblocker,Empfehlungen ausblenden,Shorts ausblenden,Feed-Blocker,Social-Fokus,Mac
- **Description** (570/4000):

  Wählen Sie das YouTube- oder das Paket „Social-Verknüpfungen“, aktivieren Sie es in Safari und blenden Sie ausgewählte Empfehlungen und Entdeckungslinks mit gebündelten CSS-Regeln aus. Prüfen Sie den von Safari gemeldeten Erweiterungsstatus und fordern Sie ein Neuladen der Regeln an.

  Die Regeln blockieren keine ganzen Websites, keine allgemeine Werbung, keine Netzwerkanfragen und keine Videowiedergabe. Seitenänderungen können Selektoren unwirksam machen. Eine aktivierte Erweiterung beweist nicht, dass die Regeln noch greifen. QuietWeb liest keinen Browserverlauf.

- **What's New** (895/4000):

  - Regelpaket-Menü mit Tastenkürzeln: YouTube (⌘1), Social-Verknüpfungen (⌘2), Status prüfen (⌘R) und Regeln neu laden (⇧⌘R).
  - Der Status der Safari-Erweiterung wird als Symbol und Wort angezeigt, mit VoiceOver-Beschriftungen und gesprochenem Statussatz.
  - Die Anleitung nennt die ausgewählte Erweiterung.
  - „In Safari-Einstellungen öffnen“ (⌥⌘,) bittet Safari, den Einstellungsbereich der Erweiterung zu öffnen.
  - „Pakete in Safari“ zeigt den von Safari gemeldeten Status jedes Regelpakets.
  - QuietWeb prüft den Status in Safari erneut, wenn Sie aus Safari zurückkehren.
  - Die Beschreibungen der Safari-Erweiterungen sind jetzt lokalisiert.
  - Oberfläche auf Deutsch, Spanisch, Französisch, Italienisch, Japanisch, Koreanisch, Portugiesisch (Brasilien), Vietnamesisch, Chinesisch (vereinfacht), Chinesisch (traditionell), Niederländisch, Polnisch, Türkisch, Schwedisch und Indonesisch verfügbar.

### es-ES

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (23/30): Ocultar feeds de Safari
- **Promotional text** (159/170): Elija el paquete de YouTube o Atajos sociales, actívelo en Safari y oculte enlaces de recomendaciones con reglas CSS incluidas. Compruebe el estado y recargue.
- **Keywords** (90/100 bytes): bloqueador Safari,ocultar recomendaciones,ocultar Shorts,bloquear feeds,enfoque social,Mac
- **Description** (562/4000):

  Elija el paquete de YouTube o Atajos sociales, actívelo en Safari y oculte enlaces de recomendaciones y descubrimiento seleccionados mediante reglas CSS incluidas. Compruebe el estado de la extensión que informa Safari y solicite una recarga de las reglas.

  Las reglas no bloquean sitios completos, anuncios generales, solicitudes de red ni la reproducción de vídeo. Los cambios en las páginas pueden dejar de coincidir con los selectores. Que una extensión esté activada no demuestra que las reglas sigan funcionando. QuietWeb no lee el historial de navegación.

- **What's New** (830/4000):

  - Menú Paquete de reglas con atajos: YouTube (⌘1), Atajos sociales (⌘2), Comprobar estado (⌘R) y Recargar reglas (⇧⌘R).
  - El estado de la extensión de Safari se muestra con símbolo y palabra, con etiquetas de VoiceOver y una frase hablada.
  - Las instrucciones nombran la extensión seleccionada.
  - «Abrir en los ajustes de Safari» (⌥⌘,) pide a Safari que abra el panel de ajustes de la extensión.
  - «Paquetes en Safari» muestra el estado que informa Safari para cada paquete de reglas.
  - QuietWeb vuelve a comprobar el estado de Safari cuando regresa desde Safari.
  - Las descripciones de las extensiones de Safari ya están localizadas.
  - Interfaz disponible en alemán, español, francés, italiano, japonés, coreano, portugués (Brasil), vietnamita, chino simplificado, chino tradicional, neerlandés, polaco, turco, sueco e indonesio.

### fr-FR

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (30/30): Masquer des flux Safari ciblés
- **Promotional text** (170/170): Choisissez YouTube ou Raccourcis sociaux, activez le paquet dans Safari et masquez des liens de recommandation avec les règles CSS incluses. Vérifiez l’état et rechargez.
- **Keywords** (92/100 bytes): bloqueur contenu Safari,masquer recommandations,masquer Shorts,bloquer flux,focus social,Mac
- **Description** (577/4000):

  Choisissez le paquet YouTube ou Raccourcis sociaux, activez-le dans Safari et masquez des liens de recommandation et de découverte sélectionnés grâce aux règles CSS incluses. Vérifiez l’état de l’extension signalé par Safari et demandez un rechargement des règles.

  Ces règles ne bloquent ni des sites entiers, ni les publicités générales, ni les requêtes réseau, ni la lecture vidéo. Une modification des pages peut empêcher les sélecteurs de correspondre. Une extension activée ne prouve pas que les règles fonctionnent encore. QuietWeb ne lit pas l’historique de navigation.

- **What's New** (869/4000):

  - Menu Paquet de règles avec raccourcis : YouTube (⌘1), Raccourcis sociaux (⌘2), Vérifier l’état (⌘R) et Recharger les règles (⇧⌘R).
  - L’état de l’extension Safari est affiché avec un symbole et un mot, des libellés VoiceOver et une phrase d’état lue.
  - Les instructions nomment l’extension sélectionnée.
  - Le bouton « Ouvrir dans les réglages de Safari » (⌥⌘,) demande à Safari d’ouvrir le volet des réglages de l’extension.
  - « Paquets dans Safari » affiche l’état signalé par Safari pour chaque paquet de règles.
  - QuietWeb vérifie à nouveau l’état de Safari lorsque vous revenez de Safari.
  - Les descriptions des extensions Safari sont désormais localisées.
  - Interface disponible en allemand, espagnol, français, italien, japonais, coréen, portugais (Brésil), vietnamien, chinois simplifié, chinois traditionnel, néerlandais, polonais, turc, suédois et indonésien.

### it

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (20/30): Nascondi feed Safari
- **Promotional text** (157/170): Scegli il pacchetto YouTube o Scorciatoie social, abilitalo in Safari e nascondi i link ai consigli con le regole CSS incluse. Controlla lo stato e ricarica.
- **Keywords** (86/100 bytes): blocco contenuti Safari,nascondi consigli,nascondi Shorts,blocca feed,focus social,Mac
- **Description** (536/4000):

  Scegli il pacchetto YouTube o Scorciatoie social, abilitalo in Safari e nascondi link selezionati a consigli e scoperte usando le regole CSS incluse. Controlla lo stato dell’estensione segnalato da Safari e richiedi una ricarica delle regole.

  Le regole non bloccano interi siti, annunci generici, richieste di rete o la riproduzione video. Le modifiche alle pagine possono rendere i selettori non più corrispondenti. Un’estensione abilitata non dimostra che le regole funzionino ancora. QuietWeb non legge la cronologia di navigazione.

- **What's New** (854/4000):

  - Menu Pacchetto di regole con scorciatoie: YouTube (⌘1), Scorciatoie social (⌘2), Controlla stato (⌘R) e Ricarica regole (⇧⌘R).
  - Lo stato dell’estensione Safari è mostrato con simbolo e parola, etichette VoiceOver e una frase di stato letta.
  - Le istruzioni indicano l’estensione selezionata.
  - Il pulsante «Apri nelle impostazioni di Safari» (⌥⌘,) chiede a Safari di aprire il pannello impostazioni dell’estensione.
  - «Pacchetti in Safari» mostra lo stato segnalato da Safari per ogni pacchetto di regole.
  - QuietWeb ricontrolla lo stato di Safari quando torni da Safari.
  - Le descrizioni delle estensioni di Safari sono ora localizzate.
  - Interfaccia disponibile in tedesco, spagnolo, francese, italiano, giapponese, coreano, portoghese (Brasile), vietnamita, cinese semplificato, cinese tradizionale, olandese, polacco, turco, svedese e indonesiano.

### ja

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (19/30): Safari のフィードを選んで非表示
- **Promotional text** (91/170): YouTube またはソーシャルショートカットのパックを選び、Safari で有効にすると、同梱の CSS ルールで選んだおすすめリンクを隠せます。状態の確認と再読み込みも可能です。
- **Keywords** (95/100 bytes): Safari,コンテンツブロッカー,おすすめ非表示,Shorts,フィードブロック,Mac
- **Description** (264/4000):

  YouTube またはソーシャルショートカットのパックを選び、Safari で有効にすると、同梱のコンテンツブロッカーが CSS ルールで選んだおすすめリンクや探索リンクを隠します。Safari が報告する機能拡張の状態を確認し、アプリからルールの再読み込みを要求できます。

  これらのルールはサイト全体、一般的な広告、ネットワーク要求、動画の再生をブロックしません。ページの変更によりセレクターが一致しなくなる場合があります。機能拡張が有効でもルールが機能しているとは限りません。QuietWeb は閲覧履歴を読み取りません。

- **What's New** (439/4000):

  - ルールパックメニューとキーボードショートカット: YouTube（⌘1）、ソーシャルショートカット（⌘2）、状態を確認（⌘R）、ルールを再読み込み（⇧⌘R）。
  - Safari 機能拡張の状態を記号と語で表示し、VoiceOver ラベルと読み上げ文を追加。
  - 手順に選択中の機能拡張名を表示。
  - 「Safari の設定を開く」ボタン（⌥⌘,）は、Safari に機能拡張の設定パネルを開くよう求めます。
  - 「Safari 内のパック」には、各ルールパックについて Safari が報告した状態が表示されます。
  - Safari から戻ると、QuietWeb は Safari 上の状態を再確認します。
  - Safari 機能拡張の説明文が多言語化されました。
  - ドイツ語、スペイン語、フランス語、イタリア語、日本語、韓国語、ポルトガル語（ブラジル）、ベトナム語、簡体字中国語、繁体字中国語、オランダ語、ポーランド語、トルコ語、スウェーデン語、インドネシア語に対応。

### ko

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (16/30): Safari 피드 선택 숨기기
- **Promotional text** (93/170): YouTube 또는 소셜 바로가기 팩을 선택해 Safari에서 켜면 포함된 CSS 규칙으로 선택한 추천 링크를 숨깁니다. 상태 확인과 규칙 다시 불러오기도 지원합니다.
- **Keywords** (85/100 bytes): Safari,콘텐츠 차단기,추천 숨기기,Shorts 숨기기,피드 차단,집중,Mac
- **Description** (292/4000):

  YouTube 또는 소셜 바로가기 팩을 선택해 Safari에서 켜면 포함된 콘텐츠 차단기가 CSS 규칙으로 선택한 추천 및 탐색 링크를 숨깁니다. Safari가 보고한 확장 프로그램 상태를 확인하고 앱에서 규칙 다시 불러오기를 요청할 수 있습니다.

  이 규칙은 사이트 전체, 일반 광고, 네트워크 요청 또는 동영상 재생을 차단하지 않습니다. 페이지가 바뀌면 선택자가 더 이상 일치하지 않을 수 있습니다. 확장 프로그램이 활성화되어 있어도 규칙이 계속 작동한다는 뜻은 아닙니다. QuietWeb은 방문 기록을 읽지 않습니다.

- **What's New** (481/4000):

  - 규칙 팩 메뉴와 키보드 단축키: YouTube(⌘1), 소셜 바로가기(⌘2), 상태 확인(⌘R), 규칙 다시 불러오기(⇧⌘R).
  - Safari 확장 프로그램 상태를 기호와 단어로 표시하고 VoiceOver 라벨과 읽어 주는 상태 문장을 추가했습니다.
  - 안내 문구에 선택한 확장 프로그램 이름을 표시합니다.
  - ‘Safari 설정에서 열기’ 버튼(⌥⌘,)은 Safari에 확장 프로그램의 설정 패널을 열도록 요청합니다.
  - ‘Safari의 팩’에는 각 규칙 팩에 대해 Safari가 보고한 상태가 표시됩니다.
  - Safari에서 돌아오면 QuietWeb이 Safari 상태를 다시 확인합니다.
  - Safari 확장 프로그램 설명이 이제 현지화되었습니다.
  - 독일어, 스페인어, 프랑스어, 이탈리아어, 일본어, 한국어, 포르투갈어(브라질), 베트남어, 중국어(간체), 중국어(번체), 네덜란드어, 폴란드어, 튀르키예어, 스웨덴어, 인도네시아어를 지원합니다.

### pt-BR

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (22/30): Oculte feeds do Safari
- **Promotional text** (160/170): Escolha o pacote YouTube ou Atalhos sociais, ative no Safari e oculte links de recomendação com regras CSS incluídas. Verifique o estado e recarregue as regras.
- **Keywords** (87/100 bytes): bloqueador Safari,ocultar recomendações,ocultar Shorts,bloquear feeds,foco social,Mac
- **Description** (536/4000):

  Escolha o pacote YouTube ou Atalhos sociais, ative-o no Safari e oculte links selecionados de recomendações e descoberta usando regras CSS incluídas. Verifique o estado da extensão informado pelo Safari e solicite uma recarga das regras no app.

  Estas regras não bloqueiam sites inteiros, anúncios gerais, solicitações de rede nem a reprodução de vídeo. Mudanças nas páginas podem fazer os seletores pararem de corresponder. Uma extensão ativada não prova que as regras continuam funcionando. O QuietWeb não lê o histórico de navegação.

- **What's New** (817/4000):

  - Menu Pacote de regras com atalhos: YouTube (⌘1), Atalhos sociais (⌘2), Verificar status (⌘R) e Recarregar regras (⇧⌘R).
  - O estado da extensão do Safari aparece com símbolo e palavra, rótulos de VoiceOver e uma frase de status falada.
  - As instruções nomeiam a extensão selecionada.
  - O botão «Abrir nos ajustes do Safari» (⌥⌘,) pede ao Safari que abra o painel de ajustes da extensão.
  - «Pacotes no Safari» mostra o estado informado pelo Safari para cada pacote de regras.
  - O QuietWeb verifica o estado no Safari de novo quando você volta do Safari.
  - As descrições das extensões do Safari agora estão localizadas.
  - Interface disponível em alemão, espanhol, francês, italiano, japonês, coreano, português (Brasil), vietnamita, chinês simplificado, chinês tradicional, holandês, polonês, turco, sueco e indonésio.

### vi

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (27/30): Ẩn nguồn cấp Safari đã chọn
- **Promotional text** (147/170): Chọn gói YouTube hoặc Lối tắt mạng xã hội, bật trong Safari và ẩn liên kết đề xuất bằng quy tắc CSS đi kèm. Kiểm tra trạng thái và tải lại quy tắc.
- **Keywords** (82/100 bytes): chặn nội dung Safari,ẩn đề xuất,ẩn Shorts,chặn feed,tập trung,Mac
- **Description** (471/4000):

  Chọn gói YouTube hoặc Lối tắt mạng xã hội, bật trong Safari rồi ẩn các liên kết đề xuất và khám phá đã chọn bằng quy tắc CSS đi kèm. Kiểm tra trạng thái tiện ích do Safari báo cáo và yêu cầu tải lại quy tắc ngay trong ứng dụng.

  Các quy tắc này không chặn toàn bộ trang web, quảng cáo nói chung, yêu cầu mạng hay phát video. Thay đổi trên trang có thể khiến bộ chọn ngừng khớp. Tiện ích đã bật không chứng minh quy tắc vẫn hoạt động. QuietWeb không đọc lịch sử duyệt web.

- **What's New** (731/4000):

  - Menu Gói quy tắc với phím tắt: YouTube (⌘1), Lối tắt mạng xã hội (⌘2), Kiểm tra trạng thái (⌘R) và Tải lại quy tắc (⇧⌘R).
  - Trạng thái tiện ích Safari hiển thị bằng ký hiệu và từ, có nhãn VoiceOver và câu trạng thái đọc thành tiếng.
  - Hướng dẫn nêu tên tiện ích đang chọn.
  - Nút «Mở trong cài đặt Safari» (⌥⌘,) yêu cầu Safari mở bảng cài đặt của tiện ích.
  - «Gói trong Safari» hiển thị trạng thái mà Safari báo cáo cho từng gói quy tắc.
  - QuietWeb kiểm tra lại trạng thái Safari khi bạn quay lại từ Safari.
  - Mô tả tiện ích Safari giờ đã được bản địa hóa.
  - Giao diện có tiếng Đức, Tây Ban Nha, Pháp, Ý, Nhật, Hàn, Bồ Đào Nha (Brazil), Việt, Trung (giản thể), Trung (phồn thể), Hà Lan, Ba Lan, Thổ Nhĩ Kỳ, Thụy Điển và Indonesia.

### zh-Hans

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (16/30): 隐藏选定的 Safari 信息流
- **Promotional text** (81/170): 选择 YouTube 或社交快捷入口规则包并在 Safari 中启用，用内置 CSS 规则隐藏选定的推荐链接。可查看 Safari 报告的状态并请求重新加载规则。
- **Keywords** (89/100 bytes): Safari,内容拦截器,隐藏推荐,隐藏 Shorts,屏蔽信息流,专注,减少分心,Mac
- **Description** (181/4000):

  选择 YouTube 或社交快捷入口规则包并在 Safari 中启用，内置内容拦截器会用 CSS 规则隐藏选定的推荐和探索链接。您可以查看 Safari 报告的扩展状态，并在应用中请求重新加载规则。

  这些规则不会阻止整个网站、一般广告、网络请求或视频播放。页面更改可能导致选择器不再匹配。扩展已启用并不证明规则仍然有效。QuietWeb 不会读取浏览历史记录。

- **What's New** (350/4000):

  - 规则包菜单与键盘快捷键：YouTube（⌘1）、社交快捷入口（⌘2）、检查状态（⌘R）、重新加载规则（⇧⌘R）。
  - 以符号和文字显示 Safari 扩展状态，并提供 VoiceOver 标签和朗读状态句子。
  - 说明文字会写出当前选择的扩展名称。
  - “在 Safari 设置中打开”按钮（⌥⌘,）会请求 Safari 打开该扩展的设置面板。
  - “Safari 中的规则包”显示 Safari 为每个规则包报告的状态。
  - 从 Safari 返回时，QuietWeb 会重新检查 Safari 中的状态。
  - Safari 扩展的说明现已本地化。
  - 界面支持德语、西班牙语、法语、意大利语、日语、韩语、葡萄牙语（巴西）、越南语、简体中文、繁体中文、荷兰语、波兰语、土耳其语、瑞典语和印尼语。

### zh-Hant

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (16/30): 隱藏選定的 Safari 資訊流
- **Promotional text** (77/170): 選擇 YouTube 或社群捷徑規則包並在 Safari 中啟用，以內建 CSS 規則隱藏選定的推薦連結。可查看 Safari 回報的狀態並重新載入規則。
- **Keywords** (76/100 bytes): Safari,內容阻擋器,隱藏推薦,隱藏 Shorts,阻擋資訊流,專注,Mac
- **Description** (182/4000):

  選擇 YouTube 或社群捷徑規則包並在 Safari 中啟用，內建內容阻擋器會以 CSS 規則隱藏選定的推薦與探索連結。您可以查看 Safari 回報的延伸功能狀態，並在應用程式中要求重新載入規則。

  這些規則不會封鎖整個網站、一般廣告、網路請求或影片播放。頁面變更可能使選擇器不再符合。延伸功能已啟用並不代表規則仍然有效。QuietWeb 不會讀取瀏覽紀錄。

- **What's New** (353/4000):

  - 規則包選單與鍵盤快速鍵：YouTube（⌘1）、社群捷徑（⌘2）、檢查狀態（⌘R）與重新載入規則（⇧⌘R）。
  - Safari 延伸功能狀態以符號與文字顯示，並提供 VoiceOver 標籤與朗讀的狀態句。
  - 說明文字會列出目前選取的延伸功能名稱。
  - 「在 Safari 設定中打開」按鈕（⌥⌘,）會請 Safari 打開該延伸功能的設定面板。
  - 「Safari 中的規則包」會顯示 Safari 為兩個規則包回報的狀態。
  - 從 Safari 返回時，QuietWeb 會重新檢查 Safari 狀態。
  - Safari 延伸功能的說明現已本地化。
  - 介面支援德文、西班牙文、法文、義大利文、日文、韓文、葡萄牙文（巴西）、越南文、簡體中文、繁體中文、荷蘭文、波蘭文、土耳其文、瑞典文與印尼文。

### nl-NL

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (29/30): Geselecteerde feeds verbergen
- **Promotional text** (167/170): Kies het YouTube- of Sociale snelkoppelingen-pakket, zet het in Safari aan en verberg geselecteerde aanbevelingen met CSS-regels. Controleer de status en laad opnieuw.
- **Keywords** (92/100 bytes): Safari contentblocker,verberg aanbevelingen,verberg Shorts,feeds blokkeren,sociale focus,Mac
- **Description** (557/4000):

  Kies het YouTube- of Sociale snelkoppelingen-pakket, zet het aan in Safari en verberg geselecteerde aanbevelings- en ontdekkingslinks met meegeleverde CSS-regels. Controleer de door Safari gemelde status van de extensie en vraag in de app om opnieuw laden van de regels.

  Deze regels blokkeren geen hele sites, algemene advertenties, netwerkverzoeken of videoweergave. Wijzigingen in pagina’s kunnen ervoor zorgen dat selectors niet meer overeenkomen. Een ingeschakelde extensie bewijst niet dat de regels nog werken. QuietWeb leest geen browsegeschiedenis.

- **What's New** (864/4000):

  - Regelpakketmenu met sneltoetsen: YouTube (⌘1), Sociale snelkoppelingen (⌘2), Status controleren (⌘R) en Regels opnieuw laden (⇧⌘R).
  - De status van de Safari-extensie wordt getoond met een symbool en een woord, met VoiceOver-labels en een uitgesproken statuszin.
  - De instructies noemen de geselecteerde extensie.
  - De knop „Open in Safari-instellingen“ (⌥⌘,) vraagt Safari het instellingenvenster van de extensie te openen.
  - „Pakketten in Safari“ toont de door Safari gemelde status van beide regelpakketten.
  - QuietWeb controleert de Safari-status opnieuw wanneer u terugkeert uit Safari.
  - Beschrijvingen van Safari-extensies zijn nu gelokaliseerd.
  - Interface beschikbaar in Duits, Spaans, Frans, Italiaans, Japans, Koreaans, Portugees (Brazilië), Vietnamees, Chinees (vereenvoudigd), Chinees (traditioneel), Nederlands, Pools, Turks, Zweeds en Indonesisch.

### pl

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (27/30): Ukryj wybrane kanały Safari
- **Promotional text** (163/170): Wybierz pakiet YouTube lub Skróty do mediów społecznościowych, włącz go w Safari i ukryj wybrane rekomendacje regułami CSS. Sprawdź stan i załaduj reguły ponownie.
- **Keywords** (86/100 bytes): blokada treści Safari,ukryj rekomendacje,ukryj Shorts,blokada kanałów,skupienie,Mac
- **Description** (528/4000):

  Wybierz pakiet YouTube lub Skróty do mediów społecznościowych, włącz go w Safari i ukryj wybrane linki rekomendacji oraz odkrywania za pomocą wbudowanych reguł CSS. Sprawdź stan rozszerzenia zgłoszony przez Safari i poproś aplikację o ponowne załadowanie reguł.

  Te reguły nie blokują całych witryn, ogólnych reklam, żądań sieciowych ani odtwarzania wideo. Zmiany na stronach mogą sprawić, że selektory przestaną pasować. Włączone rozszerzenie nie dowodzi, że reguły nadal działają. QuietWeb nie odczytuje historii przeglądania.

- **What's New** (864/4000):

  - Menu Pakiet reguł ze skrótami klawiszowymi: YouTube (⌘1), Skróty do mediów społecznościowych (⌘2), Sprawdź stan (⌘R) i Załaduj reguły ponownie (⇧⌘R).
  - Stan rozszerzenia Safari jest pokazany symbolem i słowem, z etykietami VoiceOver i wypowiadanym zdaniem o stanie.
  - Instrukcje podają nazwę wybranego rozszerzenia.
  - Przycisk „Otwórz w ustawieniach Safari” (⌥⌘,) prosi Safari o otwarcie panelu ustawień rozszerzenia.
  - „Pakiety w Safari” pokazuje stan zgłoszony przez Safari dla obu pakietów reguł.
  - QuietWeb ponownie sprawdza stan Safari po powrocie z Safari.
  - Opisy rozszerzeń Safari są teraz zlokalizowane.
  - Interfejs dostępny w językach: niemieckim, hiszpańskim, francuskim, włoskim, japońskim, koreańskim, portugalskim (brazylijskim), wietnamskim, chińskim uproszczonym, chińskim tradycyjnym, niderlandzkim, polskim, tureckim, szwedzkim i indonezyjskim.

### tr

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (30/30): Seçili Safari akışlarını gizle
- **Promotional text** (168/170): YouTube veya Sosyal kısayollar paketini seçin, Safari'de etkinleştirin ve CSS kurallarıyla seçili önerileri gizleyin. Durumu kontrol edin ve kuralları yeniden yükleyin.
- **Keywords** (89/100 bytes): Safari içerik engelleyici,önerileri gizle,Shorts gizle,akış engelleme,sosyal odak,Mac
- **Description** (520/4000):

  YouTube veya Sosyal kısayollar paketini seçin, Safari'de etkinleştirin; paketle gelen içerik engelleyiciler seçili öneri ve keşif bağlantılarını CSS kurallarıyla gizler. Safari'nin bildirdiği uzantı durumunu kontrol edin ve uygulamadan kuralların yeniden yüklenmesini isteyin.

  Bu kurallar tüm siteleri, genel reklamları, ağ isteklerini veya video oynatmayı engellemez. Sayfa değişiklikleri seçicilerin eşleşmesini durdurabilir. Etkin bir uzantı, kuralların hâlâ çalıştığını kanıtlamaz. QuietWeb tarama geçmişini okumaz.

- **What's New** (840/4000):

  - Kural Paketi menüsü ve klavye kısayolları: YouTube (⌘1), Sosyal kısayollar (⌘2), Durumu kontrol et (⌘R) ve Kuralları yeniden yükle (⇧⌘R).
  - Safari uzantı durumu bir simge ve bir sözcükle gösterilir; VoiceOver etiketleri ve sesli durum cümlesi içerir.
  - Yönergeler seçili uzantının adını gösterir.
  - „Safari Ayarları'nda aç“ düğmesi (⌥⌘,) Safari'den uzantının ayarlar bölmesini açmasını ister.
  - „Safari'deki paketler“, iki kural paketinin de Safari'nin bildirdiği durumunu gösterir.
  - Safari'den döndüğünüzde QuietWeb Safari durumunu yeniden kontrol eder.
  - Safari uzantılarının açıklamaları artık yerelleştirildi.
  - Arayüz şu dillerde kullanılabilir: Almanca, İspanyolca, Fransızca, İtalyanca, Japonca, Korece, Portekizce (Brezilya), Vietnamca, Basitleştirilmiş Çince, Geleneksel Çince, Hollandaca, Lehçe, Türkçe, İsveççe ve Endonezyaca.

### sv

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (24/30): Dölj valda Safari-flöden
- **Promotional text** (166/170): Välj paketet YouTube eller Sociala genvägar, aktivera det i Safari och dölj valda rekommendationslänkar med CSS-regler. Kontrollera statusen och läs in reglerna igen.
- **Keywords** (98/100 bytes): Safari-innehållsblockerare,dölj rekommendationer,dölj Shorts,flödesblockerare,social fokus,Mac
- **Description** (519/4000):

  Välj paketet YouTube eller Sociala genvägar, aktivera det i Safari och dölj valda rekommendations- och upptäcktslänkar med medföljande CSS-regler. Kontrollera tilläggets status som Safari rapporterar och begär att reglerna läses in igen från appen.

  Reglerna blockerar inte hela webbplatser, allmänna annonser, nätverksbegäranden eller videouppspelning. Ändringar på sidorna kan göra att selektorerna slutar matcha. Ett aktiverat tillägg visar inte att reglerna fortfarande fungerar. QuietWeb läser inte webbhistoriken.

- **What's New** (840/4000):

  - Menyn Regelpaket med tangentbordsgenvägar: YouTube (⌘1), Sociala genvägar (⌘2), Kontrollera status (⌘R) och Läs in regler igen (⇧⌘R).
  - Statusen för Safari-tillägget visas med en symbol och ett ord, med VoiceOver-etiketter och en uppläst statusmening.
  - Anvisningarna anger namnet på det valda tillägget.
  - Knappen „Öppna i Safari-inställningarna“ (⌥⌘,) ber Safari att öppna tilläggets inställningsruta.
  - „Paket i Safari“ visar den status Safari rapporterar för båda regelpaketen.
  - QuietWeb kontrollerar Safari-statusen igen när du återvänder från Safari.
  - Beskrivningarna av Safari-tillägg är nu lokaliserade.
  - Gränssnittet finns på tyska, spanska, franska, italienska, japanska, koreanska, portugisiska (Brasilien), vietnamesiska, förenklad kinesiska, traditionell kinesiska, nederländska, polska, turkiska, svenska och indonesiska.

### id

- **Name** (16/30): QuietWeb for Mac
- **Subtitle** (25/30): Sembunyikan feed terpilih
- **Promotional text** (170/170): Pilih paket YouTube atau Pintasan sosial, aktifkan di Safari, lalu sembunyikan tautan rekomendasi terpilih dengan aturan CSS bawaan. Periksa status dan muat ulang aturan.
- **Keywords** (95/100 bytes): pemblokir konten Safari,sembunyikan rekomendasi,sembunyikan Shorts,blokir feed,fokus sosial,Mac
- **Description** (503/4000):

  Pilih paket YouTube atau Pintasan sosial, aktifkan di Safari, lalu sembunyikan tautan rekomendasi dan penjelajahan terpilih menggunakan aturan CSS bawaan. Periksa status ekstensi yang dilaporkan Safari dan minta aplikasi memuat ulang aturan.

  Aturan ini tidak memblokir seluruh situs, iklan umum, permintaan jaringan, atau pemutaran video. Perubahan halaman dapat membuat selektor berhenti cocok. Ekstensi yang aktif tidak membuktikan aturan masih berfungsi. QuietWeb tidak membaca riwayat penjelajahan.

- **What's New** (803/4000):

  - Menu Paket Aturan dengan pintasan keyboard: YouTube (⌘1), Pintasan sosial (⌘2), Periksa status (⌘R), dan Muat ulang aturan (⇧⌘R).
  - Status ekstensi Safari ditampilkan dengan simbol dan kata, dengan label VoiceOver serta kalimat status yang dibacakan.
  - Petunjuk menyebutkan nama ekstensi yang dipilih.
  - Tombol „Buka di Pengaturan Safari“ (⌥⌘,) meminta Safari membuka panel pengaturan ekstensi.
  - „Paket di Safari“ menampilkan status yang dilaporkan Safari untuk kedua paket aturan.
  - QuietWeb memeriksa ulang status Safari saat Anda kembali dari Safari.
  - Deskripsi ekstensi Safari kini dilokalkan.
  - Antarmuka tersedia dalam bahasa Jerman, Spanyol, Prancis, Italia, Jepang, Korea, Portugis (Brasil), Vietnam, Tionghoa sederhana, Tionghoa tradisional, Belanda, Polandia, Turki, Swedia, dan Indonesia.
