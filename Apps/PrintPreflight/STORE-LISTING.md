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

**Privacy labels and age rating:** Not completed against the exact candidate build.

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

  Everything runs on this Mac. No account. No data leaves your Mac. Source PDFs are never changed.

  Print Preflight is not a PDF/X validator. It does not check artwork, color (RGB or CMYK), ink coverage, spot colors, fonts, image resolution or overprint. It does not certify print readiness. A printer must still approve the job.

  Findings and the review PDF are in English.

- **What's New** (594/4000):

  - Proof menu with keyboard shortcuts: Add files (⌘O), Inspect (⌘R), Cancel (⌘.) and Export review PDF (⌘E).
  - Drag PDFs or folders from Finder into the window to add them to the batch.
  - Trim size presets: A4, A5, A6, US Letter, US Legal and business card. A clear message appears when a setting is out of range.
  - Findings are grouped by file, with a symbol and a word for each status. The review PDF includes a summary line.
  - Available in German, Spanish, French, Italian, Japanese, Korean, Portuguese (Brazil), Vietnamese and Simplified Chinese. Findings and the review PDF stay in English.


### de-DE

- **Name** (15/30): Print Preflight
- **Subtitle** (21/30): PDF-Seitenmaße prüfen
- **Promotional text** (163/170): Prüfen Sie Endformat, Beschnitt und MediaBox mehrerer PDFs und exportieren Sie einen Prüfbericht. Alles bleibt auf Ihrem Mac, und Quelldateien bleiben unverändert.
- **Keywords** (93/100 bytes): PDF-Geometrie,Seitenbox,Beschnitt,Anschnitt,Endformat,Bleed,Druckvorstufe,PDF-Prüfung,Ordner
- **Description** (889/4000):

  Prüft die TrimBox (Endformat), BleedBox (Beschnitt) und MediaBox jeder Seite über mehrere PDFs oder Auftragsordner hinweg. Print Preflight vergleicht die Werte mit einem Mindestbeschnitt und optional einem Ziel-Endformat und listet die Befunde je Datei auf.

  Exportieren Sie einen Prüfbericht als PDF mit den verwendeten Kriterien, den Befunden und den nicht geprüften Punkten. Dateien fügen Sie hinzu, indem Sie PDFs oder Ordner aus dem Finder in das Fenster ziehen, oder mit Befehl-O.

  Alles läuft auf diesem Mac. Kein Konto. Keine Daten verlassen Ihren Mac. Quell-PDFs werden nie verändert.

  Print Preflight ist kein PDF/X-Validator. Es prüft weder Gestaltung noch Farbe (RGB oder CMYK), Farbdeckung, Schmuckfarben, Schriften, Bildauflösung oder Überdrucken. Es bestätigt keine Druckreife. Ihre Druckerei muss den Auftrag weiterhin freigeben.

  Befunde und Prüfbericht sind auf Englisch.

- **What's New** (750/4000):

  - Menü „Prüfen“ mit Tastenkürzeln: Dateien hinzufügen (Befehl-O), Prüfen (Befehl-R), Abbrechen (Befehl-Punkt) und Prüfbericht als PDF exportieren (Befehl-E).
  - PDFs oder Ordner aus dem Finder in das Fenster ziehen, um sie dem Stapel hinzuzufügen.
  - Endformat-Voreinstellungen: A4, A5, A6, US Letter, US Legal und Visitenkarte. Liegt eine Einstellung außerhalb des zulässigen Bereichs, erscheint eine klare Meldung.
  - Befunde sind nach Datei gruppiert, jeder Status mit einem Symbol und einem Wort. Der Prüfbericht enthält eine Zusammenfassungszeile.
  - Verfügbar auf Deutsch, Spanisch, Französisch, Italienisch, Japanisch, Koreanisch, Portugiesisch (Brasilien), Vietnamesisch und Vereinfachtem Chinesisch. Befunde und Prüfbericht bleiben auf Englisch.


### es-ES

- **Name** (15/30): Print Preflight
- **Subtitle** (21/30): Revisar geometría PDF
- **Promotional text** (166/170): Revise formato final, sangrado y cajas de medios de varios PDF y exporte un informe. Todo queda en su Mac, los originales no cambian y la imprenta aprueba el trabajo.
- **Keywords** (96/100 bytes): geometría PDF,cajas de página,sangrado,formato final,preimpresión,revisar PDF,trabajo,carpeta
- **Description** (910/4000):

  Revisa la TrimBox (formato final), la BleedBox (sangrado) y la MediaBox de cada página en un lote de PDF o carpetas de trabajo. Print Preflight compara esos valores con un sangrado mínimo y, si lo desea, con un formato final objetivo, y muestra los hallazgos de cada archivo.

  Exporte un informe de revisión en PDF con los criterios usados, los hallazgos y lo que no se ha revisado. Añada archivos arrastrando PDF o carpetas desde el Finder a la ventana, o con ⌘O.

  Todo se ejecuta en este Mac. Sin cuenta. Ningún dato sale de su Mac. Los PDF originales nunca se modifican.

  Print Preflight no es un validador PDF/X. No revisa el arte, el color (RGB o CMYK), la cobertura de tinta, los colores directos, las fuentes, la resolución de imagen ni la sobreimpresión. No certifica que el trabajo esté listo para imprimir. La imprenta debe aprobar el trabajo.

  Los hallazgos y el informe de revisión están en inglés.

- **What's New** (653/4000):

  - Menú Revisar con atajos de teclado: Añadir archivos (⌘O), Inspeccionar (⌘R), Cancelar (⌘.) y Exportar informe PDF (⌘E).
  - Arrastre PDF o carpetas desde el Finder a la ventana para añadirlos al lote.
  - Formatos finales predefinidos: A4, A5, A6, US Letter, US Legal y tarjeta de visita. Aparece un mensaje claro cuando un ajuste está fuera de rango.
  - Los hallazgos se agrupan por archivo, con un símbolo y una palabra para cada estado. El informe PDF incluye una línea de resumen.
  - Disponible en alemán, español, francés, italiano, japonés, coreano, portugués (Brasil), vietnamita y chino simplificado. Los hallazgos y el informe PDF siguen en inglés.


### fr-FR

- **Name** (15/30): Print Preflight
- **Subtitle** (25/30): Vérifier la géométrie PDF
- **Promotional text** (164/170): Contrôlez format fini, fond perdu et cadres de plusieurs PDF, puis exportez un rapport. Tout reste sur votre Mac, sans modifier les sources. Votre imprimeur valide.
- **Keywords** (90/100 bytes): géométrie PDF,fond perdu,format fini,cadre page,prépresse,vérifier PDF,dossier,travail
- **Description** (1012/4000):

  Contrôle les TrimBox (format fini), BleedBox (fond perdu) et MediaBox de chaque page sur un lot de PDF ou de dossiers de travail. Print Preflight compare ces valeurs à un fond perdu minimal et, si vous le souhaitez, à un format fini cible, puis liste les résultats pour chaque fichier.

  Exportez un rapport de contrôle en PDF qui indique les critères utilisés, les résultats et les points non vérifiés. Ajoutez des fichiers en faisant glisser des PDF ou des dossiers du Finder dans la fenêtre, ou avec ⌘O.

  Tout fonctionne sur ce Mac. Aucun compte. Aucune donnée ne quitte votre Mac. Les PDF sources ne sont jamais modifiés.

  Print Preflight n’est pas un validateur PDF/X. Il ne contrôle ni les visuels, ni la couleur (RVB ou CMJN), ni la couverture d’encre, ni les tons directs, ni les polices, ni la résolution des images, ni la surimpression. Il ne certifie pas qu’un fichier est prêt pour l’impression. Votre imprimeur doit encore valider le travail.

  Les résultats et le rapport de contrôle sont en anglais.

- **What's New** (687/4000):

  - Menu Contrôle avec raccourcis clavier : Ajouter des fichiers (⌘O), Inspecter (⌘R), Annuler (⌘.) et Exporter le rapport PDF (⌘E).
  - Faites glisser des PDF ou des dossiers du Finder dans la fenêtre pour les ajouter au lot.
  - Formats finis prédéfinis : A4, A5, A6, US Letter, US Legal et carte de visite. Un message clair s’affiche si un réglage sort de la plage autorisée.
  - Les résultats sont regroupés par fichier, avec un symbole et un mot pour chaque statut. Le rapport PDF contient une ligne de synthèse.
  - Disponible en allemand, espagnol, français, italien, japonais, coréen, portugais (Brésil), vietnamien et chinois simplifié. Les résultats et le rapport PDF restent en anglais.


### it

- **Name** (15/30): Print Preflight
- **Subtitle** (23/30): Controllo geometria PDF
- **Promotional text** (165/170): Controlla formato rifilato, abbondanza e riquadri di più PDF ed esporta un report. Tutto resta sul tuo Mac, senza modificare i file. Lo stampatore approva il lavoro.
- **Keywords** (93/100 bytes): geometria PDF,abbondanza,smarginatura,formato rifilato,prestampa,verifica PDF,cartella,lavoro
- **Description** (946/4000):

  Controlla TrimBox (formato rifilato), BleedBox (abbondanza) e MediaBox di ogni pagina in un gruppo di PDF o cartelle di lavoro. Print Preflight confronta questi valori con un’abbondanza minima e, se lo scegli, con un formato rifilato di destinazione, ed elenca i risultati per ogni file.

  Esporta un report di revisione in PDF con i criteri usati, i risultati e ciò che non è stato controllato. Aggiungi file trascinando PDF o cartelle dal Finder nella finestra, oppure con ⌘O.

  Tutto viene eseguito su questo Mac. Nessun account. Nessun dato lascia il tuo Mac. I PDF originali non vengono mai modificati.

  Print Preflight non è un validatore PDF/X. Non controlla grafica, colore (RGB o CMYK), copertura di inchiostro, colori speciali (spot), font, risoluzione delle immagini o sovrastampa. Non certifica che il file sia pronto per la stampa. Lo stampatore deve comunque approvare il lavoro.

  I risultati e il report di revisione sono in inglese.

- **What's New** (660/4000):

  - Menu Verifica con scorciatoie da tastiera: Aggiungi file (⌘O), Ispeziona (⌘R), Annulla (⌘.) ed Esporta report PDF (⌘E).
  - Trascina PDF o cartelle dal Finder nella finestra per aggiungerli al gruppo.
  - Formati predefiniti: A4, A5, A6, US Letter, US Legal e biglietto da visita. Compare un messaggio chiaro quando un’impostazione è fuori intervallo.
  - I risultati sono raggruppati per file, con un simbolo e una parola per ogni stato. Il report PDF include una riga di riepilogo.
  - Disponibile in tedesco, spagnolo, francese, italiano, giapponese, coreano, portoghese (Brasile), vietnamita e cinese semplificato. I risultati e il report PDF restano in inglese.


### ja

- **Name** (15/30): Print Preflight
- **Subtitle** (12/30): PDFのページ領域を確認
- **Promotional text** (93/170): 複数のPDFの仕上がりサイズ、塗り足し、メディアボックスをまとめて確認し、確認レポートを書き出せます。処理はすべてMacの中で完結し、元のファイルは変更されず、承認は印刷会社が行います。
- **Keywords** (87/100 bytes): PDF,ページボックス,塗り足し,仕上がりサイズ,入稿,フォルダ,検査
- **Description** (455/4000):

  PDFのトリムボックス（仕上がり）、ブリードボックス（塗り足し）、メディアボックスを、複数のPDFやジョブフォルダにまたがって確認します。Print Preflight は各ページの値を、最小の塗り足し量と任意の仕上がりサイズと比較し、ファイルごとに結果を一覧表示します。

  確認基準、結果、確認していない項目をまとめた確認レポートをPDFで書き出せます。PDFやフォルダはFinderからウインドウにドラッグして追加するか、⌘Oで追加します。

  すべての処理はこのMacの中で行われます。アカウントは不要です。データがMacの外に送られることはありません。元のPDFは変更されません。

  Print Preflight は PDF/X 検証ツールではありません。アートワーク、色（RGBまたはCMYK）、インク量、特色、フォント、画像解像度、オーバープリントは確認しません。印刷の準備が整っていることを認証するものではありません。最終的な承認は印刷会社が行います。

  結果と確認レポートは英語で表示されます。

- **What's New** (327/4000):

  - 「確認」メニューとキーボードショートカット: ファイルを追加（⌘O）、確認（⌘R）、キャンセル（⌘.）、確認レポートを書き出し（⌘E）。
  - PDFやフォルダをFinderからウインドウにドラッグして、バッチに追加できます。
  - 仕上がりサイズのプリセット: A4、A5、A6、US Letter、US Legal、名刺。設定が範囲外の場合は、分かりやすいメッセージを表示します。
  - 結果はファイルごとにまとめられ、各ステータスに記号と語が付きます。確認レポートには要約行が含まれます。
  - ドイツ語、スペイン語、フランス語、イタリア語、日本語、韓国語、ポルトガル語（ブラジル）、ベトナム語、簡体字中国語に対応。結果と確認レポートは英語のままです。


### ko

- **Name** (15/30): Print Preflight
- **Subtitle** (13/30): PDF 페이지 박스 점검
- **Promotional text** (106/170): 여러 PDF의 트림 박스, 도련, 미디어 박스를 한꺼번에 확인하고 검토 보고서를 내보내세요. 모든 작업은 Mac 안에서 이루어지고, 원본 파일은 바뀌지 않으며, 최종 승인은 인쇄소가 합니다.
- **Keywords** (87/100 bytes): PDF,페이지 박스,도련,재단 크기,인쇄 전 점검,작업 파일,폴더,검사
- **Description** (476/4000):

  여러 PDF나 작업 폴더의 각 페이지에 대해 트림 박스(재단선), 도련 박스(블리드), 미디어 박스를 확인합니다. Print Preflight는 이 값을 최소 도련 값 및 선택 사항인 목표 재단 크기와 비교하고, 파일별로 결과를 나열합니다.

  확인 기준, 결과, 확인하지 않은 항목이 담긴 검토 보고서를 PDF로 내보낼 수 있습니다. Finder에서 PDF나 폴더를 창으로 끌어 놓거나 ⌘O로 파일을 추가하세요.

  모든 작업은 이 Mac에서 실행됩니다. 계정이 필요 없습니다. 데이터는 Mac 밖으로 나가지 않습니다. 원본 PDF는 변경되지 않습니다.

  Print Preflight는 PDF/X 검증 도구가 아닙니다. 아트워크, 색상(RGB 또는 CMYK), 잉크 커버리지, 별색, 글꼴, 이미지 해상도, 오버프린트는 확인하지 않습니다. 인쇄 준비 완료를 인증하지 않으며, 인쇄소의 승인이 여전히 필요합니다.

  결과와 검토 보고서는 영어로 표시됩니다.

- **What's New** (342/4000):

  - ‘검사’ 메뉴와 키보드 단축키: 파일 추가(⌘O), 검사(⌘R), 취소(⌘.), 검토 보고서 내보내기(⌘E).
  - Finder에서 PDF나 폴더를 창으로 끌어 놓으면 작업 묶음에 추가됩니다.
  - 재단 크기 프리셋: A4, A5, A6, US Letter, US Legal, 명함. 설정이 범위를 벗어나면 명확한 메시지가 표시됩니다.
  - 결과는 파일별로 묶이며, 각 상태마다 기호와 단어가 함께 표시됩니다. 검토 보고서에는 요약 줄이 있습니다.
  - 독일어, 스페인어, 프랑스어, 이탈리아어, 일본어, 한국어, 포르투갈어(브라질), 베트남어, 중국어(간체)로 제공됩니다. 결과와 검토 보고서는 영어로 유지됩니다.


### pt-BR

- **Name** (15/30): Print Preflight
- **Subtitle** (26/30): Verificar geometria de PDF
- **Promotional text** (165/170): Verifique formato final, sangria e caixas de mídia de vários PDFs e exporte um relatório. Tudo fica no seu Mac, os originais não mudam e a gráfica aprova o trabalho.
- **Keywords** (97/100 bytes): geometria PDF,sangria,formato final,caixa de página,pré-impressão,verificar PDF,pasta,trabalho
- **Description** (904/4000):

  Verifica a TrimBox (formato final), a BleedBox (sangria) e a MediaBox de cada página em um lote de PDFs ou pastas de trabalho. O Print Preflight compara esses valores com uma sangria mínima e, se você quiser, com um formato final de destino, e lista as constatações de cada arquivo.

  Exporte um relatório de revisão em PDF com os critérios usados, as constatações e o que não foi verificado. Adicione arquivos arrastando PDFs ou pastas do Finder para a janela, ou com ⌘O.

  Tudo funciona neste Mac. Sem conta. Nenhum dado sai do seu Mac. Os PDFs originais nunca são alterados.

  O Print Preflight não é um validador PDF/X. Não verifica arte, cor (RGB ou CMYK), cobertura de tinta, cores especiais, fontes, resolução de imagens nem sobreimpressão. Não certifica que o material está pronto para impressão. A gráfica ainda precisa aprovar o trabalho.

  As constatações e o relatório de revisão estão em inglês.

- **What's New** (672/4000):

  - Menu Verificar com atalhos de teclado: Adicionar arquivos (⌘O), Inspecionar (⌘R), Cancelar (⌘.) e Exportar relatório PDF (⌘E).
  - Arraste PDFs ou pastas do Finder para a janela para adicioná-los ao lote.
  - Formatos finais predefinidos: A4, A5, A6, US Letter, US Legal e cartão de visita. Uma mensagem clara aparece quando um ajuste está fora do intervalo.
  - As constatações são agrupadas por arquivo, com um símbolo e uma palavra para cada status. O relatório PDF inclui uma linha de resumo.
  - Disponível em alemão, espanhol, francês, italiano, japonês, coreano, português (Brasil), vietnamita e chinês simplificado. As constatações e o relatório PDF continuam em inglês.


### vi

- **Name** (15/30): Print Preflight
- **Subtitle** (27/30): Kiểm tra hình học trang PDF
- **Promotional text** (154/170): Kiểm tra khổ thành phẩm, tràn lề và hộp media của nhiều PDF rồi xuất báo cáo. Mọi thứ ở trên Mac, tệp gốc không đổi, và nhà in vẫn là bên duyệt công việc.
- **Keywords** (95/100 bytes): PDF,tràn lề,khổ thành phẩm,hộp trang,kiểm tra PDF,thư mục,công việc,xem lại
- **Description** (887/4000):

  Kiểm tra TrimBox (khổ thành phẩm), BleedBox (tràn lề) và MediaBox của từng trang trên một loạt tệp PDF hoặc thư mục công việc. Print Preflight so sánh các giá trị này với độ tràn lề tối thiểu và khổ thành phẩm mục tiêu nếu bạn chọn, rồi liệt kê kết quả cho từng tệp.

  Xuất báo cáo xem lại dạng PDF gồm tiêu chí đã dùng, kết quả và những mục chưa được kiểm tra. Thêm tệp bằng cách kéo PDF hoặc thư mục từ Finder vào cửa sổ, hoặc bấm ⌘O.

  Mọi thao tác đều chạy trên Mac này. Không cần tài khoản. Không có dữ liệu nào rời khỏi Mac của bạn. Tệp PDF gốc không bao giờ bị thay đổi.

  Print Preflight không phải là công cụ xác thực PDF/X. Ứng dụng không kiểm tra bản vẽ, màu sắc (RGB hoặc CMYK), độ phủ mực, màu spot, phông chữ, độ phân giải ảnh hay overprint. Ứng dụng không xác nhận tệp đã sẵn sàng in. Nhà in vẫn phải duyệt công việc.

  Kết quả và báo cáo xem lại được hiển thị bằng tiếng Anh.

- **What's New** (552/4000):

  - Menu Kiểm tra với phím tắt: Thêm tệp (⌘O), Kiểm tra (⌘R), Hủy (⌘.) và Xuất báo cáo PDF (⌘E).
  - Kéo PDF hoặc thư mục từ Finder vào cửa sổ để thêm vào loạt xử lý.
  - Khổ thành phẩm đặt sẵn: A4, A5, A6, US Letter, US Legal và danh thiếp. Một thông báo rõ ràng xuất hiện khi thiết lập nằm ngoài phạm vi.
  - Kết quả được nhóm theo tệp, mỗi trạng thái có một ký hiệu và một từ. Báo cáo PDF có một dòng tóm tắt.
  - Có sẵn bằng tiếng Đức, Tây Ban Nha, Pháp, Ý, Nhật, Hàn, Bồ Đào Nha (Brazil), Việt và Trung (giản thể). Kết quả và báo cáo PDF vẫn bằng tiếng Anh.


### zh-Hans

- **Name** (15/30): Print Preflight
- **Subtitle** (11/30): 检查 PDF 页面几何
- **Promotional text** (68/170): 一次检查多份 PDF 的成品尺寸、出血和媒体框，并导出审阅报告。所有处理都在您的 Mac 上完成，源文件不会被更改，印刷厂仍需确认作业。
- **Keywords** (71/100 bytes): PDF,出血,成品尺寸,页面框,印前,裁切,文件夹,作业,检查
- **Description** (345/4000):

  检查一批 PDF 或作业文件夹中每页的裁切框（TrimBox）、出血框（BleedBox）和媒体框（MediaBox）。Print Preflight 会将这些数值与最小出血量以及可选的目标成品尺寸进行比较，并按文件列出检查结果。

  可导出 PDF 审阅报告，列出所用条件、检查结果以及未检查的项目。您可以将 PDF 或文件夹从访达拖入窗口添加，也可以使用 ⌘O。

  所有处理都在这台 Mac 上完成。无需账户。没有任何数据离开您的 Mac。源 PDF 文件从不会被修改。

  Print Preflight 不是 PDF/X 验证工具。它不检查图稿、颜色（RGB 或 CMYK）、墨量、专色、字体、图像分辨率或叠印。它不对印刷就绪作出认证。印刷厂仍需确认作业。

  检查结果和审阅报告为英文。

- **What's New** (246/4000):

  - “检查”菜单与键盘快捷键：添加文件（⌘O）、检查（⌘R）、取消（⌘.）、导出审阅 PDF（⌘E）。
  - 可将 PDF 或文件夹从访达拖入窗口，添加到批次中。
  - 成品尺寸预设：A4、A5、A6、US Letter、US Legal 和名片。当某项设置超出范围时，会显示清晰的提示。
  - 检查结果按文件分组，每种状态都有对应的符号和文字。审阅 PDF 包含一行摘要。
  - 支持德语、西班牙语、法语、意大利语、日语、韩语、葡萄牙语（巴西）、越南语和简体中文。检查结果和审阅 PDF 保持英文。
