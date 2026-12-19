# Print Preflight — Mac App Store listing draft

**Status:** English (US) copy and primary category synced to App Store Connect on 2026-12-08; no build attached; not submitted.
**Locale:** en-US.  
**Source:** [PRODUCT.md](PRODUCT.md) and [DESIGN.md](DESIGN.md).  
**Primary App Store category:** Productivity (`PRODUCTIVITY`), mapped from `LSApplicationCategoryType` and read back on 2026-12-08.
**Age rating:** 4+ (`FOUR_PLUS` read back from ASC on 2026-12-08); draft declaration, review before submission.
**Name check:** Authenticated App Store Connect readback on 2026-12-08 matched the en-US name, subtitle, description, support URL and privacy URL to this draft.

## Customer-facing copy

**App name (15/30 characters):** Print Preflight

**Subtitle (23/30 characters):** Check PDF page geometry

**Promotional text:** Not set. No current promotion is approved.

**Description (333/4000 characters):**

Check PDF page geometry across a batch and export a review report. Inspect the measurements before sending a job onward.

Print Preflight is not a PDF/X validator. It does not verify color, resolution, ink coverage, font embedding, or press readiness unless a specific check is described for the build. It does not alter source PDFs.


## Support and privacy URLs

- **Support URL:** https://cjs.vn/mac-app-support/
- **Privacy policy URL:** https://cjs.vn/mac-app-privacy/
- Both public pages returned HTTP 200 on 2026-12-07. The source pages are in cjs.vn commit `b2fffb04ad4f4b56c083c3d3ba953cb1375553fc`. This verifies page availability; it does not verify the current App Store Connect record.

## Fields still open

**Keywords (100-byte field):** Not ready. Apple Ads popularity and trademark/competitor checks are incomplete. Do not upload candidate terms as final keywords.

**Unranked candidate terms for research only:** PDF geometry, print preflight, page boxes, bleed check, PDF review

**Primary category:** Not approved. Confirm the category in App Store Connect and align it with the Xcode category.

**Price and availability:** Not approved. The price in PRODUCT.md is a hypothesis, not a release decision.

**Screenshots and previews:** Not captured. Use actual candidate-build screens after native QA; concept art is not a product screenshot.

**Privacy labels and age rating:** Not completed against the exact candidate build. Privacy label answer since 2026-12-19 (TelemetryKit): Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID); not used to track. See [docs/TELEMETRY.md](../../docs/TELEMETRY.md).

**App Review notes:** Not ready. Add verified, app-specific test steps and limitations before submission.

This draft records copy only. It does not authorize publication.

## Next version (0.1.1) — localized listing drafts (not native-reviewed)

Drafted by the unattended mac-improve run 20261215-0439. Not pushed to App Store Connect; 0.1.0 is in review. Print Preflight is a high-consequence app, so the founder approves submission. Translations are machine-drafted and must be checked by a native speaker with prepress vocabulary before upload.

Counts: name and subtitle in characters (limit 30); promotional text in characters (limit 170); keywords in UTF-8 bytes (limit 100); description and What's New in characters (description limit 4000).

### en-US

- **Name** (15/30): Print Preflight
- **Subtitle** (23/30): Check PDF page geometry
- **Promotional text** (162/170): Check trim, bleed and media boxes across many PDFs and export a review PDF. Runs on your Mac, never changes source files, and your printer still approves the job.
- **Keywords** (96/100 bytes): pdf geometry,page boxes,trim box,bleed box,media box,bleed check,pdf review,trim size,job folder
- **Description** (763/4000):

  Check the trim box, bleed box and media box of each page across a batch of PDFs or job folders. Print Preflight compares them with a minimum bleed and an optional target trim size, and lists the findings for each file.

  Export a review PDF that lists the criteria, the findings and what was not checked. Add files by dragging PDFs or folders from Finder into the window, or with Command-O.

  Everything runs on this Mac. No account. Your PDFs never leave your Mac. Source PDFs are never changed. Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings.

  Print Preflight is not a PDF/X validator. It does not check artwork, color (RGB or CMYK), ink coverage, spot colors, fonts, image resolution or overprint. It does not certify print readiness. A printer must still approve the job.

  Findings and the review PDF are in English.

- **What's New** (777/4000):

  - Proof menu with keyboard shortcuts: Add files (⌘O), Inspect (⌘R), Cancel (⌘.) and Export review PDF (⌘E).
  - Drag PDFs or folders from Finder into the window to add them to the batch.
  - Trim size presets: A4, A5, A6, US Letter, US Legal and business card. A clear message appears when a setting is out of range.
  - Findings are grouped by file, with a symbol and a word for each status. The review PDF includes a summary line.
  - Available in German, Spanish, French, Italian, Japanese, Korean, Portuguese (Brazil), Vietnamese, Simplified and Traditional Chinese, Dutch, Polish, Turkish, Swedish and Indonesian. Findings and the review PDF stay in English.
  - Select a page finding to see its trim, bleed and media boxes drawn to scale, with the measured bleed on each edge. Step through warnings with ⌘] and ⌘[, and copy a finding with ⌘C.


### de-DE

- **Name** (15/30): Print Preflight
- **Subtitle** (21/30): PDF-Seitenmaße prüfen
- **Promotional text** (163/170): Prüfen Sie Endformat, Beschnitt und MediaBox mehrerer PDFs und exportieren Sie einen Prüfbericht. Alles bleibt auf Ihrem Mac, und Quelldateien bleiben unverändert.
- **Keywords** (93/100 bytes): PDF-Geometrie,Seitenbox,Beschnitt,Anschnitt,Endformat,Bleed,Druckvorstufe,PDF-Prüfung,Ordner
- **Description** (889/4000):

  Prüft die TrimBox (Endformat), BleedBox (Beschnitt) und MediaBox jeder Seite über mehrere PDFs oder Auftragsordner hinweg. Print Preflight vergleicht die Werte mit einem Mindestbeschnitt und optional einem Ziel-Endformat und listet die Befunde je Datei auf.

  Exportieren Sie einen Prüfbericht als PDF mit den verwendeten Kriterien, den Befunden und den nicht geprüften Punkten. Dateien fügen Sie hinzu, indem Sie PDFs oder Ordner aus dem Finder in das Fenster ziehen, oder mit Befehl-O.

  Alles läuft auf diesem Mac. Kein Konto. Ihre PDFs verlassen Ihren Mac nie. Quell-PDFs werden nie verändert. Sendet anonyme Nutzungsstatistiken (App-Starts, Sitzungsdauer) an unseren eigenen Server. Nicht mit Ihnen verknüpft, nicht zum Tracking verwendet. In den Einstellungen abschaltbar.

  Print Preflight ist kein PDF/X-Validator. Es prüft weder Gestaltung noch Farbe (RGB oder CMYK), Farbdeckung, Schmuckfarben, Schriften, Bildauflösung oder Überdrucken. Es bestätigt keine Druckreife. Ihre Druckerei muss den Auftrag weiterhin freigeben.

  Befunde und Prüfbericht sind auf Englisch.

- **What's New** (977/4000):

  - Menü „Prüfen“ mit Tastenkürzeln: Dateien hinzufügen (Befehl-O), Prüfen (Befehl-R), Abbrechen (Befehl-Punkt) und Prüfbericht als PDF exportieren (Befehl-E).
  - PDFs oder Ordner aus dem Finder in das Fenster ziehen, um sie dem Stapel hinzuzufügen.
  - Endformat-Voreinstellungen: A4, A5, A6, US Letter, US Legal und Visitenkarte. Liegt eine Einstellung außerhalb des zulässigen Bereichs, erscheint eine klare Meldung.
  - Befunde sind nach Datei gruppiert, jeder Status mit einem Symbol und einem Wort. Der Prüfbericht enthält eine Zusammenfassungszeile.
  - Verfügbar auf Deutsch, Spanisch, Französisch, Italienisch, Japanisch, Koreanisch, Portugiesisch (Brasilien), Vietnamesisch und Vereinfachtem Chinesisch. Befunde und Prüfbericht bleiben auf Englisch.
  - Wählen Sie einen Seitenbefund, um dessen Endformat-, Beschnitt- und MediaBox maßstabsgetreu zu sehen, mit dem gemessenen Beschnitt an jeder Kante. Mit ⌘] und ⌘[ blättern Sie durch Warnungen, mit ⌘C kopieren Sie einen Befund.


### es-ES

- **Name** (15/30): Print Preflight
- **Subtitle** (21/30): Revisar geometría PDF
- **Promotional text** (166/170): Revise formato final, sangrado y cajas de medios de varios PDF y exporte un informe. Todo queda en su Mac, los originales no cambian y la imprenta aprueba el trabajo.
- **Keywords** (96/100 bytes): geometría PDF,cajas de página,sangrado,formato final,preimpresión,revisar PDF,trabajo,carpeta
- **Description** (910/4000):

  Revisa la TrimBox (formato final), la BleedBox (sangrado) y la MediaBox de cada página en un lote de PDF o carpetas de trabajo. Print Preflight compara esos valores con un sangrado mínimo y, si lo desea, con un formato final objetivo, y muestra los hallazgos de cada archivo.

  Exporte un informe de revisión en PDF con los criterios usados, los hallazgos y lo que no se ha revisado. Añada archivos arrastrando PDF o carpetas desde el Finder a la ventana, o con ⌘O.

  Todo se ejecuta en este Mac. Sin cuenta. Sus PDF nunca salen de su Mac. Los PDF originales nunca se modifican. Envía estadísticas de uso anónimas (aperturas de la app, duración de la sesión) a nuestro propio servidor. No vinculadas a usted ni usadas para rastrearle. Puede desactivarlo en Ajustes.

  Print Preflight no es un validador PDF/X. No revisa el arte, el color (RGB o CMYK), la cobertura de tinta, los colores directos, las fuentes, la resolución de imagen ni la sobreimpresión. No certifica que el trabajo esté listo para imprimir. La imprenta debe aprobar el trabajo.

  Los hallazgos y el informe de revisión están en inglés.

- **What's New** (857/4000):

  - Menú Revisar con atajos de teclado: Añadir archivos (⌘O), Inspeccionar (⌘R), Cancelar (⌘.) y Exportar informe PDF (⌘E).
  - Arrastre PDF o carpetas desde el Finder a la ventana para añadirlos al lote.
  - Formatos finales predefinidos: A4, A5, A6, US Letter, US Legal y tarjeta de visita. Aparece un mensaje claro cuando un ajuste está fuera de rango.
  - Los hallazgos se agrupan por archivo, con un símbolo y una palabra para cada estado. El informe PDF incluye una línea de resumen.
  - Disponible en alemán, español, francés, italiano, japonés, coreano, portugués (Brasil), vietnamita y chino simplificado. Los hallazgos y el informe PDF siguen en inglés.
  - Seleccione un hallazgo de página para ver sus cajas de formato final, sangrado y medios a escala, con el sangrado medido en cada borde. Recorra las advertencias con ⌘] y ⌘[, y copie un hallazgo con ⌘C.


### fr-FR

- **Name** (15/30): Print Preflight
- **Subtitle** (25/30): Vérifier la géométrie PDF
- **Promotional text** (164/170): Contrôlez format fini, fond perdu et cadres de plusieurs PDF, puis exportez un rapport. Tout reste sur votre Mac, sans modifier les sources. Votre imprimeur valide.
- **Keywords** (90/100 bytes): géométrie PDF,fond perdu,format fini,cadre page,prépresse,vérifier PDF,dossier,travail
- **Description** (1012/4000):

  Contrôle les TrimBox (format fini), BleedBox (fond perdu) et MediaBox de chaque page sur un lot de PDF ou de dossiers de travail. Print Preflight compare ces valeurs à un fond perdu minimal et, si vous le souhaitez, à un format fini cible, puis liste les résultats pour chaque fichier.

  Exportez un rapport de contrôle en PDF qui indique les critères utilisés, les résultats et les points non vérifiés. Ajoutez des fichiers en faisant glisser des PDF ou des dossiers du Finder dans la fenêtre, ou avec ⌘O.

  Tout fonctionne sur ce Mac. Aucun compte. Vos PDF ne quittent jamais votre Mac. Les PDF sources ne sont jamais modifiés. Envoie des statistiques d’utilisation anonymes (ouvertures de l’app, durée des sessions) à notre propre serveur. Non associées à vous, non utilisées pour le suivi. Désactivable dans les Réglages.

  Print Preflight n’est pas un validateur PDF/X. Il ne contrôle ni les visuels, ni la couleur (RVB ou CMJN), ni la couverture d’encre, ni les tons directs, ni les polices, ni la résolution des images, ni la surimpression. Il ne certifie pas qu’un fichier est prêt pour l’impression. Votre imprimeur doit encore valider le travail.

  Les résultats et le rapport de contrôle sont en anglais.

- **What's New** (916/4000):

  - Menu Contrôle avec raccourcis clavier : Ajouter des fichiers (⌘O), Inspecter (⌘R), Annuler (⌘.) et Exporter le rapport PDF (⌘E).
  - Faites glisser des PDF ou des dossiers du Finder dans la fenêtre pour les ajouter au lot.
  - Formats finis prédéfinis : A4, A5, A6, US Letter, US Legal et carte de visite. Un message clair s’affiche si un réglage sort de la plage autorisée.
  - Les résultats sont regroupés par fichier, avec un symbole et un mot pour chaque statut. Le rapport PDF contient une ligne de synthèse.
  - Disponible en allemand, espagnol, français, italien, japonais, coréen, portugais (Brésil), vietnamien et chinois simplifié. Les résultats et le rapport PDF restent en anglais.
  - Sélectionnez un résultat de page pour voir ses cadres de format fini, de fond perdu et de média à l’échelle, avec le fond perdu mesuré sur chaque bord. Parcourez les avertissements avec ⌘] et ⌘[, et copiez un résultat avec ⌘C.


### it

- **Name** (15/30): Print Preflight
- **Subtitle** (23/30): Controllo geometria PDF
- **Promotional text** (165/170): Controlla formato rifilato, abbondanza e riquadri di più PDF ed esporta un report. Tutto resta sul tuo Mac, senza modificare i file. Lo stampatore approva il lavoro.
- **Keywords** (93/100 bytes): geometria PDF,abbondanza,smarginatura,formato rifilato,prestampa,verifica PDF,cartella,lavoro
- **Description** (946/4000):

  Controlla TrimBox (formato rifilato), BleedBox (abbondanza) e MediaBox di ogni pagina in un gruppo di PDF o cartelle di lavoro. Print Preflight confronta questi valori con un’abbondanza minima e, se lo scegli, con un formato rifilato di destinazione, ed elenca i risultati per ogni file.

  Esporta un report di revisione in PDF con i criteri usati, i risultati e ciò che non è stato controllato. Aggiungi file trascinando PDF o cartelle dal Finder nella finestra, oppure con ⌘O.

  Tutto viene eseguito su questo Mac. Nessun account. I tuoi PDF non lasciano mai il tuo Mac. I PDF originali non vengono mai modificati. Invia statistiche di utilizzo anonime (aperture dell’app, durata delle sessioni) al nostro server. Non collegate a te, non usate per il tracciamento. Puoi disattivarle nelle Impostazioni.

  Print Preflight non è un validatore PDF/X. Non controlla grafica, colore (RGB o CMYK), copertura di inchiostro, colori speciali (spot), font, risoluzione delle immagini o sovrastampa. Non certifica che il file sia pronto per la stampa. Lo stampatore deve comunque approvare il lavoro.

  I risultati e il report di revisione sono in inglese.

- **What's New** (872/4000):

  - Menu Verifica con scorciatoie da tastiera: Aggiungi file (⌘O), Ispeziona (⌘R), Annulla (⌘.) ed Esporta report PDF (⌘E).
  - Trascina PDF o cartelle dal Finder nella finestra per aggiungerli al gruppo.
  - Formati predefiniti: A4, A5, A6, US Letter, US Legal e biglietto da visita. Compare un messaggio chiaro quando un’impostazione è fuori intervallo.
  - I risultati sono raggruppati per file, con un simbolo e una parola per ogni stato. Il report PDF include una riga di riepilogo.
  - Disponibile in tedesco, spagnolo, francese, italiano, giapponese, coreano, portoghese (Brasile), vietnamita e cinese semplificato. I risultati e il report PDF restano in inglese.
  - Seleziona un risultato di pagina per vedere i suoi riquadri di formato rifilato, abbondanza e media in scala, con l’abbondanza misurata su ogni lato. Scorri gli avvisi con ⌘] e ⌘[, e copia un risultato con ⌘C.


### ja

- **Name** (15/30): Print Preflight
- **Subtitle** (12/30): PDFのページ領域を確認
- **Promotional text** (93/170): 複数のPDFの仕上がりサイズ、塗り足し、メディアボックスをまとめて確認し、確認レポートを書き出せます。処理はすべてMacの中で完結し、元のファイルは変更されず、承認は印刷会社が行います。
- **Keywords** (87/100 bytes): PDF,ページボックス,塗り足し,仕上がりサイズ,入稿,フォルダ,検査
- **Description** (455/4000):

  PDFのトリムボックス（仕上がり）、ブリードボックス（塗り足し）、メディアボックスを、複数のPDFやジョブフォルダにまたがって確認します。Print Preflight は各ページの値を、最小の塗り足し量と任意の仕上がりサイズと比較し、ファイルごとに結果を一覧表示します。

  確認基準、結果、確認していない項目をまとめた確認レポートをPDFで書き出せます。PDFやフォルダはFinderからウインドウにドラッグして追加するか、⌘Oで追加します。

  すべての処理はこのMacの中で行われます。アカウントは不要です。PDFがMacの外に送られることはありません。元のPDFは変更されません。匿名の使用状況統計（アプリの起動、セッションの長さ）を当社のサーバへ送信します。あなた個人とは結び付けられず、トラッキングには使用されません。設定でオフにできます。

  Print Preflight は PDF/X 検証ツールではありません。アートワーク、色（RGBまたはCMYK）、インク量、特色、フォント、画像解像度、オーバープリントは確認しません。印刷の準備が整っていることを認証するものではありません。最終的な承認は印刷会社が行います。

  結果と確認レポートは英語で表示されます。

- **What's New** (421/4000):

  - 「確認」メニューとキーボードショートカット: ファイルを追加（⌘O）、確認（⌘R）、キャンセル（⌘.）、確認レポートを書き出し（⌘E）。
  - PDFやフォルダをFinderからウインドウにドラッグして、バッチに追加できます。
  - 仕上がりサイズのプリセット: A4、A5、A6、US Letter、US Legal、名刺。設定が範囲外の場合は、分かりやすいメッセージを表示します。
  - 結果はファイルごとにまとめられ、各ステータスに記号と語が付きます。確認レポートには要約行が含まれます。
  - ドイツ語、スペイン語、フランス語、イタリア語、日本語、韓国語、ポルトガル語（ブラジル）、ベトナム語、簡体字中国語に対応。結果と確認レポートは英語のままです。
  - ページの結果を選択すると、仕上がり、塗り足し、メディアの各ボックスを縮尺どおりに表示し、各辺で計測した塗り足し量を示します。⌘]と⌘[で警告を順に移動し、⌘Cで結果をコピーできます。


### ko

- **Name** (15/30): Print Preflight
- **Subtitle** (13/30): PDF 페이지 박스 점검
- **Promotional text** (106/170): 여러 PDF의 트림 박스, 도련, 미디어 박스를 한꺼번에 확인하고 검토 보고서를 내보내세요. 모든 작업은 Mac 안에서 이루어지고, 원본 파일은 바뀌지 않으며, 최종 승인은 인쇄소가 합니다.
- **Keywords** (87/100 bytes): PDF,페이지 박스,도련,재단 크기,인쇄 전 점검,작업 파일,폴더,검사
- **Description** (476/4000):

  여러 PDF나 작업 폴더의 각 페이지에 대해 트림 박스(재단선), 도련 박스(블리드), 미디어 박스를 확인합니다. Print Preflight는 이 값을 최소 도련 값 및 선택 사항인 목표 재단 크기와 비교하고, 파일별로 결과를 나열합니다.

  확인 기준, 결과, 확인하지 않은 항목이 담긴 검토 보고서를 PDF로 내보낼 수 있습니다. Finder에서 PDF나 폴더를 창으로 끌어 놓거나 ⌘O로 파일을 추가하세요.

  모든 작업은 이 Mac에서 실행됩니다. 계정이 필요 없습니다. PDF는 Mac 밖으로 나가지 않습니다. 원본 PDF는 변경되지 않습니다. 익명 사용 통계(앱 실행, 세션 길이)를 자체 서버로 보냅니다. 사용자와 연결되지 않으며 추적에 사용되지 않습니다. 설정에서 끌 수 있습니다.

  Print Preflight는 PDF/X 검증 도구가 아닙니다. 아트워크, 색상(RGB 또는 CMYK), 잉크 커버리지, 별색, 글꼴, 이미지 해상도, 오버프린트는 확인하지 않습니다. 인쇄 준비 완료를 인증하지 않으며, 인쇄소의 승인이 여전히 필요합니다.

  결과와 검토 보고서는 영어로 표시됩니다.

- **What's New** (447/4000):

  - ‘검사’ 메뉴와 키보드 단축키: 파일 추가(⌘O), 검사(⌘R), 취소(⌘.), 검토 보고서 내보내기(⌘E).
  - Finder에서 PDF나 폴더를 창으로 끌어 놓으면 작업 묶음에 추가됩니다.
  - 재단 크기 프리셋: A4, A5, A6, US Letter, US Legal, 명함. 설정이 범위를 벗어나면 명확한 메시지가 표시됩니다.
  - 결과는 파일별로 묶이며, 각 상태마다 기호와 단어가 함께 표시됩니다. 검토 보고서에는 요약 줄이 있습니다.
  - 독일어, 스페인어, 프랑스어, 이탈리아어, 일본어, 한국어, 포르투갈어(브라질), 베트남어, 중국어(간체)로 제공됩니다. 결과와 검토 보고서는 영어로 유지됩니다.
  - 페이지 결과를 선택하면 재단, 도련, 미디어 박스를 축척에 맞춰 그리고 각 가장자리의 측정된 도련 값을 보여 줍니다. ⌘]와 ⌘[로 경고를 차례로 확인하고, ⌘C로 결과를 복사하세요.


### pt-BR

- **Name** (15/30): Print Preflight
- **Subtitle** (26/30): Verificar geometria de PDF
- **Promotional text** (165/170): Verifique formato final, sangria e caixas de mídia de vários PDFs e exporte um relatório. Tudo fica no seu Mac, os originais não mudam e a gráfica aprova o trabalho.
- **Keywords** (97/100 bytes): geometria PDF,sangria,formato final,caixa de página,pré-impressão,verificar PDF,pasta,trabalho
- **Description** (904/4000):

  Verifica a TrimBox (formato final), a BleedBox (sangria) e a MediaBox de cada página em um lote de PDFs ou pastas de trabalho. O Print Preflight compara esses valores com uma sangria mínima e, se você quiser, com um formato final de destino, e lista as constatações de cada arquivo.

  Exporte um relatório de revisão em PDF com os critérios usados, as constatações e o que não foi verificado. Adicione arquivos arrastando PDFs ou pastas do Finder para a janela, ou com ⌘O.

  Tudo funciona neste Mac. Sem conta. Seus PDFs nunca saem do seu Mac. Os PDFs originais nunca são alterados. Envia estatísticas de uso anônimas (aberturas do app, duração das sessões) para o nosso próprio servidor. Não vinculadas a você, não usadas para rastreamento. Desative em Ajustes.

  O Print Preflight não é um validador PDF/X. Não verifica arte, cor (RGB ou CMYK), cobertura de tinta, cores especiais, fontes, resolução de imagens nem sobreimpressão. Não certifica que o material está pronto para impressão. A gráfica ainda precisa aprovar o trabalho.

  As constatações e o relatório de revisão estão em inglês.

- **What's New** (876/4000):

  - Menu Verificar com atalhos de teclado: Adicionar arquivos (⌘O), Inspecionar (⌘R), Cancelar (⌘.) e Exportar relatório PDF (⌘E).
  - Arraste PDFs ou pastas do Finder para a janela para adicioná-los ao lote.
  - Formatos finais predefinidos: A4, A5, A6, US Letter, US Legal e cartão de visita. Uma mensagem clara aparece quando um ajuste está fora do intervalo.
  - As constatações são agrupadas por arquivo, com um símbolo e uma palavra para cada status. O relatório PDF inclui uma linha de resumo.
  - Disponível em alemão, espanhol, francês, italiano, japonês, coreano, português (Brasil), vietnamita e chinês simplificado. As constatações e o relatório PDF continuam em inglês.
  - Selecione uma constatação de página para ver suas caixas de formato final, sangria e mídia em escala, com a sangria medida em cada borda. Percorra os avisos com ⌘] e ⌘[, e copie uma constatação com ⌘C.


### vi

- **Name** (15/30): Print Preflight
- **Subtitle** (27/30): Kiểm tra hình học trang PDF
- **Promotional text** (154/170): Kiểm tra khổ thành phẩm, tràn lề và hộp media của nhiều PDF rồi xuất báo cáo. Mọi thứ ở trên Mac, tệp gốc không đổi, và nhà in vẫn là bên duyệt công việc.
- **Keywords** (95/100 bytes): PDF,tràn lề,khổ thành phẩm,hộp trang,kiểm tra PDF,thư mục,công việc,xem lại
- **Description** (887/4000):

  Kiểm tra TrimBox (khổ thành phẩm), BleedBox (tràn lề) và MediaBox của từng trang trên một loạt tệp PDF hoặc thư mục công việc. Print Preflight so sánh các giá trị này với độ tràn lề tối thiểu và khổ thành phẩm mục tiêu nếu bạn chọn, rồi liệt kê kết quả cho từng tệp.

  Xuất báo cáo xem lại dạng PDF gồm tiêu chí đã dùng, kết quả và những mục chưa được kiểm tra. Thêm tệp bằng cách kéo PDF hoặc thư mục từ Finder vào cửa sổ, hoặc bấm ⌘O.

  Mọi thao tác đều chạy trên Mac này. Không cần tài khoản. Tệp PDF của bạn không bao giờ rời khỏi Mac. Tệp PDF gốc không bao giờ bị thay đổi. Gửi thống kê sử dụng ẩn danh (số lần mở ứng dụng, thời lượng phiên) đến máy chủ của chúng tôi. Không liên kết với bạn, không dùng để theo dõi. Có thể tắt trong Cài đặt.

  Print Preflight không phải là công cụ xác thực PDF/X. Ứng dụng không kiểm tra bản vẽ, màu sắc (RGB hoặc CMYK), độ phủ mực, màu spot, phông chữ, độ phân giải ảnh hay overprint. Ứng dụng không xác nhận tệp đã sẵn sàng in. Nhà in vẫn phải duyệt công việc.

  Kết quả và báo cáo xem lại được hiển thị bằng tiếng Anh.

- **What's New** (750/4000):

  - Menu Kiểm tra với phím tắt: Thêm tệp (⌘O), Kiểm tra (⌘R), Hủy (⌘.) và Xuất báo cáo PDF (⌘E).
  - Kéo PDF hoặc thư mục từ Finder vào cửa sổ để thêm vào loạt xử lý.
  - Khổ thành phẩm đặt sẵn: A4, A5, A6, US Letter, US Legal và danh thiếp. Một thông báo rõ ràng xuất hiện khi thiết lập nằm ngoài phạm vi.
  - Kết quả được nhóm theo tệp, mỗi trạng thái có một ký hiệu và một từ. Báo cáo PDF có một dòng tóm tắt.
  - Có sẵn bằng tiếng Đức, Tây Ban Nha, Pháp, Ý, Nhật, Hàn, Bồ Đào Nha (Brazil), Việt và Trung (giản thể). Kết quả và báo cáo PDF vẫn bằng tiếng Anh.
  - Chọn một kết quả trang để xem các hộp khổ thành phẩm, tràn lề và media được vẽ đúng tỷ lệ, cùng độ tràn lề đo được ở mỗi cạnh. Dùng ⌘] và ⌘[ để chuyển qua các cảnh báo, và ⌘C để sao chép kết quả.


### zh-Hans

- **Name** (15/30): Print Preflight
- **Subtitle** (11/30): 检查 PDF 页面几何
- **Promotional text** (68/170): 一次检查多份 PDF 的成品尺寸、出血和媒体框，并导出审阅报告。所有处理都在您的 Mac 上完成，源文件不会被更改，印刷厂仍需确认作业。
- **Keywords** (71/100 bytes): PDF,出血,成品尺寸,页面框,印前,裁切,文件夹,作业,检查
- **Description** (345/4000):

  检查一批 PDF 或作业文件夹中每页的裁切框（TrimBox）、出血框（BleedBox）和媒体框（MediaBox）。Print Preflight 会将这些数值与最小出血量以及可选的目标成品尺寸进行比较，并按文件列出检查结果。

  可导出 PDF 审阅报告，列出所用条件、检查结果以及未检查的项目。您可以将 PDF 或文件夹从访达拖入窗口添加，也可以使用 ⌘O。

  所有处理都在这台 Mac 上完成。无需账户。您的 PDF 不会离开您的 Mac。源 PDF 文件从不会被修改。向我们自己的服务器发送匿名使用统计（应用打开次数、会话时长）。不与您关联，不用于跟踪。可在设置中关闭。

  Print Preflight 不是 PDF/X 验证工具。它不检查图稿、颜色（RGB 或 CMYK）、墨量、专色、字体、图像分辨率或叠印。它不对印刷就绪作出认证。印刷厂仍需确认作业。

  检查结果和审阅报告为英文。

- **What's New** (321/4000):

  - “检查”菜单与键盘快捷键：添加文件（⌘O）、检查（⌘R）、取消（⌘.）、导出审阅 PDF（⌘E）。
  - 可将 PDF 或文件夹从访达拖入窗口，添加到批次中。
  - 成品尺寸预设：A4、A5、A6、US Letter、US Legal 和名片。当某项设置超出范围时，会显示清晰的提示。
  - 检查结果按文件分组，每种状态都有对应的符号和文字。审阅 PDF 包含一行摘要。
  - 支持德语、西班牙语、法语、意大利语、日语、韩语、葡萄牙语（巴西）、越南语和简体中文。检查结果和审阅 PDF 保持英文。
  - 选择页面检查结果，可按比例查看其裁切框、出血框和媒体框，并显示每条边测得的出血量。使用 ⌘] 和 ⌘[ 逐条浏览警告，使用 ⌘C 复制检查结果。

The six locales below (zh-Hant, nl-NL, pl, tr, sv, id) are machine-drafted and not native-reviewed. A native speaker with prepress vocabulary must check them before upload.

### zh-Hant

- **Name** (15/30): Print Preflight
- **Subtitle** (11/30): 檢查 PDF 頁面幾何
- **Promotional text** (68/170): 一次檢查多份 PDF 的成品尺寸、出血和媒體框，並匯出審閱報告。所有處理都在您的 Mac 上完成，源文件不會被更改，印刷廠仍需確認作業。
- **Keywords** (71/100 bytes): PDF,出血,成品尺寸,頁面框,印前,裁切,資料夾,作業,檢查
- **Description** (344/4000):

  檢查一批 PDF 或作業資料夾中每頁的裁切框（TrimBox）、出血框（BleedBox）和媒體框（MediaBox）。Print Preflight 會將這些數值與最小出血量以及可選的目標成品尺寸比較，並按檔案列出檢查結果。

  可匯出 PDF 審閱報告，列出所用條件、檢查結果以及未檢查的項目。您可以將 PDF 或資料夾從 Finder 拖入視窗，或使用 ⌘O 加入。

  所有處理都在這台 Mac 上完成。無需帳號。您的 PDF 不會離開您的 Mac。原始 PDF 絕不會被更改。向我們自己的伺服器傳送匿名使用統計（App 開啟次數、工作階段長度）。不會與您連結，也不用於追蹤。可在設定中關閉。

  Print Preflight 不是 PDF/X 驗證工具。它不檢查美術設計、色彩（RGB 或 CMYK）、墨量、專色、字型、影像解析度或疊印。它不認證印刷就緒狀態。印刷廠仍需確認作業。

  檢查結果和審閱報告為英文。

- **What's New** (318/4000):

  - 「檢查」選單與鍵盤快捷鍵：加入檔案（⌘O）、檢查（⌘R）、取消（⌘.）、匯出審閱 PDF（⌘E）。
  - 可將 PDF 或資料夾從 Finder 拖入視窗，加入批次。
  - 成品尺寸預設：A4、A5、A6、US Letter、US Legal 和名片。設定超出範圍時會顯示清楚的提示。
  - 檢查結果按檔案分組，每種狀態都有符號和文字。審閱 PDF 包含一行摘要。
  - 支援德語、西班牙語、法語、義大利語、日語、韓語、葡萄牙語（巴西）、越南語和簡體中文。檢查結果和審閱 PDF 保持英文。
  - 選取頁面檢查結果，可依比例查看其裁切框、出血框和媒體框，並顯示每條邊測得的出血量。使用 ⌘] 和 ⌘[ 逐條瀏覽警告，使用 ⌘C 拷貝檢查結果。

### nl-NL

- **Name** (15/30): Print Preflight
- **Subtitle** (24/30): Controleer PDF-geometrie
- **Promotional text** (156/170): Controleer TrimBox, BleedBox en MediaBox van meerdere pdf's en exporteer een beoordelingsrapport. Alles blijft op uw Mac; bronbestanden blijven ongewijzigd.
- **Keywords** (79/100 bytes): pdf geometrie,paginakaders,afloop,formaat,prepress,pdf controle,jobmap,drukwerk
- **Description** (883/4000):

  Controleer de TrimBox (formaat), BleedBox (afloop) en MediaBox van elke pagina in een batch van pdf's of jobmappen. Print Preflight vergelijkt die waarden met een minimale afloop en eventueel een gewenst doelformaat, en toont de bevindingen per bestand.

  Exporteer een beoordelings-pdf met de gebruikte criteria, de bevindingen en de punten die niet zijn gecontroleerd. Voeg bestanden toe door pdf's of mappen vanuit de Finder in het venster te slepen, of met Command-O.

  Alles draait op deze Mac. Geen account. Uw pdf's verlaten uw Mac nooit. Bronbestanden worden nooit gewijzigd. Stuurt anonieme gebruiksstatistieken (het openen van de app, sessieduur) naar onze eigen server. Niet aan u gekoppeld, niet gebruikt om u te volgen. Uit te zetten in Instellingen.

  Print Preflight is geen PDF/X-validator. Het controleert geen artwork, kleur (RGB of CMYK), inktdekking, steunkleuren, lettertypen, beeldresolutie of overdrukken. Het certificeert de drukgereedheid niet. Uw drukkerij moet de opdracht nog goedkeuren.

  Bevindingen en de beoordelings-pdf zijn in het Engels.

- **What's New** (919/4000):

  - Menu Controleer met sneltoetsen: Bestanden toevoegen (⌘O), Controleren (⌘R), Annuleren (⌘.) en Beoordelings-pdf exporteren (⌘E).
  - Sleep pdf's of mappen vanuit de Finder naar het venster om ze aan de batch toe te voegen.
  - Formaatvoorinstellingen: A4, A5, A6, US Letter, US Legal en visitekaartje. Er verschijnt een duidelijke melding wanneer een instelling buiten het bereik valt.
  - Bevindingen zijn per bestand gegroepeerd, met een symbool en een woord voor elke status. De beoordelings-pdf bevat een samenvattingsregel.
  - Beschikbaar in het Duits, Spaans, Frans, Italiaans, Japans, Koreaans, Portugees (Brazilië), Vietnamees en vereenvoudigd Chinees. Bevindingen en de beoordelings-pdf blijven in het Engels.
  - Selecteer een paginabevinding om de TrimBox-, BleedBox- en MediaBox-kaders op schaal te zien, met de gemeten afloop aan elke rand. Blader met ⌘] en ⌘[ door waarschuwingen en kopieer een bevinding met ⌘C.

### pl

- **Name** (15/30): Print Preflight
- **Subtitle** (21/30): Sprawdź geometrię PDF
- **Promotional text** (155/170): Sprawdzaj formaty, spady i ramki mediów w wielu plikach PDF i eksportuj raport do przeglądu. Wszystko działa na Macu, a pliki źródłowe pozostają bez zmian.
- **Keywords** (74/100 bytes): geometria pdf,ramki stron,spad,format,preflight,sprawdź pdf,zlecenie,druk
- **Description** (857/4000):

  Sprawdza TrimBox (format docelowy), BleedBox (spad) i MediaBox każdej strony w partii plików PDF lub folderów zleceń. Print Preflight porównuje te wartości z minimalnym spadem i opcjonalnie z docelowym formatem po przycięciu, a następnie wyświetla wyniki dla każdego pliku.

  Eksportuj PDF do przeglądu z kryteriami, wynikami i listą punktów, których nie sprawdzono. Dodaj pliki, przeciągając pliki PDF lub foldery z Findera do okna albo używając Command-O.

  Wszystko działa na tym Macu. Bez konta. Pliki PDF nie opuszczają Maca. Pliki źródłowe nigdy nie są zmieniane. Wysyła anonimowe statystyki użycia (uruchomienia aplikacji, długość sesji) na nasz własny serwer. Niepowiązane z Tobą, nieużywane do śledzenia. Można to wyłączyć w Ustawieniach.

  Print Preflight nie jest walidatorem PDF/X. Nie sprawdza grafiki, koloru (RGB lub CMYK), pokrycia farbą, kolorów dodatkowych, fontów, rozdzielczości obrazów ani nadruku. Nie potwierdza gotowości do druku. Drukarnia musi nadal zatwierdzić zlecenie.

  Wyniki i PDF do przeglądu są po angielsku.

- **What's New** (865/4000):

  - Menu Kontrola ze skrótami klawiszowymi: Dodaj pliki (⌘O), Sprawdź (⌘R), Anuluj (⌘.) i Eksportuj PDF do przeglądu (⌘E).
  - Przeciągnij pliki PDF lub foldery z Findera do okna, aby dodać je do partii.
  - Ustawienia formatu: A4, A5, A6, US Letter, US Legal i wizytówka. Gdy ustawienie jest poza zakresem, pojawia się wyraźny komunikat.
  - Wyniki są pogrupowane według pliku, z symbolem i słowem dla każdego statusu. PDF do przeglądu zawiera wiersz podsumowania.
  - Dostępne po niemiecku, hiszpańsku, francusku, włosku, japońsku, koreańsku, portugalsku (brazylijskim), wietnamsku i chińsku uproszczonym. Wyniki i PDF do przeglądu pozostają po angielsku.
  - Wybierz wynik dla strony, aby zobaczyć ramki formatu, spadu i mediów narysowane w skali, wraz ze zmierzonym spadem przy każdej krawędzi. Przechodź między ostrzeżeniami za pomocą ⌘] i ⌘[, a wynik kopiuj za pomocą ⌘C.

### tr

- **Name** (15/30): Print Preflight
- **Subtitle** (24/30): PDF geometrisini denetle
- **Promotional text** (155/170): Birden çok PDF'in kesim, taşma payı ve medya kutularını denetleyin ve inceleme raporu dışa aktarın. Her şey Mac'inizde çalışır ve kaynak dosyalar değişmez.
- **Keywords** (92/100 bytes): pdf geometri,sayfa kutusu,taşma payı,kesim boyutu,baskı öncesi,pdf kontrol,iş klasörü
- **Description** (899/4000):

  Bir PDF grubundaki veya iş klasörlerindeki her sayfanın TrimBox (kesim kutusu), BleedBox (taşma payı kutusu) ve MediaBox (medya kutusu) değerlerini denetler. Print Preflight bu değerleri minimum taşma payı ve isteğe bağlı hedef kesim boyutuyla karşılaştırır ve sonuçları dosya bazında listeler.

  Kullanılan ölçütleri, bulguları ve denetlenmeyen noktaları içeren bir PDF inceleme raporu dışa aktarın. Dosyaları veya klasörleri Finder'dan pencereye sürükleyerek ya da ⌘O ile ekleyin.

  Her şey bu Mac'te çalışır. Hesap gerekmez. PDF'leriniz Mac'inizden çıkmaz. Kaynak PDF'ler hiçbir zaman değiştirilmez. Anonim kullanım istatistiklerini (uygulama açılışları, oturum süresi) kendi sunucumuza gönderir. Sizinle ilişkilendirilmez, izleme için kullanılmaz. Ayarlar’dan kapatabilirsiniz.

  Print Preflight bir PDF/X doğrulayıcı değildir. Çizimleri, rengi (RGB veya CMYK), mürekkep kapsamını, spot renkleri, yazı tiplerini, görüntü çözünürlüğünü veya overprint'i denetlemez. Baskıya hazır olduğunu onaylamaz. İşi basımevinin yine onaylaması gerekir.

  Bulgular ve inceleme raporu İngilizcedir.

- **What's New** (835/4000):

  - Denetle menüsü ve klavye kısayolları: Dosya ekle (⌘O), Denetle (⌘R), İptal (⌘.) ve İnceleme PDF'sini dışa aktar (⌘E).
  - Dosyaları veya klasörleri Finder'dan pencereye sürükleyerek partiye ekleyin.
  - Kesim ön ayarları: A4, A5, A6, US Letter, US Legal ve kartvizit. Bir ayar aralığın dışındaysa açık bir mesaj görünür.
  - Bulgular dosyaya göre gruplanır; her durum bir simge ve bir kelimeyle gösterilir. İnceleme PDF'si bir özet satırı içerir.
  - Almanca, İspanyolca, Fransızca, İtalyanca, Japonca, Korece, Portekizce (Brezilya), Vietnamca ve Basitleştirilmiş Çince dillerinde kullanılabilir. Bulgular ve inceleme PDF'si İngilizce kalır.
  - Bir sayfa bulgusu seçerek kesim, taşma payı ve medya kutularını ölçekli olarak görün; her kenardaki ölçülen taşma payı da gösterilir. Uyarılarda ⌘] ve ⌘[ ile gezinin, bir bulguyu ⌘C ile kopyalayın.

### sv

- **Name** (15/30): Print Preflight
- **Subtitle** (24/30): Kontrollera PDF-geometri
- **Promotional text** (149/170): Kontrollera beskärnings-, utfalls- och mediaboxar i flera PDF-filer och exportera en gransknings-PDF. Allt körs på din Mac och källfiler ändras inte.
- **Keywords** (70/100 bytes): pdf geometri,sidbox,utfall,beskärning,förtryck,pdf kontroll,jobbmapp
- **Description** (887/4000):

  Kontrollerar TrimBox (beskärningsstorlek), BleedBox (utfall) och MediaBox för varje sida i en grupp PDF-filer eller jobbmappar. Print Preflight jämför värdena med ett minsta utfall och, om du vill, en målstorlek efter beskärning, och listar resultaten för varje fil.

  Exportera en gransknings-PDF som visar de kriterier som användes, resultaten och vad som inte kontrollerades. Lägg till filer genom att dra PDF-filer eller mappar från Finder till fönstret, eller med Kommando-O.

  Allt körs på den här Mac:en. Inget konto. Dina PDF-filer lämnar aldrig din Mac. Källfiler ändras aldrig. Skickar anonym användningsstatistik (appstarter, sessionslängd) till vår egen server. Inte kopplad till dig och används inte för spårning. Kan stängas av i Inställningar.

  Print Preflight är inte en PDF/X-validerare. Den kontrollerar inte grafik, färg (RGB eller CMYK), täckning av bläck, separationsfärger, teckensnitt, bildupplösning eller övertryck. Den intygar inte att filen är tryckklar. Tryckeriet måste fortfarande godkänna jobbet.

  Resultat och gransknings-PDF visas på engelska.

- **What's New** (899/4000):

  - Menyn Kontrollera med kortkommandon: Lägg till filer (⌘O), Kontrollera (⌘R), Avbryt (⌘.) och Exportera gransknings-PDF (⌘E).
  - Dra PDF-filer eller mappar från Finder till fönstret för att lägga till dem i gruppen.
  - Förinställningar för beskärningsstorlek: A4, A5, A6, US Letter, US Legal och visitkort. Ett tydligt meddelande visas när en inställning ligger utanför intervallet.
  - Resultaten grupperas per fil, med en symbol och ett ord för varje status. Gransknings-PDF:en innehåller en sammanfattningsrad.
  - Tillgänglig på tyska, spanska, franska, italienska, japanska, koreanska, portugisiska (Brasilien), vietnamesiska och förenklad kinesiska. Resultat och gransknings-PDF förblir på engelska.
  - Välj ett sidresultat för att se dess beskärnings-, utfalls- och mediaboxar i skala, med det uppmätta utfallet vid varje kant. Bläddra bland varningar med ⌘] och ⌘[ och kopiera ett resultat med ⌘C.

### id

- **Name** (15/30): Print Preflight
- **Subtitle** (20/30): Periksa geometri PDF
- **Promotional text** (137/170): Periksa kotak potong, bleed, dan media di banyak PDF, lalu ekspor PDF tinjauan. Semua berjalan di Mac Anda dan file sumber tidak berubah.
- **Keywords** (80/100 bytes): geometri pdf,kotak halaman,bleed,ukuran potong,prepress,cek pdf,folder pekerjaan
- **Description** (870/4000):

  Memeriksa TrimBox (ukuran potong), BleedBox (bleed) dan MediaBox setiap halaman dalam kumpulan PDF atau folder pekerjaan. Print Preflight membandingkan nilai tersebut dengan bleed minimum dan, jika Anda mau, ukuran potong target, lalu menampilkan temuan untuk setiap file.

  Ekspor PDF tinjauan yang mencantumkan kriteria, temuan, dan hal yang tidak diperiksa. Tambahkan file dengan menyeret PDF atau folder dari Finder ke jendela, atau dengan Command-O.

  Semua berjalan di Mac ini. Tanpa akun. File PDF Anda tidak pernah keluar dari Mac Anda. File PDF sumber tidak pernah diubah. Mengirim statistik penggunaan anonim (pembukaan app, lama sesi) ke server kami sendiri. Tidak ditautkan ke Anda, tidak digunakan untuk pelacakan. Nonaktifkan di Pengaturan.

  Print Preflight bukan validator PDF/X. Aplikasi ini tidak memeriksa artwork, warna (RGB atau CMYK), cakupan tinta, warna spot, font, resolusi gambar, atau overprint. Aplikasi ini tidak memastikan kesiapan cetak. Percetakan tetap harus menyetujui pekerjaan.

  Temuan dan PDF tinjauan berbahasa Inggris.

- **What's New** (826/4000):

  - Menu Periksa dengan pintasan keyboard: Tambah file (⌘O), Periksa (⌘R), Batal (⌘.) dan Ekspor PDF tinjauan (⌘E).
  - Seret PDF atau folder dari Finder ke jendela untuk menambahkannya ke kumpulan.
  - Preset ukuran potong: A4, A5, A6, US Letter, US Legal dan kartu nama. Pesan yang jelas muncul saat pengaturan berada di luar rentang.
  - Temuan dikelompokkan per file, dengan simbol dan kata untuk setiap status. PDF tinjauan memuat satu baris ringkasan.
  - Tersedia dalam bahasa Jerman, Spanyol, Prancis, Italia, Jepang, Korea, Portugis (Brasil), Vietnam, dan Mandarin Sederhana. Temuan dan PDF tinjauan tetap berbahasa Inggris.
  - Pilih temuan halaman untuk melihat kotak potong, bleed, dan media yang digambar sesuai skala, dengan bleed yang diukur di setiap tepi. Telusuri peringatan dengan ⌘] dan ⌘[, dan salin temuan dengan ⌘C.
