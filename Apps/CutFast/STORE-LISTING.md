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

**Privacy labels and age rating:** Not completed against the exact candidate build.

**App Review notes:** Not ready. Add verified, app-specific test steps and limitations before submission.

This draft records copy only. It does not authorize publication.

## Next-version listing drafts (not pushed; 0.1.0 is waiting for App Review since 2026-12-12)

**Translations are machine-drafted and have not been reviewed by native speakers.** The en-US copy describes the next build on this branch (trim menu, drag and drop, timecode range track, named clips with length readback, nine added languages). Nothing in this section has been entered in App Store Connect or submitted. Counts: name and subtitle in characters, description in characters, keywords in UTF-8 bytes.

### en-US

**Name (19/30):** CutFast: Trim Clips  
**Subtitle (28/30):** Passthrough MOV and MP4 cuts

**Description (861/1200 characters):**

CutFast trims one start and end time out of a video and saves the result as a new file.

Set the range with the playhead, the Start and End fields, or timecode such as 1:23.5. The Trim menu has bracket shortcuts: ⌘[ marks the start, ⌘] marks the end, and ⌘E exports a new clip. Drag a video onto the window to open it.

Export uses passthrough. CutFast does not re-encode, and it writes a new MOV or a compatible MP4. Cuts follow codec and keyframe boundaries, so the clip may start or end away from the frame you chose. It is not frame-accurate. After export, CutFast reads back the clip's length and shows how it compares with the length you asked for.

The original file is never overwritten. Inputs are capped at 2 GiB and four hours. Multiple cuts and incompatible codecs are not supported.

CutFast works offline. It needs no account and collects no data.

**Keywords (88/100 bytes):** MOV,MP4,video cut,export,timecode,keyframe,passthrough,video range,start end,short video

**What's New:**
• Trim menu with bracket shortcuts: ⌘[ and ⌘] mark start and end, ⌘E exports
• Drag a video onto the window to open it
• Timecode range track; enter times as 1:23.5 or in seconds
• Named clips and a readback of the exported length
• Interface in nine more languages

### de-DE

**Name (24/30):** CutFast: Clips schneiden  
**Subtitle (26/30):** Schnitte ohne Neukodierung

**Description (1124/1200 characters):**

CutFast schneidet einen Anfang und ein Ende aus einem Video heraus und speichert das Ergebnis als neue Datei.

Den Bereich setzen Sie mit dem Abspielkopf, den Feldern Start und Ende oder mit Timecodes wie 1:23.5. Das Menü „Schneiden“ bietet Klammer-Kürzel: ⌘[ setzt den Anfang, ⌘] setzt das Ende, ⌘E exportiert einen neuen Clip. Ziehen Sie ein Video auf das Fenster, um es zu öffnen.

Der Export nutzt Passthrough. CutFast kodiert nicht neu und schreibt ein neues MOV oder ein kompatibles MP4. Schnitte folgen den Grenzen von Codec und Keyframes, daher kann der Clip gegenüber dem gewählten Bild früher oder später beginnen oder enden. Der Schnitt ist nicht bildgenau. Nach dem Export liest CutFast die Länge des Clips zurück und zeigt, wie sie zur angeforderten Länge passt.

Das Original wird nie überschrieben. Eingaben sind auf 2 GiB und vier Stunden begrenzt. Mehrfachschnitte und inkompatible Codecs werden nicht unterstützt.

CutFast funktioniert offline. Es braucht kein Konto und erfasst keine Daten. Einige Systemmeldungen, etwa „Abbrechen“ und Statuszeilen von Aufträgen, können weiterhin auf Englisch erscheinen.

**Keywords (92/100 bytes):** MOV,MP4,Video-Schnitt,Export,Timecode,Keyframe,Passthrough,Videobereich,Start Ende,Kurzvideo

**What's New:**
• Menü „Schneiden“ mit Klammer-Kürzeln: ⌘[ und ⌘] setzen Anfang und Ende, ⌘E exportiert
• Video per Drag & Drop auf das Fenster ziehen, um es zu öffnen
• Bereichsleiste mit Timecode-Eingabe wie 1:23.5 oder Sekunden
• Benannte Clips und Anzeige der gelesenen Länge nach dem Export
• Oberfläche in neun weiteren Sprachen

### es-ES

**Name (23/30):** CutFast: Recortar clips  
**Subtitle (22/30):** Cortes sin recodificar

**Description (1068/1200 characters):**

CutFast recorta un inicio y un final de un vídeo y guarda el resultado como un archivo nuevo.

Define el intervalo con el cabezal de reproducción, los campos Inicio y Fin, o con código de tiempo como 1:23.5. El menú Recortar tiene atajos con corchetes: ⌘[ marca el inicio, ⌘] marca el final y ⌘E exporta un clip nuevo. Arrastra un vídeo a la ventana para abrirlo.

La exportación usa passthrough. CutFast no recodifica y escribe un MOV nuevo o un MP4 compatible. Los cortes siguen los límites del códec y de los fotogramas clave, así que el clip puede empezar o terminar lejos del fotograma que elegiste. No es exacto fotograma a fotograma. Tras exportar, CutFast lee la duración del clip y muestra cómo se compara con la que pediste.

El original nunca se sobrescribe. Las entradas están limitadas a 2 GiB y cuatro horas. No se admiten varios cortes ni códecs incompatibles.

CutFast funciona sin conexión. No necesita cuenta y no recopila datos. Algunos mensajes del sistema, como Cancelar y las líneas de estado de los trabajos, pueden seguir apareciendo en inglés.

**Keywords (89/100 bytes):** MOV,MP4,corte de vídeo,exportar,código de tiempo,fotograma clave,passthrough,inicio fin

**What's New:**
• Menú Recortar con atajos de corchetes: ⌘[ y ⌘] marcan inicio y final, ⌘E exporta
• Arrastra un vídeo a la ventana para abrirlo
• Barra de intervalo con código de tiempo; escribe tiempos como 1:23.5 o segundos
• Clips con nombre y lectura de la duración exportada
• Interfaz en otros nueve idiomas

### fr-FR

**Name (26/30):** CutFast : Rogner des clips  
**Subtitle (24/30):** Découpes sans réencodage

**Description (1098/1200 characters):**

CutFast extrait un début et une fin d’une vidéo et enregistre le résultat dans un nouveau fichier.

Réglez l’intervalle avec la tête de lecture, les champs Début et Fin, ou un code temporel comme 1:23.5. Le menu Rogner propose des raccourcis entre crochets : ⌘[ marque le début, ⌘] marque la fin et ⌘E exporte un nouveau clip. Faites glisser une vidéo sur la fenêtre pour l’ouvrir.

L’export utilise le passthrough. CutFast ne réencode pas et écrit un MOV ou un MP4 compatible. Les coupes suivent les limites du codec et des images clés : le clip peut donc commencer ou finir à côté de l’image choisie. Ce n’est pas une coupe image par image. Après l’export, CutFast relit la durée du clip et indique l’écart avec la durée demandée.

L’original n’est jamais écrasé. Les entrées sont limitées à 2 Gio et quatre heures. Les coupes multiples et les codecs incompatibles ne sont pas pris en charge.

CutFast fonctionne hors ligne. Aucun compte n’est requis et aucune donnée n’est collectée. Certains messages système, comme Annuler et les lignes d’état des tâches, peuvent encore apparaître en anglais.

**Keywords (91/100 bytes):** MOV,MP4,découpe vidéo,export,code temporel,image clé,passthrough,plage vidéo,début fin

**What's New:**
• Menu Rogner avec raccourcis entre crochets : ⌘[ et ⌘] marquent début et fin, ⌘E exporte
• Faites glisser une vidéo sur la fenêtre pour l’ouvrir
• Piste d’intervalle avec code temporel ; saisie en 1:23.5 ou en secondes
• Clips nommés et relecture de la durée exportée
• Interface dans neuf autres langues

### it

**Name (22/30):** CutFast: Ritaglia clip  
**Subtitle (22/30):** Tagli senza ricodifica

**Description (1059/1200 characters):**

CutFast ritaglia un inizio e una fine da un video e salva il risultato come nuovo file.

Imposta l’intervallo con la testina di riproduzione, i campi Inizio e Fine o un timecode come 1:23.5. Il menu Ritaglia offre scorciatoie con parentesi: ⌘[ segna l’inizio, ⌘] segna la fine e ⌘E esporta una nuova clip. Trascina un video sulla finestra per aprirlo.

L’esportazione usa il passthrough. CutFast non ricodifica e scrive un MOV o un MP4 compatibile. I tagli seguono i limiti di codec e fotogrammi chiave, quindi la clip può iniziare o finire lontano dal fotogramma scelto. Non è un taglio fotogramma per fotogramma. Dopo l’esportazione, CutFast rilegge la durata della clip e mostra la differenza rispetto a quella richiesta.

L’originale non viene mai sovrascritto. Gli input sono limitati a 2 GiB e quattro ore. Tagli multipli e codec incompatibili non sono supportati.

CutFast funziona offline. Non richiede un account e non raccoglie dati. Alcuni messaggi di sistema, come Annulla e le righe di stato delle operazioni, possono comparire ancora in inglese.

**Keywords (96/100 bytes):** MOV,MP4,taglio video,esporta,timecode,fotogramma chiave,passthrough,intervallo video,inizio fine

**What's New:**
• Menu Ritaglia con scorciatoie a parentesi: ⌘[ e ⌘] segnano inizio e fine, ⌘E esporta
• Trascina un video sulla finestra per aprirlo
• Barra dell’intervallo con timecode; inserisci i tempi come 1:23.5 o in secondi
• Clip con nome e rilettura della durata esportata
• Interfaccia in altre nove lingue

### ja

**Name (17/30):** CutFast: クリップをトリム  
**Subtitle (13/30):** 再エンコードなしで切り出し

**Description (552/1200 characters):**

CutFast は、動画から開始位置と終了位置を指定して切り出し、結果を新しいファイルとして保存します。

範囲は再生ヘッド、「開始」と「終了」の欄、または 1:23.5 のようなタイムコードで指定できます。「トリム」メニューには角かっこのショートカットがあります。⌘[ で開始位置、⌘] で終了位置を設定し、⌘E で新しいクリップを書き出します。動画をウインドウにドラッグして開くこともできます。

書き出しはパススルーで行います。CutFast は再エンコードせず、新しい MOV または互換性のある MP4 を書き出します。カットはコーデックとキーフレームの境界に沿うため、クリップは選んだフレームから前後にずれて始まったり終わったりすることがあります。フレーム単位の正確さはありません。書き出し後、CutFast はクリップの長さを読み取り、指定した長さとの差を表示します。

元のファイルは上書きされません。入力は 2 GiB、4 時間までです。複数のカットや互換性のないコーデックには対応していません。

CutFast はオフラインで動作します。アカウントは不要で、データは収集しません。 「キャンセル」やジョブの状態表示など、一部のシステムメッセージは英語のまま表示されることがあります。

**Keywords (87/100 bytes):** MOV,MP4,動画切り出し,書き出し,タイムコード,パススルー,開始終了

**What's New:**
• 「トリム」メニューに角かっこのショートカット: ⌘[ と ⌘] で開始・終了を設定、⌘E で書き出し
• 動画をウインドウにドラッグして開けます
• タイムコードで範囲を表示・入力できるトラック
• 名前付きクリップと、書き出し後の長さの表示
• 9 言語を追加

### ko

**Name (15/30):** CutFast: 클립 다듬기  
**Subtitle (11/30):** 재인코딩 없이 자르기

**Description (558/1200 characters):**

CutFast는 동영상의 시작과 끝 시간을 지정해 잘라낸 뒤 결과를 새 파일로 저장합니다.

구간은 재생헤드, 시작과 끝 입력란, 또는 1:23.5 같은 타임코드로 지정합니다. 다듬기 메뉴에는 대괄호 단축키가 있습니다. ⌘[는 시작, ⌘]는 끝을 표시하고, ⌘E는 새 클립을 내보냅니다. 동영상을 창으로 끌어다 놓으면 열 수 있습니다.

내보내기는 패스스루 방식입니다. CutFast는 다시 인코딩하지 않고 새 MOV 또는 호환되는 MP4를 씁니다. 자르기는 코덱과 키프레임 경계를 따르므로, 클립이 선택한 프레임과 다른 위치에서 시작하거나 끝날 수 있습니다. 프레임 단위로 정확하지 않습니다. 내보낸 뒤 CutFast는 클립 길이를 다시 읽어 요청한 길이와 비교해 보여 줍니다.

원본 파일은 덮어쓰지 않습니다. 입력은 2GiB, 4시간까지 지원합니다. 여러 구간 자르기와 호환되지 않는 코덱은 지원하지 않습니다.

CutFast는 오프라인에서 작동합니다. 계정이 필요 없고 어떤 데이터도 수집하지 않습니다. '취소'나 작업 상태 줄 같은 일부 시스템 메시지는 여전히 영어로 표시될 수 있습니다.

**Keywords (97/100 bytes):** MOV,MP4,동영상 자르기,내보내기,타임코드,키프레임,패스스루,구간,시작 끝

**What's New:**
• 다듬기 메뉴의 대괄호 단축키: ⌘[와 ⌘]로 시작과 끝 표시, ⌘E로 내보내기
• 동영상을 창으로 끌어다 놓아 열기
• 타임코드가 표시되는 구간 트랙; 1:23.5 같은 시간이나 초 입력
• 이름이 붙은 클립과 내보낸 뒤 길이 표시
• 다른 9개 언어 지원

### pt-BR

**Name (24/30):** CutFast: Recortar clipes  
**Subtitle (24/30):** Cortes sem recodificação

**Description (1022/1200 characters):**

O CutFast recorta um início e um fim de um vídeo e salva o resultado como um arquivo novo.

Defina o intervalo com a cabeça de reprodução, os campos Início e Fim ou um código de tempo como 1:23.5. O menu Cortar tem atalhos com colchetes: ⌘[ marca o início, ⌘] marca o fim e ⌘E exporta um clipe novo. Arraste um vídeo para a janela para abri-lo.

A exportação usa passthrough. O CutFast não recodifica e grava um MOV novo ou um MP4 compatível. Os cortes seguem os limites do codec e dos quadros-chave, então o clipe pode começar ou terminar longe do quadro escolhido. Os cortes não são exatos quadro a quadro. Depois de exportar, o CutFast lê a duração do clipe e mostra a diferença em relação à duração pedida.

O original nunca é sobrescrito. As entradas são limitadas a 2 GiB e quatro horas. Vários cortes e codecs incompatíveis não são aceitos.

O CutFast funciona offline. Não exige conta e não coleta dados. Algumas mensagens do sistema, como Cancelar e as linhas de status de tarefas, ainda podem aparecer em inglês.

**Keywords (86/100 bytes):** MOV,MP4,corte de vídeo,exportar,código de tempo,quadro-chave,passthrough,início fim

**What's New:**
• Menu Cortar com atalhos de colchetes: ⌘[ e ⌘] marcam início e fim, ⌘E exporta
• Arraste um vídeo para a janela para abri-lo
• Faixa de intervalo com código de tempo; digite 1:23.5 ou segundos
• Clipes com nome e leitura da duração exportada
• Interface em outros nove idiomas

### vi

**Name (17/30):** CutFast: Cắt clip  
**Subtitle (20/30):** Cắt không tái mã hóa

**Description (971/1200 characters):**

CutFast cắt một điểm bắt đầu và kết thúc khỏi video rồi lưu kết quả thành tệp mới.

Đặt khoảng cắt bằng đầu phát, các ô Bắt đầu và Kết thúc, hoặc mã thời gian như 1:23.5. Menu Cắt có phím tắt dấu ngoặc: ⌘[ đánh dấu điểm bắt đầu, ⌘] đánh dấu điểm kết thúc và ⌘E xuất một clip mới. Kéo video vào cửa sổ để mở.

Xuất dùng chế độ passthrough. CutFast không mã hóa lại và ghi ra tệp MOV mới hoặc MP4 tương thích. Các điểm cắt bám theo ranh giới codec và khung khóa, nên clip có thể bắt đầu hoặc kết thúc lệch khỏi khung hình bạn chọn. Đây không phải cắt chính xác từng khung hình. Sau khi xuất, CutFast đọc lại độ dài clip và cho biết chênh lệch so với độ dài đã yêu cầu.

Bản gốc không bao giờ bị ghi đè. Đầu vào tối đa 2 GiB và bốn giờ. Không hỗ trợ nhiều lần cắt và codec không tương thích.

CutFast hoạt động ngoại tuyến. Không cần tài khoản và không thu thập dữ liệu. Một số thông báo hệ thống, chẳng hạn Hủy và dòng trạng thái tác vụ, vẫn có thể hiển thị bằng tiếng Anh.

**Keywords (91/100 bytes):** MOV,MP4,cắt video,xuất,mã thời gian,khung khóa,passthrough,bắt đầu kết thúc

**What's New:**
• Menu Cắt có phím tắt dấu ngoặc: ⌘[ và ⌘] đánh dấu đầu và cuối, ⌘E xuất
• Kéo video vào cửa sổ để mở
• Thanh khoảng cắt có mã thời gian; nhập 1:23.5 hoặc số giây
• Clip có tên và hiển thị độ dài đọc lại sau khi xuất
• Giao diện thêm chín ngôn ngữ

### zh-Hans

**Name (13/30):** CutFast: 修剪片段  
**Subtitle (9/30):** 无需重新编码的剪切

**Description (373/1200 characters):**

CutFast 从视频中截取一个开始时间和结束时间，并把结果保存为新文件。

可以用播放头、“开始”和“结束”输入框，或 1:23.5 这样的时间码设定范围。“修剪”菜单提供方括号快捷键：⌘[ 标记开始，⌘] 标记结束，⌘E 导出新剪辑。把视频拖到窗口上即可打开。

导出使用直通（passthrough），CutFast 不重新编码，输出新的 MOV 或兼容的 MP4。剪切点会跟随编解码器和关键帧边界，因此剪辑可能比你选的画面提前或延后开始或结束，并非逐帧精确。导出后，CutFast 会读取剪辑的时长，并显示它与你要求时长的差异。

原始文件不会被覆盖。输入文件最大 2 GiB、四小时。不支持多段剪切和不兼容的编解码器。

CutFast 可离线使用，无需账户，不收集任何数据。 部分系统消息（例如“取消”和任务状态行）可能仍以英文显示。

**Keywords (90/100 bytes):** MOV,MP4,视频剪切,导出,时间码,关键帧,直通,视频范围,开始结束,短视频

**What's New:**
• “修剪”菜单带方括号快捷键：⌘[ 和 ⌘] 标记开始和结束，⌘E 导出
• 把视频拖到窗口上即可打开
• 带时间码的范围轨道；可输入 1:23.5 或秒数
• 有名称的剪辑，并在导出后显示读取到的时长
• 界面新增九种语言
