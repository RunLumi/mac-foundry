# CutFast — Mac App Store listing draft

**Status:** 0.1.0 (build 2) submitted and WAITING_FOR_REVIEW since 2026-12-12; en-US listing as below. Localized drafts for the next version are at the end (not pushed).
**Locale:** en-US.  
**Source:** [PRODUCT.md](PRODUCT.md) and [DESIGN.md](DESIGN.md).  
**Primary App Store category:** Photo & Video (`PHOTO_AND_VIDEO`), mapped from `LSApplicationCategoryType` and read back on 2026-12-08.
**Age rating:** 4+ (`FOUR_PLUS` read back from ASC on 2026-12-08); draft declaration, review before submission.
**Name check:** Authenticated App Store Connect readback on 2026-12-08 matched the en-US name, subtitle, description, support URL and privacy URL to this draft.

## Customer-facing copy

**App name (7/30 characters):** CutFast

**Subtitle (24/30 characters):** Trim supported MOV clips

**Promotional text:** Not set. No current promotion is approved.

**Description (398/4000 characters):**

Set one start and end time, then export a new MOV for compatible video. CutFast uses passthrough and does not re-encode. Because cuts follow codec and keyframe boundaries, the output may start or end away from the exact chosen frame. It is not frame-accurate.

Inputs are capped at 2 GiB and four hours. Multiple cuts and incompatible codecs are not supported. The original file is not overwritten.


## Support and privacy URLs

- **Support URL:** https://cjs.vn/mac-app-support/
- **Privacy policy URL:** https://cjs.vn/mac-app-privacy/
- Both public pages returned HTTP 200 on 2026-12-07. The source pages are in cjs.vn commit `b2fffb04ad4f4b56c083c3d3ba953cb1375553fc`. This verifies page availability; it does not verify the current App Store Connect record.

## Fields still open

**Keywords (100-byte field):** Not ready. Apple Ads popularity and trademark/competitor checks are incomplete. Do not upload candidate terms as final keywords.

**Unranked candidate terms for research only:** MOV trim, video trim, cut video, clip export, passthrough

**Primary category:** Not approved. Confirm the category in App Store Connect and align it with the Xcode category.

**Price and availability:** Not approved. The price in PRODUCT.md is a hypothesis, not a release decision.

**Screenshots and previews:** Not captured. Use actual candidate-build screens after native QA; concept art is not a product screenshot.

**Privacy labels and age rating:** Not completed against the exact candidate build. Privacy label answer since 2026-12-19 (TelemetryKit): Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID); not used to track. See [docs/TELEMETRY.md](../../docs/TELEMETRY.md).

**App Review notes:** Not ready. Add verified, app-specific test steps and limitations before submission.

This draft records copy only. It does not authorize publication.

## Next-version listing drafts (not pushed; 0.1.0 is waiting for App Review since 2026-12-12; updated 2026-12-17 for 0.1.1)

**Translations are machine-drafted and have not been reviewed by native speakers.** The 2026-12-17 additions are also machine-drafted and not native-reviewed: Play Range, 1 s and 0.1 s range nudges, a free-space check before export, and six new interface languages (Traditional Chinese, Dutch, Polish, Turkish, Swedish and Indonesian). The en-US copy describes the 0.1.1 build on this branch (trim menu, drag and drop, timecode range track, named clips with length readback, Play Range, range nudges, free-space check, 15 added languages). App Store Connect localizations for zh-Hant, nl-NL, pl, tr, sv and id do not exist yet and must be created when pushing. Nothing in this section has been entered in App Store Connect or submitted. Counts: name and subtitle in characters, description in characters, keywords in UTF-8 bytes.

### en-US

**Name (19/30):** CutFast: Trim Clips  
**Subtitle (28/30):** Passthrough MOV and MP4 cuts

**Description (964/1200 characters):**

CutFast trims one start and end time out of a video and saves the result as a new file.

Set the range with the playhead, the Start and End fields, or timecode such as 1:23.5. The Trim menu has bracket shortcuts: ⌘[ marks the start, ⌘] marks the end, and ⌘E exports a new clip. ⌘↩ plays just the selected range. ⌥⌘ arrows move the start by one second, and ⌥⇧⌘ arrows move the end. Drag a video onto the window to open it.

Export uses passthrough. CutFast does not re-encode, and it writes a new MOV or a compatible MP4. Cuts follow codec and keyframe boundaries, so the clip may start or end away from the frame you chose. It is not frame-accurate. After export, CutFast reads back the clip's length and shows how it compares with the length you asked for.

The original file is never overwritten. Inputs are capped at 2 GiB and four hours. Multiple cuts and incompatible codecs are not supported.

CutFast works offline. It needs no account, and your videos never leave your Mac. Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings.

**Keywords (88/100 bytes):** MOV,MP4,video cut,export,timecode,keyframe,passthrough,video range,start end,short video

**What's New:**
• Trim menu with bracket shortcuts: ⌘[ and ⌘] mark start and end, ⌘E exports
• Drag a video onto the window to open it
• Timecode range track; enter times as 1:23.5 or in seconds
• Named clips and a readback of the exported length
• Play Range (⌘↩) plays from the start bracket and pauses at the end bracket, to check the cut before saving
• Move the start or end by 1 s with ⌥⌘ arrow keys (⌥⇧⌘ for the end), or by 0.1 s from the Trim menu
• Before export, checks for enough free space and says how much is needed if there is not
• Interface in 15 more languages

### de-DE

**Name (24/30):** CutFast: Clips schneiden  
**Subtitle (26/30):** Schnitte ohne Neukodierung

**Description (1197/1200 characters):**

CutFast schneidet einen Anfang und ein Ende aus einem Video heraus und speichert das Ergebnis als neue Datei.

Den Bereich setzen Sie mit dem Abspielkopf, den Feldern Start und Ende oder mit Timecodes wie 1:23.5. Das Menü „Schneiden“ bietet Klammer-Kürzel: ⌘[ setzt den Anfang, ⌘] setzt das Ende, ⌘E exportiert einen neuen Clip. ⌘↩ spielt die Auswahl ab; ⌥⌘ verschiebt den Anfang, ⌥⇧⌘ das Ende um 1 s. Ziehen Sie ein Video auf das Fenster, um es zu öffnen.

Der Export nutzt Passthrough. CutFast kodiert nicht neu und schreibt ein neues MOV oder ein kompatibles MP4. Schnitte folgen den Grenzen von Codec und Keyframes, daher kann der Clip gegenüber dem gewählten Bild früher oder später beginnen oder enden. Der Schnitt ist nicht bildgenau. Nach dem Export liest CutFast die Länge des Clips zurück und zeigt, wie sie zur angeforderten Länge passt.

Das Original wird nie überschrieben. Eingaben sind auf 2 GiB und vier Stunden begrenzt. Mehrfachschnitte und inkompatible Codecs werden nicht unterstützt.

CutFast funktioniert offline. Es braucht kein Konto. Sendet anonyme Nutzungsstatistiken (App-Starts, Sitzungsdauer) an unseren eigenen Server. Nicht mit Ihnen verknüpft, nicht zum Tracking verwendet. In den Einstellungen abschaltbar. Einige Systemmeldungen, etwa „Abbrechen“ und Statuszeilen von Aufträgen, können weiterhin auf Englisch erscheinen.

**Keywords (92/100 bytes):** MOV,MP4,Video-Schnitt,Export,Timecode,Keyframe,Passthrough,Videobereich,Start Ende,Kurzvideo

**What's New:**
• Menü „Schneiden“ mit Klammer-Kürzeln: ⌘[ und ⌘] setzen Anfang und Ende, ⌘E exportiert
• Video per Drag & Drop auf das Fenster ziehen, um es zu öffnen
• Bereichsleiste mit Timecode-Eingabe wie 1:23.5 oder Sekunden
• Benannte Clips und Anzeige der gelesenen Länge nach dem Export
• Bereich abspielen (⌘↩) spielt ab der Anfangsklammer und hält an der Endklammer, um den Schnitt vor dem Speichern zu prüfen
• Anfang oder Ende mit ⌥⌘-Pfeiltasten um 1 s verschieben (⌥⇧⌘ für das Ende) oder im Menü „Schneiden“ um 0,1 s
• Vor dem Export wird geprüft, ob genug Speicherplatz frei ist, und bei Bedarf angezeigt, wie viel nötig ist
• Oberfläche in 15 weiteren Sprachen

### es-ES

**Name (23/30):** CutFast: Recortar clips  
**Subtitle (22/30):** Cortes sin recodificar

**Description (1146/1200 characters):**

CutFast recorta un inicio y un final de un vídeo y guarda el resultado como un archivo nuevo.

Define el intervalo con el cabezal de reproducción, los campos Inicio y Fin, o con código de tiempo como 1:23.5. El menú Recortar tiene atajos con corchetes: ⌘[ marca el inicio, ⌘] marca el final y ⌘E exporta un clip nuevo. ⌘↩ reproduce solo el intervalo; ⌥⌘ mueve el inicio y ⌥⇧⌘ el final un segundo. Arrastra un vídeo a la ventana para abrirlo.

La exportación usa passthrough. CutFast no recodifica y escribe un MOV nuevo o un MP4 compatible. Los cortes siguen los límites del códec y de los fotogramas clave, así que el clip puede empezar o terminar lejos del fotograma que elegiste. No es exacto fotograma a fotograma. Tras exportar, CutFast lee la duración del clip y muestra cómo se compara con la que pediste.

El original nunca se sobrescribe. Las entradas están limitadas a 2 GiB y cuatro horas. No se admiten varios cortes ni códecs incompatibles.

CutFast funciona sin conexión. No necesita cuenta. Envía estadísticas de uso anónimas (aperturas de la app, duración de la sesión) a nuestro propio servidor. No vinculadas a ti ni usadas para rastrearte. Puedes desactivarlo en Ajustes. Algunos mensajes del sistema, como Cancelar y las líneas de estado de los trabajos, pueden seguir apareciendo en inglés.

**Keywords (89/100 bytes):** MOV,MP4,corte de vídeo,exportar,código de tiempo,fotograma clave,passthrough,inicio fin

**What's New:**
• Menú Recortar con atajos de corchetes: ⌘[ y ⌘] marcan inicio y final, ⌘E exporta
• Arrastra un vídeo a la ventana para abrirlo
• Barra de intervalo con código de tiempo; escribe tiempos como 1:23.5 o segundos
• Clips con nombre y lectura de la duración exportada
• Reproducir intervalo (⌘↩) reproduce desde el corchete de inicio y se detiene en el de final, para revisar el corte antes de guardar
• Mover el inicio o el final 1 s con las flechas y ⌥⌘ (⌥⇧⌘ para el final), o 0,1 s desde el menú Recortar
• Antes de exportar, comprueba que haya espacio libre suficiente y dice cuánto se necesita si no lo hay
• Interfaz en otros 15 idiomas

### fr-FR

**Name (26/30):** CutFast : Rogner des clips  
**Subtitle (24/30):** Découpes sans réencodage

**Description (1171/1200 characters):**

CutFast extrait un début et une fin d’une vidéo et enregistre le résultat dans un nouveau fichier.

Réglez l’intervalle avec la tête de lecture, les champs Début et Fin, ou un code temporel comme 1:23.5. Le menu Rogner propose des raccourcis entre crochets : ⌘[ marque le début, ⌘] marque la fin et ⌘E exporte un nouveau clip. ⌘↩ lit la plage choisie ; ⌥⌘ décale le début, ⌥⇧⌘ la fin, d’une seconde. Faites glisser une vidéo sur la fenêtre pour l’ouvrir.

L’export utilise le passthrough. CutFast ne réencode pas et écrit un MOV ou un MP4 compatible. Les coupes suivent les limites du codec et des images clés : le clip peut donc commencer ou finir à côté de l’image choisie. Ce n’est pas une coupe image par image. Après l’export, CutFast relit la durée du clip et indique l’écart avec la durée demandée.

L’original n’est jamais écrasé. Les entrées sont limitées à 2 Gio et quatre heures. Les coupes multiples et les codecs incompatibles ne sont pas pris en charge.

CutFast fonctionne hors ligne. Aucun compte n’est requis. Envoie des statistiques d’utilisation anonymes (ouvertures de l’app, durée des sessions) à notre propre serveur. Non associées à vous, non utilisées pour le suivi. Désactivable dans les Réglages. Certains messages système, comme Annuler et les lignes d’état des tâches, peuvent encore apparaître en anglais.

**Keywords (91/100 bytes):** MOV,MP4,découpe vidéo,export,code temporel,image clé,passthrough,plage vidéo,début fin

**What's New:**
• Menu Rogner avec raccourcis entre crochets : ⌘[ et ⌘] marquent début et fin, ⌘E exporte
• Faites glisser une vidéo sur la fenêtre pour l’ouvrir
• Piste d’intervalle avec code temporel ; saisie en 1:23.5 ou en secondes
• Clips nommés et relecture de la durée exportée
• Lire la plage (⌘↩) lit depuis le crochet de début et s’arrête au crochet de fin, pour vérifier la coupe avant l’enregistrement
• Déplacer le début ou la fin de 1 s avec les flèches et ⌥⌘ (⌥⇧⌘ pour la fin), ou de 0,1 s depuis le menu Rogner
• Avant l’export, vérifie l’espace libre et indique la place nécessaire si elle manque
• Interface dans 15 autres langues

### it

**Name (22/30):** CutFast: Ritaglia clip  
**Subtitle (22/30):** Tagli senza ricodifica

**Description (1139/1200 characters):**

CutFast ritaglia un inizio e una fine da un video e salva il risultato come nuovo file.

Imposta l’intervallo con la testina di riproduzione, i campi Inizio e Fine o un timecode come 1:23.5. Il menu Ritaglia offre scorciatoie con parentesi: ⌘[ segna l’inizio, ⌘] segna la fine e ⌘E esporta una nuova clip. ⌘↩ riproduce solo l’intervallo; ⌥⌘ sposta l’inizio e ⌥⇧⌘ la fine di un secondo. Trascina un video sulla finestra per aprirlo.

L’esportazione usa il passthrough. CutFast non ricodifica e scrive un MOV o un MP4 compatibile. I tagli seguono i limiti di codec e fotogrammi chiave, quindi la clip può iniziare o finire lontano dal fotogramma scelto. Non è un taglio fotogramma per fotogramma. Dopo l’esportazione, CutFast rilegge la durata della clip e mostra la differenza rispetto a quella richiesta.

L’originale non viene mai sovrascritto. Gli input sono limitati a 2 GiB e quattro ore. Tagli multipli e codec incompatibili non sono supportati.

CutFast funziona offline. Non richiede un account. Invia statistiche di utilizzo anonime (aperture dell’app, durata delle sessioni) al nostro server. Non collegate a te, non usate per il tracciamento. Puoi disattivarle nelle Impostazioni. Alcuni messaggi di sistema, come Annulla e le righe di stato delle operazioni, possono comparire ancora in inglese.

**Keywords (96/100 bytes):** MOV,MP4,taglio video,esporta,timecode,fotogramma chiave,passthrough,intervallo video,inizio fine

**What's New:**
• Menu Ritaglia con scorciatoie a parentesi: ⌘[ e ⌘] segnano inizio e fine, ⌘E esporta
• Trascina un video sulla finestra per aprirlo
• Barra dell’intervallo con timecode; inserisci i tempi come 1:23.5 o in secondi
• Clip con nome e rilettura della durata esportata
• Riproduci intervallo (⌘↩) riproduce dal segno di inizio e si ferma a quello di fine, per controllare il taglio prima di salvare
• Sposta inizio o fine di 1 s con le frecce e ⌥⌘ (⌥⇧⌘ per la fine), o di 0,1 s dal menu Ritaglia
• Prima dell’esportazione controlla lo spazio libero e indica quanto ne serve se non basta
• Interfaccia in altre 15 lingue

### ja

**Name (17/30):** CutFast: クリップをトリム  
**Subtitle (13/30):** 再エンコードなしで切り出し

**Description (597/1200 characters):**

CutFast は、動画から開始位置と終了位置を指定して切り出し、結果を新しいファイルとして保存します。

範囲は再生ヘッド、「開始」と「終了」の欄、または 1:23.5 のようなタイムコードで指定できます。「トリム」メニューには角かっこのショートカットがあります。⌘[ で開始位置、⌘] で終了位置を設定し、⌘E で新しいクリップを書き出します。⌘↩ は選択した範囲だけを再生し、⌥⌘ で開始を、⌥⇧⌘ で終了を 1 秒ずつ動かします。動画をウインドウにドラッグして開くこともできます。

書き出しはパススルーで行います。CutFast は再エンコードせず、新しい MOV または互換性のある MP4 を書き出します。カットはコーデックとキーフレームの境界に沿うため、クリップは選んだフレームから前後にずれて始まったり終わったりすることがあります。フレーム単位の正確さはありません。書き出し後、CutFast はクリップの長さを読み取り、指定した長さとの差を表示します。

元のファイルは上書きされません。入力は 2 GiB、4 時間までです。複数のカットや互換性のないコーデックには対応していません。

CutFast はオフラインで動作します。アカウントは不要です。匿名の使用状況統計（アプリの起動、セッションの長さ）を当社のサーバへ送信します。あなた個人とは結び付けられず、トラッキングには使用されません。設定でオフにできます。 「キャンセル」やジョブの状態表示など、一部のシステムメッセージは英語のまま表示されることがあります。

**Keywords (87/100 bytes):** MOV,MP4,動画切り出し,書き出し,タイムコード,パススルー,開始終了

**What's New:**
• 「トリム」メニューに角かっこのショートカット: ⌘[ と ⌘] で開始・終了を設定、⌘E で書き出し
• 動画をウインドウにドラッグして開けます
• タイムコードで範囲を表示・入力できるトラック
• 名前付きクリップと、書き出し後の長さの表示
• 範囲を再生（⌘↩）: 開始の角かっこから再生し、終了の角かっこで一時停止して、保存前にカットを確認できます
• ⌥⌘ の矢印キーで開始または終了を 1 秒（終了は ⌥⇧⌘）、「トリム」メニューから 0.1 秒ずつ動かせます
• 書き出し前に空き容量を確認し、足りない場合は必要な容量を表示します
• 15 言語を追加

### ko

**Name (15/30):** CutFast: 클립 다듬기  
**Subtitle (11/30):** 재인코딩 없이 자르기

**Description (603/1200 characters):**

CutFast는 동영상의 시작과 끝 시간을 지정해 잘라낸 뒤 결과를 새 파일로 저장합니다.

구간은 재생헤드, 시작과 끝 입력란, 또는 1:23.5 같은 타임코드로 지정합니다. 다듬기 메뉴에는 대괄호 단축키가 있습니다. ⌘[는 시작, ⌘]는 끝을 표시하고, ⌘E는 새 클립을 내보냅니다. ⌘↩는 선택한 구간만 재생하며, ⌥⌘는 시작을, ⌥⇧⌘는 끝을 1초씩 옮깁니다. 동영상을 창으로 끌어다 놓으면 열 수 있습니다.

내보내기는 패스스루 방식입니다. CutFast는 다시 인코딩하지 않고 새 MOV 또는 호환되는 MP4를 씁니다. 자르기는 코덱과 키프레임 경계를 따르므로, 클립이 선택한 프레임과 다른 위치에서 시작하거나 끝날 수 있습니다. 프레임 단위로 정확하지 않습니다. 내보낸 뒤 CutFast는 클립 길이를 다시 읽어 요청한 길이와 비교해 보여 줍니다.

원본 파일은 덮어쓰지 않습니다. 입력은 2GiB, 4시간까지 지원합니다. 여러 구간 자르기와 호환되지 않는 코덱은 지원하지 않습니다.

CutFast는 오프라인에서 작동합니다. 계정이 필요 없습니다. 익명 사용 통계(앱 실행, 세션 길이)를 자체 서버로 보냅니다. 사용자와 연결되지 않으며 추적에 사용되지 않습니다. 설정에서 끌 수 있습니다. '취소'나 작업 상태 줄 같은 일부 시스템 메시지는 여전히 영어로 표시될 수 있습니다.

**Keywords (97/100 bytes):** MOV,MP4,동영상 자르기,내보내기,타임코드,키프레임,패스스루,구간,시작 끝

**What's New:**
• 다듬기 메뉴의 대괄호 단축키: ⌘[와 ⌘]로 시작과 끝 표시, ⌘E로 내보내기
• 동영상을 창으로 끌어다 놓아 열기
• 타임코드가 표시되는 구간 트랙; 1:23.5 같은 시간이나 초 입력
• 이름이 붙은 클립과 내보낸 뒤 길이 표시
• 구간 재생(⌘↩): 시작 표시에서 재생하고 끝 표시에서 멈춰, 저장 전에 자른 부분을 확인합니다
• ⌥⌘ 화살표 키로 시작이나 끝을 1초씩 (끝은 ⌥⇧⌘), 또는 다듬기 메뉴에서 0.1초씩 옮깁니다
• 내보내기 전에 여유 공간을 확인하고, 부족하면 필요한 용량을 알려 줍니다
• 다른 15개 언어 지원

### pt-BR

**Name (24/30):** CutFast: Recortar clipes  
**Subtitle (24/30):** Cortes sem recodificação

**Description (1102/1200 characters):**

O CutFast recorta um início e um fim de um vídeo e salva o resultado como um arquivo novo.

Defina o intervalo com a cabeça de reprodução, os campos Início e Fim ou um código de tempo como 1:23.5. O menu Cortar tem atalhos com colchetes: ⌘[ marca o início, ⌘] marca o fim e ⌘E exporta um clipe novo. ⌘↩ toca só o intervalo selecionado; ⌥⌘ move o início e ⌥⇧⌘ o fim em um segundo. Arraste um vídeo para a janela para abri-lo.

A exportação usa passthrough. O CutFast não recodifica e grava um MOV novo ou um MP4 compatível. Os cortes seguem os limites do codec e dos quadros-chave, então o clipe pode começar ou terminar longe do quadro escolhido. Os cortes não são exatos quadro a quadro. Depois de exportar, o CutFast lê a duração do clipe e mostra a diferença em relação à duração pedida.

O original nunca é sobrescrito. As entradas são limitadas a 2 GiB e quatro horas. Vários cortes e codecs incompatíveis não são aceitos.

O CutFast funciona offline. Não exige conta. Envia estatísticas de uso anônimas (aberturas do app, duração das sessões) para o nosso próprio servidor. Não vinculadas a você, não usadas para rastreamento. Desative em Ajustes. Algumas mensagens do sistema, como Cancelar e as linhas de status de tarefas, ainda podem aparecer em inglês.

**Keywords (86/100 bytes):** MOV,MP4,corte de vídeo,exportar,código de tempo,quadro-chave,passthrough,início fim

**What's New:**
• Menu Cortar com atalhos de colchetes: ⌘[ e ⌘] marcam início e fim, ⌘E exporta
• Arraste um vídeo para a janela para abri-lo
• Faixa de intervalo com código de tempo; digite 1:23.5 ou segundos
• Clipes com nome e leitura da duração exportada
• Reproduzir intervalo (⌘↩) toca do colchete de início e pausa no colchete de fim, para conferir o corte antes de salvar
• Mover o início ou o fim em 1 s com as setas e ⌥⌘ (⌥⇧⌘ para o fim), ou em 0,1 s pelo menu Cortar
• Antes de exportar, verifica se há espaço livre suficiente e informa quanto é preciso, se não houver
• Interface em outros 15 idiomas

### vi

**Name (17/30):** CutFast: Cắt clip  
**Subtitle (20/30):** Cắt không tái mã hóa

**Description (1052/1200 characters):**

CutFast cắt một điểm bắt đầu và kết thúc khỏi video rồi lưu kết quả thành tệp mới.

Đặt khoảng cắt bằng đầu phát, các ô Bắt đầu và Kết thúc, hoặc mã thời gian như 1:23.5. Menu Cắt có phím tắt dấu ngoặc: ⌘[ đánh dấu điểm bắt đầu, ⌘] đánh dấu điểm kết thúc và ⌘E xuất một clip mới. ⌘↩ chỉ phát khoảng đã chọn; ⌥⌘ dời điểm bắt đầu, ⌥⇧⌘ dời điểm kết thúc một giây. Kéo video vào cửa sổ để mở.

Xuất dùng chế độ passthrough. CutFast không mã hóa lại và ghi ra tệp MOV mới hoặc MP4 tương thích. Các điểm cắt bám theo ranh giới codec và khung khóa, nên clip có thể bắt đầu hoặc kết thúc lệch khỏi khung hình bạn chọn. Đây không phải cắt chính xác từng khung hình. Sau khi xuất, CutFast đọc lại độ dài clip và cho biết chênh lệch so với độ dài đã yêu cầu.

Bản gốc không bao giờ bị ghi đè. Đầu vào tối đa 2 GiB và bốn giờ. Không hỗ trợ nhiều lần cắt và codec không tương thích.

CutFast hoạt động ngoại tuyến. Không cần tài khoản. Gửi thống kê sử dụng ẩn danh (số lần mở ứng dụng, thời lượng phiên) đến máy chủ của chúng tôi. Không liên kết với bạn, không dùng để theo dõi. Có thể tắt trong Cài đặt. Một số thông báo hệ thống, chẳng hạn Hủy và dòng trạng thái tác vụ, vẫn có thể hiển thị bằng tiếng Anh.

**Keywords (91/100 bytes):** MOV,MP4,cắt video,xuất,mã thời gian,khung khóa,passthrough,bắt đầu kết thúc

**What's New:**
• Menu Cắt có phím tắt dấu ngoặc: ⌘[ và ⌘] đánh dấu đầu và cuối, ⌘E xuất
• Kéo video vào cửa sổ để mở
• Thanh khoảng cắt có mã thời gian; nhập 1:23.5 hoặc số giây
• Clip có tên và hiển thị độ dài đọc lại sau khi xuất
• Phát khoảng (⌘↩) phát từ điểm đánh dấu bắt đầu và dừng ở điểm kết thúc, để kiểm tra đoạn cắt trước khi lưu
• Dời điểm bắt đầu hoặc kết thúc 1 giây bằng phím mũi tên với ⌥⌘ (⌥⇧⌘ cho điểm kết thúc), hoặc 0,1 giây từ menu Cắt
• Trước khi xuất, kiểm tra dung lượng trống và cho biết cần bao nhiêu nếu không đủ
• Giao diện thêm 15 ngôn ngữ

### zh-Hans

**Name (13/30):** CutFast: 修剪片段  
**Subtitle (9/30):** 无需重新编码的剪切

**Description (413/1200 characters):**

CutFast 从视频中截取一个开始时间和结束时间，并把结果保存为新文件。

可以用播放头、“开始”和“结束”输入框，或 1:23.5 这样的时间码设定范围。“修剪”菜单提供方括号快捷键：⌘[ 标记开始，⌘] 标记结束，⌘E 导出新剪辑。⌘↩ 只播放所选范围；⌥⌘ 方向键移动开始点，⌥⇧⌘ 移动结束点，每次 1 秒。把视频拖到窗口上即可打开。

导出使用直通（passthrough），CutFast 不重新编码，输出新的 MOV 或兼容的 MP4。剪切点会跟随编解码器和关键帧边界，因此剪辑可能比你选的画面提前或延后开始或结束，并非逐帧精确。导出后，CutFast 会读取剪辑的时长，并显示它与你要求时长的差异。

原始文件不会被覆盖。输入文件最大 2 GiB、四小时。不支持多段剪切和不兼容的编解码器。

CutFast 可离线使用，无需账户。向我们自己的服务器发送匿名使用统计（应用打开次数、会话时长）。不与你关联，不用于跟踪。可在设置中关闭。 部分系统消息（例如“取消”和任务状态行）可能仍以英文显示。

**Keywords (90/100 bytes):** MOV,MP4,视频剪切,导出,时间码,关键帧,直通,视频范围,开始结束,短视频

**What's New:**
• “修剪”菜单带方括号快捷键：⌘[ 和 ⌘] 标记开始和结束，⌘E 导出
• 把视频拖到窗口上即可打开
• 带时间码的范围轨道；可输入 1:23.5 或秒数
• 有名称的剪辑，并在导出后显示读取到的时长
• 播放范围（⌘↩）从开始标记播放，到结束标记暂停，便于在保存前检查剪切
• 用 ⌥⌘ 方向键将开始或结束点移动 1 秒（结束点用 ⌥⇧⌘），或在“修剪”菜单中移动 0.1 秒
• 导出前检查可用磁盘空间，空间不足时会显示所需容量
• 界面新增 15 种语言

### zh-Hant

**Name (13/30):** CutFast: 剪輯片段  
**Subtitle (7/30):** 免重新編碼剪輯

**Description (417/4000 characters):**

CutFast 從影片中截取一個開始時間和結束時間，並把結果儲存為新檔案。

可以用播放頭、「開始」與「結束」欄位，或 1:23.5 這樣的時間碼設定範圍。「剪輯」選單提供方括號快捷鍵：⌘[ 標記開始，⌘] 標記結束，⌘E 匯出新片段。⌘↩ 只播放所選範圍；⌥⌘ 方向鍵移動開始點，⌥⇧⌘ 移動結束點，每次一秒。把影片拖到視窗上即可開啟。

匯出使用直通（passthrough），CutFast 不重新編碼，輸出新的 MOV 或相容的 MP4。剪切點會跟隨編解碼器與關鍵影格的邊界，因此片段可能比你選的畫面提前或延後開始或結束。這不是逐格精確的剪輯。匯出後，CutFast 會讀回片段的長度，並顯示它與你要求長度的差異。

原始檔案不會被覆寫。輸入檔案最大 2 GiB、四小時。不支援多段剪切與不相容的編解碼器。

CutFast 可離線使用，不需要帳號。向我們自己的伺服器傳送匿名使用統計（App 開啟次數、工作階段長度）。不會與你連結，也不用於追蹤。可在設定中關閉。部分系統訊息（例如「取消」和工作狀態列）可能仍以英文顯示。

**Keywords (93/100 bytes):** MOV,MP4,影片剪輯,匯出,時間碼,關鍵影格,直通,影片範圍,開始結束,短影片

**What's New:**
• 「剪輯」選單有方括號快捷鍵：⌘[ 和 ⌘] 標記開始和結束，⌘E 匯出
• 把影片拖到視窗上即可開啟
• 帶時間碼的範圍軌道；可輸入 1:23.5 或秒數
• 有名稱的片段，並在匯出後顯示讀回的長度
• 播放範圍（⌘↩）從開始標記播放，到結束標記暫停，方便在儲存前檢查剪輯
• 用 ⌥⌘ 方向鍵將開始或結束點移動 1 秒（結束點用 ⌥⇧⌘），或在「剪輯」選單中移動 0.1 秒
• 匯出前檢查可用磁碟空間，空間不足時會顯示所需容量
• 介面新增 15 種語言

### nl-NL

**Name (25/30):** CutFast: Clips bijsnijden  
**Subtitle (26/30):** Knippen zonder hercodering

**Description (1189/4000 characters):**

CutFast knipt één begin- en eindtijd uit een video en slaat het resultaat op als nieuw bestand.

Stel het bereik in met de afspeelkop, de velden Start en Einde of een timecode zoals 1:23.5. Het menu Bijsnijden heeft haakjes-sneltoetsen: ⌘[ markeert het begin, ⌘] markeert het einde en ⌘E exporteert een nieuwe clip. ⌘↩ speelt alleen het gekozen bereik af; ⌥⌘ verplaatst het begin en ⌥⇧⌘ het einde één seconde. Sleep een video naar het venster om die te openen.

Export gebruikt passthrough. CutFast codeert niet opnieuw en schrijft een nieuwe MOV of een compatibele MP4. Knipmomenten volgen de grenzen van codec en keyframes, dus de clip kan eerder of later beginnen of eindigen dan het gekozen beeld. Het is niet frame-nauwkeurig. Na de export leest CutFast de lengte van de clip terug en toont hoe die zich verhoudt tot de gevraagde lengte.

Het origineel wordt nooit overschreven. Invoerbestanden zijn beperkt tot 2 GiB en vier uur. Meerdere knippen en incompatibele codecs worden niet ondersteund.

CutFast werkt offline. Er is geen account nodig. Stuurt anonieme gebruiksstatistieken (het openen van de app, sessieduur) naar onze eigen server. Niet aan jou gekoppeld, niet gebruikt om je te volgen. Uit te zetten in Instellingen. Sommige systeemberichten, zoals Annuleren en taakstatusregels, kunnen nog in het Engels verschijnen.

**Keywords (97/100 bytes):** MOV,MP4,video knippen,exporteren,timecode,keyframe,passthrough,videobereik,begin eind,korte video

**What's New:**
• Menu Bijsnijden met haakjes-sneltoetsen: ⌘[ en ⌘] markeren begin en einde, ⌘E exporteert
• Sleep een video naar het venster om die te openen
• Bereikbalk met timecode; typ tijden als 1:23.5 of in seconden
• Benoemde clips en een terugmelding van de geëxporteerde lengte
• Bereik afspelen (⌘↩) speelt af vanaf de startmarkering en pauzeert bij de eindmarkering, zodat je de knip vóór het opslaan kunt controleren
• Begin of einde 1 s verplaatsen met ⌥⌘-pijltoetsen (⌥⇧⌘ voor het einde), of 0,1 s via het menu Bijsnijden
• Controleert vóór het exporteren of er genoeg vrije ruimte is en zegt hoeveel er nodig is als dat niet zo is
• Interface in 15 andere talen

### pl

**Name (27/30):** CutFast: Przycinanie klipów  
**Subtitle (22/30):** Cięcia bez rekodowania

**Description (1091/4000 characters):**

CutFast wycina z wideo jeden czas początku i końca i zapisuje wynik jako nowy plik.

Ustaw zakres głowicą odtwarzania, polami Początek i Koniec albo kodem czasu, np. 1:23.5. Menu Przycinanie ma skróty z nawiasami: ⌘[ oznacza początek, ⌘] oznacza koniec, a ⌘E eksportuje nowy klip. ⌘↩ odtwarza tylko zaznaczony zakres; ⌥⌘ przesuwa początek, a ⌥⇧⌘ koniec o jedną sekundę. Przeciągnij wideo na okno, aby je otworzyć.

Eksport używa passthrough. CutFast nie koduje ponownie i zapisuje nowy plik MOV lub zgodny MP4. Cięcia wypadają na granicach kodeka i klatek kluczowych, więc klip może zaczynać się lub kończyć inaczej niż wybrana klatka. Nie jest to dokładne co do klatki. Po eksporcie CutFast odczytuje długość klipu i pokazuje, jak wypada w porównaniu z żądaną długością.

Oryginalny plik nigdy nie jest nadpisywany. Pliki wejściowe są ograniczone do 2 GiB i czterech godzin. Wiele cięć i niezgodne kodeki nie są obsługiwane.

CutFast działa offline. Nie wymaga konta. Wysyła anonimowe statystyki użycia (uruchomienia aplikacji, długość sesji) na nasz własny serwer. Niepowiązane z Tobą, nieużywane do śledzenia. Można to wyłączyć w Ustawieniach. Niektóre komunikaty systemowe, np. Anuluj i wiersze stanu zadań, mogą nadal pojawiać się po angielsku.

**Keywords (97/100 bytes):** MOV,MP4,cięcie wideo,eksport,kod czasu,klatka kluczowa,passthrough,zakres wideo,początek koniec

**What's New:**
• Menu Przycinanie ze skrótami z nawiasami: ⌘[ i ⌘] oznaczają początek i koniec, ⌘E eksportuje
• Przeciągnij wideo na okno, aby je otworzyć
• Pasek zakresu z kodem czasu; wpisuj czasy jak 1:23.5 lub w sekundach
• Nazwane klipy i odczyt długości po eksporcie
• Odtwórz zakres (⌘↩) odtwarza od znacznika początku i zatrzymuje się na znaczniku końca, aby sprawdzić cięcie przed zapisaniem
• Przesuń początek lub koniec o 1 s klawiszami strzałek z ⌥⌘ (⌥⇧⌘ dla końca) albo o 0,1 s z menu Przycinanie
• Przed eksportem sprawdza, czy jest wystarczająco dużo wolnego miejsca, i informuje, ile trzeba, jeśli go brakuje
• Interfejs w 15 kolejnych językach

### tr

**Name (20/30):** CutFast: Klip kırpma  
**Subtitle (24/30):** Yeniden kodlamadan kesme

**Description (1125/4000 characters):**

CutFast bir videodan bir başlangıç ve bitiş zamanı arasını keser ve sonucu yeni bir dosya olarak kaydeder.

Aralığı oynatma başlığıyla, Başlangıç ve Bitiş alanlarıyla ya da 1:23.5 gibi bir zaman koduyla belirleyin. Kırpma menüsünde köşeli parantez kısayolları vardır: ⌘[ başlangıcı, ⌘] bitişi işaretler ve ⌘E yeni bir klip dışa aktarır. ⌘↩ yalnızca seçili aralığı oynatır; ⌥⌘ başlangıcı, ⌥⇧⌘ bitişi bir saniye kaydırır. Açmak için bir videoyu pencereye sürükleyin.

Dışa aktarma passthrough kullanır. CutFast yeniden kodlama yapmaz ve yeni bir MOV ya da uyumlu bir MP4 yazar. Kesimler codec ve anahtar kare sınırlarını izler; bu yüzden klip, seçtiğiniz kareden farklı bir yerde başlayabilir ya da bitebilir. Kare hassasiyetinde değildir. Dışa aktarmadan sonra CutFast klibin süresini yeniden okur ve istediğiniz süreyle karşılaştırmasını gösterir.

Özgün dosya asla üzerine yazılmaz. Girdiler 2 GiB ve dört saatle sınırlıdır. Birden çok kesim ve uyumsuz codec'ler desteklenmez.

CutFast çevrimdışı çalışır. Hesap gerektirmez. Anonim kullanım istatistiklerini (uygulama açılışları, oturum süresi) kendi sunucumuza gönderir. Sizinle ilişkilendirilmez, izleme için kullanılmaz. Ayarlar’dan kapatabilirsiniz. İptal gibi bazı sistem iletileri ve iş durum satırları hâlâ İngilizce görünebilir.

**Keywords (85/100 bytes):** MOV,MP4,video kesme,dışa aktar,zaman kodu,anahtar kare,passthrough,video aralığı

**What's New:**
• Kırpma menüsünde köşeli parantez kısayolları: ⌘[ ve ⌘] başlangıç ve bitişi işaretler, ⌘E dışa aktarır
• Açmak için bir videoyu pencereye sürükleyin
• Zaman koduyla aralık çubuğu; zamanları 1:23.5 biçiminde ya da saniye olarak girin
• Adlandırılmış klipler ve dışa aktarılan klibin süresinin geri okunması
• Aralığı oynat (⌘↩) başlangıç işaretinden oynatır ve bitiş işaretinde durur; kesimi kaydetmeden önce kontrol edersiniz
• Başlangıcı veya bitişi ⌥⌘ ok tuşlarıyla 1 sn (bitiş için ⌥⇧⌘), ya da Kırpma menüsünden 0,1 sn kaydırın
• Dışa aktarmadan önce yeterli boş alan olup olmadığını denetler; yoksa gereken miktarı gösterir
• Arayüz 15 dil daha destekliyor

### sv

**Name (21/30):** CutFast: Trimma klipp  
**Subtitle (26/30):** Klippningar utan omkodning

**Description (1109/4000 characters):**

CutFast klipper ut en start- och sluttid ur en video och sparar resultatet som en ny fil.

Ställ in intervallet med uppspelningshuvudet, fälten Start och Slut eller en tidkod som 1:23.5. Menyn Trimma har kortkommandon med hakparenteser: ⌘[ markerar början, ⌘] markerar slutet och ⌘E exporterar ett nytt klipp. ⌘↩ spelar bara upp det valda intervallet; ⌥⌘ flyttar början och ⌥⇧⌘ slutet en sekund. Dra en video till fönstret för att öppna den.

Export använder passthrough. CutFast kodar inte om och skriver en ny MOV eller en kompatibel MP4. Snitten följer gränserna för codec och nyckelbilder, så klippet kan börja eller sluta på en annan plats än den bild du valde. Det är inte bildexakt. Efter export läser CutFast av klippets längd och visar hur den jämför med den längd du begärde.

Originalfilen skrivs aldrig över. Indata är begränsade till 2 GiB och fyra timmar. Flera klipp och inkompatibla codecs stöds inte.

CutFast fungerar offline. Det kräver inget konto. Skickar anonym användningsstatistik (appstarter, sessionslängd) till vår egen server. Inte kopplad till dig och används inte för spårning. Kan stängas av i Inställningar. Vissa systemmeddelanden, till exempel Avbryt och statusrader för jobb, kan fortfarande visas på engelska.

**Keywords (96/100 bytes):** MOV,MP4,videoklipp,exportera,tidskod,nyckelbild,passthrough,videointervall,start slut,kort video

**What's New:**
• Menyn Trimma med kortkommandon med hakparenteser: ⌘[ och ⌘] markerar början och slutet, ⌘E exporterar
• Dra en video till fönstret för att öppna den
• Intervallspår med tidkod; ange tider som 1:23.5 eller i sekunder
• Namngivna klipp och visning av den exporterade längden
• Spela upp intervall (⌘↩) spelar från startmarkeringen och pausar vid slutmarkeringen, så att du kan kontrollera klippet innan du sparar
• Flytta början eller slutet 1 s med piltangenterna och ⌥⌘ (⌥⇧⌘ för slutet), eller 0,1 s från menyn Trimma
• Kontrollerar att det finns tillräckligt med ledigt utrymme före export och visar hur mycket som behövs om det inte räcker
• Gränssnitt på 15 ytterligare språk

### id

**Name (20/30):** CutFast: Potong Klip  
**Subtitle (27/30):** Potongan tanpa encode ulang

**Description (1090/4000 characters):**

CutFast memotong satu waktu mulai dan selesai dari video dan menyimpan hasilnya sebagai file baru.

Atur rentang dengan playhead, kolom Mulai dan Selesai, atau kode waktu seperti 1:23.5. Menu Potong memiliki pintasan kurung: ⌘[ menandai awal, ⌘] menandai akhir, dan ⌘E mengekspor klip baru. ⌘↩ hanya memutar rentang yang dipilih; ⌥⌘ menggeser awal dan ⌥⇧⌘ akhir satu detik. Seret video ke jendela untuk membukanya.

Ekspor menggunakan passthrough. CutFast tidak meng-encode ulang dan menulis MOV baru atau MP4 yang kompatibel. Potongan mengikuti batas codec dan keyframe, sehingga klip mungkin mulai atau berakhir di luar frame yang Anda pilih. Ini tidak akurat per frame. Setelah ekspor, CutFast membaca ulang durasi klip dan menampilkan selisihnya dengan durasi yang diminta.

File asli tidak pernah ditimpa. Input dibatasi 2 GiB dan empat jam. Beberapa potongan dan codec yang tidak kompatibel tidak didukung.

CutFast berfungsi offline. Tidak perlu akun. Mengirim statistik penggunaan anonim (pembukaan app, lama sesi) ke server kami sendiri. Tidak ditautkan ke Anda, tidak digunakan untuk pelacakan. Nonaktifkan di Pengaturan. Beberapa pesan sistem, seperti Batal dan baris status tugas, mungkin masih muncul dalam bahasa Inggris.

**Keywords (100/100 bytes):** MOV,MP4,potong video,ekspor,kode waktu,frame kunci,passthrough,rentang video,awal akhir,video pendek

**What's New:**
• Menu Potong dengan pintasan kurung: ⌘[ dan ⌘] menandai awal dan akhir, ⌘E mengekspor
• Seret video ke jendela untuk membukanya
• Trek rentang dengan kode waktu; masukkan waktu seperti 1:23.5 atau dalam detik
• Klip bernama dan pembacaan ulang durasi yang diekspor
• Putar rentang (⌘↩) memutar dari penanda awal dan berhenti di penanda akhir, untuk memeriksa potongan sebelum disimpan
• Geser awal atau akhir 1 detik dengan tombol panah dan ⌥⌘ (⌥⇧⌘ untuk akhir), atau 0,1 detik dari menu Potong
• Sebelum ekspor, memeriksa ruang kosong yang cukup dan menyebutkan berapa yang dibutuhkan jika kurang
• Antarmuka dalam 15 bahasa tambahan
