# Reclaim for Mac — Mac App Store listing draft

**Status:** English (US) copy and primary category synced to App Store Connect on 2026-12-08; no build attached; not submitted.
**Locale:** en-US.  
**Source:** [PRODUCT.md](PRODUCT.md) and [DESIGN.md](DESIGN.md).  
**Primary App Store category:** Utilities (`UTILITIES`), mapped from `LSApplicationCategoryType` and read back on 2026-12-08.
**Age rating:** 4+ (`FOUR_PLUS` read back from ASC on 2026-12-08); draft declaration, review before submission.
**Name check:** Authenticated App Store Connect readback on 2026-12-08 matched the en-US name, subtitle, description, support URL and privacy URL to this draft.

## Customer-facing copy

**App name (15/30 characters):** Reclaim for Mac

**Subtitle (28/30 characters):** See what is using disk space

**Promotional text:** Not set. No current promotion is approved.

**Description (462/4000 characters):**

Scan a chosen folder and rank ordinary files by logical size. Where the file system reports allocated blocks, show that value separately. Filter by name, extension, type, or size, and export a CSV when requested.

The scan skips hidden items, package interiors, and symbolic links, and stops at its announced item limit. Allocated blocks can be unavailable or overlap for APFS clones; they are not an estimate of recoverable space. Reclaim does not delete files.


## Support and privacy URLs

- **Support URL:** https://cjs.vn/mac-app-support/
- **Privacy policy URL:** https://cjs.vn/mac-app-privacy/
- Both public pages returned HTTP 200 on 2026-12-07. The source pages are in cjs.vn commit `b2fffb04ad4f4b56c083c3d3ba953cb1375553fc`. This verifies page availability; it does not verify the current App Store Connect record.

## Fields still open

**Keywords (100-byte field):** Not ready. Apple Ads popularity and trademark/competitor checks are incomplete. Do not upload candidate terms as final keywords.

**Unranked candidate terms for research only:** disk space, large files, folder size, storage scan, file size

**Primary category:** Not approved. Confirm the category in App Store Connect and align it with the Xcode category.

**Price and availability:** Not approved. The price in PRODUCT.md is a hypothesis, not a release decision.

**Screenshots and previews:** Not captured. Use actual candidate-build screens after native QA; concept art is not a product screenshot.

**Privacy labels and age rating:** Not completed against the exact candidate build. Privacy label answer since 2026-12-19 (TelemetryKit): Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID); not used to track. See [docs/TELEMETRY.md](../../docs/TELEMETRY.md).

**App Review notes:** Not ready. Add verified, app-specific test steps and limitations before submission.

This draft records copy only. It does not authorize publication.

## Next version (0.1.1) — localized listing drafts (not native-reviewed)

Drafted by the mac-improve run 20261216-0035-Reclaim. Not pushed to App Store Connect; 0.1.0 is in review. Translations are machine-drafted and must be checked by a native speaker before upload.

Counts: name and subtitle in characters (limit 30); promotional text in characters (limit 170); keywords in UTF-8 bytes (limit 100); description and What's New in characters (description limit 4000).

### en-US

- **Name** (15/30): Reclaim for Mac
- **Subtitle** (28/30): See what is using disk space
- **Promotional text** (135/170): Scan a folder, rank files by logical size, and compare reported allocation. Filter, reveal in Finder, and export a CSV when you choose.
- **Keywords** (84/100 bytes): disk space,large files,storage scan,folder size,file size,d drive,cleanup review,Mac
- **Description** (535/4000):

  Scan a chosen folder and rank ordinary files by logical size. Where the file system reports allocated blocks, show that value separately. Filter by name, type, or size, then reveal a file in Finder or export a CSV when you choose.

  Scanning skips hidden items, package interiors, and symbolic links, and stops at its announced item limit. Allocated blocks can be unavailable or overlap for APFS clones; they are not an estimate of recoverable space. Reclaim never deletes files, does not read browsing history and never sends file names or paths. Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings.

- **What's New** (en-US, updated 2026-12-19):

  - Reclaim menu with shortcuts: Scan Folder (⌘O), Rescan Folder (⌘R), Cancel Scan (⌘.), Reveal in Finder (⇧⌘R), Export Filtered List (⌘E) and Clear Filters (⇧⌘K).
  - Drop a folder onto the window to scan it.
  - The largest file types show a proportional share bar and accessible labels.
  - Every file row has a VoiceOver sentence with logical size, reported allocation and notes.
  - Largest folders: see which top-level folder holds the most bytes, then click it to filter the list.
  - Sort the file table by name, size, reported allocation, last modified or location.
  - Quick Look the selected file with Space or ⌘Y; right-click for Quick Look, Reveal in Finder and Copy Path (⌥⌘C).
  - New "Untouched for" filter (6 months, 1 year, 2 years) and a Last modified column; the CSV adds last_modified.
  - Interface available in German, Spanish, French, Italian, Japanese, Korean, Portuguese (Brazil), Vietnamese, Simplified Chinese, Dutch, Polish and Turkish. Shared job status text stays English.

  (2026-12-19: the Largest folders, sorting, Quick Look and Untouched-for bullets are in English only; the other locales' What's New must be extended with them before upload.)

### de-DE

- **Name** (15/30): Reclaim for Mac
- **Subtitle** (26/30): Sehen, was Speicher belegt
- **Promotional text** (156/170): Ordner scannen, Dateien nach logischer Größe sortieren und die gemeldete Belegung vergleichen. Filtern, im Finder zeigen und CSV nur auf Wunsch exportieren.
- **Keywords** (92/100 bytes): Speicherplatz, große Dateien, Speicheranalyse, Ordnergröße, Dateigröße, Festplatte, Mac
- **Description** (592/4000):

  Einen ausgewählten Ordner scannen und gewöhnliche Dateien nach logischer Größe sortieren. Wenn das Dateisystem belegte Blöcke meldet, wird dieser Wert getrennt angezeigt. Nach Name, Typ oder Größe filtern und eine Datei im Finder zeigen oder auf Wunsch eine CSV exportieren.

  Der Scan überspringt versteckte Objekte, Paketinhalt und symbolische Links und stoppt am angekündigten Limit. Belegte Blöcke können fehlen oder sich bei APFS-Klonen überschneiden; sie sind keine Schätzung des freigebbaren Speichers. Reclaim löscht niemals Dateien, liest keinen Browserverlauf und sendet keine Dateinamen oder Pfade. Sendet anonyme Nutzungsstatistiken (App-Starts, Sitzungsdauer) an unseren eigenen Server. Nicht mit Ihnen verknüpft, nicht zum Tracking verwendet. In den Einstellungen abschaltbar.

- **What's New** (652/4000):

  - Reclaim-Menü mit Tastenkürzeln: Ordner scannen (⌘O), Ordner erneut scannen (⌘R), Scan abbrechen (⌘.), Im Finder zeigen (⇧⌘R), gefilterte Liste exportieren (⌘E) und Filter löschen (⇧⌘K).
  - Einen Ordner zum Scannen auf das Fenster ziehen.
  - Die größten Dateitypen zeigen einen anteiligen Balken und zugängliche Beschriftungen.
  - Jede Dateizeile hat einen VoiceOver-Satz mit logischer Größe, gemeldeter Belegung und Hinweisen.
  - Oberfläche auf Deutsch, Spanisch, Französisch, Italienisch, Japanisch, Koreanisch, Portugiesisch (Brasilien), Vietnamesisch und Chinesisch (vereinfacht). Statusmeldungen des gemeinsam genutzten Auftrags bleiben auf Englisch.

### es-ES

- **Name** (15/30): Reclaim for Mac
- **Subtitle** (23/30): Mira qué ocupa tu disco
- **Promotional text** (144/170): Analice una carpeta, ordene archivos por tamaño lógico y compare la asignación informada. Filtre, muestre en Finder y exporte CSV cuando quiera.
- **Keywords** (94/100 bytes): espacio en disco,archivos grandes,análisis almacenamiento,tamaño carpeta,tamaño archivo,Mac
- **Description** (570/4000):

  Analice una carpeta elegida y ordene los archivos normales por tamaño lógico. Si el sistema de archivos informa bloques asignados, muestre ese valor por separado. Filtre por nombre, tipo o tamaño y muestre un archivo en Finder o exporte un CSV cuando quiera.

  El análisis omite elementos ocultos, interiores de paquetes y enlaces simbólicos, y se detiene en su límite anunciado. Los bloques asignados pueden faltar o solaparse en clones APFS; no son una estimación de espacio recuperable. Reclaim nunca elimina archivos, no lee el historial de navegación ni envía nombres de archivo ni rutas. Envía estadísticas de uso anónimas (aperturas de la app, duración de la sesión) a nuestro propio servidor. No vinculadas a usted ni usadas para rastrearle. Puede desactivarlo en Ajustes.

- **What's New** (573/4000):

  - Menú Reclaim con atajos: Analizar carpeta (⌘O), Volver a analizar (⌘R), Cancelar análisis (⌘.), Mostrar en Finder (⇧⌘R), Exportar lista filtrada (⌘E) y Borrar filtros (⇧⌘K).
  - Arrastre una carpeta a la ventana para analizarla.
  - Los tipos más grandes muestran una barra proporcional y etiquetas accesibles.
  - Cada fila tiene una frase de VoiceOver con tamaño lógico, asignación informada y notas.
  - Interfaz en alemán, español, francés, italiano, japonés, coreano, portugués (Brasil), vietnamita y chino simplificado. El estado compartido del trabajo permanece en inglés.

### fr-FR

- **Name** (15/30): Reclaim for Mac
- **Subtitle** (28/30): Voir ce qui occupe le disque
- **Promotional text** (148/170): Analysez un dossier, classez les fichiers par taille logique et comparez l’allocation signalée. Filtrez, affichez dans le Finder et exportez un CSV.
- **Keywords** (78/100 bytes): espace disque,gros fichiers,analyse stockage,taille dossier,taille fichier,Mac
- **Description** (639/4000):

  Analysez un dossier choisi et classez les fichiers ordinaires par taille logique. Lorsque le système de fichiers signale des blocs alloués, affichez cette valeur séparément. Filtrez par nom, type ou taille, puis affichez un fichier dans le Finder ou exportez un CSV au besoin.

  L’analyse ignore les éléments masqués, l’intérieur des paquets et les liens symboliques, et s’arrête à sa limite annoncée. Les blocs alloués peuvent manquer ou se chevaucher pour les clones APFS ; ils ne constituent pas une estimation d’espace récupérable. Reclaim ne supprime jamais de fichiers, ne lit pas l’historique de navigation et n’envoie aucun nom de fichier ni chemin. Envoie des statistiques d’utilisation anonymes (ouvertures de l’app, durée des sessions) à notre propre serveur. Non associées à vous, non utilisées pour le suivi. Désactivable dans les Réglages.

- **What's New** (611/4000):

  - Menu Reclaim avec raccourcis : Analyser un dossier (⌘O), Relancer l’analyse (⌘R), Annuler l’analyse (⌘.), Afficher dans le Finder (⇧⌘R), Exporter la liste filtrée (⌘E) et Effacer les filtres (⇧⌘K).
  - Déposez un dossier sur la fenêtre pour l’analyser.
  - Les principaux types affichent une barre proportionnelle et des libellés accessibles.
  - Chaque ligne possède une phrase VoiceOver avec taille logique, allocation signalée et remarques.
  - Interface en allemand, espagnol, français, italien, japonais, coréen, portugais (Brésil), vietnamien et chinois simplifié. Le statut partagé des tâches reste en anglais.

### it

- **Name** (15/30): Reclaim for Mac
- **Subtitle** (27/30): Scopri cosa occupa il disco
- **Promotional text** (152/170): Analizza una cartella, ordina i file per dimensione logica e confronta l’allocazione segnalata. Filtra, mostra nel Finder ed esporta un CSV quando vuoi.
- **Keywords** (86/100 bytes): spazio disco,file grandi,analisi archiviazione,dimensione cartella,dimensione file,Mac
- **Description** (572/4000):

  Analizza una cartella scelta e ordina i file normali per dimensione logica. Quando il file system segnala blocchi allocati, mostra quel valore separatamente. Filtra per nome, tipo o dimensione, poi mostra un file nel Finder o esporta un CSV quando vuoi.

  L’analisi ignora elementi nascosti, contenuto dei pacchetti e collegamenti simbolici e si ferma al limite annunciato. I blocchi allocati possono mancare o sovrapporsi per i cloni APFS; non sono una stima dello spazio recuperabile. Reclaim non elimina mai file, non legge la cronologia di navigazione e non invia nomi di file né percorsi. Invia statistiche di utilizzo anonime (aperture dell’app, durata delle sessioni) al nostro server. Non collegate a te, non usate per il tracciamento. Puoi disattivarle nelle Impostazioni.

- **What's New** (588/4000):

  - Menu Reclaim con scorciatoie: Analizza cartella (⌘O), Rianalizza cartella (⌘R), Annulla analisi (⌘.), Mostra nel Finder (⇧⌘R), Esporta elenco filtrato (⌘E) e Cancella filtri (⇧⌘K).
  - Trascina una cartella nella finestra per analizzarla.
  - I tipi più grandi mostrano una barra proporzionale ed etichette accessibili.
  - Ogni riga ha una frase VoiceOver con dimensione logica, allocazione segnalata e note.
  - Interfaccia in tedesco, spagnolo, francese, italiano, giapponese, coreano, portoghese (Brasile), vietnamita e cinese semplificato. Lo stato condiviso dei processi resta in inglese.

### ja

- **Name** (15/30): Reclaim for Mac
- **Subtitle** (12/30): ディスク容量の内訳を確認
- **Promotional text** (72/170): フォルダをスキャンして論理サイズ順に並べ、報告された割り当てを比較。フィルタ、Finder で表示、必要なときだけ CSV 書き出しができます。
- **Keywords** (88/100 bytes): ディスク容量,大きなファイル,ストレージ分析,フォルダサイズ,Mac
- **Description** (267/4000):

  選んだフォルダをスキャンし、通常のファイルを論理サイズ順に並べます。ファイルシステムが割り当てブロックを報告する場合は、その値を別に表示します。名前、種類、サイズで絞り込み、Finder で表示したり必要なときだけ CSV を書き出したりできます。

  スキャンは隠し項目、パッケージ内部、シンボリックリンクを除外し、表示された上限で停止します。割り当てブロックは不明な場合や APFS クローンで重複する場合があり、回収可能な容量の見積もりではありません。Reclaim はファイルを削除せず、閲覧履歴を読まず、ファイル名やパスを送信しません。匿名の使用状況統計（アプリの起動、セッションの長さ）を当社のサーバへ送信します。あなた個人とは結び付けられず、トラッキングには使用されません。設定でオフにできます。

- **What's New** (299/4000):

  - Reclaim メニューとショートカット: フォルダをスキャン（⌘O）、再スキャン（⌘R）、スキャンをキャンセル（⌘.）、Finder で表示（⇧⌘R）、絞り込みリストを書き出す（⌘E）、絞り込みをクリア（⇧⌘K）。
  - フォルダをウインドウにドロップしてスキャンできます。
  - 大きい種類に比率バーとアクセシブルなラベルを表示します。
  - 各行に論理サイズ、報告された割り当て、注記を含む VoiceOver 文があります。
  - ドイツ語、スペイン語、フランス語、イタリア語、日本語、韓国語、ポルトガル語（ブラジル）、ベトナム語、簡体字中国語に対応。共有のジョブ状態テキストは英語のままです。

### ko

- **Name** (15/30): Reclaim for Mac
- **Subtitle** (13/30): 디스크 공간 사용처 확인
- **Promotional text** (82/170): 폴더를 검사해 논리 크기순으로 파일을 정렬하고 보고된 할당량을 비교하세요. 필터링, Finder에서 보기, 필요할 때 CSV 내보내기가 가능합니다.
- **Keywords** (80/100 bytes): 디스크 공간,큰 파일,저장 공간 분석,폴더 크기,파일 크기,Mac
- **Description** (283/4000):

  선택한 폴더를 검사하고 일반 파일을 논리 크기순으로 정렬합니다. 파일 시스템이 할당 블록을 보고하면 해당 값을 별도로 표시합니다. 이름, 유형 또는 크기로 필터링한 뒤 Finder에서 파일을 보거나 원할 때 CSV를 내보내세요.

  검사는 숨김 항목, 패키지 내부, 심볼릭 링크를 건너뛰며 안내된 한도에서 멈춥니다. 할당 블록은 없을 수 있고 APFS 클론에서 겹칠 수 있으며, 확보 가능한 공간의 추정치가 아닙니다. Reclaim은 파일을 삭제하지 않고 방문 기록을 읽지 않으며 파일 이름이나 경로를 전송하지 않습니다. 익명 사용 통계(앱 실행, 세션 길이)를 자체 서버로 보냅니다. 사용자와 연결되지 않으며 추적에 사용되지 않습니다. 설정에서 끌 수 있습니다.

- **What's New** (314/4000):

  - Reclaim 메뉴와 단축키: 폴더 검색(⌘O), 폴더 다시 검색(⌘R), 검색 취소(⌘.), Finder에서 보기(⇧⌘R), 필터된 목록 내보내기(⌘E), 필터 지우기(⇧⌘K).
  - 폴더를 창에 끌어 놓아 검사할 수 있습니다.
  - 가장 큰 유형에 비율 막대와 접근성 레이블을 표시합니다.
  - 각 파일 행에 논리 크기, 보고된 할당량, 참고 사항을 담은 VoiceOver 문장이 있습니다.
  - 독일어, 스페인어, 프랑스어, 이탈리아어, 일본어, 한국어, 포르투갈어(브라질), 베트남어, 중국어(간체)를 지원합니다. 공유 작업 상태 텍스트는 영어로 유지됩니다.

### pt-BR

- **Name** (15/30): Reclaim for Mac
- **Subtitle** (24/30): Veja o que ocupa o disco
- **Promotional text** (141/170): Verifique uma pasta, ordene arquivos por tamanho lógico e compare a alocação informada. Filtre, mostre no Finder e exporte CSV quando quiser.
- **Keywords** (90/100 bytes): espaço em disco,arquivos grandes,análise armazenamento,tamanho pasta,tamanho arquivo,Mac
- **Description** (552/4000):

  Verifique uma pasta escolhida e ordene arquivos comuns por tamanho lógico. Quando o sistema de arquivos informa blocos alocados, mostre esse valor separadamente. Filtre por nome, tipo ou tamanho e mostre um arquivo no Finder ou exporte um CSV quando quiser.

  A verificação ignora itens ocultos, conteúdo de pacotes e links simbólicos, e para no limite anunciado. Blocos alocados podem faltar ou se sobrepor em clones APFS; não são uma estimativa de espaço recuperável. O Reclaim nunca exclui arquivos, não lê o histórico de navegação e não envia nomes de arquivos nem caminhos. Envia estatísticas de uso anônimas (aberturas do app, duração das sessões) para o nosso próprio servidor. Não vinculadas a você, não usadas para rastreamento. Desative em Ajustes.

- **What's New** (575/4000):

  - Menu Reclaim com atalhos: Verificar pasta (⌘O), Verificar pasta novamente (⌘R), Cancelar verificação (⌘.), Mostrar no Finder (⇧⌘R), Exportar lista filtrada (⌘E) e Limpar filtros (⇧⌘K).
  - Solte uma pasta na janela para verificá-la.
  - Os maiores tipos mostram uma barra proporcional e rótulos acessíveis.
  - Cada linha tem uma frase de VoiceOver com tamanho lógico, alocação informada e observações.
  - Interface em alemão, espanhol, francês, italiano, japonês, coreano, português (Brasil), vietnamita e chinês simplificado. O texto de status compartilhado permanece em inglês.

### vi

- **Name** (15/30): Reclaim for Mac
- **Subtitle** (28/30): Xem dung lượng đĩa đang dùng
- **Promotional text** (131/170): Quét thư mục, xếp hạng tệp theo kích thước logic và so sánh cấp phát được báo cáo. Lọc, hiện trong Finder và xuất CSV khi bạn muốn.
- **Keywords** (84/100 bytes): dung lượng đĩa,tệp lớn,phân tích lưu trữ,kích thước thư mục,Mac
- **Description** (517/4000):

  Quét thư mục đã chọn và xếp hạng tệp thông thường theo kích thước logic. Khi hệ thống tệp báo cáo khối đã cấp phát, hiển thị giá trị đó riêng. Lọc theo tên, loại hoặc kích thước, sau đó hiện tệp trong Finder hoặc xuất CSV khi bạn muốn.

  Quét bỏ qua mục ẩn, nội dung gói và liên kết tượng trưng, dừng ở giới hạn đã công bố. Khối đã cấp phát có thể thiếu hoặc chồng lấn với bản sao APFS; đây không phải ước tính dung lượng có thể thu hồi. Reclaim không bao giờ xóa tệp, không đọc lịch sử duyệt web và không gửi tên tệp hay đường dẫn. Gửi thống kê sử dụng ẩn danh (số lần mở ứng dụng, thời lượng phiên) đến máy chủ của chúng tôi. Không liên kết với bạn, không dùng để theo dõi. Có thể tắt trong Cài đặt.

- **What's New** (498/4000):

  - Menu Reclaim với phím tắt: Quét thư mục (⌘O), Quét lại thư mục (⌘R), Hủy quét (⌘.), Hiện trong Finder (⇧⌘R), Xuất danh sách đã lọc (⌘E) và Xóa bộ lọc (⇧⌘K).
  - Thả thư mục vào cửa sổ để quét.
  - Loại tệp lớn nhất hiển thị thanh tỷ lệ và nhãn trợ năng.
  - Mỗi hàng có câu VoiceOver gồm kích thước logic, cấp phát được báo cáo và ghi chú.
  - Giao diện có tiếng Đức, Tây Ban Nha, Pháp, Ý, Nhật, Hàn, Bồ Đào Nha (Brazil), Việt và Trung (giản thể). Văn bản trạng thái tác vụ dùng chung vẫn bằng tiếng Anh.

### zh-Hans

- **Name** (15/30): Reclaim for Mac
- **Subtitle** (11/30): 查看磁盘空间被什么占用
- **Promotional text** (49/170): 扫描文件夹，按逻辑大小排列文件，并比较报告的已分配大小。可筛选、在访达中显示，并随时导出 CSV。
- **Keywords** (68/100 bytes): 磁盘空间,大文件,存储分析,文件夹大小,文件大小,Mac
- **Description** (173/4000):

  扫描所选文件夹并按逻辑大小排列普通文件。当文件系统报告已分配块时，单独显示该值。按名称、类型或大小筛选，然后在访达中显示文件或按需导出 CSV。

  扫描会跳过隐藏项目、包内部内容和符号链接，并在公布的上限处停止。已分配块可能缺失，或在 APFS 克隆之间重叠；它们不代表可恢复空间。Reclaim 从不删除文件，不读取浏览历史记录，也不发送文件名或路径。向我们自己的服务器发送匿名使用统计（应用打开次数、会话时长）。不与你关联，不用于跟踪。可在设置中关闭。

- **What's New** (225/4000):

  - Reclaim 菜单与快捷键：扫描文件夹（⌘O）、重新扫描文件夹（⌘R）、取消扫描（⌘.）、在访达中显示（⇧⌘R）、导出筛选后的列表（⌘E）和清除筛选（⇧⌘K）。
  - 可将文件夹拖入窗口进行扫描。
  - 最大的文件类型显示比例条和无障碍标签。
  - 每个文件行都有包含逻辑大小、报告的已分配大小和备注的 VoiceOver 句子。
  - 界面支持德语、西班牙语、法语、意大利语、日语、韩语、葡萄牙语（巴西）、越南语和简体中文。共享任务状态文字保持英文。

### nl-NL

- **Name** (15/30): Reclaim for Mac
- **Subtitle** (29/30): Zie wat schijfruimte gebruikt
- **Promotional text** (157/170): Scan een map, rangschik bestanden op logische grootte en vergelijk de gemelde schijfgrootte. Filter, toon in Finder en exporteer een CSV wanneer je dat wilt.
- **Keywords** (83/100 bytes): schijfruimte,grote bestanden,opslag scannen,mapgrootte,bestandsgrootte,harde schijf
- **Description** (783/4000):

  Scan een gekozen map en rangschik gewone bestanden op logische grootte. Wanneer het bestandssysteem toegewezen blokken meldt, toont Reclaim die waarde apart. Filter op naam, type of grootte en toon daarna een bestand in Finder of exporteer op verzoek een CSV.

  De scan slaat verborgen items, pakketinhoud en symbolische koppelingen over en stopt bij de aangekondigde limiet voor items. Toegewezen blokken kunnen ontbreken of overlappen bij APFS-klonen; het is geen schatting van terugwinbare ruimte. Reclaim verwijdert nooit bestanden, leest geen browsegeschiedenis en verstuurt nooit bestandsnamen of paden. Stuurt anonieme gebruiksstatistieken (app-starts, sessieduur) naar onze eigen server. Niet gekoppeld aan jou en niet gebruikt voor tracking. Uit te schakelen in Instellingen.
- **What's New** (599/4000):

  - Reclaim-menu met sneltoetsen: Map scannen (⌘O), Map opnieuw scannen (⌘R), Scan annuleren (⌘.), Toon in Finder (⇧⌘R), Gefilterde lijst exporteren (⌘E) en Filters wissen (⇧⌘K).
  - Zet een map op het venster om te scannen.
  - De grootste bestandstypen tonen een evenredige balk en toegankelijke labels.
  - Elke bestandsrij heeft een VoiceOver-zin met logische grootte, gemelde schijfgrootte en notities.
  - Interface beschikbaar in Duits, Spaans, Frans, Italiaans, Japans, Koreaans, Portugees (Brazilië), Vietnamees, vereenvoudigd Chinees, Nederlands, Pools en Turks. Gedeelde taakstatustekst blijft in het Engels.

### pl

- **Name** (15/30): Reclaim for Mac
- **Subtitle** (24/30): Sprawdź, co zajmuje dysk
- **Promotional text** (144/170): Skanuj folder, sortuj pliki według rozmiaru logicznego i porównuj zgłaszaną zajętość. Filtruj, pokazuj w Finderze i eksportuj CSV, gdy zechcesz.
- **Keywords** (87/100 bytes): miejsce na dysku,duże pliki,analiza pamięci,rozmiar folderu,rozmiar pliku,dysk twardy
- **Description** (803/4000):

  Przeskanuj wybrany folder i uszereguj zwykłe pliki według rozmiaru logicznego. Gdy system plików zgłasza zajęte bloki, Reclaim pokazuje tę wartość osobno. Filtruj według nazwy, typu lub rozmiaru, a następnie pokaż plik w Finderze albo eksportuj CSV, gdy zechcesz.

  Skanowanie pomija ukryte elementy, zawartość pakietów i dowiązania symboliczne oraz zatrzymuje się na ogłoszonym limicie elementów. Zajęte bloki mogą być niedostępne lub nakładać się przy klonach APFS; nie są szacunkiem miejsca do odzyskania. Reclaim nigdy nie usuwa plików, nie czyta historii przeglądania i nie wysyła nazw plików ani ścieżek. Wysyła anonimowe statystyki użytkowania (uruchomienia aplikacji, długość sesji) na nasz własny serwer. Nie są powiązane z Tobą ani wykorzystywane do śledzenia. Można to wyłączyć w Ustawieniach.
- **What's New** (653/4000):

  - Menu Reclaim ze skrótami: Skanuj folder (⌘O), Skanuj folder ponownie (⌘R), Anuluj skanowanie (⌘.), Pokaż w Finderze (⇧⌘R), Eksportuj przefiltrowaną listę (⌘E) i Wyczyść filtry (⇧⌘K).
  - Przeciągnij folder na okno, aby go przeskanować.
  - Największe typy plików pokazują proporcjonalny pasek udziału i etykiety dostępne dla VoiceOver.
  - Każdy wiersz pliku ma zdanie dla VoiceOver z rozmiarem logicznym, zgłaszaną zajętością i notatkami.
  - Interfejs dostępny po niemiecku, hiszpańsku, francusku, włosku, japońsku, koreańsku, portugalsku (Brazylia), wietnamsku, chińsku uproszczonym, holendersku, polsku i turecku. Wspólny tekst stanu zadania pozostaje po angielsku.

### tr

- **Name** (15/30): Reclaim for Mac
- **Subtitle** (27/30): Neyin yer kapladığını görün
- **Promotional text** (162/170): Klasörü tarayın, dosyaları mantıksal boyuta göre sıralayın ve bildirilen ayrılmış boyutları karşılaştırın. Filtreleyin, Finder'da gösterin ya da CSV dışa aktarın.
- **Keywords** (99/100 bytes): disk alanı,büyük dosyalar,depolama taraması,klasör boyutu,dosya boyutu,sabit disk,alan analizi
- **Description** (773/4000):

  Seçtiğiniz bir klasörü tarayın ve olağan dosyaları mantıksal boyuta göre sıralayın. Dosya sistemi ayrılmış blokları bildirdiğinde Reclaim bu değeri ayrıca gösterir. Ada, türe veya boyuta göre filtreleyin; ardından bir dosyayı Finder'da gösterin ya da isterseniz CSV dışa aktarın.

  Tarama gizli öğeleri, paket içeriklerini ve sembolik bağlantıları atlar; duyurulan öğe sınırında durur. APFS klonlarında ayrılmış bloklar eksik olabilir ya da çakışabilir; bunlar geri kazanılabilir alanın tahmini değildir. Reclaim dosyaları asla silmez, tarayıcı geçmişini okumaz ve dosya adlarını ya da yolları göndermez. Anonim kullanım istatistiklerini (uygulama açılışları, oturum süresi) kendi sunucumuza gönderir. Size bağlanmaz ve izleme için kullanılmaz. Ayarlar'dan kapatabilirsiniz.
- **What's New** (630/4000):

  - Kısayollu Reclaim menüsü: Klasörü Tara (⌘O), Klasörü Yeniden Tara (⌘R), Taramayı İptal Et (⌘.), Finder'da Göster (⇧⌘R), Filtrelenmiş Listeyi Dışa Aktar (⌘E) ve Filtreleri Kaldır (⇧⌘K).
  - Klasörü taramak için pencereye sürükleyin.
  - En büyük dosya türleri orantılı bir pay çubuğu ve erişilebilir etiketler gösterir.
  - Her dosya satırında mantıksal boyut, bildirilen ayrılmış boyut ve notları içeren bir VoiceOver cümlesi bulunur.
  - Arayüz Almanca, İspanyolca, Fransızca, İtalyanca, Japonca, Korece, Portekizce (Brezilya), Vietnamca, Basitleştirilmiş Çince, Hollandaca, Lehçe ve Türkçe kullanılabilir. Ortak iş durumu metni İngilizce kalır.
