# Stage Cue for Mac — Mac App Store listing draft

**Status:** English (US) copy and primary category synced to App Store Connect on 2026-12-08; no build attached; not submitted.
**Locale:** en-US.  
**Source:** [PRODUCT.md](PRODUCT.md) and [DESIGN.md](DESIGN.md).  
**Primary App Store category:** Productivity (`PRODUCTIVITY`), mapped from `LSApplicationCategoryType` and read back on 2026-12-08.
**Age rating:** 4+ (`FOUR_PLUS` read back from ASC on 2026-12-08); draft declaration, review before submission.
**Name check:** Authenticated App Store Connect readback on 2026-12-08 matched the en-US name, subtitle, description, support URL and privacy URL to this draft.

## Customer-facing copy

**App name (17/30 characters):** Stage Cue for Mac

**Subtitle (28/30 characters):** Time cues from a run of show

**Promotional text:** Not set. No current promotion is approved.

**Description (334/4000 characters):**

Load a run-of-show CSV, track cues, and control a timer from the operator window. Open a separate confidence monitor window to show the current cue and time.

The monitor is an app window. Stage Cue does not verify external-display connection, NDI/OBS output, or what another app presents. Test your display setup before a live event.


## Support and privacy URLs

- **Support URL:** https://cjs.vn/mac-app-support/
- **Privacy policy URL:** https://cjs.vn/mac-app-privacy/
- Both public pages returned HTTP 200 on 2026-12-07. The source pages are in cjs.vn commit `b2fffb04ad4f4b56c083c3d3ba953cb1375553fc`. This verifies page availability; it does not verify the current App Store Connect record.

## Fields still open

**Keywords (100-byte field):** Not ready. Apple Ads popularity and trademark/competitor checks are incomplete. Do not upload candidate terms as final keywords.

**Unranked candidate terms for research only:** show timer, run of show, cue timer, speaker timer, event timer

**Primary category:** Not approved. Confirm the category in App Store Connect and align it with the Xcode category.

**Price and availability:** Not approved. The price in PRODUCT.md is a hypothesis, not a release decision.

**Screenshots and previews:** Not captured. Use actual candidate-build screens after native QA; concept art is not a product screenshot.

**Privacy labels and age rating:** Not completed against the exact candidate build. Privacy label answer since 2026-12-19 (TelemetryKit): Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID); not used to track. See [docs/TELEMETRY.md](../../docs/TELEMETRY.md).

**App Review notes:** Not ready. Add verified, app-specific test steps and limitations before submission.

This draft records copy only. It does not authorize publication.

## Next version (0.1.1) — localized listing drafts (not native-reviewed)

Drafted by the mac-improve run 20261216-0150-StageCue. Not pushed to App Store Connect; 0.1.0 is in review. Translations are machine-drafted and must be checked by a native speaker before upload.

Counts: name and subtitle in characters (limit 30); promotional text in characters (limit 170); keywords in UTF-8 bytes (limit 100); description and What's New in characters (description limit 4000).

### en-US

- **Name** (17/30): Stage Cue for Mac
- **Subtitle** (28/30): Time cues from a run of show
- **Promotional text** (143/170): Run a live event from a simple cue list: import a CSV, watch the countdown, adjust time and open a separate confidence monitor for the speaker.
- **Keywords** (82/100 bytes): show timer,run of show,cue timer,speaker timer,event timer,countdown,presenter,Mac
- **Description** (420/4000):

  Load a run-of-show CSV, move through cues, and control a countdown from the operator window. Open a separate confidence monitor window to show the current cue and time to a speaker.

  The monitor is an app window. Stage Cue does not verify external-display connection, NDI/OBS output, or what another app presents. Test your display setup before a live event. Cue files stay on this Mac; no account. Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings.

- **What's New** (497/4000):

  - Show menu with shortcuts: Start/Pause (⌘↩), Previous/Next (⌘[ / ⌘]), Reset (⇧⌘R), −30 s (⌘-), +30 s (⌘=), Toggle Blackout (⌘B), Open confidence monitor (⇧⌘M), Import CSV (⌘O) and Export CSV (⌘E).
  - Localized host chrome, cue editor, monitor labels and accessibility sentences in nine languages.
  - VoiceOver cue rows read title, speaker, duration and current-cue state; the clock reads remaining or overtime seconds.
  - CSV headers, default sample cue data and shared engine errors remain English.

### de-DE

- **Name** (17/30): Stage Cue for Mac
- **Subtitle** (29/30): Cues aus dem Ablaufplan timen
- **Promotional text** (164/170): Live-Event mit einer einfachen Cue-Liste steuern: CSV importieren, Countdown verfolgen, Zeit anpassen und einen separaten Vertrauensmonitor für den Sprecher öffnen.
- **Keywords** (86/100 bytes): Show-Timer,Ablaufplan,Cue-Timer,Sprecher-Timer,Event-Timer,Countdown,Präsentation,Mac
- **Description** (463/4000):

  Ablaufplan-CSV laden, durch Cues wechseln und einen Countdown im Bedienerfenster steuern. Einen separaten Vertrauensmonitor öffnen, um dem Sprecher aktuellen Cue und Zeit zu zeigen.

  Der Monitor ist ein App-Fenster. Stage Cue prüft keine externe Displayverbindung, keinen NDI/OBS-Ausgang und nicht, was eine andere App zeigt. Testen Sie die Displayeinrichtung vor einer Live-Veranstaltung. Cue-Dateien bleiben auf diesem Mac; kein Konto. Sendet anonyme Nutzungsstatistiken (App-Starts, Sitzungsdauer) an unseren eigenen Server. Nicht mit Ihnen verknüpft, nicht zum Tracking verwendet. In den Einstellungen abschaltbar.

- **What's New** (530/4000):

  - Show-Menü mit Tastenkürzeln: Start/Pause (⌘↩), Zurück/Weiter (⌘[ / ⌘]), Zurücksetzen (⇧⌘R), −30 s (⌘-), +30 s (⌘=), Abdunklung umschalten (⌘B), Vertrauensmonitor öffnen (⇧⌘M), CSV importieren (⌘O) und CSV exportieren (⌘E).
  - Lokalisierte Oberfläche, Cue-Editor, Monitorbeschriftungen und VoiceOver-Sätze in neun Sprachen.
  - VoiceOver-Cue-Zeilen lesen Titel, Sprecher, Dauer und aktuellen Status; die Uhr liest verbleibende oder überzogene Sekunden.
  - CSV-Header, Standard-Cue-Daten und gemeinsame Engine-Fehler bleiben englisch.

### es-ES

- **Name** (17/30): Stage Cue for Mac
- **Subtitle** (29/30): Tiempos de un guion de evento
- **Promotional text** (159/170): Controle un evento en vivo con una lista de cues: importe un CSV, siga la cuenta atrás, ajuste el tiempo y abra un monitor de confianza aparte para el ponente.
- **Keywords** (75/100 bytes): temporizador show,guion evento,tiempo cues,ponente,evento,cuenta atrás,Mac
- **Description** (478/4000):

  Cargue un CSV de guion, recorra los cues y controle una cuenta atrás desde la ventana del operador. Abra una ventana de monitor de confianza aparte para mostrar al ponente el cue y la hora actuales.

  El monitor es una ventana de la app. Stage Cue no verifica la conexión a pantalla externa, la salida NDI/OBS ni lo que presenta otra app. Pruebe su configuración de pantallas antes de un evento en vivo. Los archivos de cues permanecen en este Mac; sin cuenta. Envía estadísticas de uso anónimas (aperturas de la app, duración de la sesión) a nuestro propio servidor. No vinculadas a usted ni usadas para rastrearle. Puede desactivarlo en Ajustes.

- **What's New** (541/4000):

  - Menú Show con atajos: Iniciar/Pausa (⌘↩), Anterior/Siguiente (⌘[ / ⌘]), Restablecer (⇧⌘R), −30 s (⌘-), +30 s (⌘=), Alternar apagado (⌘B), Abrir monitor de confianza (⇧⌘M), Importar CSV (⌘O) y Exportar CSV (⌘E).
  - Interfaz, editor de cues, etiquetas del monitor y frases de VoiceOver localizadas en nueve idiomas.
  - Las filas de cues de VoiceOver leen título, ponente, duración y estado actual; el reloj lee segundos restantes o de exceso.
  - Los encabezados CSV, los cues de ejemplo y los errores compartidos del motor permanecen en inglés.

### fr-FR

- **Name** (17/30): Stage Cue for Mac
- **Subtitle** (18/30): Minuter un déroulé
- **Promotional text** (162/170): Pilotez un événement avec une liste de cues : importez un CSV, suivez le compte à rebours, ajustez le temps et ouvrez un moniteur de confiance pour l’intervenant.
- **Keywords** (87/100 bytes): minuteur spectacle,déroulé,minuteur cue,intervenant,événement,compte à rebours,Mac
- **Description** (507/4000):

  Chargez un CSV de déroulé, parcourez les cues et contrôlez un compte à rebours depuis la fenêtre opérateur. Ouvrez une fenêtre de moniteur de confiance distincte pour montrer le cue et l’heure actuels à l’intervenant.

  Le moniteur est une fenêtre de l’app. Stage Cue ne vérifie pas la connexion à un écran externe, la sortie NDI/OBS ni ce qu’affiche une autre app. Testez votre installation d’écrans avant un événement en direct. Les fichiers de cues restent sur ce Mac ; aucun compte. Envoie des statistiques d’utilisation anonymes (ouvertures de l’app, durée des sessions) à notre propre serveur. Non associées à vous, non utilisées pour le suivi. Désactivable dans les Réglages.

- **What's New** (572/4000):

  - Menu Show avec raccourcis : Démarrer/Pause (⌘↩), Précédent/Suivant (⌘[ / ⌘]), Réinitialiser (⇧⌘R), −30 s (⌘-), +30 s (⌘=), Basculer le masquage (⌘B), Ouvrir le moniteur de confiance (⇧⌘M), Importer CSV (⌘O) et Exporter CSV (⌘E).
  - Interface, éditeur de cues, libellés du moniteur et phrases VoiceOver localisés en neuf langues.
  - Les lignes de cues VoiceOver lisent titre, intervenant, durée et état courant ; l’horloge lit les secondes restantes ou de dépassement.
  - Les en-têtes CSV, les cues d’exemple par défaut et les erreurs partagées du moteur restent en anglais.

### it

- **Name** (17/30): Stage Cue for Mac
- **Subtitle** (21/30): Tempo di una scaletta
- **Promotional text** (167/170): Gestisci un evento dal vivo con una semplice lista di cue: importa un CSV, segui il conto alla rovescia, regola il tempo e apri un monitor di conferma per il relatore.
- **Keywords** (95/100 bytes): timer show,scaletta spettacolo,timer cue,timer relatore,evento,conto alla rovescia,relatore,Mac
- **Description** (488/4000):

  Carica un CSV di scaletta, scorri i cue e controlla un conto alla rovescia dalla finestra operatore. Apri una finestra separata di monitor di conferma per mostrare al relatore il cue e l’ora correnti.

  Il monitor è una finestra dell’app. Stage Cue non verifica il collegamento a display esterni, l’uscita NDI/OBS né ciò che mostra un’altra app. Verifica la configurazione degli schermi prima di un evento dal vivo. I file dei cue restano su questo Mac; nessun account. Invia statistiche di utilizzo anonime (aperture dell’app, durata delle sessioni) al nostro server. Non collegate a te, non usate per il tracciamento. Puoi disattivarle nelle Impostazioni.

- **What's New** (538/4000):

  - Menu Show con scorciatoie: Avvia/Pausa (⌘↩), Precedente/Successivo (⌘[ / ⌘]), Reimposta (⇧⌘R), −30 s (⌘-), +30 s (⌘=), Attiva/disattiva oscuramento (⌘B), Apri monitor di conferma (⇧⌘M), Importa CSV (⌘O) ed Esporta CSV (⌘E).
  - Interfaccia, editor cue, etichette del monitor e frasi VoiceOver localizzate in nove lingue.
  - Le righe cue VoiceOver leggono titolo, relatore, durata e stato corrente; l’orologio legge secondi rimanenti o oltre.
  - Intestazioni CSV, cue di esempio predefiniti ed errori condivisi del motore restano in inglese.

### ja

- **Name** (17/30): Stage Cue for Mac
- **Subtitle** (14/30): 進行表からキューをタイム管理
- **Promotional text** (80/170): シンプルなキューリストでライブイベントを進行。CSV を読み込み、カウントダウンを確認し、時間を調整し、演者用のコンフィデンスモニターを別ウインドウで開けます。
- **Keywords** (80/100 bytes): ショータイマー,進行表,キュー,カウントダウン,イベント,Mac
- **Description** (237/4000):

  進行表 CSV を読み込み、キューを移動し、オペレータウインドウからカウントダウンを操作します。別のコンフィデンスモニターウインドウを開き、現在のキューと残り時間を演者に表示します。

  モニターはアプリのウインドウです。Stage Cue は外部ディスプレイ接続、NDI/OBS 出力、他のアプリが表示している内容を検証しません。ライブイベント前にディスプレイ構成をテストしてください。キューファイルはこの Mac に残り、アカウントは不要です。匿名の使用状況統計（アプリの起動、セッションの長さ）を当社のサーバへ送信します。あなた個人とは結び付けられず、トラッキングには使用されません。設定でオフにできます。

- **What's New** (292/4000):

  - Show メニューとショートカット: 開始/一時停止（⌘↩）、前/次（⌘[ / ⌘]）、リセット（⇧⌘R）、−30 秒（⌘-）、+30 秒（⌘=）、ブラックアウト切り替え（⌘B）、コンフィデンスモニターを開く（⇧⌘M）、CSV 読み込み（⌘O）、CSV 書き出し（⌘E）。
  - ホスト UI、キューエディタ、モニターラベル、VoiceOver 文を 9 言語でローカライズ。
  - VoiceOver のキュー行はタイトル、演者、時間、現在の状態を読み上げ、時計は残り秒または超過秒を読み上げます。
  - CSV ヘッダー、既定のサンプルキュー、共有エンジンのエラーは英語のままです。

### ko

- **Name** (17/30): Stage Cue for Mac
- **Subtitle** (14/30): 진행표에서 큐 타이머 관리
- **Promotional text** (83/170): 간단한 큐 목록으로 라이브 이벤트를 운영하세요. CSV를 가져오고 카운트다운을 확인하며 시간을 조정하고 발표자용 신뢰도 모니터를 별도 창으로 여세요.
- **Keywords** (67/100 bytes): 쇼 타이머,진행표,큐,발표자,이벤트,카운트다운,Mac
- **Description** (233/4000):

  진행표 CSV를 불러오고 큐를 이동하며 운영자 창에서 카운트다운을 제어합니다. 별도의 신뢰도 모니터 창을 열어 발표자에게 현재 큐와 시간을 표시하세요.

  모니터는 앱 창입니다. Stage Cue는 외부 디스플레이 연결, NDI/OBS 출력 또는 다른 앱이 표시하는 내용을 검증하지 않습니다. 라이브 이벤트 전에 디스플레이 구성을 테스트하세요. 큐 파일은 이 Mac에 남으며 계정이 필요 없습니다. 익명 사용 통계(앱 실행, 세션 길이)를 자체 서버로 보냅니다. 사용자와 연결되지 않으며 추적에 사용되지 않습니다. 설정에서 끌 수 있습니다.

- **What's New** (297/4000):

  - Show 메뉴와 단축키: 시작/일시 정지(⌘↩), 이전/다음(⌘[ / ⌘]), 초기화(⇧⌘R), −30초(⌘-), +30초(⌘=), 블랙아웃 전환(⌘B), 신뢰도 모니터 열기(⇧⌘M), CSV 가져오기(⌘O), CSV 내보내기(⌘E).
  - 호스트 UI, 큐 편집기, 모니터 레이블 및 VoiceOver 문장을 9개 언어로 현지화.
  - VoiceOver 큐 행은 제목, 발표자, 시간, 현재 상태를 읽고 시계는 남은 시간 또는 초과 시간을 읽습니다.
  - CSV 헤더, 기본 샘플 큐 데이터 및 공유 엔진 오류는 영어로 유지됩니다.

### pt-BR

- **Name** (17/30): Stage Cue for Mac
- **Subtitle** (29/30): Cronometre cues de um roteiro
- **Promotional text** (156/170): Controle um evento com uma lista de cues: importe um CSV, acompanhe a contagem regressiva, ajuste o tempo e abra um monitor de confiança para o palestrante.
- **Keywords** (71/100 bytes): timer show,roteiro,timer cue,palestrante,evento,contagem regressiva,Mac
- **Description** (461/4000):

  Carregue um CSV de roteiro, percorra os cues e controle uma contagem regressiva na janela do operador. Abra uma janela separada de monitor de confiança para mostrar ao palestrante o cue e o horário atuais.

  O monitor é uma janela do app. O Stage Cue não verifica conexão com tela externa, saída NDI/OBS nem o que outro app apresenta. Teste sua configuração de telas antes de um evento ao vivo. Os arquivos de cues ficam neste Mac; sem conta. Envia estatísticas de uso anônimas (aberturas do app, duração das sessões) para o nosso próprio servidor. Não vinculadas a você, não usadas para rastreamento. Desative em Ajustes.

- **What's New** (540/4000):

  - Menu Show com atalhos: Iniciar/Pausar (⌘↩), Anterior/Próximo (⌘[ / ⌘]), Redefinir (⇧⌘R), −30 s (⌘-), +30 s (⌘=), Alternar apagamento (⌘B), Abrir monitor de confiança (⇧⌘M), Importar CSV (⌘O) e Exportar CSV (⌘E).
  - Interface, editor de cues, rótulos do monitor e frases de VoiceOver localizados em nove idiomas.
  - As linhas de cues do VoiceOver leem título, palestrante, duração e estado atual; o relógio lê segundos restantes ou excedidos.
  - Cabeçalhos CSV, cues de exemplo padrão e erros compartilhados do mecanismo permanecem em inglês.

### vi

- **Name** (17/30): Stage Cue for Mac
- **Subtitle** (20/30): Canh giờ cue từ lịch
- **Promotional text** (141/170): Điều hành sự kiện trực tiếp bằng danh sách cue: nhập CSV, theo dõi đếm ngược, điều chỉnh thời gian và mở màn hình tin cậy riêng cho diễn giả.
- **Keywords** (88/100 bytes): hẹn giờ show,lịch chương trình,cue,diễn giả,sự kiện,đếm ngược,Mac
- **Description** (446/4000):

  Tải CSV lịch chương trình, di chuyển qua các cue và điều khiển đồng hồ đếm ngược từ cửa sổ điều hành. Mở cửa sổ màn hình tin cậy riêng để hiển thị cue và thời gian hiện tại cho diễn giả.

  Màn hình là một cửa sổ ứng dụng. Stage Cue không xác minh kết nối màn hình ngoài, đầu ra NDI/OBS hay nội dung ứng dụng khác trình bày. Hãy kiểm tra thiết lập màn hình trước sự kiện trực tiếp. Tệp cue ở lại trên Mac này; không cần tài khoản. Gửi thống kê sử dụng ẩn danh (số lần mở ứng dụng, thời lượng phiên) đến máy chủ của chúng tôi. Không liên kết với bạn, không dùng để theo dõi. Có thể tắt trong Cài đặt.

- **What's New** (510/4000):

  - Menu Show với phím tắt: Bắt đầu/Tạm dừng (⌘↩), Trước/Tiếp (⌘[ / ⌘]), Đặt lại (⇧⌘R), −30 giây (⌘-), +30 giây (⌘=), Bật/tắt tắt màn hình (⌘B), Mở màn hình tin cậy (⇧⌘M), Nhập CSV (⌘O) và Xuất CSV (⌘E).
  - Giao diện, trình chỉnh sửa cue, nhãn màn hình và câu VoiceOver được bản địa hóa bằng chín ngôn ngữ.
  - Hàng cue VoiceOver đọc tiêu đề, diễn giả, thời lượng và trạng thái hiện tại; đồng hồ đọc số giây còn lại hoặc quá giờ.
  - Tiêu đề CSV, dữ liệu cue mẫu mặc định và lỗi công cụ dùng chung vẫn bằng tiếng Anh.

### zh-Hans

- **Name** (17/30): Stage Cue for Mac
- **Subtitle** (11/30): 根据演出流程为提示计时
- **Promotional text** (51/170): 用简单的提示列表运行现场活动：导入 CSV、查看倒计时、调整时间，并为演讲者打开单独的信心监视器窗口。
- **Keywords** (100/100 bytes): 演出计时器,演出流程,提示计时器,演讲者计时器,活动计时器,倒计时,演讲,Mac
- **Description** (153/4000):

  载入演出流程 CSV，切换提示，并在操作员窗口中控制倒计时。打开单独的信心监视器窗口，向演讲者显示当前提示和时间。

  监视器是一个应用窗口。Stage Cue 不验证外接显示器连接、NDI/OBS 输出或其他应用显示的内容。请在现场活动前测试显示器设置。提示文件留在这台 Mac 上；无需账户。向我们自己的服务器发送匿名使用统计（应用打开次数、会话时长）。不与你关联，不用于跟踪。可在设置中关闭。

- **What's New** (228/4000):

  - Show 菜单与快捷键：开始/暂停（⌘↩）、上一个/下一个（⌘[ / ⌘]）、重置（⇧⌘R）、−30 秒（⌘-）、+30 秒（⌘=）、切换黑屏（⌘B）、打开信心监视器（⇧⌘M）、导入 CSV（⌘O）和导出 CSV（⌘E）。
  - 界面、提示编辑器、监视器标签和 VoiceOver 句子支持九种语言。
  - VoiceOver 提示行会朗读标题、演讲者、时长和当前状态；时钟会朗读剩余或超时秒数。
  - CSV 表头、默认示例提示数据和共享引擎错误保持英文。
