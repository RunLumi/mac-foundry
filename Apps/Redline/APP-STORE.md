# Redline: App Store Connect listing (draft)

| Field | Value |
|---|---|
| Name (≤30) | Redline: Compare Documents |
| Subtitle (≤30) | Compare PDF & Word, offline |
| Bundle ID | com.runlumi.redline |
| Primary / secondary category | Productivity / Business |
| Price | $49.99 one-time (founder approved 2026-12-08; was the hypothesis in PRODUCT.md / the validation brief) |
| Age rating | 4+ |
| App Privacy | Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID). Not used to track. Since 2026-12-19 (TelemetryKit); see [docs/TELEMETRY.md](../../docs/TELEMETRY.md). |
| Export compliance | `ITSAppUsesNonExemptEncryption = NO` |
| Support URL / Privacy policy URL | https://cjs.vn/mac-app-support / https://cjs.vn/mac-app-privacy |
| Copyright | 2026 Cloudjet Solutions Pte. Ltd. |

## Promotional text (≤170)
See exactly what changed between two drafts, PDF to PDF or PDF to Word, and export a numbered redline PDF. Confidential drafts stay on your Mac.

## Description
Redline compares two versions of a document and shows every change.

• Compare PDF, Word (.docx, .doc), RTF, plain text or Markdown, in any combination
• Insertions, deletions, replacements and moved paragraphs, each numbered
• Reflowed lines, soft hyphens, ligatures and quote styles don't create false changes
• Drop both drafts at once: the older file becomes the original
• Jump between changes with ⌘] and ⌘[, with "Change 3 of 12" in the status line
• Show only insertions, deletions, replacements or moves (⌘1–⌘5), with the same change numbers
• Find in changes (⌘F): type a word such as "liability" to list only the changes that contain it
• Copy one change (⌥⌘C) or the whole numbered change list (⇧⌘C) as plain text for email or chat
• Go to Change (⌘L): type the number someone mentions on a call and Redline jumps straight to it
• Export the change list as CSV (⇧⌘E) for a negotiation log in Numbers or Excel
• Each slip shows the file's size and modification date, and Redline warns if the Original looks newer than the Revised
• Export a redline PDF with a cover page (file names, SHA-256 fingerprints, date and counts), the marked-up text and a numbered list of changes. Before exporting, Redline checks that both files are still the ones it compared

Available in English, German, Spanish, French, Italian, Dutch, Swedish, Danish, Norwegian, Finnish, Polish, Czech, Turkish, Indonesian, Vietnamese, Japanese, Korean, Brazilian Portuguese, and Simplified and Traditional Chinese; exported PDFs are in English.

Everything runs on your Mac: no account, and your documents are never uploaded. Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings.

Redline compares text. It does not compare formatting, images, tables as tables, comments or tracked changes inside the files, and PDFs without a text layer need OCR first. It is a reading aid, not legal advice.

## Keywords (≤100)
diff,contract,docx,changes,lawyer,legal,blackline,versions,review,difference,text,draft,comparison

English subtitle and keywords changed on 2027-01-01 for the version after 1.0.4 (live: "PDF and Word redlines, offline" and the old keywords). The keywords no longer repeat words from the name and subtitle. The translated listings are unchanged.

## What's New (1.0.4)

• Go to Change (⌘L): type a change number, for example the one a colleague mentions on a call, and Redline selects it, even if a filter or search was hiding it.
• Export Change List as CSV (⇧⌘E): one row per change with its number, kind, location and text, ready for Numbers or Excel.
• Copy Shown Changes (⇧⌥⌘C): after filtering or searching, copy just the changes you see.
• Right-click a slip to show the file in Finder or open it in its default app.
• Now also in Danish, Finnish, Norwegian and Czech.

## What's New (1.0.3, shipped)

• Find in changes (⌘F): type a word such as "indemnity" to list only the changes that contain it. ⌘] and ⌘[ step through the matches; change numbers stay the same.
• Copy one change: Compare › Copy Selected Change (⌥⌘C), or Copy Change from a margin note's shortcut menu.
• Each slip now shows the file's size and modification date. If the Original was modified after the Revised, Redline says so and offers Swap.
• If a draft changes after you compare it, the export alert now offers Compare Again.
• Now also in Traditional Chinese, Dutch, Polish, Turkish, Swedish and Indonesian.

## What's New (1.0.2, shipped)

• Show one kind of change at a time: View › Show Insertions, Deletions, Replacements or Moves (⌘1–⌘5). Change numbers stay the same in the galley, the change list and the PDF.
• Deletion red and insertion blue are darker on paper, for easier reading, and stronger still with Increase Contrast.
• Redline now refuses to compare a file with itself, instead of reporting no differences.
• The window, menus and messages are available in German, Spanish, French, Italian, Japanese, Korean, Brazilian Portuguese, Simplified Chinese and Vietnamese. Exported redline PDFs remain in English.

## What's New (1.0.1, shipped)
• Drop both drafts at once, or choose them together with File › Choose Both Versions… (⌥⌘O).
• Compare › Copy Change List (⇧⌘C) copies the numbered changes as plain text.
• The status line shows which change you're on, and VoiceOver announces each change as you step through.
• With Reduce Motion on, jumping to a change no longer animates.
• Export checks that both files are unchanged since you compared them.

## Review notes
No sign-in. Create two short text files (for example "The fee is 10. Payment within thirty days." and "The fee is 12. Payment within forty-five days."), drag both onto the window at once (or File › Choose Both Versions…), then Compare (⌘R). Step with ⌘] / ⌘[, choose Compare › Copy Change List, then Export Redline PDF… (⌘E). Press ⌘3 to show only deletions, then ⌘1 to show all. Press ⌘F and type "forty" to list only matching changes; Escape clears it. Select a margin note and press ⌥⌘C to copy that one change. Press ⌘L, type 2 and Return to go to change 2. Choose Compare › Export Change List as CSV… (⇧⌘E) to save a CSV.

## Screenshots
`screenshots/1.png` (1440×900): the real window with synthetic data, made with the Debug snapshot hook and `scripts/compose_screenshot.swift`.

## Localized listings (draft, not native-reviewed)

Pushed to App Store Connect with 1.0.2 (4) on 2026-12-16. Translations are machine-drafted and not yet checked by a native speaker. Limits: name and subtitle 30 characters, promotional text 170 characters, keywords 100 UTF-8 bytes. "PDF", "RTF", "SHA-256", "⌘" and file extensions stay untranslated, and every language keeps the not-legal-advice disclaimer.
1.0.3 adds zh-Hant, nl-NL, pl, tr, sv and id (machine-drafted, not native-reviewed).
1.0.4 adds da, fi, no and cs (machine-drafted, not native-reviewed); every locale gets What's New (1.0.4).

### de-DE

**Name:** Redline: Dokumente vergleichen

**Subtitle:** PDF und Word vergleichen

**Promotional text:** Sehen Sie genau, was sich zwischen zwei Entwürfen geändert hat, und exportieren Sie eine nummerierte Redline-PDF. Vertrauliche Entwürfe bleiben auf Ihrem Mac.

**Description:**

Redline vergleicht zwei Fassungen eines Dokuments und zeigt jede Änderung.

• Vergleichen Sie PDF, Word (.docx, .doc), RTF, Klartext oder Markdown, in beliebiger Kombination
• Einfügungen, Löschungen, Ersetzungen und verschobene Absätze, jeweils nummeriert
• Umbrüche, weiche Trennzeichen, Ligaturen und Anführungszeichen erzeugen keine falschen Änderungen
• Legen Sie beide Entwürfe gleichzeitig ab: Die ältere Datei wird zum Original
• Springen Sie mit ⌘] und ⌘[ zwischen Änderungen, mit „Änderung 3 von 12“ in der Statuszeile
• Zeigen Sie nur Einfügungen, Löschungen, Ersetzungen oder Verschiebungen an (⌘1–⌘5), mit denselben Änderungsnummern
• In Änderungen suchen (⌘F): Geben Sie ein Wort wie „Haftung“ ein, um nur die Änderungen aufzulisten, die es enthalten
• Kopieren Sie eine Änderung (⌥⌘C) oder die ganze nummerierte Änderungsliste (⇧⌘C) als Klartext für E-Mail oder Chat
• Gehen Sie zu Änderung (⌘L): Geben Sie die Nummer ein, die jemand im Telefonat nennt, und Redline springt direkt dorthin
• Exportieren Sie die Änderungsliste als CSV (⇧⌘E) für ein Verhandlungsprotokoll in Numbers oder Excel
• Jede Dateikarte zeigt Dateigröße und Änderungsdatum, und Redline warnt, wenn das Original neuer aussieht als die überarbeitete Fassung
• Exportieren Sie eine Redline-PDF mit Deckblatt (Dateinamen, SHA-256-Fingerabdrücke, Datum und Anzahl), dem markierten Text und einer nummerierten Liste der Änderungen. Vor dem Export prüft Redline, ob beide Dateien noch die sind, die verglichen wurden

Verfügbar auf Englisch, Deutsch, Spanisch, Französisch, Italienisch, Niederländisch, Schwedisch, Dänisch, Norwegisch, Finnisch, Polnisch, Tschechisch, Türkisch, Indonesisch, Vietnamesisch, Japanisch, Koreanisch, brasilianischem Portugiesisch, vereinfachtem und traditionellem Chinesisch; exportierte PDFs sind auf Englisch.

Alles läuft auf Ihrem Mac: kein Konto, kein Upload. Sendet anonyme Nutzungsstatistiken (App-Starts, Sitzungsdauer) an unseren eigenen Server. Nicht mit Ihnen verknüpft, nicht zum Tracking verwendet. In den Einstellungen abschaltbar.

Redline vergleicht Text. Formatierung, Bilder, Tabellen als Tabellen, Kommentare und Änderungsverfolgung innerhalb der Dateien werden nicht verglichen, und PDFs ohne Textebene benötigen zuerst OCR. Es ist eine Lesehilfe, keine Rechtsberatung.

**Keywords:** Vertrag,Änderungen,Synopse,Versionen,Anwalt,Revision,Diff,Entwurf,PDF,DOCX

**What's New (1.0.4):**

• Gehen Sie zu Änderung (⌘L): Geben Sie eine Änderungsnummer ein, etwa die, die ein Kollege im Telefonat nennt, und Redline wählt sie aus, auch wenn ein Filter oder eine Suche sie verborgen hat.
• Änderungsliste als CSV exportieren (⇧⌘E): eine Zeile pro Änderung mit Nummer, Art, Fundstelle und Text, bereit für Numbers oder Excel.
• Angezeigte Änderungen kopieren (⇧⌥⌘C): Kopieren Sie nach dem Filtern oder Suchen nur die Änderungen, die Sie sehen.
• Klicken Sie eine Dateikarte mit der rechten Maustaste an, um die Datei im Finder zu zeigen oder in der Standard-App zu öffnen.
• Jetzt auch auf Dänisch, Finnisch, Norwegisch und Tschechisch verfügbar.

**What's New (1.0.2, shipped):**

• Eine Art von Änderung auf einmal anzeigen: Darstellung › Einfügungen, Löschungen, Ersetzungen oder Verschiebungen anzeigen (⌘1–⌘5). Die Änderungsnummern bleiben in der Ansicht, der Änderungsliste und im PDF gleich.
• Löschungen in Rot und Einfügungen in Blau sind auf Papier dunkler, damit sie leichter zu lesen sind, und mit erhöhtem Kontrast noch kräftiger.
• Redline verweigert jetzt den Vergleich einer Datei mit sich selbst, statt keine Unterschiede zu melden.
• Fenster, Menüs und Meldungen sind auf Deutsch, Spanisch, Französisch, Italienisch, Japanisch, Koreanisch, brasilianischem Portugiesisch, vereinfachtem Chinesisch und Vietnamesisch verfügbar. Exportierte Redline-PDFs bleiben auf Englisch.

### es-ES

**Name:** Redline: Comparar documentos

**Subtitle:** Comparar PDF y Word offline

**Promotional text:** Vea exactamente qué cambió entre dos borradores, de PDF a PDF o de PDF a Word, y exporte un PDF de redline numerado. Los borradores confidenciales permanecen en su Mac.

**Description:**

Redline compara dos versiones de un documento y muestra cada cambio.

• Compare PDF, Word (.docx, .doc), RTF, texto sin formato o Markdown, en cualquier combinación
• Inserciones, eliminaciones, sustituciones y párrafos movidos, cada uno numerado
• Los saltos de línea, los guiones blandos, las ligaduras y los estilos de comillas no crean cambios falsos
• Arrastre los dos borradores a la vez: el archivo más antiguo pasa a ser el original
• Salte entre cambios con ⌘] y ⌘[, con «Cambio 3 de 12» en la barra de estado
• Muestre solo inserciones, eliminaciones, sustituciones o movimientos (⌘1–⌘5), con los mismos números de cambio
• Buscar en los cambios (⌘F): escriba una palabra como «responsabilidad» para listar solo los cambios que la contienen
• Copie un cambio (⌥⌘C) o la lista numerada completa de cambios (⇧⌘C) como texto sin formato para el correo o el chat
• Vaya a un cambio (⌘L): escriba el número que alguien menciona en una llamada y Redline lo lleva directamente a él
• Exporte la lista de cambios como CSV (⇧⌘E) para un registro de negociación en Numbers o Excel
• Cada ficha de archivo muestra el tamaño y la fecha de modificación, y Redline avisa si el original parece más reciente que la versión revisada
• Exporte un PDF de redline con portada (nombres de archivo, huellas SHA-256, fecha y recuentos), el texto marcado y una lista numerada de cambios. Antes de exportar, Redline comprueba que ambos archivos siguen siendo los que comparó

Disponible en inglés, alemán, español, francés, italiano, neerlandés, sueco, danés, noruego, finés, polaco, checo, turco, indonesio, vietnamita, japonés, coreano, portugués de Brasil, chino simplificado y chino tradicional; los PDF exportados están en inglés.

Todo se ejecuta en su Mac: sin cuenta y sin subida de archivos. Envía estadísticas de uso anónimas (aperturas de la app, duración de la sesión) a nuestro propio servidor. No vinculadas a usted ni usadas para rastrearle. Puede desactivarlo en Ajustes.

Redline compara texto. No compara formato, imágenes, tablas como tablas, comentarios ni control de cambios dentro de los archivos, y los PDF sin capa de texto necesitan OCR antes. Es una ayuda para la lectura, no asesoramiento jurídico.

**Keywords:** contrato,cambios,versiones,abogado,legal,revisión,borrador,diferencias,PDF,DOCX

**What's New (1.0.4):**

• Ir a un cambio (⌘L): escriba el número de un cambio, por ejemplo el que un colega menciona en una llamada, y Redline lo seleccionará, incluso si un filtro o una búsqueda lo ocultaba.
• Exportar la lista de cambios como CSV (⇧⌘E): una fila por cambio con su número, tipo, ubicación y texto, lista para Numbers o Excel.
• Copiar los cambios mostrados (⇧⌥⌘C): después de filtrar o buscar, copie solo los cambios que ve.
• Haga clic derecho en una ficha de archivo para mostrar el archivo en el Finder o abrirlo en su app predeterminada.
• Ahora también disponible en danés, finés, noruego y checo.

**What's New (1.0.2, shipped):**

• Muestre un tipo de cambio cada vez: Visualización › Mostrar inserciones, eliminaciones, sustituciones o movimientos (⌘1–⌘5). Los números de cambio siguen siendo los mismos en la vista, la lista de cambios y el PDF.
• Los colores de eliminación (rojo) e inserción (azul) son más oscuros en papel para leer mejor, y aún más intensos con Aumentar contraste.
• Redline ya no compara un archivo consigo mismo; ahora lo indica en lugar de informar de que no hay diferencias.
• La ventana, los menús y los mensajes están disponibles en alemán, español, francés, italiano, japonés, coreano, portugués de Brasil, chino simplificado y vietnamita. Los PDF de redline exportados siguen en inglés.

### fr-FR

**Name:** Redline : comparer contrats

**Subtitle:** PDF et Word, hors ligne

**Promotional text:** Voyez ce qui a changé entre deux brouillons, de PDF à PDF ou de PDF à Word, et exportez un PDF redline numéroté. Les brouillons confidentiels restent sur votre Mac.

**Description:**

Redline compare deux versions d'un document et affiche chaque modification.

• Comparez des PDF, des Word (.docx, .doc), des RTF, du texte brut ou du Markdown, dans toutes les combinaisons
• Insertions, suppressions, remplacements et paragraphes déplacés, chacun numéroté
• Les retours à la ligne, traits d'union conditionnels, ligatures et styles de guillemets ne créent pas de fausses modifications
• Déposez les deux brouillons en même temps : le fichier le plus ancien devient l'original
• Passez d'une modification à l'autre avec ⌘] et ⌘[, avec « Modification 3 sur 12 » dans la barre d'état
• N'affichez que les insertions, suppressions, remplacements ou déplacements (⌘1–⌘5), avec les mêmes numéros de modification
• Rechercher dans les modifications (⌘F) : saisissez un mot comme « responsabilité » pour ne lister que les modifications qui le contiennent
• Copiez une modification (⌥⌘C) ou la liste numérotée complète (⇧⌘C) en texte brut pour un e-mail ou une messagerie
• Aller à une modification (⌘L) : saisissez le numéro mentionné par un collègue pendant un appel, et Redline la sélectionne directement
• Exportez la liste des modifications en CSV (⇧⌘E) pour un journal de négociation dans Numbers ou Excel
• Chaque fiche de fichier affiche la taille et la date de modification du fichier, et Redline vous avertit si l'original semble plus récent que la version révisée
• Exportez un PDF redline avec une page de garde (noms de fichiers, empreintes SHA-256, date et totaux), le texte annoté et une liste numérotée des modifications. Avant l'export, Redline vérifie que les deux fichiers sont toujours ceux qu'il a comparés

Disponible en anglais, allemand, espagnol, français, italien, néerlandais, suédois, danois, norvégien, finnois, polonais, tchèque, turc, indonésien, vietnamien, japonais, coréen, portugais (Brésil), chinois simplifié et chinois traditionnel ; les PDF exportés sont en anglais.

Tout fonctionne sur votre Mac : pas de compte, pas d'envoi de fichiers. Envoie des statistiques d’utilisation anonymes (ouvertures de l’app, durée des sessions) à notre propre serveur. Non associées à vous, non utilisées pour le suivi. Désactivable dans les Réglages.

Redline compare le texte. Il ne compare ni la mise en forme, ni les images, ni les tableaux en tant que tels, ni les commentaires ou les modifications suivies présents dans les fichiers ; les PDF sans couche de texte nécessitent d'abord une reconnaissance OCR. C'est une aide à la lecture, pas un conseil juridique.

**Keywords:** modifications,versions,juridique,avocat,révision,différences,brouillon,accord,PDF,DOCX

**What's New (1.0.4):**

• Aller à une modification (⌘L) : saisissez le numéro d'une modification, par exemple celui qu'un collègue mentionne pendant un appel, et Redline la sélectionne, même si un filtre ou une recherche la masquait.
• Exporter la liste des modifications en CSV (⇧⌘E) : une ligne par modification avec son numéro, sa nature, son emplacement et son texte, prête pour Numbers ou Excel.
• Copier les modifications affichées (⇧⌥⌘C) : après un filtre ou une recherche, copiez uniquement les modifications que vous voyez.
• Cliquez avec le bouton droit sur une fiche de fichier pour afficher le fichier dans le Finder ou l'ouvrir dans son application par défaut.
• Désormais aussi disponible en danois, finnois, norvégien et tchèque.

**What's New (1.0.2, shipped):**

• Affichez un seul type de modification à la fois : Présentation › Afficher les insertions, suppressions, remplacements ou déplacements (⌘1–⌘5). Les numéros de modification restent identiques dans la vue, la liste des modifications et le PDF.
• Le rouge des suppressions et le bleu des insertions sont plus foncés sur papier pour une lecture plus facile, et encore plus marqués avec Augmenter le contraste.
• Redline refuse désormais de comparer un fichier avec lui-même, au lieu d'afficher l'absence de différences.
• La fenêtre, les menus et les messages sont disponibles en allemand, espagnol, français, italien, japonais, coréen, portugais (Brésil), chinois simplifié et vietnamien. Les PDF redline exportés restent en anglais.

### it

**Name:** Redline: confronta documenti

**Subtitle:** Revisioni PDF e Word, offline

**Promotional text:** Vedi esattamente cosa è cambiato tra due bozze, da PDF a PDF o da PDF a Word, ed esporta un PDF redline numerato. Le bozze riservate restano sul tuo Mac.

**Description:**

Redline confronta due versioni di un documento e mostra ogni modifica.

• Confronta PDF, Word (.docx, .doc), RTF, testo semplice o Markdown, in qualsiasi combinazione
• Inserimenti, eliminazioni, sostituzioni e paragrafi spostati, ciascuno numerato
• Ritorni a capo, trattini unificatori, legature e stili di virgolette non creano falsi cambiamenti
• Trascina entrambe le bozze insieme: il file più vecchio diventa l'originale
• Passa da una modifica all'altra con ⌘] e ⌘[, con «Modifica 3 di 12» nella barra di stato
• Mostra solo inserimenti, eliminazioni, sostituzioni o spostamenti (⌘1–⌘5), con gli stessi numeri di modifica
• Cerca nelle modifiche (⌘F): digita una parola come «responsabilità» per elencare solo le modifiche che la contengono
• Copia una modifica (⌥⌘C) o l'elenco numerato completo (⇧⌘C) come testo semplice per email o chat
• Vai a una modifica (⌘L): digita il numero che qualcuno cita durante una chiamata e Redline lo seleziona direttamente
• Esporta l'elenco delle modifiche come CSV (⇧⌘E) per un registro della negoziazione in Numbers o Excel
• Ogni scheda file mostra la dimensione e la data di modifica del file, e Redline avvisa se l'Originale sembra più recente della versione revisionata
• Esporta un PDF redline con copertina (nomi dei file, impronte SHA-256, data e conteggi), il testo con le modifiche evidenziate e un elenco numerato delle modifiche. Prima dell'esportazione, Redline verifica che entrambi i file siano ancora quelli confrontati

Disponibile in inglese, tedesco, spagnolo, francese, italiano, olandese, svedese, danese, norvegese, finlandese, polacco, ceco, turco, indonesiano, vietnamita, giapponese, coreano, portoghese brasiliano, cinese semplificato e cinese tradizionale; i PDF esportati sono in inglese.

Tutto funziona sul tuo Mac: nessun account, nessun caricamento. Invia statistiche di utilizzo anonime (aperture dell’app, durata delle sessioni) al nostro server. Non collegate a te, non usate per il tracciamento. Puoi disattivarle nelle Impostazioni.

Redline confronta il testo. Non confronta formattazione, immagini, tabelle come tali, commenti o revisioni tracciate all'interno dei file, e i PDF senza livello di testo richiedono prima un OCR. È uno strumento di lettura, non una consulenza legale.

**Keywords:** contratto,modifiche,versioni,legale,avvocato,revisione,differenze,bozza,PDF,DOCX

**What's New (1.0.4):**

• Vai a una modifica (⌘L): digita il numero di una modifica, ad esempio quello che un collega cita durante una chiamata, e Redline la seleziona, anche se un filtro o una ricerca la nascondeva.
• Esporta l'elenco delle modifiche come CSV (⇧⌘E): una riga per modifica con numero, tipo, posizione e testo, pronta per Numbers o Excel.
• Copia le modifiche visualizzate (⇧⌥⌘C): dopo aver filtrato o cercato, copia solo le modifiche che vedi.
• Fai clic destro su una scheda file per mostrare il file nel Finder o aprirlo nell'app predefinita.
• Ora disponibile anche in danese, finlandese, norvegese e ceco.

**What's New (1.0.2, shipped):**

• Mostra un solo tipo di modifica alla volta: Vista › Mostra inserimenti, eliminazioni, sostituzioni o spostamenti (⌘1–⌘5). I numeri delle modifiche restano gli stessi nella vista, nell'elenco delle modifiche e nel PDF.
• Il rosso delle eliminazioni e il blu degli inserimenti sono più scuri su carta per una lettura più facile, e ancora più marcati con Aumenta contrasto.
• Redline ora rifiuta di confrontare un file con se stesso, invece di segnalare che non ci sono differenze.
• Finestra, menu e messaggi sono disponibili in tedesco, spagnolo, francese, italiano, giapponese, coreano, portoghese brasiliano, cinese semplificato e vietnamita. I PDF redline esportati restano in inglese.

### ja

**Name:** Redline: 契約書と差分を比較

**Subtitle:** PDFとWordの差分、オフライン

**Promotional text:** PDF 同士、または PDF と Word の間で、どの部分が変わったかを正確に確認し、番号付きの赤入れ PDF を書き出せます。機密の草稿は Mac の中に残ります。

**Description:**

Redline は文書の 2 つのバージョンを比較し、すべての変更を表示します。

• PDF、Word（.docx、.doc）、RTF、プレーンテキスト、Markdown を任意の組み合わせで比較
• 挿入、削除、置換、移動された段落を、それぞれ番号付きで表示
• 改行、ソフトハイフン、合字、引用符のスタイルによる誤った変更は表示されません
• 2 つの草稿を一度にドロップすると、古いファイルが原本になります
• ⌘] と ⌘[ で変更箇所を移動。ステータスラインに「変更 3 / 12」と表示されます
• 挿入、削除、置換、移動のいずれかだけを表示（⌘1〜⌘5）。変更番号は変わりません
• 変更内容を検索（⌘F）：「責任」などの語を入力すると、その語を含む変更だけを一覧表示します
• 1 件の変更（⌥⌘C）、または番号付きの変更一覧全体（⇧⌘C）を、メールやチャット用にプレーンテキストでコピー
• 変更へ移動（⌘L）：通話で同僚が挙げた変更番号を入力すると、Redline がその変更へ直接移動します
• 変更一覧を CSV で書き出し（⇧⌘E）：交渉のログとして Numbers や Excel で開けます
• 各ファイルカードにファイルサイズと更新日を表示します。原本が修正版より新しい場合は、Redline が警告します
• 表紙（ファイル名、SHA-256 フィンガープリント、日付と件数）、赤入れされた本文、番号付きの変更一覧を含む赤入れ PDF を書き出せます。書き出す前に、Redline は比較した 2 つのファイルが変わっていないことを確認します

英語、ドイツ語、スペイン語、フランス語、イタリア語、オランダ語、スウェーデン語、デンマーク語、ノルウェー語、フィンランド語、ポーランド語、チェコ語、トルコ語、インドネシア語、ベトナム語、日本語、韓国語、ポルトガル語（ブラジル）、簡体字中国語、繁体字中国語に対応しています。書き出した PDF は英語です。

すべて Mac の中で処理されます。アカウントやアップロードはありません。匿名の使用状況統計（アプリの起動、セッションの長さ）を当社のサーバへ送信します。あなた個人とは結び付けられず、トラッキングには使用されません。設定でオフにできます。

Redline はテキストを比較します。書式、画像、表としての表、コメント、ファイル内の変更履歴は比較しません。テキストレイヤーのない PDF には先に OCR が必要です。これは読解の補助であり、法的助言ではありません。

**Keywords:** 法務,弁護士,版,変更履歴,改訂,草稿,文書,法律,PDF,DOCX

**What's New (1.0.4):**

• 変更へ移動（⌘L）：通話で同僚が挙げた変更番号を入力すると、フィルタや検索で隠れていても、その変更を選択します。
• 変更一覧を CSV で書き出し（⇧⌘E）：変更ごとに番号、種類、場所、テキストを 1 行ずつ書き出し、Numbers や Excel でそのまま使えます。
• 表示中の変更をコピー（⇧⌥⌘C）：フィルタや検索の後に、表示されている変更だけをコピーします。
• ファイルカードを右クリックして、Finder でファイルを表示するか、既定のアプリで開けます。
• デンマーク語、フィンランド語、ノルウェー語、チェコ語にも対応しました。

**What's New (1.0.2, shipped):**

• 一度に 1 種類の変更だけを表示: 表示 › 挿入、削除、置換、移動のみを表示（⌘1〜⌘5）。変更番号は表示、変更一覧、PDF で同じままです。
• 削除の赤と挿入の青を紙の上で濃くして読みやすくしました。「コントラストを高める」を使うとさらに強くなります。
• ファイルを自分自身と比較しようとしたとき、差分なしと表示する代わりに比較を拒否するようになりました。
• ウインドウ、メニュー、メッセージがドイツ語、スペイン語、フランス語、イタリア語、日本語、韓国語、ポルトガル語（ブラジル）、簡体字中国語、ベトナム語で利用できます。書き出した赤入れ PDF は英語のままです。

### ko

**Name:** Redline: 계약서와 문서 비교

**Subtitle:** PDF·Word 문서 비교, 오프라인

**Promotional text:** 두 초안 사이에서 정확히 무엇이 바뀌었는지 PDF에서 PDF로, 또는 PDF에서 Word로 확인하고, 번호가 매겨진 레드라인 PDF로 내보내세요. 기밀 초안은 Mac에 남습니다.

**Description:**

Redline은 문서의 두 버전을 비교하고 모든 변경 사항을 보여 줍니다.

• PDF, Word(.docx, .doc), RTF, 일반 텍스트, Markdown을 어떤 조합으로든 비교
• 삽입, 삭제, 대체, 이동된 단락을 각각 번호와 함께 표시
• 줄 바꿈, 소프트 하이픈, 합자, 따옴표 스타일 때문에 잘못된 변경이 생기지 않습니다
• 두 초안을 한 번에 놓으면 더 오래된 파일이 원본이 됩니다
• ⌘]와 ⌘[로 변경 사항 사이를 이동하며, 상태 줄에 '변경 3/12'가 표시됩니다
• 삽입, 삭제, 대체 또는 이동만 표시(⌘1–⌘5), 변경 번호는 그대로 유지됩니다
• 변경 내용에서 검색(⌘F): '책임'과 같은 단어를 입력하면 그 단어가 포함된 변경만 나열합니다
• 변경 하나(⌥⌘C) 또는 번호가 매겨진 전체 변경 목록(⇧⌘C)을 이메일이나 채팅에 붙여 넣을 수 있도록 일반 텍스트로 복사합니다
• ⌘L로 변경으로 이동: 통화 중 동료가 말한 번호를 입력하면 Redline이 해당 변경으로 바로 이동합니다
• 변경 목록을 CSV로 내보내기(⇧⌘E): Numbers나 Excel에서 협상 기록으로 사용할 수 있습니다
• 각 파일 카드에 파일 크기와 수정 날짜가 표시되며, 원본이 수정본보다 최신으로 보이면 Redline이 경고합니다
• 표지(파일 이름, SHA-256 지문, 날짜와 개수), 표시된 본문, 번호가 매겨진 변경 목록을 포함한 레드라인 PDF를 내보냅니다. 내보내기 전에 Redline은 두 파일이 비교했던 그대로인지 확인합니다

영어, 독일어, 스페인어, 프랑스어, 이탈리아어, 네덜란드어, 스웨덴어, 덴마크어, 노르웨이어, 핀란드어, 폴란드어, 체코어, 터키어, 인도네시아어, 베트남어, 일본어, 한국어, 포르투갈어(브라질), 중국어 간체, 중국어 번체로 제공됩니다. 내보낸 PDF는 영어입니다.

모든 작업은 Mac에서 이루어집니다. 계정이나 업로드가 없습니다. 익명 사용 통계(앱 실행, 세션 길이)를 자체 서버로 보냅니다. 사용자와 연결되지 않으며 추적에 사용되지 않습니다. 설정에서 끌 수 있습니다.

Redline은 텍스트를 비교합니다. 서식, 이미지, 표 구조, 댓글, 파일 내부의 변경 내용 추적은 비교하지 않으며, 텍스트 레이어가 없는 PDF는 먼저 OCR이 필요합니다. 읽기 보조 도구이며 법률 자문이 아닙니다.

**Keywords:** 법무,변호사,변경,버전,검토,차이,초안,개정,PDF,DOCX

**What's New (1.0.4):**

• ⌘L로 변경으로 이동: 통화 중 동료가 언급한 변경 번호를 입력하면, 필터나 검색으로 가려져 있더라도 Redline이 해당 변경을 선택합니다.
• 변경 목록을 CSV로 내보내기(⇧⌘E): 변경마다 번호, 종류, 위치, 텍스트를 한 행으로 담아 Numbers나 Excel에서 바로 사용할 수 있습니다.
• 표시된 변경 복사(⇧⌥⌘C): 필터나 검색 후 화면에 보이는 변경만 복사합니다.
• 파일 카드를 우클릭하여 Finder에서 파일을 보거나 기본 앱에서 열 수 있습니다.
• 이제 덴마크어, 핀란드어, 노르웨이어, 체코어로도 제공됩니다.

**What's New (1.0.2, shipped):**

• 한 번에 한 종류의 변경만 표시: 보기 › 삽입, 삭제, 대체 또는 이동만 표시(⌘1–⌘5). 변경 번호는 보기, 변경 목록, PDF에서 동일하게 유지됩니다.
• 삭제(빨강)와 삽입(파랑)은 종이에서 더 진하게 보여 읽기 쉬워졌고, 대비 강화를 켜면 더 뚜렷해집니다.
• 파일을 자기 자신과 비교하면 차이가 없다고 보고하는 대신 비교를 거부합니다.
• 창, 메뉴, 메시지가 독일어, 스페인어, 프랑스어, 이탈리아어, 일본어, 한국어, 포르투갈어(브라질), 중국어 간체, 베트남어로 제공됩니다. 내보낸 레드라인 PDF는 영어로 유지됩니다.

### pt-BR

**Name:** Redline: comparar documentos

**Subtitle:** Revisões de PDF e Word offline

**Promotional text:** Veja exatamente o que mudou entre duas minutas, de PDF para PDF ou de PDF para Word, e exporte um PDF de redline numerado. Minutas confidenciais ficam no seu Mac.

**Description:**

O Redline compara duas versões de um documento e mostra cada alteração.

• Compare PDF, Word (.docx, .doc), RTF, texto simples ou Markdown, em qualquer combinação
• Inserções, exclusões, substituições e parágrafos movidos, cada um numerado
• Quebras de linha, hifens opcionais, ligaduras e estilos de aspas não criam alterações falsas
• Arraste as duas minutas de uma vez: o arquivo mais antigo se torna o original
• Pule entre alterações com ⌘] e ⌘[, com "Alteração 3 de 12" na barra de status
• Mostre apenas inserções, exclusões, substituições ou movimentos (⌘1–⌘5), com os mesmos números de alteração
• Pesquise nas alterações (⌘F): digite uma palavra como "responsabilidade" para listar apenas as alterações que a contêm
• Copie uma alteração (⌥⌘C) ou a lista numerada completa de alterações (⇧⌘C) como texto simples para e-mail ou chat
• Vá para uma alteração (⌘L): digite o número que alguém menciona em uma chamada e o Redline leva você direto a ela
• Exporte a lista de alterações como CSV (⇧⌘E) para um registro de negociação no Numbers ou no Excel
• Cada ficha de arquivo mostra o tamanho e a data de modificação do arquivo, e o Redline avisa se o Original parece mais recente que o Revisado
• Exporte um PDF de redline com capa (nomes dos arquivos, impressões SHA-256, data e totais), o texto marcado e uma lista numerada de alterações. Antes de exportar, o Redline verifica se os dois arquivos ainda são os que foram comparados

Disponível em inglês, alemão, espanhol, francês, italiano, holandês, sueco, dinamarquês, norueguês, finlandês, polonês, tcheco, turco, indonésio, vietnamita, japonês, coreano, português (Brasil), chinês simplificado e chinês tradicional; os PDFs exportados ficam em inglês.

Tudo roda no seu Mac: sem conta e sem envio de arquivos. Envia estatísticas de uso anônimas (aberturas do app, duração das sessões) para o nosso próprio servidor. Não vinculadas a você, não usadas para rastreamento. Desative em Ajustes.

O Redline compara texto. Ele não compara formatação, imagens, tabelas como tabelas, comentários ou controle de alterações dentro dos arquivos, e PDFs sem camada de texto precisam de OCR antes. É um apoio à leitura, não aconselhamento jurídico.

**Keywords:** contrato,versões,jurídico,advogado,alterações,revisão,minuta,diferenças,DOCX,PDF

**What's New (1.0.4):**

• Vá para uma alteração (⌘L): digite o número de uma alteração, por exemplo aquele que um colega menciona em uma chamada, e o Redline a seleciona, mesmo que um filtro ou uma pesquisa a estivesse ocultando.
• Exporte a lista de alterações como CSV (⇧⌘E): uma linha por alteração, com número, tipo, local e texto, pronta para o Numbers ou o Excel.
• Copie as alterações exibidas (⇧⌥⌘C): depois de filtrar ou pesquisar, copie só as alterações que você vê.
• Clique com o botão direito em uma ficha de arquivo para mostrar o arquivo no Finder ou abri-lo no app padrão.
• Agora também em dinamarquês, finlandês, norueguês e tcheco.

**What's New (1.0.2, shipped):**

• Mostre um tipo de alteração por vez: Visualizar › Mostrar inserções, exclusões, substituições ou movimentos (⌘1–⌘5). Os números das alterações continuam os mesmos na visualização, na lista de alterações e no PDF.
• As cores de exclusão (vermelho) e de inserção (azul) estão mais escuras no papel, para facilitar a leitura, e ainda mais fortes com Aumentar contraste.
• O Redline agora recusa comparar um arquivo com ele mesmo, em vez de informar que não há diferenças.
• A janela, os menus e as mensagens estão disponíveis em alemão, espanhol, francês, italiano, japonês, coreano, português (Brasil), chinês simplificado e vietnamita. Os PDFs de redline exportados continuam em inglês.

### zh-Hans

**Name:** Redline: 合同与文档对比

**Subtitle:** PDF与Word修订对比，离线

**Promotional text:** 逐条查看两份草稿之间的变化，支持 PDF 对 PDF 或 PDF 对 Word，并导出带编号的修订 PDF。机密草稿始终保留在您的 Mac 上。

**Description:**

Redline 对比文档的两个版本，并显示每一处修改。

• 可任意组合对比 PDF、Word（.docx、.doc）、RTF、纯文本或 Markdown
• 插入、删除、替换和移动的段落均带编号
• 换行、软连字符、连字和引号样式不会产生误报的修改
• 同时拖入两份草稿：较旧的文件作为原件
• 使用 ⌘] 和 ⌘[ 在修改之间跳转，状态栏显示“第 3 处，共 12 处”
• 仅显示插入、删除、替换或移动（⌘1–⌘5），修改编号保持不变
• 搜索修改（⌘F）：输入“责任”等词语，即可只列出包含该词的修改
• 复制单条修改（⌥⌘C）或整个编号修改列表（⇧⌘C），以纯文本形式用于邮件或聊天
• 前往修改（⌘L）：输入通话中有人提到的修改编号，Redline 会直接跳转到该处
• 将修改列表导出为 CSV（⇧⌘E），用于在 Numbers 或 Excel 中记录谈判过程
• 每个文件卡片显示文件大小和修改日期；如果原件看起来比修订版更新，Redline 会提示
• 导出带封面的修订 PDF，封面包含文件名、SHA-256 指纹、日期和数量统计，并附带标注文本和带编号的修改列表。导出前，Redline 会检查两个文件是否仍是对比时的文件

支持英语、德语、西班牙语、法语、意大利语、荷兰语、瑞典语、丹麦语、挪威语、芬兰语、波兰语、捷克语、土耳其语、印度尼西亚语、越南语、日语、韩语、葡萄牙语（巴西）、简体中文和繁体中文。导出的 PDF 为英文。

所有处理都在您的 Mac 上完成：无需账户，不上传。向我们自己的服务器发送匿名使用统计（应用打开次数、会话时长）。不与您关联，不用于跟踪。可在设置中关闭。

Redline 只对比文本。它不对比格式、图片、表格结构、批注或文件内的修订标记；没有文本层的 PDF 需要先进行 OCR。它是阅读辅助工具，不是法律建议。

**Keywords:** 法务,律师,修订,版本,变更,差异,草稿,修改,PDF,DOCX

**What's New (1.0.4):**

• 前往修改（⌘L）：输入修改编号，例如同事在通话中提到的编号，即使修改被筛选或搜索隐藏，Redline 也会选中它。
• 将修改列表导出为 CSV（⇧⌘E）：每处修改一行，包含编号、类型、位置和文本，可直接用于 Numbers 或 Excel。
• 复制显示的修改（⇧⌥⌘C）：筛选或搜索后，仅复制您看到的修改。
• 右键点击文件卡片，可在访达中显示文件，或用默认应用打开。
• 现已支持丹麦语、芬兰语、挪威语和捷克语。

**What's New (1.0.2, shipped):**

• 每次只显示一种修改：显示 › 显示插入、删除、替换或移动（⌘1–⌘5）。修改编号在视图、修改列表和 PDF 中保持不变。
• 删除（红色）和插入（蓝色）在纸面上颜色更深，更易阅读；开启“提高对比度”后更加醒目。
• Redline 现在拒绝将文件与其自身对比，而不再报告没有差异。
• 窗口、菜单和提示信息现已支持德语、西班牙语、法语、意大利语、日语、韩语、葡萄牙语（巴西）、简体中文和越南语。导出的修订 PDF 仍为英文。

### vi

**Name:** Redline: So sánh tài liệu

**Subtitle:** PDF và Word, ngoại tuyến

**Promotional text:** Xem chính xác những gì đã thay đổi giữa hai bản nháp, từ PDF sang PDF hoặc từ PDF sang Word, và xuất PDF redline có đánh số. Bản nháp bảo mật vẫn ở trên Mac của bạn.

**Description:**

Redline so sánh hai phiên bản của một tài liệu và hiển thị mọi thay đổi.

• So sánh PDF, Word (.docx, .doc), RTF, văn bản thuần túy hoặc Markdown, theo bất kỳ tổ hợp nào
• Phần chèn thêm, xóa, thay thế và đoạn đã di chuyển, mỗi mục đều được đánh số
• Ngắt dòng, dấu gạch nối mềm, ligature và kiểu dấu ngoặc kép không tạo ra thay đổi giả
• Kéo cả hai bản nháp cùng lúc: tệp cũ hơn sẽ là bản gốc
• Chuyển giữa các thay đổi bằng ⌘] và ⌘[, với "Thay đổi 3 / 12" trên thanh trạng thái
• Chỉ hiển thị phần chèn thêm, xóa, thay thế hoặc di chuyển (⌘1–⌘5), với cùng số thay đổi
• Tìm trong thay đổi (⌘F): nhập một từ như "trách nhiệm" để chỉ liệt kê các thay đổi có chứa từ đó
• Sao chép một thay đổi (⌥⌘C) hoặc toàn bộ danh sách thay đổi đã đánh số (⇧⌘C) dưới dạng văn bản thuần túy để gửi qua email hoặc chat
• Chuyển đến thay đổi (⌘L): nhập số thay đổi mà ai đó nhắc đến trong cuộc gọi, Redline sẽ chọn ngay thay đổi đó
• Xuất danh sách thay đổi ra CSV (⇧⌘E) để làm nhật ký đàm phán trong Numbers hoặc Excel
• Mỗi thẻ tệp hiển thị kích thước và ngày sửa đổi của tệp; Redline cảnh báo nếu Bản gốc có vẻ mới hơn Bản đã chỉnh sửa
• Xuất PDF redline với trang bìa (tên tệp, dấu vân tay SHA-256, ngày và số lượng), văn bản đã đánh dấu và danh sách thay đổi có đánh số. Trước khi xuất, Redline kiểm tra xem hai tệp vẫn là các tệp đã được so sánh

Có sẵn bằng tiếng Anh, Đức, Tây Ban Nha, Pháp, Ý, Hà Lan, Thụy Điển, Đan Mạch, Na Uy, Phần Lan, Ba Lan, Séc, Thổ Nhĩ Kỳ, Indonesia, tiếng Việt, Nhật, Hàn, Bồ Đào Nha (Brazil), tiếng Trung giản thể và tiếng Trung phồn thể; các PDF đã xuất bằng tiếng Anh.

Mọi thứ chạy trên Mac của bạn: không cần tài khoản, không tải lên. Gửi thống kê sử dụng ẩn danh (số lần mở ứng dụng, thời lượng phiên) đến máy chủ của chúng tôi. Không liên kết với bạn, không dùng để theo dõi. Có thể tắt trong Cài đặt.

Redline so sánh văn bản. Không so sánh định dạng, hình ảnh, bảng dưới dạng bảng, nhận xét hoặc theo dõi thay đổi bên trong tệp; PDF không có lớp văn bản cần OCR trước. Đây là công cụ hỗ trợ đọc, không phải tư vấn pháp lý.

**Keywords:** hợp đồng,pháp lý,luật sư,phiên bản,thay đổi,bản nháp,đối chiếu,PDF,DOCX

**What's New (1.0.4):**

• Chuyển đến thay đổi (⌘L): nhập số của một thay đổi, chẳng hạn số mà đồng nghiệp nhắc đến trong cuộc gọi, và Redline sẽ chọn thay đổi đó, ngay cả khi bộ lọc hoặc tìm kiếm đang ẩn nó.
• Xuất danh sách thay đổi ra CSV (⇧⌘E): mỗi thay đổi một dòng gồm số, loại, vị trí và nội dung, sẵn sàng dùng trong Numbers hoặc Excel.
• Sao chép các thay đổi đang hiển thị (⇧⌥⌘C): sau khi lọc hoặc tìm kiếm, chỉ sao chép những thay đổi bạn đang thấy.
• Bấm chuột phải vào thẻ tệp để hiện tệp trong Finder hoặc mở bằng ứng dụng mặc định.
• Giờ cũng có tiếng Đan Mạch, Phần Lan, Na Uy và Séc.

**What's New (1.0.2, shipped):**

• Chỉ hiển thị một loại thay đổi mỗi lần: Xem › Chỉ hiện phần chèn thêm, xóa, thay thế hoặc di chuyển (⌘1–⌘5). Số thay đổi giữ nguyên trong chế độ xem, danh sách thay đổi và PDF.
• Màu xóa (đỏ) và chèn thêm (xanh dương) đậm hơn khi đọc trên giấy để dễ đọc hơn, và đậm hơn nữa khi bật Tăng độ tương phản.
• Redline giờ từ chối so sánh một tệp với chính nó, thay vì báo là không có khác biệt.
• Cửa sổ, menu và thông báo đã có bằng tiếng Đức, Tây Ban Nha, Pháp, Ý, Nhật, Hàn, Bồ Đào Nha (Brazil), tiếng Trung giản thể và tiếng Việt. Các PDF redline đã xuất vẫn bằng tiếng Anh.

### zh-Hant

**Name:** Redline: 合約與文件比對

**Subtitle:** PDF與Word修訂比對，離線

**Promotional text:** 逐條查看兩份草稿之間的變化，支援 PDF 對 PDF 或 PDF 對 Word，並匯出帶編號的修訂 PDF。機密草稿始終留在您的 Mac 上。

**Description:**

Redline 比對文件的兩個版本，並顯示每一處修改。

• 可任意組合比對 PDF、Word（.docx、.doc）、RTF、純文字或 Markdown
• 插入、刪除、取代和移動的段落均帶編號
• 換行、軟連字號、連字和引號樣式不會產生誤報的修改
• 同時拖入兩份草稿：較舊的檔案作為原件
• 使用 ⌘] 和 ⌘[ 在修改之間跳轉，狀態列顯示「第 3 處，共 12 處」
• 僅顯示插入、刪除、取代或移動（⌘1–⌘5），修改編號保持不變
• 搜尋修改（⌘F）：輸入「責任」等字詞，即可只列出包含該字詞的修改
• 以純文字複製單一修改（⌥⌘C）或整份編號修改清單（⇧⌘C），便於郵件或聊天傳送
• 前往修改（⌘L）：輸入通話中有人提到的修改編號，Redline 會直接跳到該處
• 將修改清單匯出為 CSV（⇧⌘E），以便在 Numbers 或 Excel 中記錄協商過程
• 每個檔案卡片顯示檔案大小與修改日期；若原件的修改時間晚於修訂版，Redline 會提示
• 匯出帶封面的修訂 PDF，封面包含檔案名稱、SHA-256 指紋、日期與數量統計，並附帶標註文字和帶編號的修改清單。匯出前，Redline 會檢查兩個檔案是否仍是比對時的檔案

支援英文、德文、西班牙文、法文、義大利文、荷蘭文、瑞典文、丹麥文、挪威文、芬蘭文、波蘭文、捷克文、土耳其文、印尼文、越南文、日文、韓文、葡萄牙文（巴西）、簡體中文和繁體中文。匯出的 PDF 為英文。

所有處理都在您的 Mac 上完成：無需帳戶、不上傳。向我們自己的伺服器傳送匿名使用統計（App 開啟次數、工作階段長度）。不會與您連結，也不用於追蹤。可在設定中關閉。

Redline 只比對文字。它不比對格式、圖片、表格結構、註解或檔案內的修訂追蹤；沒有文字層的 PDF 需要先進行 OCR。它是閱讀輔助工具，不是法律建議。

**Keywords:** 合約,法務,律師,修訂,版本,變更,差異,草稿,PDF,DOCX

**What's New (1.0.4):**

• 前往修改（⌘L）：輸入修改編號，例如同事在通話中提到的編號，即使修改被篩選或搜尋隱藏，Redline 也會選取它。
• 將修改清單匯出為 CSV（⇧⌘E）：每處修改一列，包含編號、類型、位置與文字，可直接用於 Numbers 或 Excel。
• 拷貝顯示的修改（⇧⌥⌘C）：篩選或搜尋後，只拷貝您看到的修改。
• 在檔案卡片上按右鍵，可在 Finder 中顯示檔案，或以預設 App 開啟。
• 現已支援丹麥文、芬蘭文、挪威文與捷克文。

### nl-NL

**Name:** Redline: Vergelijk documenten

**Subtitle:** PDF en Word, offline

**Promotional text:** Zie precies wat er tussen twee concepten is veranderd, PDF naar PDF of PDF naar Word, en exporteer een genummerde redline-PDF. Vertrouwelijke concepten blijven op uw Mac.

**Description:**

Redline vergelijkt twee versies van een document en toont elke wijziging.

• Vergelijk PDF, Word (.docx, .doc), RTF, platte tekst of Markdown, in elke combinatie
• Invoegingen, verwijderingen, vervangingen en verplaatste alinea's, elk genummerd
• Terugloop van regels, zachte koppeltekens, ligaturen en aanhalingstekens leveren geen valse wijzigingen op
• Zet beide concepten tegelijk neer: het oudste bestand wordt het origineel
• Spring met ⌘] en ⌘[ tussen wijzigingen, met "Wijziging 3 van 12" in de statusregel
• Toon alleen invoegingen, verwijderingen, vervangingen of verplaatsingen (⌘1–⌘5), met dezelfde wijzigingsnummers
• Zoek in wijzigingen (⌘F): typ een woord zoals "aansprakelijkheid" om alleen de wijzigingen met dat woord te tonen
• Kopieer één wijziging (⌥⌘C) of de hele genummerde lijst met wijzigingen (⇧⌘C) als platte tekst voor e-mail of chat
• Ga naar een wijziging (⌘L): typ het nummer dat iemand tijdens een gesprek noemt, en Redline springt er meteen naartoe
• Exporteer de lijst met wijzigingen als CSV (⇧⌘E) voor een onderhandelingslogboek in Numbers of Excel
• Elke bestandskaart toont de bestandsgrootte en wijzigingsdatum, en Redline waarschuwt als het Origineel nieuwer lijkt dan de Herziene versie
• Exporteer een redline-PDF met voorblad (bestandsnamen, SHA-256-vingerafdrukken, datum en aantallen), de gemarkeerde tekst en een genummerde lijst met wijzigingen. Voor het exporteren controleert Redline of beide bestanden nog dezelfde zijn als die zijn vergeleken

Beschikbaar in het Engels, Duits, Spaans, Frans, Italiaans, Nederlands, Zweeds, Deens, Noors, Fins, Pools, Tsjechisch, Turks, Indonesisch, Vietnamees, Japans, Koreaans, Braziliaans Portugees, en vereenvoudigd en traditioneel Chinees; geëxporteerde PDF's zijn in het Engels.

Alles draait op uw Mac: geen account, geen upload. Stuurt anonieme gebruiksstatistieken (het openen van de app, sessieduur) naar onze eigen server. Niet aan u gekoppeld, niet gebruikt om u te volgen. Uit te zetten in Instellingen.

Redline vergelijkt tekst. Het vergelijkt geen opmaak, afbeeldingen, tabellen als tabellen, opmerkingen of wijzigingen die in de bestanden zijn bijgehouden, en pdf's zonder tekstlaag hebben eerst OCR nodig. Het is een leeshulp, geen juridisch advies.

**Keywords:** contract,wijzigingen,versies,advocaat,juridisch,herziening,concept,verschillen,PDF,DOCX

**What's New (1.0.4):**

• Ga naar een wijziging (⌘L): typ het nummer van een wijziging, bijvoorbeeld het nummer dat een collega tijdens een gesprek noemt, en Redline selecteert die, ook als een filter of zoekopdracht die verborgen hield.
• Exporteer de lijst met wijzigingen als CSV (⇧⌘E): één rij per wijziging met nummer, soort, locatie en tekst, klaar voor Numbers of Excel.
• Zichtbare wijzigingen kopiëren (⇧⌥⌘C): kopieer na filteren of zoeken alleen de wijzigingen die u ziet.
• Klik met de rechtermuisknop op een bestandskaart om het bestand in de Finder te tonen of het in de standaard-app te openen.
• Nu ook beschikbaar in het Deens, Fins, Noors en Tsjechisch.

### pl

**Name:** Redline: Porównaj dokumenty

**Subtitle:** Porównanie PDF i Word offline

**Promotional text:** Zobacz dokładnie, co zmieniło się między dwiema wersjami (PDF z PDF lub PDF z Word) i wyeksportuj ponumerowany PDF redline. Poufne projekty zostają na Twoim Macu.

**Description:**

Redline porównuje dwie wersje dokumentu i pokazuje każdą zmianę.

• Porównuj PDF, Word (.docx, .doc), RTF, zwykły tekst lub Markdown, w dowolnej kombinacji
• Wstawienia, usunięcia, zamiany i przeniesione akapity, każdy ponumerowany
• Zawijanie wierszy, miękkie łączniki, ligatury i style cudzysłowów nie tworzą fałszywych zmian
• Upuść oba projekty naraz: starszy plik staje się oryginałem
• Przeskakuj między zmianami klawiszami ⌘] i ⌘[, a w pasku stanu widać „Zmiana 3 z 12”
• Pokaż tylko wstawienia, usunięcia, zamiany lub przeniesienia (⌘1–⌘5), z tymi samymi numerami zmian
• Szukaj w zmianach (⌘F): wpisz słowo, np. „odpowiedzialność”, aby pokazać tylko zmiany, które je zawierają
• Skopiuj jedną zmianę (⌥⌘C) lub całą ponumerowaną listę zmian (⇧⌘C) jako zwykły tekst do e-maila lub czatu
• Przejdź do zmiany (⌘L): wpisz numer, o którym ktoś wspomni podczas rozmowy, a Redline od razu przeniesie cię do niej
• Eksportuj listę zmian jako CSV (⇧⌘E) jako dziennik negocjacji w Numbers lub Excelu
• Każda karta pliku pokazuje rozmiar i datę modyfikacji pliku, a Redline ostrzega, jeśli Oryginał wygląda na nowszy niż Wersja poprawiona
• Wyeksportuj PDF redline z okładką (nazwy plików, odciski SHA-256, data i liczby), oznaczonym tekstem i ponumerowaną listą zmian. Przed eksportem Redline sprawdza, czy oba pliki to nadal te, które porównano

Dostępne w językach: angielskim, niemieckim, hiszpańskim, francuskim, włoskim, niderlandzkim, szwedzkim, duńskim, norweskim, fińskim, polskim, czeskim, tureckim, indonezyjskim, wietnamskim, japońskim, koreańskim, portugalskim (brazylijskim) oraz chińskim uproszczonym i tradycyjnym; eksportowane PDF-y są po angielsku.

Wszystko działa na Twoim Macu: bez konta i bez wysyłania plików. Wysyła anonimowe statystyki użycia (uruchomienia aplikacji, długość sesji) na nasz własny serwer. Niepowiązane z Tobą, nieużywane do śledzenia. Można to wyłączyć w Ustawieniach.

Redline porównuje tekst. Nie porównuje formatowania, obrazów, tabel jako tabel, komentarzy ani śledzenia zmian w plikach, a PDF-y bez warstwy tekstowej wymagają najpierw OCR. To narzędzie pomocnicze do czytania, a nie porada prawna.

**Keywords:** umowa,zmiany,wersje,prawnik,prawny,redakcja,projekt,różnice,DOCX,PDF

**What's New (1.0.4):**

• Przejdź do zmiany (⌘L): wpisz numer zmiany, na przykład ten, o którym kolega wspomniał podczas rozmowy, a Redline ją zaznaczy, nawet jeśli była ukryta przez filtr lub wyszukiwanie.
• Eksportuj listę zmian jako CSV (⇧⌘E): jeden wiersz na zmianę z numerem, rodzajem, lokalizacją i tekstem, gotowy do Numbers lub Excela.
• Kopiuj widoczne zmiany (⇧⌥⌘C): po filtrowaniu lub wyszukiwaniu skopiuj tylko zmiany, które widzisz.
• Kliknij prawym przyciskiem kartę pliku, aby pokazać plik w Finderze lub otworzyć go w domyślnej aplikacji.
• Teraz także po duńsku, fińsku, norwesku i czesku.

### tr

**Name:** Redline: Belge karşılaştır

**Subtitle:** PDF ve Word, çevrimdışı

**Promotional text:** İki taslak arasındaki tüm değişiklikleri görün; PDF'den PDF'ye veya Word'e karşılaştırıp numaralı bir redline PDF dışa aktarın. Gizli taslaklar Mac'inizde kalır.

**Description:**

Redline, bir belgenin iki sürümünü karşılaştırır ve her değişikliği gösterir.

• PDF, Word (.docx, .doc), RTF, düz metin ve Markdown dosyalarını istediğiniz kombinasyonda karşılaştırın
• Eklemeler, silmeler, değiştirmeler ve taşınan paragraflar; her biri numaralı
• Satır kaydırmaları, yumuşak tireler, ligatürler ve tırnak stilleri sahte değişiklik oluşturmaz
• İki taslağı aynı anda bırakın: daha eski dosya orijinal olur
• ⌘] ve ⌘[ ile değişiklikler arasında geçin; durum satırında "Değişiklik 3 / 12" görünür
• Yalnızca eklemeleri, silmeleri, değiştirmeleri veya taşımaları gösterin (⌘1–⌘5); değişiklik numaraları aynı kalır
• Değişikliklerde arayın (⌘F): yalnızca bu kelimeyi içeren değişiklikleri listelemek için "sorumluluk" gibi bir kelime yazın
• Tek bir değişikliği (⌥⌘C) veya numaralı değişiklik listesinin tamamını (⇧⌘C) e-posta veya sohbet için düz metin olarak kopyalayın
• Değişikliğe git (⌘L): bir görüşmede birinin söylediği numarayı yazın, Redline sizi doğrudan o değişikliğe götürsün
• Değişiklik listesini CSV olarak dışa aktarın (⇧⌘E): Numbers veya Excel'de müzakere kaydı tutmak için
• Her dosya kartı dosyanın boyutunu ve değiştirilme tarihini gösterir; Orijinal, Revize edilmiş sürümden daha yeni görünüyorsa Redline uyarır
• Kapak sayfası (dosya adları, SHA-256 parmak izleri, tarih ve sayılar), işaretlenmiş metin ve numaralı değişiklik listesi içeren bir redline PDF dışa aktarın. Dışa aktarmadan önce Redline, iki dosyanın karşılaştırılanlarla aynı olduğunu denetler

Şu dillerde kullanılabilir: İngilizce, Almanca, İspanyolca, Fransızca, İtalyanca, Hollandaca, İsveççe, Danca, Norveççe, Fince, Lehçe, Çekçe, Türkçe, Endonezyaca, Vietnamca, Japonca, Korece, Brezilya Portekizcesi ile basitleştirilmiş ve geleneksel Çince; dışa aktarılan PDF'ler İngilizcedir.

Her şey Mac'inizde çalışır: hesap yok, yükleme yok. Anonim kullanım istatistiklerini (uygulama açılışları, oturum süresi) kendi sunucumuza gönderir. Sizinle ilişkilendirilmez, izleme için kullanılmaz. Ayarlar’dan kapatabilirsiniz.

Redline metni karşılaştırır. Biçimlendirmeyi, görselleri, tabloları tablo olarak, yorumları veya dosyaların içindeki izlenen değişiklikleri karşılaştırmaz; metin katmanı olmayan PDF'ler için önce OCR gerekir. Bu bir okuma yardımcısıdır, hukuki tavsiye değildir.

**Keywords:** sözleşme,değişiklik,sürüm,avukat,hukuki,revizyon,taslak,fark,PDF,DOCX

**What's New (1.0.4):**

• Değişikliğe git (⌘L): bir görüşmede bir meslektaşınızın andığı gibi değişiklik numarasını yazın; bir filtre veya arama onu gizliyor olsa bile Redline o değişikliği seçer.
• Değişiklik listesini CSV olarak dışa aktarın (⇧⌘E): her değişiklik için numara, tür, konum ve metin içeren bir satır; Numbers veya Excel'de hazır.
• Gösterilen değişiklikleri kopyalayın (⇧⌥⌘C): filtreleme veya aramadan sonra yalnızca gördüğünüz değişiklikleri kopyalayın.
• Bir dosya kartına sağ tıklayarak dosyayı Finder'da gösterin veya varsayılan uygulamasında açın.
• Artık Danca, Fince, Norveççe ve Çekçe de destekleniyor.

### sv

**Name:** Redline: Jämför dokument

**Subtitle:** PDF och Word, offline

**Promotional text:** Se exakt vad som ändrats mellan två utkast, PDF till PDF eller PDF till Word, och exportera en numrerad redline-PDF. Konfidentiella utkast stannar på din Mac.

**Description:**

Redline jämför två versioner av ett dokument och visar varje ändring.

• Jämför PDF, Word (.docx, .doc), RTF, ren text eller Markdown i valfri kombination
• Infogningar, borttagningar, ersättningar och flyttade stycken, var och en numrerad
• Radbrytningar, mjuka bindestreck, ligaturer och citattecken skapar inga falska ändringar
• Släpp båda utkasten samtidigt: den äldre filen blir originalet
• Hoppa mellan ändringar med ⌘] och ⌘[, med "Ändring 3 av 12" på statusraden
• Visa bara infogningar, borttagningar, ersättningar eller flyttningar (⌘1–⌘5), med samma ändringsnummer
• Sök i ändringar (⌘F): skriv ett ord som "ansvar" för att bara lista ändringar som innehåller det
• Kopiera en ändring (⌥⌘C) eller hela den numrerade ändringslistan (⇧⌘C) som ren text till e-post eller chatt
• Gå till en ändring (⌘L): skriv numret som någon nämner i ett samtal, så hoppar Redline direkt dit
• Exportera ändringslistan som CSV (⇧⌘E) för en förhandlingslogg i Numbers eller Excel
• Varje filkort visar filens storlek och ändringsdatum, och Redline varnar om originalet verkar nyare än den reviderade versionen
• Exportera en redline-PDF med omslagssida (filnamn, SHA-256-fingeravtryck, datum och antal), den markerade texten och en numrerad lista över ändringar. Innan export kontrollerar Redline att båda filerna fortfarande är de som jämfördes

Tillgänglig på engelska, tyska, spanska, franska, italienska, nederländska, svenska, danska, norska, finska, polska, tjeckiska, turkiska, indonesiska, vietnamesiska, japanska, koreanska, brasiliansk portugisiska samt förenklad och traditionell kinesiska; exporterade PDF-filer är på engelska.

Allt körs på din Mac: inget konto, ingen uppladdning. Skickar anonym användningsstatistik (appstarter, sessionslängd) till vår egen server. Inte kopplad till dig och används inte för spårning. Kan stängas av i Inställningar.

Redline jämför text. Det jämför inte formatering, bilder, tabeller som tabeller, kommentarer eller spårade ändringar i filerna, och PDF-filer utan textlager behöver OCR först. Det är ett läshjälpmedel, inte juridisk rådgivning.

**Keywords:** avtal,ändringar,versioner,advokat,juridik,granskning,utkast,skillnader,PDF,DOCX

**What's New (1.0.4):**

• Gå till ändring (⌘L): skriv ett ändringsnummer, till exempel det en kollega nämner i ett samtal, så väljer Redline den, även om ett filter eller en sökning dolde den.
• Exportera ändringslistan som CSV (⇧⌘E): en rad per ändring med nummer, typ, plats och text, redo för Numbers eller Excel.
• Kopiera visade ändringar (⇧⌥⌘C): efter filtrering eller sökning kopierar du bara de ändringar du ser.
• Högerklicka på ett filkort för att visa filen i Finder eller öppna den i standardappen.
• Nu även på danska, finska, norska och tjeckiska.

### id

**Name:** Redline: Bandingkan dokumen

**Subtitle:** PDF dan Word, offline

**Promotional text:** Lihat persis apa yang berubah antara dua draf, PDF ke PDF atau PDF ke Word, dan ekspor PDF redline yang bernomor. Draf rahasia tetap berada di Mac Anda.

**Description:**

Redline membandingkan dua versi dokumen dan menampilkan setiap perubahan.

• Bandingkan PDF, Word (.docx, .doc), RTF, teks biasa, atau Markdown, dalam kombinasi apa pun
• Penyisipan, penghapusan, penggantian, dan paragraf yang dipindahkan, masing-masing diberi nomor
• Pemenggalan baris, tanda hubung lunak, ligatur, dan gaya tanda kutip tidak membuat perubahan palsu
• Letakkan kedua draf sekaligus: file yang lebih lama menjadi asli
• Lompat antar-perubahan dengan ⌘] dan ⌘[, dengan "Perubahan 3 dari 12" di bilah status
• Tampilkan hanya penyisipan, penghapusan, penggantian, atau pemindahan (⌘1–⌘5), dengan nomor perubahan yang sama
• Cari dalam perubahan (⌘F): ketik kata seperti "tanggung jawab" untuk hanya menampilkan perubahan yang memuatnya
• Salin satu perubahan (⌥⌘C) atau seluruh daftar perubahan bernomor (⇧⌘C) sebagai teks biasa untuk email atau chat
• Buka perubahan (⌘L): ketik nomor yang disebut seseorang dalam panggilan, dan Redline langsung membuka perubahan itu
• Ekspor daftar perubahan sebagai CSV (⇧⌘E) untuk catatan negosiasi di Numbers atau Excel
• Setiap kartu file menampilkan ukuran dan tanggal modifikasi file, dan Redline memperingatkan jika Asli tampak lebih baru daripada Revisi
• Ekspor PDF redline dengan halaman sampul (nama file, sidik jari SHA-256, tanggal, dan jumlah), teks yang ditandai, dan daftar perubahan bernomor. Sebelum mengekspor, Redline memeriksa bahwa kedua file masih sama dengan yang dibandingkan

Tersedia dalam bahasa Inggris, Jerman, Spanyol, Prancis, Italia, Belanda, Swedia, Denmark, Norwegia, Finlandia, Polandia, Ceko, Turki, Indonesia, Vietnam, Jepang, Korea, Portugis Brasil, serta Mandarin sederhana dan tradisional; PDF yang diekspor berbahasa Inggris.

Semuanya berjalan di Mac Anda: tanpa akun, tanpa unggah. Mengirim statistik penggunaan anonim (pembukaan app, lama sesi) ke server kami sendiri. Tidak ditautkan ke Anda, tidak digunakan untuk pelacakan. Nonaktifkan di Pengaturan.

Redline membandingkan teks. Redline tidak membandingkan format, gambar, tabel sebagai tabel, komentar, atau perubahan terlacak di dalam file, dan PDF tanpa lapisan teks memerlukan OCR terlebih dahulu. Ini adalah alat bantu membaca, bukan nasihat hukum.

**Keywords:** kontrak,perubahan,versi,pengacara,hukum,revisi,draf,perbedaan,PDF,DOCX

**What's New (1.0.4):**

• Buka perubahan (⌘L): ketik nomor perubahan, misalnya yang disebut rekan dalam panggilan, dan Redline akan memilihnya, meskipun filter atau pencarian menyembunyikannya.
• Ekspor daftar perubahan sebagai CSV (⇧⌘E): satu baris per perubahan dengan nomor, jenis, lokasi, dan teks, siap untuk Numbers atau Excel.
• Salin perubahan yang ditampilkan (⇧⌥⌘C): setelah memfilter atau mencari, salin hanya perubahan yang Anda lihat.
• Klik kanan kartu file untuk menampilkan file di Finder atau membukanya di aplikasi default.
• Kini juga tersedia dalam bahasa Denmark, Finlandia, Norwegia, dan Ceko.

### da

**Name:** Redline: Sammenlign dokumenter

**Subtitle:** PDF og Word, offline

**Promotional text:** Se præcis, hvad der er ændret mellem to udkast, fra PDF til PDF eller fra PDF til Word, og eksportér en nummereret redline-PDF. Fortrolige udkast bliver på din Mac.

**Description:**

Redline sammenligner to versioner af et dokument og viser hver ændring.

• Sammenlign PDF, Word (.docx, .doc), RTF, almindelig tekst eller Markdown i enhver kombination
• Indsættelser, sletninger, erstatninger og flyttede afsnit, hver med nummer
• Linjeskift, bløde bindestreger, ligaturer og anførselstegn skaber ikke falske ændringer
• Læg begge udkast samtidig: den ældste fil bliver originalen
• Hop mellem ændringer med ⌘] og ⌘[, med "Ændring 3 af 12" i statuslinjen
• Vis kun indsættelser, sletninger, erstatninger eller flytninger (⌘1–⌘5), med de samme ændringsnumre
• Søg i ændringer (⌘F): skriv et ord som "ansvar" for kun at vise de ændringer, der indeholder det
• Kopiér én ændring (⌥⌘C) eller hele den nummererede ændringsliste (⇧⌘C) som almindelig tekst til e-mail eller chat
• Gå til ændring (⌘L): skriv det nummer, nogen nævner i et opkald, og Redline springer direkte til den
• Eksportér ændringslisten som CSV (⇧⌘E) til en forhandlingslog i Numbers eller Excel
• Hvert filkort viser filens størrelse og ændringsdato, og Redline advarer, hvis originalen ser nyere ud end den reviderede version
• Eksportér en redline-PDF med forside (filnavne, SHA-256-fingeraftryk, dato og antal), den markerede tekst og en nummereret liste over ændringer. Før eksport kontrollerer Redline, at begge filer stadig er dem, der blev sammenlignet

Tilgængelig på engelsk, tysk, spansk, fransk, italiensk, hollandsk, svensk, dansk, norsk, finsk, polsk, tjekkisk, tyrkisk, indonesisk, vietnamesisk, japansk, koreansk, brasiliansk portugisisk samt forenklet og traditionel kinesisk; eksporterede PDF'er er på engelsk.

Alt kører på din Mac: ingen konto, ingen upload. Sender anonym brugsstatistik (åbninger af appen, sessionslængde) til vores egen server. Ikke knyttet til dig og ikke brugt til sporing. Kan slås fra i Indstillinger.

Redline sammenligner tekst. Den sammenligner ikke formatering, billeder, tabeller som tabeller, kommentarer eller sporede ændringer inde i filerne, og PDF'er uden et tekstlag skal først igennem OCR. Det er en læsehjælp, ikke juridisk rådgivning.

**Keywords:** kontrakt,ændringer,versioner,advokat,juridisk,revision,udkast,forskelle,PDF,DOCX

**What's New (1.0.4):**

• Gå til ændring (⌘L): Skriv et ændringsnummer, for eksempel det en kollega nævner i et opkald, og Redline vælger den, selv hvis et filter eller en søgning skjulte den.
• Eksportér ændringslisten som CSV (⇧⌘E): én række pr. ændring med nummer, type, placering og tekst, klar til Numbers eller Excel.
• Kopiér viste ændringer (⇧⌥⌘C): Efter filtrering eller søgning kopieres kun de ændringer, du ser.
• Højreklik på et filkort for at vise filen i Finder eller åbne den i standardappen.
• Nu også på dansk, finsk, norsk og tjekkisk.

### fi

**Name:** Redline: Vertaa asiakirjoja

**Subtitle:** PDF ja Word, offline

**Promotional text:** Näe tarkalleen, mitä kahden luonnoksen välillä muuttui, PDF:stä PDF:ään tai PDF:stä Wordiin, ja vie numeroitu redline-PDF. Luottamukselliset luonnokset pysyvät Macillasi.

**Description:**

Redline vertaa asiakirjan kahta versiota ja näyttää jokaisen muutoksen.

• Vertaa PDF-, Word- (.docx, .doc), RTF-, pelkkää tekstiä tai Markdown-tiedostoja keskenään missä tahansa yhdistelmässä
• Lisäykset, poistot, korvaukset ja siirretyt kappaleet, kaikki numeroituina
• Rivinvaihdot, pehmeät tavuviivat, ligatuurit ja lainausmerkkityylit eivät luo vääriä muutoksia
• Pudota molemmat luonnokset kerralla: vanhempi tiedosto on alkuperäinen
• Siirry muutoksiin näppäimillä ⌘] ja ⌘[, ja tilarivillä näkyy "Muutos 3/12"
• Näytä vain lisäykset, poistot, korvaukset tai siirrot (⌘1–⌘5) samoilla muutosnumeroilla
• Hae muutoksista (⌘F): kirjoita sana, esimerkiksi "vastuu", niin näet vain sen sisältävät muutokset
• Kopioi yksi muutos (⌥⌘C) tai koko numeroitu muutoslista (⇧⌘C) pelkkänä tekstinä sähköpostiin tai chattiin
• Siirry muutokseen (⌘L): kirjoita numero, jonka joku mainitsee puhelussa, ja Redline hyppää suoraan siihen
• Vie muutoslista CSV-tiedostona (⇧⌘E) neuvottelulokiksi Numbersiin tai Exceliin
• Jokainen tiedostokortti näyttää tiedoston koon ja muokkauspäivän, ja Redline varoittaa, jos alkuperäinen näyttää uudemmalta kuin tarkistettu versio
• Vie redline-PDF, jossa on kansisivu (tiedostonimet, SHA-256-sormenjäljet, päivämäärä ja määrät), merkitty teksti ja numeroitu luettelo muutoksista. Ennen vientiä Redline tarkistaa, että molemmat tiedostot ovat yhä ne, jotka verrattiin

Saatavilla englanniksi, saksaksi, espanjaksi, ranskaksi, italiaksi, hollanniksi, ruotsiksi, tanskaksi, norjaksi, suomeksi, puolaksi, tšekiksi, turkiksi, indonesiaksi, vietnamiksi, japaniksi, koreaksi, brasilianportugaliksi sekä yksinkertaistetuksi ja perinteiseksi kiinaksi; viedyt PDF-tiedostot ovat englanniksi.

Kaikki toimii Macillasi: ei tiliä, ei tiedostojen lähetystä. Lähettää nimettömiä käyttötilastoja (apin avaukset, istuntojen kesto) omalle palvelimellemme. Ei yhdistetä sinuun eikä käytetä seurantaan. Voit poistaa sen käytöstä asetuksista.

Redline vertaa tekstiä. Se ei vertaa muotoilua, kuvia, taulukoita taulukkona, kommentteja tai tiedostojen sisäisiä jäljitettyjä muutoksia, ja PDF-tiedostot ilman tekstikerrosta tarvitsevat ensin OCR:n. Se on lukuapu, ei oikeudellista neuvontaa.

**Keywords:** sopimus,muutokset,versiot,asianajaja,lakimies,tarkistus,luonnos,erot,PDF,DOCX

**What's New (1.0.4):**

• Siirry muutokseen (⌘L): kirjoita muutoksen numero, esimerkiksi se, jonka kollega mainitsee puhelussa, ja Redline valitsee sen, vaikka suodatin tai haku olisi piilottanut sen.
• Vie muutoslista CSV-tiedostona (⇧⌘E): yksi rivi per muutos, sisältäen numeron, tyypin, sijainnin ja tekstin, valmis Numbersiin tai Exceliin.
• Kopioi näkyvät muutokset (⇧⌥⌘C): suodatuksen tai haun jälkeen kopioi vain näkemäsi muutokset.
• Napsauta tiedostokorttia hiiren oikealla painikkeella, niin näet tiedoston Finderissa tai avaat sen oletussovelluksessa.
• Nyt myös tanskaksi, suomeksi, norjaksi ja tšekiksi.

### no

**Name:** Redline: Sammenlign dokumenter

**Subtitle:** PDF og Word, offline

**Promotional text:** Se nøyaktig hva som er endret mellom to utkast, fra PDF til PDF eller fra PDF til Word, og eksporter en nummerert redline-PDF. Konfidensielle utkast blir på Macen din.

**Description:**

Redline sammenligner to versjoner av et dokument og viser hver endring.

• Sammenlign PDF, Word (.docx, .doc), RTF, ren tekst eller Markdown i alle kombinasjoner
• Innsettinger, slettinger, erstatninger og flyttede avsnitt, hver med nummer
• Linjebryting, myke bindestreker, ligaturer og anførselstegn gir ikke falske endringer
• Slipp begge utkastene samtidig: den eldste filen blir originalen
• Hopp mellom endringer med ⌘] og ⌘[, med «Endring 3 av 12» i statuslinjen
• Vis bare innsettinger, slettinger, erstatninger eller flyttinger (⌘1–⌘5), med de samme endringsnumrene
• Søk i endringer (⌘F): skriv et ord som «ansvar» for bare å vise endringene som inneholder det
• Kopier én endring (⌥⌘C) eller hele den nummererte endringslisten (⇧⌘C) som ren tekst til e-post eller chat
• Gå til endring (⌘L): skriv nummeret noen nevner i en samtale, og Redline hopper rett dit
• Eksporter endringslisten som CSV (⇧⌘E) til en forhandlingslogg i Numbers eller Excel
• Hvert filkort viser filens størrelse og endringsdato, og Redline varsler hvis originalen ser nyere ut enn den reviderte versjonen
• Eksporter en redline-PDF med forside (filnavn, SHA-256-fingeravtrykk, dato og antall), den markerte teksten og en nummerert liste over endringer. Før eksport sjekker Redline at begge filene fortsatt er de som ble sammenlignet

Tilgjengelig på engelsk, tysk, spansk, fransk, italiensk, nederlandsk, svensk, dansk, norsk, finsk, polsk, tsjekkisk, tyrkisk, indonesisk, vietnamesisk, japansk, koreansk, brasiliansk portugisisk, forenklet og tradisjonell kinesisk; eksporterte PDF-er er på engelsk.

Alt kjører på Macen din: ingen konto, ingen opplasting. Sender anonym bruksstatistikk (åpninger av appen, øktlengde) til vår egen server. Ikke knyttet til deg og ikke brukt til sporing. Kan slås av i Innstillinger.

Redline sammenligner tekst. Det sammenligner ikke formatering, bilder, tabeller som tabeller, kommentarer eller sporede endringer i filene, og PDF-er uten tekstlag må gjennom OCR først. Det er et lesehjelpemiddel, ikke juridisk rådgivning.

**Keywords:** kontrakt,endringer,versjoner,advokat,juridisk,revisjon,utkast,forskjeller,PDF,DOCX

**What's New (1.0.4):**

• Gå til endring (⌘L): Skriv et endringsnummer, for eksempel det en kollega nevner i en samtale, og Redline velger den, selv om et filter eller et søk skjulte den.
• Eksporter endringslisten som CSV (⇧⌘E): én rad per endring med nummer, type, plassering og tekst, klar for Numbers eller Excel.
• Kopier viste endringer (⇧⌥⌘C): Etter filtrering eller søk kopierer du bare endringene du ser.
• Høyreklikk et filkort for å vise filen i Finder eller åpne den i standardappen.
• Nå også tilgjengelig på dansk, finsk, norsk og tsjekkisk.

### cs

**Name:** Redline: Porovnat dokumenty

**Subtitle:** PDF a Word, offline

**Promotional text:** Zobrazte přesně, co se změnilo mezi dvěma koncepty, z PDF do PDF nebo z PDF do Wordu, a exportujte očíslovaný redline PDF. Důvěrné koncepty zůstanou na vašem Macu.

**Description:**

Redline porovná dvě verze dokumentu a zobrazí každou změnu.

• Porovnávejte PDF, Word (.docx, .doc), RTF, prostý text nebo Markdown v libovolné kombinaci
• Vložení, smazání, nahrazení a přesunuté odstavce, každé očíslované
• Zalamování řádků, měkké spojovníky, ligatury a styly uvozovek nevytvoří falešné změny
• Přetáhněte oba koncepty najednou: starší soubor se stane originálem
• Přeskakujte mezi změnami pomocí ⌘] a ⌘[, s "Změna 3 z 12" ve stavovém řádku
• Zobrazte jen vložení, smazání, nahrazení nebo přesuny (⌘1–⌘5), se stejnými čísly změn
• Hledejte ve změnách (⌘F): zadejte slovo, například "odpovědnost", a zobrazí se jen změny, které ho obsahují
• Zkopírujte jednu změnu (⌥⌘C) nebo celý očíslovaný seznam změn (⇧⌘C) jako prostý text do e-mailu nebo chatu
• Přejděte na změnu (⌘L): zadejte číslo, které někdo zmíní při hovoru, a Redline vás tam přesune
• Exportujte seznam změn jako CSV (⇧⌘E) pro záznam z jednání v Numbers nebo Excelu
• Každá karta souboru zobrazuje velikost a datum změny a Redline upozorní, pokud se originál zdá novější než revidovaná verze
• Exportujte redline PDF s titulní stránkou (názvy souborů, otisky SHA-256, datum a počty), označeným textem a očíslovaným seznamem změn. Před exportem Redline ověří, že jsou oba soubory stále ty, které porovnal

Dostupné v angličtině, němčině, španělštině, francouzštině, italštině, nizozemštině, švédštině, dánštině, norštině, finštině, polštině, češtině, turečtině, indonéštině, vietnamštině, japonštině, korejštině, brazilské portugalštině a zjednodušené i tradiční čínštině; exportovaná PDF jsou v angličtině.

Vše běží na vašem Macu: bez účtu a bez nahrávání. Odesílá anonymní statistiky používání (spuštění aplikace, délka relace) na náš vlastní server. Nepropojeno s vámi, nepoužívá se ke sledování. Lze vypnout v Nastavení.

Redline porovnává text. Neporovnává formátování, obrázky, tabulky jako tabulky, komentáře ani sledované změny uvnitř souborů a PDF bez textové vrstvy nejdříve potřebují OCR. Je to pomůcka pro čtení, nikoli právní poradenství.

**Keywords:** smlouva,změny,verze,advokát,právní,revize,koncept,rozdíly,PDF,DOCX

**What's New (1.0.4):**

• Přejít na změnu (⌘L): zadejte číslo změny, například to, které kolega zmíní při hovoru, a Redline ji vybere, i když ji skrýval filtr nebo hledání.
• Exportovat seznam změn jako CSV (⇧⌘E): jeden řádek na změnu s číslem, typem, umístěním a textem, připravený pro Numbers nebo Excel.
• Kopírovat zobrazené změny (⇧⌥⌘C): po filtrování nebo hledání zkopírujte jen změny, které vidíte.
• Kliknutím pravým tlačítkem na kartu souboru zobrazíte soubor ve Finderu nebo jej otevřete ve výchozí aplikaci.
• Nyní také v dánštině, finštině, norštině a češtině.
