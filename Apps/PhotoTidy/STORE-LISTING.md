# PhotoTidy for Mac — Mac App Store listing draft

**Status:** English (US) copy and primary category synced to App Store Connect on 2026-12-08; no build attached; not submitted.
**Locale:** en-US.  
**Source:** [PRODUCT.md](PRODUCT.md) and [DESIGN.md](DESIGN.md).  
**Primary App Store category:** Photo & Video (`PHOTO_AND_VIDEO`), mapped from `LSApplicationCategoryType` and read back on 2026-12-08.
**Age rating:** 4+ (`FOUR_PLUS` read back from ASC on 2026-12-08); draft declaration, review before submission.
**Name check:** Authenticated App Store Connect readback on 2026-12-08 matched the en-US name, subtitle, description, support URL and privacy URL to this draft.

## Customer-facing copy

**App name (17/30 characters):** PhotoTidy for Mac

**Subtitle (29/30 characters):** Find exact and similar photos

**Promotional text:** Not set. No current promotion is approved.

**Description (501/4000 characters):**

Find byte-identical images and review visually similar candidates in a selected folder.

Exact duplicates and similarity suggestions are shown separately with thumbnails and file paths. Similarity is a heuristic: it can miss matches and can group different images.

For an exact-duplicate group, choose one file and confirm moving it to Finder Trash. PhotoTidy rechecks size and content hash before the move. It never selects a file or deletes automatically, and it does not change the Photos library.


## Support and privacy URLs

- **Support URL:** https://cjs.vn/mac-app-support/
- **Privacy policy URL:** https://cjs.vn/mac-app-privacy/
- Both public pages returned HTTP 200 on 2026-12-07. The source pages are in cjs.vn commit `b2fffb04ad4f4b56c083c3d3ba953cb1375553fc`. This verifies page availability; it does not verify the current App Store Connect record.

## Fields still open

**Keywords (100-byte field):** Not ready. Apple Ads popularity and trademark/competitor checks are incomplete. Do not upload candidate terms as final keywords.

**Unranked candidate terms for research only:** duplicate photos, similar images, photo compare, image cleanup

**Primary category:** Not approved. Confirm the category in App Store Connect and align it with the Xcode category.

**Price and availability:** Not approved. The price in PRODUCT.md is a hypothesis, not a release decision.

**Screenshots and previews:** Not captured. Use actual candidate-build screens after native QA; concept art is not a product screenshot.

**Privacy labels and age rating:** Not completed against the exact candidate build. Privacy label answer since 2026-12-19 (TelemetryKit): Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID); not used to track. See [docs/TELEMETRY.md](../../docs/TELEMETRY.md).

**App Review notes:** Not ready. Add verified, app-specific test steps and limitations before submission.

This draft records copy only. It does not authorize publication.

## Next version listing drafts (not pushed to App Store Connect; translations not native-reviewed)

Drafts for the next version after the current en-US listing. Nothing here was pushed to App Store Connect. Only shipped behaviour is described; similarity is a heuristic; nothing is deleted automatically; the Photos library is not changed; no accuracy claims are made. Length checks: names and subtitles in characters, promotional text, description and What's New in characters, keywords in UTF-8 bytes. Name/subtitle limit 30; promotional 170; description and What's New 4000; keywords 100 bytes. Counts: name, subtitle and promotional text in characters; description and What's New counted as text without list markers, with paragraphs or bullets joined by one line break (description paragraphs by a blank line). This section covers 16 locales: en-US, de-DE, es-ES, fr-FR, it, ja, ko, pt-BR, vi, zh-Hans, zh-Hant, nl-NL, pl, tr, sv and id.

### en-US

- **Name** (17/30): PhotoTidy for Mac
- **Subtitle** (29/30): Find exact and similar photos
- **Promotional text** (148/170): Review byte-identical photos and similar-looking pairs in any folder. Nothing is deleted automatically, and each Trash move needs your confirmation.
- **Keywords** (99/100 bytes): duplicates,duplicate photos,similar images,lookalike,compare,pixel,cleanup,trash,folder,review,scan
- **Description** (913/4000):

  PhotoTidy helps you review the photos in one folder before you change anything.

  Exact Duplicates lists files with identical bytes, matched by SHA-256 content hash. Choose one file and confirm. PhotoTidy checks its size and hash again, then moves only that file to Finder Trash.

  Similar Photos lists visually similar candidate pairs with thumbnails, pixel sizes and a closeness word: Very close, Close or Loose. Pick Strict, Normal or Broad sensitivity. Similarity is a heuristic, not proof of a duplicate, and different images can match. Review both photos before deciding.

  Drop a folder on the window or choose Scan folder. Rescan repeats the last scan. VoiceOver describes each group, pair and thumbnail.

  PhotoTidy never deletes automatically, never selects a file for you, and does not change your Photos library. It needs no account or internet connection. The interface is available in sixteen languages.

- **What's New** (812/4000):

  - Review menu: Exact Duplicates (Command-1) and Similar Photos (Command-2).
  - Rescan (Command-R) scans the same folder again after you change files in Finder.
  - Drop one folder on the window to scan it.
  - Similar Photos: each pair shows a closeness word (Very close, Close or Loose) and both pixel sizes.
  - VoiceOver describes each match group, pair and thumbnail.
  - Similar Photos: step through pairs with Command-] and Command-[, and use Reveal Both in Finder.
  - Exact Duplicates: each copy shows its creation date. The copy with the earliest creation date is labelled "Oldest copy"; the label reports only that date.
  - Scan summaries read correctly for one item, such as "1 candidate pair".
  - After you move a copy to Trash, the remaining results stay on screen. A rescan is not needed.
  - The interface now comes in 16 languages.

### de-DE

- **Name** (21/30): PhotoTidy für den Mac
- **Subtitle** (30/30): Exakte & ähnliche Fotos finden
- **Promotional text** (152/170): Prüfen Sie Fotos mit identischen Bytes und ähnliche Paare in einem Ordner. Nichts wird automatisch gelöscht; jedes Verschieben braucht Ihre Bestätigung.
- **Keywords** (95/100 bytes): duplikate,doppelte bilder,ähnliche bilder,vergleich,pixel,aufräumen,papierkorb,ordner,prüfen
- **Description** (1078/4000):

  PhotoTidy hilft Ihnen, die Fotos eines Ordners zu prüfen, bevor Sie etwas ändern.

  Exakte Duplikate zeigt Dateien mit identischen Bytes, erkannt über einen SHA-256-Inhalts-Hash. Wählen Sie eine Datei aus und bestätigen Sie. PhotoTidy prüft Größe und Hash erneut und verschiebt dann nur diese eine Datei in den Papierkorb im Finder.

  Ähnliche Fotos zeigt optisch ähnliche Kandidatenpaare mit Vorschaubildern, Pixelgrößen und einem Nähe-Begriff: Sehr nah, Nah oder Locker. Wählen Sie die Empfindlichkeit Streng, Normal oder Breit. Ähnlichkeit ist eine Heuristik und kein Beweis für ein Duplikat; verschiedene Bilder können übereinstimmen. Prüfen Sie beide Fotos, bevor Sie entscheiden.

  Ziehen Sie einen Ordner auf das Fenster oder wählen Sie Ordner scannen. Erneut scannen wiederholt den letzten Scan. VoiceOver beschreibt jede Gruppe, jedes Paar und jedes Vorschaubild.

  PhotoTidy löscht nie automatisch, wählt nie eine Datei für Sie aus und verändert Ihre Fotomediathek nicht. Ein Konto oder eine Internetverbindung ist nicht nötig. Die Oberfläche gibt es in sechzehn Sprachen.

- **What's New** (975/4000):

  - Menü Prüfen: Exakte Duplikate (Befehl-1) und Ähnliche Fotos (Befehl-2).
  - Erneut scannen (Befehl-R) scannt denselben Ordner erneut, nachdem Sie Dateien im Finder geändert haben.
  - Einen Ordner auf das Fenster ziehen, um ihn zu scannen.
  - Ähnliche Fotos: Jedes Paar zeigt einen Nähe-Begriff (Sehr nah, Nah oder Locker) und beide Pixelgrößen.
  - VoiceOver beschreibt jede Treffergruppe, jedes Paar und jedes Vorschaubild.
  - Ähnliche Fotos: Mit Befehl-] und Befehl-[ durch die Paare blättern; „Beide im Finder zeigen“ zeigt beide Fotos im Finder.
  - Exakte Duplikate: Jede Kopie zeigt ihr Erstellungsdatum. Die Kopie mit dem frühesten Erstellungsdatum heißt „Älteste Kopie“; die Bezeichnung nennt nur dieses Datum.
  - Scan-Zusammenfassungen stimmen auch bei nur einem Treffer, z. B. „1 Kandidatenpaar“.
  - Nachdem Sie eine Kopie in den Papierkorb verschoben haben, bleiben die übrigen Ergebnisse auf dem Bildschirm. Ein erneutes Scannen ist nicht nötig.
  - Die Oberfläche gibt es jetzt in 16 Sprachen.

### es-ES

- **Name** (18/30): PhotoTidy para Mac
- **Subtitle** (25/30): Fotos exactas y similares
- **Promotional text** (169/170): Revise fotos de bytes idénticos y pares de aspecto parecido en cualquier carpeta. No se borra nada automáticamente; cada traslado a la Papelera requiere su confirmación.
- **Keywords** (97/100 bytes): duplicados,fotos repetidas,imágenes similares,comparar,píxeles,limpiar,papelera,carpeta,revisar
- **Description** (1038/4000):

  PhotoTidy le ayuda a revisar las fotos de una carpeta antes de cambiar nada.

  Duplicados exactos muestra archivos con bytes idénticos, comparados mediante un hash SHA-256 del contenido. Elija un archivo y confírmelo. PhotoTidy vuelve a comprobar su tamaño y su hash, y después mueve solo ese archivo a la Papelera del Finder.

  Fotos similares muestra pares candidatos visualmente parecidos, con miniaturas, tamaños en píxeles y una palabra de cercanía: Muy cercana, Cercana o Holgada. Elija la sensibilidad Estricta, Normal o Amplia. La similitud es una heurística, no una prueba de duplicado, y pueden coincidir imágenes distintas. Revise ambas fotos antes de decidir.

  Arrastre una carpeta a la ventana o elija Analizar carpeta. Volver a analizar repite el último análisis. VoiceOver describe cada grupo, cada par y cada miniatura.

  PhotoTidy nunca borra automáticamente, no elige ningún archivo por usted y no modifica su biblioteca de Fotos. No necesita cuenta ni conexión a Internet. La interfaz está disponible en dieciséis idiomas.

- **What's New** (909/4000):

  - Menú Revisar: Duplicados exactos (⌘1) y Fotos similares (⌘2).
  - Volver a analizar (⌘R) vuelve a analizar la misma carpeta después de cambiar archivos en el Finder.
  - Arrastre una carpeta a la ventana para analizarla.
  - Fotos similares: cada par muestra una palabra de cercanía (Muy cercana, Cercana o Holgada) y los dos tamaños en píxeles.
  - VoiceOver describe cada grupo, cada par y cada miniatura.
  - Fotos similares: recorra los pares con ⌘] y ⌘[ y use «Mostrar ambas en el Finder».
  - Duplicados exactos: cada copia muestra su fecha de creación. La copia con la fecha de creación más antigua se marca como «Copia más antigua»; la etiqueta solo indica esa fecha.
  - Los resúmenes del análisis se leen bien aunque haya un solo resultado, por ejemplo «1 par candidato».
  - Tras mover una copia a la Papelera, los demás resultados siguen en pantalla. No hace falta volver a analizar.
  - La interfaz ya está disponible en 16 idiomas.

### fr-FR

- **Name** (18/30): PhotoTidy pour Mac
- **Subtitle** (28/30): Photos exactes et similaires
- **Promotional text** (169/170): Examinez les photos aux octets identiques et les paires similaires dans un dossier. Rien n’est supprimé automatiquement ; chaque envoi à la Corbeille exige confirmation.
- **Keywords** (78/100 bytes): doublons,images similaires,comparer,pixels,nettoyer,corbeille,dossier,examiner
- **Description** (1134/4000):

  PhotoTidy vous aide à examiner les photos d’un dossier avant de modifier quoi que ce soit.

  Doublons exacts affiche les fichiers aux octets identiques, comparés par empreinte SHA-256 du contenu. Choisissez un fichier et confirmez. PhotoTidy revérifie sa taille et son empreinte, puis ne déplace que ce fichier vers la Corbeille du Finder.

  Photos similaires affiche des paires candidates visuellement proches, avec vignettes, dimensions en pixels et un terme de proximité : Très proche, Proche ou Approximative. Choisissez une sensibilité Stricte, Normale ou Large. La similarité est une heuristique, pas une preuve de doublon, et des images différentes peuvent correspondre. Examinez les deux photos avant de décider.

  Faites glisser un dossier dans la fenêtre ou choisissez Analyser un dossier. Analyser à nouveau relance la dernière analyse. VoiceOver décrit chaque groupe, chaque paire et chaque vignette.

  PhotoTidy ne supprime jamais automatiquement, ne sélectionne aucun fichier à votre place et ne modifie pas votre photothèque. Aucun compte ni connexion Internet n’est nécessaire. L’interface est disponible en seize langues.

- **What's New** (998/4000):

  - Menu Examiner : Doublons exacts (⌘1), Photos similaires (⌘2).
  - Analyser à nouveau (⌘R) relance l’analyse du même dossier après que vous avez modifié des fichiers dans le Finder.
  - Faites glisser un dossier dans la fenêtre pour l’analyser.
  - Photos similaires : chaque paire affiche un terme de proximité (Très proche, Proche ou Approximative) et les deux dimensions en pixels.
  - VoiceOver décrit chaque groupe, chaque paire et chaque vignette.
  - Photos similaires : parcourez les paires avec ⌘] et ⌘[, puis utilisez « Afficher les deux dans le Finder ».
  - Doublons exacts : chaque copie affiche sa date de création. La copie la plus ancienne porte le libellé « Copie la plus ancienne », qui indique seulement cette date.
  - Les résumés d’analyse restent corrects pour un seul résultat, par exemple « 1 paire candidate ».
  - Après le déplacement d’une copie vers la Corbeille, les autres résultats restent à l’écran ; il n’est pas nécessaire de relancer l’analyse.
  - L’interface est désormais disponible en 16 langues.

### it

- **Name** (17/30): PhotoTidy per Mac
- **Subtitle** (20/30): Foto esatte e simili
- **Promotional text** (158/170): Controlla foto con byte identici e coppie simili in qualsiasi cartella. Nulla viene eliminato automaticamente; ogni spostamento nel Cestino richiede conferma.
- **Keywords** (92/100 bytes): duplicati,immagini duplicate,immagini simili,confronta,pixel,pulizia,cestino,cartella,rivedi
- **Description** (1054/4000):

  PhotoTidy ti aiuta a controllare le foto di una cartella prima di modificare qualsiasi cosa.

  Duplicati esatti mostra i file con byte identici, confrontati tramite un hash SHA-256 del contenuto. Scegli un file e conferma. PhotoTidy ricontrolla dimensione e hash, poi sposta solo quel file nel Cestino del Finder.

  Foto simili mostra coppie candidate visivamente simili, con miniature, dimensioni in pixel e una parola di vicinanza: Molto vicina, Vicina o Approssimativa. Scegli la sensibilità Rigorosa, Normale o Ampia. La somiglianza è un’euristica, non una prova di duplicato, e immagini diverse possono corrispondere. Controlla entrambe le foto prima di decidere.

  Trascina una cartella nella finestra oppure scegli Scansiona cartella. Scansiona di nuovo ripete l’ultima scansione. VoiceOver descrive ogni gruppo, ogni coppia e ogni miniatura.

  PhotoTidy non elimina mai automaticamente, non seleziona file al posto tuo e non modifica la libreria Foto. Non richiede un account né una connessione Internet. L’interfaccia è disponibile in sedici lingue.

- **What's New** (937/4000):

  - Menu Rivedi: Duplicati esatti (⌘1), Foto simili (⌘2).
  - Scansiona di nuovo (⌘R) analizza di nuovo la stessa cartella dopo che hai modificato dei file nel Finder.
  - Trascina una cartella nella finestra per scansionarla.
  - Foto simili: ogni coppia mostra una parola di vicinanza (Molto vicina, Vicina o Approssimativa) e le dimensioni in pixel di entrambe le foto.
  - VoiceOver descrive ogni gruppo, ogni coppia e ogni miniatura.
  - Foto simili: scorri le coppie con ⌘] e ⌘[ e usa «Mostra entrambe nel Finder».
  - Duplicati esatti: ogni copia mostra la data di creazione. La copia con la data di creazione più antica è etichettata «Copia più vecchia»; l’etichetta riporta solo la data.
  - I riepiloghi delle scansioni sono corretti anche con un solo risultato, ad esempio «1 coppia candidata».
  - Dopo aver spostato una copia nel Cestino, i risultati rimanenti restano sullo schermo; non serve una nuova scansione.
  - L’interfaccia è ora disponibile in 16 lingue.

### ja

- **Name** (17/30): PhotoTidy for Mac
- **Subtitle** (10/30): 重複と似た写真を確認
- **Promotional text** (76/170): フォルダ内の、バイトが完全に同じ写真と、見た目が似ている写真のペアを確認できます。自動で削除されることはなく、ゴミ箱への移動はそのたびに確認が必要です。
- **Keywords** (88/100 bytes): 重複ファイル,似た画像,比較,ピクセル,整理,ゴミ箱,フォルダ,確認
- **Description** (519/4000):

  PhotoTidy は、何かを変更する前に、フォルダ内の写真を確認できるアプリです。

  完全一致の重複は、SHA-256 のコンテンツハッシュで照合し、バイトが同じファイルを一覧表示します。ファイルを 1 つ選んで確認すると、PhotoTidy がサイズとハッシュを再確認し、そのファイルだけを Finder のゴミ箱へ移動します。

  類似写真は、見た目が似ている候補のペアを、サムネイル、ピクセルサイズ、近さを表す「非常に近い」「近い」「緩い」の表示とともに一覧表示します。感度は「厳密」「標準」「広め」から選べます。類似度は推定であり、重複の証拠ではありません。異なる画像が一致することもあるため、判断する前に両方の写真を確認してください。

  フォルダをウインドウにドロップするか、「フォルダをスキャン」を選んでください。「再スキャン」は直前のスキャンを繰り返します。VoiceOver は各グループ、ペア、サムネイルを読み上げます。

  PhotoTidy が自動で削除することはなく、代わりにファイルを選ぶこともありません。写真ライブラリも変更しません。アカウントやインターネット接続は不要です。表示は 16 言語に対応しています。

- **What's New** (425/4000):

  - 「確認」メニュー: 完全一致の重複 (⌘1)、類似写真 (⌘2)。
  - 「再スキャン」(⌘R) は、Finder でファイルを変更したあと、同じフォルダを再スキャンします。
  - フォルダを 1 つウインドウにドロップしてスキャンできます。
  - 類似写真: 各ペアに近さの表示（「非常に近い」「近い」「緩い」）と、両方のピクセルサイズを表示します。
  - VoiceOver が一致グループ、ペア、サムネイルを読み上げます。
  - 類似写真: ⌘] と ⌘[ でペアを順に確認でき、「Finder で両方を表示」も使えます。
  - 完全一致の重複: 各コピーに作成日が表示されます。作成日が最も古いコピーには「最も古いコピー」と表示されます。この表示は作成日だけを示します。
  - 結果が 1 件だけでも、スキャンの概要は正しく表示されます（例：「候補ペア 1 件」）。
  - コピーをゴミ箱へ移動しても、残りの結果は画面に残ります。再スキャンは不要です。
  - 表示言語は 16 言語になりました。

### ko

- **Name** (17/30): PhotoTidy for Mac
- **Subtitle** (14/30): 중복 및 비슷한 사진 찾기
- **Promotional text** (83/170): 폴더 안에서 바이트가 완전히 같은 사진과 비슷해 보이는 사진 쌍을 검토하세요. 자동으로 삭제되지 않으며, 휴지통으로 옮기려면 매번 확인이 필요합니다.
- **Keywords** (92/100 bytes): 중복 찾기,중복 사진,비슷한 이미지,비교,픽셀,정리,휴지통,폴더,검토
- **Description** (559/4000):

  PhotoTidy는 무엇을 바꾸기 전에 폴더의 사진을 검토할 수 있게 도와줍니다.

  완전 중복은 SHA-256 콘텐츠 해시로 비교해 바이트가 같은 파일을 보여줍니다. 파일 하나를 고르고 확인하면, PhotoTidy가 크기와 해시를 다시 확인한 뒤 그 파일만 Finder 휴지통으로 옮깁니다.

  비슷한 사진은 시각적으로 비슷한 후보 쌍을 미리보기, 픽셀 크기, 그리고 "매우 가까움", "가까움", "느슨함" 중 하나의 근접도 표시와 함께 보여줍니다. 민감도는 "엄격", "보통", "넓게" 중에서 고를 수 있습니다. 유사성은 추정 방식이며 중복의 증거가 아닙니다. 서로 다른 이미지도 일치할 수 있으므로 결정하기 전에 두 사진을 모두 검토하세요.

  폴더를 창으로 끌어 놓거나 "폴더 스캔"을 선택하세요. "다시 스캔"은 마지막 스캔을 반복합니다. VoiceOver는 각 그룹, 쌍, 미리보기를 설명합니다.

  PhotoTidy는 자동으로 삭제하지 않고, 파일을 대신 골라주지도 않으며, 사진 보관함을 변경하지 않습니다. 계정이나 인터넷 연결이 필요하지 않습니다. 인터페이스는 16개 언어로 제공됩니다.

- **What's New** (460/4000):

  - 검토 메뉴: 완전 중복 (⌘1), 비슷한 사진 (⌘2).
  - 다시 스캔(⌘R)은 Finder에서 파일을 바꾼 뒤 같은 폴더를 다시 스캔합니다.
  - 폴더를 창으로 끌어 놓으면 스캔합니다.
  - 비슷한 사진: 각 쌍은 근접도 표시("매우 가까움", "가까움", "느슨함" 중 하나)와 두 사진의 픽셀 크기를 보여줍니다.
  - VoiceOver가 일치 그룹, 쌍, 미리보기를 읽어 줍니다.
  - 비슷한 사진: ⌘]와 ⌘[로 쌍을 넘기고, "Finder에서 둘 다 보기"를 사용할 수 있습니다.
  - 완전 중복: 각 사본에 생성 날짜가 표시됩니다. 생성 날짜가 가장 이른 사본에는 "가장 오래된 사본"이라고 표시되며, 날짜만 알려 줍니다.
  - 결과가 하나뿐이어도 스캔 요약이 올바르게 표시됩니다(예: "후보 쌍 1개").
  - 사본을 휴지통으로 옮긴 뒤에도 남은 결과가 화면에 그대로 있으며, 다시 스캔할 필요가 없습니다.
  - 인터페이스는 이제 16개 언어로 제공됩니다.

### pt-BR

- **Name** (18/30): PhotoTidy para Mac
- **Subtitle** (24/30): Fotos exatas e parecidas
- **Promotional text** (162/170): Revise fotos com bytes idênticos e pares visualmente parecidos em qualquer pasta. Nada é excluído automaticamente, e cada envio para o Lixo exige sua confirmação.
- **Keywords** (88/100 bytes): duplicatas,fotos duplicadas,imagens parecidas,comparar,pixels,limpeza,lixo,pasta,revisar
- **Description** (1034/4000):

  O PhotoTidy ajuda você a revisar as fotos de uma pasta antes de alterar qualquer coisa.

  Duplicatas exatas mostra arquivos com bytes idênticos, comparados por hash SHA-256 do conteúdo. Escolha um arquivo e confirme. O PhotoTidy verifica novamente o tamanho e o hash e move somente esse arquivo para o Lixo do Finder.

  Fotos parecidas mostra pares candidatos visualmente semelhantes, com miniaturas, tamanhos em pixels e uma palavra de proximidade: Muito próxima, Próxima ou Frouxa. Escolha a sensibilidade Rigorosa, Normal ou Ampla. Semelhança é uma heurística, não prova de duplicata, e imagens diferentes podem corresponder. Revise as duas fotos antes de decidir.

  Arraste uma pasta para a janela ou escolha Verificar pasta. Verificar novamente repete a última verificação. O VoiceOver descreve cada grupo, par e miniatura.

  O PhotoTidy nunca exclui automaticamente, não escolhe arquivos por você e não altera sua biblioteca de Fotos. Não é preciso conta nem conexão com a internet. A interface está disponível em dezesseis idiomas.

- **What's New** (891/4000):

  - Menu Revisar: Duplicatas exatas (⌘1), Fotos parecidas (⌘2).
  - Verificar novamente (⌘R) verifica a mesma pasta outra vez depois que você altera arquivos no Finder.
  - Arraste uma pasta para a janela para verificá-la.
  - Fotos parecidas: cada par mostra uma palavra de proximidade (Muito próxima, Próxima ou Frouxa) e os dois tamanhos em pixels.
  - O VoiceOver descreve cada grupo, par e miniatura.
  - Fotos parecidas: navegue entre os pares com ⌘] e ⌘[ e use «Mostrar ambas no Finder».
  - Duplicatas exatas: cada cópia mostra a data de criação. A cópia com a data de criação mais antiga recebe o rótulo «Cópia mais antiga», que indica apenas a data.
  - Os resumos das verificações ficam corretos mesmo com um único item, por exemplo «1 par candidato».
  - Depois de mover uma cópia para o Lixo, os demais resultados continuam na tela. Não é preciso verificar de novo.
  - A interface agora está disponível em 16 idiomas.

### vi

- **Name** (17/30): PhotoTidy cho Mac
- **Subtitle** (25/30): Tìm ảnh trùng và tương tự
- **Promotional text** (169/170): Xem lại ảnh có byte giống hệt và các cặp ảnh trông giống nhau trong bất kỳ thư mục nào. Không có gì bị xóa tự động, và mỗi lần chuyển vào Thùng rác đều cần bạn xác nhận.
- **Keywords** (97/100 bytes): ảnh trùng,ảnh giống nhau,so sánh ảnh,pixel,dọn dẹp,thùng rác,thư mục,xem lại
- **Description** (975/4000):

  PhotoTidy giúp bạn xem lại ảnh trong một thư mục trước khi thay đổi bất cứ điều gì.

  Trùng khớp hoàn toàn liệt kê các tệp có byte giống hệt nhau, so khớp bằng mã băm SHA-256 của nội dung. Chọn một tệp và xác nhận. PhotoTidy kiểm tra lại kích thước và mã băm, rồi chỉ chuyển tệp đó vào Thùng rác của Finder.

  Ảnh tương tự liệt kê các cặp ứng viên trông giống nhau, kèm ảnh thu nhỏ, kích thước pixel và một từ chỉ mức độ gần: Rất gần, Gần hoặc Lỏng. Chọn độ nhạy Nghiêm ngặt, Thường hoặc Rộng. Độ tương đồng chỉ là phương pháp ước lượng, không phải bằng chứng về ảnh trùng, và các ảnh khác nhau vẫn có thể khớp. Hãy xem cả hai ảnh trước khi quyết định.

  Kéo một thư mục vào cửa sổ hoặc chọn Quét thư mục. Quét lại lặp lại lần quét gần nhất. VoiceOver mô tả từng nhóm, từng cặp và từng ảnh thu nhỏ.

  PhotoTidy không bao giờ tự động xóa, không tự chọn tệp thay bạn và không thay đổi thư viện Ảnh. Không cần tài khoản hay kết nối Internet. Giao diện có sẵn bằng mười sáu ngôn ngữ.

- **What's New** (807/4000):

  - Menu Xem lại: Trùng khớp hoàn toàn (⌘1), Ảnh tương tự (⌘2).
  - Quét lại (⌘R) quét lại cùng thư mục sau khi bạn thay đổi tệp trong Finder.
  - Kéo một thư mục vào cửa sổ để quét.
  - Ảnh tương tự: mỗi cặp hiển thị một từ chỉ mức độ gần (Rất gần, Gần hoặc Lỏng) và kích thước pixel của cả hai ảnh.
  - VoiceOver đọc các nhóm kết quả khớp, cặp và ảnh thu nhỏ.
  - Ảnh tương tự: dùng ⌘] và ⌘[ để duyệt qua từng cặp, hoặc chọn «Hiện cả hai trong Finder».
  - Trùng khớp hoàn toàn: mỗi bản sao hiển thị ngày tạo. Bản sao có ngày tạo sớm nhất được gắn nhãn «Bản sao cũ nhất»; nhãn này chỉ cho biết ngày tạo.
  - Phần tóm tắt quét hiển thị đúng khi chỉ có một mục, ví dụ «1 cặp ứng viên».
  - Sau khi chuyển một bản sao vào Thùng rác, các kết quả còn lại vẫn hiển thị trên màn hình; bạn không cần quét lại.
  - Giao diện hiện có sẵn bằng 16 ngôn ngữ.

### zh-Hans

- **Name** (17/30): PhotoTidy for Mac
- **Subtitle** (11/30): 查找完全相同与相似照片
- **Promotional text** (53/170): 在任意文件夹中审阅字节完全相同的照片和外观相似的照片对。不会自动删除任何内容，每次移到废纸篓都需要您确认。
- **Keywords** (100/100 bytes): 重复照片,查找重复,相似图片,比较,像素,清理,废纸篓,文件夹,指纹,审阅,扫描
- **Description** (374/4000):

  PhotoTidy 帮助您在更改任何内容之前，审阅一个文件夹中的照片。

  完全重复项会列出字节完全相同的文件，通过内容的 SHA-256 哈希比对。选择一个文件并确认后，PhotoTidy 会重新检查其大小和哈希，然后只将该文件移到访达废纸篓。

  相似照片会列出视觉上相似的候选照片对，并显示缩略图、像素尺寸以及接近程度文字：非常接近、接近或较宽松。您可以选择“严格”、“标准”或“宽松”灵敏度。相似度只是启发式判断，并不能证明重复，不同图片也可能匹配。请先查看两张照片再作决定。

  将文件夹拖入窗口，或选择“扫描文件夹”。“重新扫描”会重复上一次的扫描。VoiceOver 会描述每个组、每对照片和每个缩略图。

  PhotoTidy 绝不会自动删除，也不会替您选择文件，并且不会更改“照片”图库。它无需账户，也无需互联网连接。界面提供十六种语言。

- **What's New** (313/4000):

  - “审阅”菜单：完全重复项 (⌘1)、相似照片 (⌘2)。
  - “重新扫描” (⌘R) 会在您于访达中更改文件后，再次扫描同一文件夹。
  - 将一个文件夹拖入窗口即可扫描。
  - 相似照片：每对照片显示接近程度文字（非常接近、接近或较宽松）以及两张照片的像素尺寸。
  - VoiceOver 会朗读每个匹配组、照片对和缩略图。
  - 相似照片：使用 ⌘] 和 ⌘[ 逐对浏览，并可使用“在访达中显示两者”。
  - 完全重复项：每个副本显示创建日期。创建日期最早的副本会标注为“最早的副本”，该标注仅表示日期。
  - 只有一个结果时，扫描摘要也能正确显示，例如“1 对候选照片”。
  - 将副本移到废纸篓后，其余结果仍保留在屏幕上，无需重新扫描。
  - 界面现已提供 16 种语言。

### zh-Hant

- **Name** (17/30): PhotoTidy for Mac
- **Subtitle** (11/30): 查找完全相同與相似照片
- **Promotional text** (57/170): 在任何資料夾中審閱位元組完全相同的照片，以及外觀相似的照片配對。不會自動刪除任何內容，每次移至垃圾桶都需要您確認。
- **Keywords** (87/100 bytes): 重複圖片,近似圖片,比較,像素,清理,垃圾桶,資料夾,審閱,掃描,副本
- **Description** (384/4000):

  PhotoTidy 幫助您在更改任何內容之前，審閱一個資料夾中的照片。

  完全重複會列出位元組完全相同的檔案，並以內容的 SHA-256 雜湊值比對。選擇一個檔案並確認後，PhotoTidy 會重新檢查其大小和雜湊值，然後只把該檔案移至 Finder 垃圾桶。

  相似照片會列出視覺上相似的候選照片配對，並顯示縮圖、像素尺寸，以及接近程度文字：非常接近、接近或寬鬆。您可以選擇「嚴格」、「標準」或「寬鬆」靈敏度。相似度只是啟發式判斷，不能證明重複，不同圖片也可能相符。請先查看兩張照片再作決定。

  將資料夾拖入視窗，或選擇「掃描資料夾」。「重新掃描」會重複上一次的掃描。VoiceOver 會描述每個群組、每組配對和每個縮圖。

  PhotoTidy 絕不會自動刪除，也不會替您選擇檔案，並且不會更改「照片」圖庫。它不需要帳號，也不需要網際網路連線。介面提供十六種語言。

- **What's New** (324/4000):

  - 「審閱」選單：完全重複 (⌘1) 與相似照片 (⌘2)。
  - 「重新掃描」(⌘R) 會在您於 Finder 中變更檔案後，重新掃描同一資料夾。
  - 將一個資料夾拖入視窗即可掃描。
  - 相似照片：每組配對顯示接近程度文字（非常接近、接近或寬鬆）以及兩張照片的像素尺寸。
  - 相似照片：使用 ⌘] 與 ⌘[ 逐組瀏覽，並可使用「在 Finder 中顯示兩者」。
  - 完全重複：每個副本顯示建立日期。建立日期最早的副本會標示為「最舊的副本」，此標示僅表示日期資訊。
  - 只有一個結果時，掃描摘要也會正確顯示，例如「1 組候選配對」。
  - 將副本移至垃圾桶後，其餘結果仍會保留在畫面上，無需重新掃描。
  - VoiceOver 會朗讀每個相符群組、配對和縮圖。
  - 介面現已提供 16 種語言。

### nl-NL

- **Name** (18/30): PhotoTidy voor Mac
- **Subtitle** (28/30): Kopieën en gelijkende foto's
- **Promotional text** (170/170): Bekijk foto's met identieke bytes en op elkaar lijkende paren in elke map. Niets wordt automatisch verwijderd; elke verplaatsing naar de Prullenbak vraagt om bevestiging.
- **Keywords** (87/100 bytes): dubbele afbeeldingen,lijkende beelden,pixels,opruimen,prullenbak,map,scannen,duplicaten
- **Description** (1067/4000):

  PhotoTidy helpt u de foto's in één map te controleren voordat u iets wijzigt.

  Exacte kopieën toont bestanden met identieke bytes, vergeleken via een SHA-256-hash van de inhoud. Kies één bestand en bevestig. PhotoTidy controleert de grootte en hash opnieuw en verplaatst daarna alleen dat bestand naar de Prullenbak van de Finder.

  Vergelijkbare foto's toont kandidaatparen die visueel op elkaar lijken, met miniaturen, pixelafmetingen en een woord voor de mate van overeenkomst: Zeer dichtbij, Dichtbij of Ruim. Kies de gevoeligheid Streng, Normaal of Breed. Gelijkenis is een heuristiek en geen bewijs van een duplicaat; verschillende afbeeldingen kunnen overeenkomen. Bekijk beide foto's voordat u beslist.

  Sleep een map naar het venster of kies Map scannen. Opnieuw scannen herhaalt de laatste scan. VoiceOver beschrijft elke groep, elk paar en elke miniatuur.

  PhotoTidy verwijdert nooit automatisch, kiest nooit een bestand voor u en wijzigt uw fotobibliotheek niet. Er is geen account of internetverbinding nodig. De interface is beschikbaar in zestien talen.

- **What's New** (931/4000):

  - Menu Controleren: Exacte kopieën (⌘1) en Vergelijkbare foto's (⌘2).
  - Opnieuw scannen (⌘R) scant dezelfde map opnieuw nadat u bestanden in de Finder hebt gewijzigd.
  - Sleep één map naar het venster om die te scannen.
  - Vergelijkbare foto's: elk paar toont een woord voor de mate van overeenkomst (Zeer dichtbij, Dichtbij of Ruim) en beide pixelafmetingen.
  - Vergelijkbare foto's: blader met ⌘] en ⌘[ door de paren en gebruik "Beide tonen in Finder".
  - Exacte kopieën: elke kopie toont de aanmaakdatum. De kopie met de vroegste aanmaakdatum krijgt het label "Oudste kopie"; dat label geeft alleen de datum aan.
  - Scanoverzichten kloppen ook bij één resultaat, bijvoorbeeld "1 kandidaatpaar".
  - Nadat u een kopie naar de Prullenbak hebt verplaatst, blijven de overige resultaten op het scherm staan; opnieuw scannen is niet nodig.
  - VoiceOver beschrijft elke overeenkomstgroep, elk paar en elke miniatuur.
  - De interface is nu beschikbaar in 16 talen.

### pl

- **Name** (17/30): PhotoTidy dla Mac
- **Subtitle** (23/30): Kopie i podobne zdjęcia
- **Promotional text** (165/170): Przeglądaj zdjęcia o identycznych bajtach i zbliżone wizualnie pary w każdym folderze. Nic nie jest usuwane automatycznie; każde przeniesienie do Kosza wymaga zgody.
- **Keywords** (77/100 bytes): duplikaty,zbliżone obrazy,porównaj,piksele,porządki,kosz,folder,skanowanie
- **Description** (1003/4000):

  PhotoTidy pomaga przejrzeć zdjęcia w jednym folderze, zanim cokolwiek zmienisz.

  Identyczne kopie zestawia pliki o identycznych bajtach, porównane za pomocą skrótu SHA-256 zawartości. Wybierz jeden plik i potwierdź. PhotoTidy ponownie sprawdza jego rozmiar i skrót, a następnie przenosi tylko ten plik do Kosza w Finderze.

  Podobne zdjęcia pokazuje pary kandydatów wizualnie zbliżonych do siebie, z miniaturami, rozmiarami w pikselach i określeniem bliskości: Bardzo blisko, Blisko lub Luźno. Wybierz czułość Ścisła, Normalna lub Szeroka. Podobieństwo to heurystyka, a nie dowód duplikatu, a różne obrazy mogą pasować. Przed decyzją obejrzyj oba zdjęcia.

  Przeciągnij folder na okno albo wybierz Skanuj folder. Ponowne skanowanie powtarza ostatnie skanowanie. VoiceOver opisuje każdą grupę, parę i miniaturę.

  PhotoTidy nigdy nie usuwa automatycznie, nie wybiera plików za Ciebie i nie zmienia biblioteki Zdjęć. Nie wymaga konta ani połączenia z internetem. Interfejs jest dostępny w szesnastu językach.

- **What's New** (862/4000):

  - Menu Przegląd: Identyczne kopie (⌘1) i Podobne zdjęcia (⌘2).
  - Ponowne skanowanie (⌘R) skanuje ten sam folder po zmianach plików w Finderze.
  - Przeciągnij jeden folder na okno, aby go przeskanować.
  - Podobne zdjęcia: każda para pokazuje określenie bliskości (Bardzo blisko, Blisko lub Luźno) i rozmiary obu zdjęć w pikselach.
  - Podobne zdjęcia: przechodź między parami klawiszami ⌘] i ⌘[ oraz użyj „Pokaż oba w Finderze”.
  - Identyczne kopie: każda kopia pokazuje datę utworzenia. Kopia z najwcześniejszą datą utworzenia jest oznaczona „Najstarsza kopia”; to tylko informacja o dacie.
  - Podsumowania skanowania są poprawne także dla jednego wyniku, np. „1 para kandydatów”.
  - Po przeniesieniu kopii do Kosza pozostałe wyniki nadal są widoczne; nie trzeba skanować ponownie.
  - VoiceOver opisuje każdą grupę dopasowań, parę i miniaturę.
  - Interfejs jest teraz dostępny w 16 językach.

### tr

- **Name** (18/30): PhotoTidy Mac için
- **Subtitle** (27/30): Kopyaları ve benzerleri bul
- **Promotional text** (167/170): Bir klasördeki birebir aynı fotoğrafları ve görünüşte benzer fotoğraf çiftlerini inceleyin. Hiçbir şey otomatik silinmez; her Çöp Kutusu taşıması onayınızı gerektirir.
- **Keywords** (91/100 bytes): yinelenen fotoğraf,görsel karşılaştır,piksel,temizle,çöp kutusu,klasör,incele,tara
- **Description** (1044/4000):

  PhotoTidy, bir şey değiştirmeden önce tek bir klasördeki fotoğrafları incelemenize yardımcı olur.

  Tam kopyalar, baytları birebir aynı olan dosyaları içerik SHA-256 karmasıyla eşleştirerek listeler. Bir dosya seçin ve onaylayın. PhotoTidy boyutunu ve karmasını yeniden denetler, ardından yalnızca o dosyayı Finder Çöp Kutusu'na taşır.

  Benzer fotoğraflar, görsel olarak benzeyen aday çiftlerini küçük resimler, piksel boyutları ve bir yakınlık ifadesiyle gösterir: Çok yakın, Yakın veya Gevşek. Hassasiyeti Katı, Normal veya Geniş olarak seçin. Benzerlik sezgisel bir yöntemdir; kopya olduğunun kanıtı değildir ve farklı görüntüler de eşleşebilir. Karar vermeden önce iki fotoğrafı da inceleyin.

  Bir klasörü pencereye sürükleyin ya da Klasörü tara seçeneğini belirleyin. Yeniden tara, son taramayı tekrarlar. VoiceOver her grubu, çifti ve küçük resmi açıklar.

  PhotoTidy hiçbir şeyi otomatik silmez, sizin yerinize dosya seçmez ve Fotoğraflar kitaplığınızı değiştirmez. Hesap veya internet bağlantısı gerektirmez. Arayüz on altı dilde sunulur.

- **What's New** (866/4000):

  - İncele menüsü: Tam kopyalar (⌘1) ve Benzer fotoğraflar (⌘2).
  - Yeniden tara (⌘R), Finder'da dosyaları değiştirdikten sonra aynı klasörü yeniden tarar.
  - Bir klasörü pencereye sürükleyerek tarayın.
  - Benzer fotoğraflar: Her çift bir yakınlık ifadesi (Çok yakın, Yakın veya Gevşek) ve iki fotoğrafın piksel boyutunu gösterir.
  - Benzer fotoğraflar: Çiftler arasında ⌘] ve ⌘[ ile gezinin; "İkisini Finder'da göster" seçeneğini kullanın.
  - Tam kopyalar: Her kopya oluşturulma tarihini gösterir. En erken oluşturulma tarihine sahip kopya "En eski kopya" olarak etiketlenir; bu etiket yalnızca tarih bilgisini verir.
  - Tarama özetleri tek sonuç için de doğru okunur, örneğin "1 aday çifti".
  - Bir kopyayı Çöp Kutusu'na taşıdıktan sonra kalan sonuçlar ekranda kalır; yeniden taramanız gerekmez.
  - VoiceOver her eşleşme grubunu, çifti ve küçük resmi açıklar.
  - Arayüz artık 16 dilde sunuluyor.

### sv

- **Name** (17/30): PhotoTidy för Mac
- **Subtitle** (28/30): Hitta exakta kopior av foton
- **Promotional text** (161/170): Granska foton med identiska byte och par som liknar varandra i valfri mapp. Inget raderas automatiskt, och varje flytt till Papperskorgen kräver din bekräftelse.
- **Keywords** (98/100 bytes): dubbletter,dubblettbilder,liknande bilder,jämför,pixlar,städa,papperskorgen,mapp,granska,skanna
- **Description** (948/4000):

  PhotoTidy hjälper dig att granska fotona i en mapp innan du ändrar något.

  Exakta dubbletter visar filer med identiska byte, jämförda med en SHA-256-hash av innehållet. Välj en fil och bekräfta. PhotoTidy kontrollerar storlek och hash igen och flyttar sedan bara den filen till Finders papperskorg.

  Liknande foton visar kandidatpar som ser lika ut, med miniatyrer, pixelmått och ett ord för hur nära de är: Mycket nära, Nära eller Löst. Välj känslighet: Sträng, Normal eller Bred. Likhet är en heuristik, inte bevis för en dubblett, och olika bilder kan matcha. Granska båda fotona innan du bestämmer dig.

  Dra en mapp till fönstret eller välj Skanna mapp. Skanna igen upprepar den senaste skanningen. VoiceOver beskriver varje grupp, varje par och varje miniatyr.

  PhotoTidy raderar aldrig automatiskt, väljer aldrig en fil åt dig och ändrar inte ditt fotobibliotek. Inget konto eller internetanslutning krävs. Gränssnittet finns på sexton språk.

- **What's New** (834/4000):

  - Granska-menyn: Exakta dubbletter (⌘1) och Liknande foton (⌘2).
  - Skanna igen (⌘R) skannar samma mapp igen efter att du ändrat filer i Finder.
  - Dra en mapp till fönstret för att skanna den.
  - Liknande foton: varje par visar ett ord för hur nära de är (Mycket nära, Nära eller Löst) och båda pixelmåtten.
  - Liknande foton: bläddra mellan paren med ⌘] och ⌘[ och använd "Visa båda i Finder".
  - Exakta dubbletter: varje kopia visar skapandedatum. Kopian med tidigast skapandedatum märks "Äldsta kopia"; märkningen anger bara datumet.
  - Skanningssammanfattningar läses korrekt även för ett enda objekt, till exempel "1 kandidatpar".
  - Efter att du flyttat en kopia till Papperskorgen finns resten av resultaten kvar på skärmen; du behöver inte skanna igen.
  - VoiceOver beskriver varje matchningsgrupp, par och miniatyr.
  - Gränssnittet finns nu på 16 språk.

### id

- **Name** (19/30): PhotoTidy untuk Mac
- **Subtitle** (28/30): Cari salinan dan foto serupa
- **Promotional text** (169/170): Tinjau foto dengan byte identik dan pasangan yang tampak mirip di folder mana pun. Tidak ada yang dihapus otomatis; tiap pemindahan ke Tong Sampah perlu konfirmasi Anda.
- **Keywords** (98/100 bytes): duplikat,gambar duplikat,gambar mirip,bandingkan,piksel,bersihkan,tong sampah,folder,tinjau,pindai
- **Description** (1025/4000):

  PhotoTidy membantu Anda meninjau foto dalam satu folder sebelum Anda mengubah apa pun.

  Salinan identik menampilkan file dengan byte yang sama persis, dicocokkan dengan hash konten SHA-256. Pilih satu file lalu konfirmasi. PhotoTidy memeriksa ulang ukuran dan hash-nya, lalu hanya memindahkan file itu ke Tong Sampah Finder.

  Foto serupa menampilkan pasangan kandidat yang tampak mirip secara visual, dengan thumbnail, ukuran piksel, dan kata tingkat kedekatan: Sangat dekat, Dekat, atau Longgar. Pilih sensitivitas Ketat, Normal, atau Luas. Kemiripan adalah heuristik, bukan bukti duplikat, dan gambar yang berbeda bisa cocok. Tinjau kedua foto sebelum memutuskan.

  Seret folder ke jendela atau pilih Pindai folder. Pindai ulang mengulang pemindaian terakhir. VoiceOver menjelaskan setiap grup, pasangan, dan thumbnail.

  PhotoTidy tidak pernah menghapus otomatis, tidak memilih file untuk Anda, dan tidak mengubah pustaka Foto Anda. Tidak memerlukan akun atau koneksi internet. Antarmukanya tersedia dalam enam belas bahasa.

- **What's New** (901/4000):

  - Menu Tinjau: Salinan identik (⌘1) dan Foto serupa (⌘2).
  - Pindai ulang (⌘R) memindai folder yang sama lagi setelah Anda mengubah file di Finder.
  - Seret satu folder ke jendela untuk memindainya.
  - Foto serupa: setiap pasangan menampilkan kata tingkat kedekatan (Sangat dekat, Dekat, atau Longgar) dan kedua ukuran piksel.
  - Foto serupa: telusuri pasangan dengan ⌘] dan ⌘[, lalu gunakan "Tampilkan Keduanya di Finder".
  - Salinan identik: setiap salinan menampilkan tanggal pembuatan. Salinan dengan tanggal pembuatan paling awal diberi label "Salinan tertua"; label ini hanya menunjukkan tanggal.
  - Ringkasan pemindaian terbaca benar meskipun hanya satu item, misalnya "1 pasangan kandidat".
  - Setelah memindahkan salinan ke Tong Sampah, hasil lainnya tetap ada di layar; Anda tidak perlu memindai ulang.
  - VoiceOver menjelaskan setiap grup yang cocok, pasangan, dan thumbnail.
  - Antarmuka kini tersedia dalam 16 bahasa.

