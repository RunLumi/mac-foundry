# Redline: App Store Connect listing (draft)

| Field | Value |
|---|---|
| Name (≤30) | Redline: Compare Documents |
| Subtitle (≤30) | PDF and Word redlines, offline |
| Bundle ID | com.runlumi.redline |
| Primary / secondary category | Productivity / Business |
| Price | $49.99 one-time (founder approved 2026-12-08; was the hypothesis in PRODUCT.md / the validation brief) |
| Age rating | 4+ |
| App Privacy | Data Not Collected |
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
• Each slip shows the file's size and modification date, and Redline warns if the Original looks newer than the Revised
• Export a redline PDF with a cover page (file names, SHA-256 fingerprints, date and counts), the marked-up text and a numbered list of changes. Before exporting, Redline checks that both files are still the ones it compared

Available in English, German, Spanish, French, Italian, Dutch, Swedish, Polish, Turkish, Indonesian, Vietnamese, Japanese, Korean, Brazilian Portuguese, and Simplified and Traditional Chinese; exported PDFs are in English.

Everything runs on your Mac: no account, no upload, no network access.

Redline compares text. It does not compare formatting, images, tables as tables, comments or tracked changes inside the files, and PDFs without a text layer need OCR first. It is a reading aid, not legal advice.

## Keywords (≤100)
compare,diff,redline,contract,pdf,word,docx,changes,lawyer,legal,blackline,versions,review

## What's New (1.0.3)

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
No sign-in, no network. Create two short text files (for example "The fee is 10. Payment within thirty days." and "The fee is 12. Payment within forty-five days."), drag both onto the window at once (or File › Choose Both Versions…), then Compare (⌘R). Step with ⌘] / ⌘[, choose Compare › Copy Change List, then Export Redline PDF… (⌘E). Press ⌘3 to show only deletions, then ⌘1 to show all. Press ⌘F and type "forty" to list only matching changes; Escape clears it. Select a margin note and press ⌥⌘C to copy that one change.

## Screenshots
`screenshots/1.png` (1440×900): the real window with synthetic data, made with the Debug snapshot hook and `scripts/compose_screenshot.swift`.

## Localized listings (draft, not native-reviewed)

Pushed to App Store Connect with 1.0.2 (4) on 2026-12-16. Translations are machine-drafted and not yet checked by a native speaker. Limits: name and subtitle 30 characters, promotional text 170 characters, keywords 100 UTF-8 bytes. "PDF", "RTF", "SHA-256", "⌘" and file extensions stay untranslated, and every language keeps the not-legal-advice disclaimer.
1.0.3 adds zh-Hant, nl-NL, pl, tr, sv and id (machine-drafted, not native-reviewed).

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
• Jede Dateikarte zeigt Dateigröße und Änderungsdatum, und Redline warnt, wenn das Original neuer aussieht als die überarbeitete Fassung
• Exportieren Sie eine Redline-PDF mit Deckblatt (Dateinamen, SHA-256-Fingerabdrücke, Datum und Anzahl), dem markierten Text und einer nummerierten Liste der Änderungen. Vor dem Export prüft Redline, ob beide Dateien noch die sind, die verglichen wurden

Verfügbar auf Englisch, Deutsch, Spanisch, Französisch, Italienisch, Niederländisch, Schwedisch, Polnisch, Türkisch, Indonesisch, Vietnamesisch, Japanisch, Koreanisch, brasilianischem Portugiesisch, vereinfachtem und traditionellem Chinesisch; exportierte PDFs sind auf Englisch.

Alles läuft auf Ihrem Mac: kein Konto, kein Upload, kein Netzwerkzugriff.

Redline vergleicht Text. Formatierung, Bilder, Tabellen als Tabellen, Kommentare und Änderungsverfolgung innerhalb der Dateien werden nicht verglichen, und PDFs ohne Textebene benötigen zuerst OCR. Es ist eine Lesehilfe, keine Rechtsberatung.

**Keywords:** Vertrag,Änderungen,Synopse,Versionen,Anwalt,Revision,Diff,Entwurf,PDF,DOCX

**What's New (1.0.3):**

• In Änderungen suchen (⌘F): Geben Sie ein Wort wie „Freistellung“ ein, um nur die Änderungen aufzulisten, die es enthalten. ⌘] und ⌘[ springen durch die Treffer; die Änderungsnummern bleiben gleich.
• Eine Änderung kopieren: Vergleichen › Ausgewählte Änderung kopieren (⌥⌘C), oder „Änderung kopieren“ im Kontextmenü einer Randnotiz.
• Jede Dateikarte zeigt jetzt Dateigröße und Änderungsdatum. Wurde das Original nach der überarbeiteten Fassung geändert, weist Redline darauf hin und bietet Tauschen an.
• Wenn sich ein Entwurf nach dem Vergleich ändert, bietet die Exportwarnung jetzt „Erneut vergleichen“ an.
• Jetzt auch auf Traditionellem Chinesisch, Niederländisch, Polnisch, Türkisch, Schwedisch und Indonesisch verfügbar.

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
• Cada ficha de archivo muestra el tamaño y la fecha de modificación, y Redline avisa si el original parece más reciente que la versión revisada
• Exporte un PDF de redline con portada (nombres de archivo, huellas SHA-256, fecha y recuentos), el texto marcado y una lista numerada de cambios. Antes de exportar, Redline comprueba que ambos archivos siguen siendo los que comparó

Disponible en inglés, alemán, español, francés, italiano, neerlandés, sueco, polaco, turco, indonesio, vietnamita, japonés, coreano, portugués de Brasil, chino simplificado y chino tradicional; los PDF exportados están en inglés.

Todo se ejecuta en su Mac: sin cuenta, sin subida de archivos y sin acceso a la red.

Redline compara texto. No compara formato, imágenes, tablas como tablas, comentarios ni control de cambios dentro de los archivos, y los PDF sin capa de texto necesitan OCR antes. Es una ayuda para la lectura, no asesoramiento jurídico.

**Keywords:** contrato,cambios,versiones,abogado,legal,revisión,borrador,diferencias,PDF,DOCX

**What's New (1.0.3):**

• Buscar en los cambios (⌘F): escriba una palabra como «indemnización» para listar solo los cambios que la contienen. ⌘] y ⌘[ recorren las coincidencias; los números de cambio no cambian.
• Copiar un cambio: Comparar › Copiar cambio seleccionado (⌥⌘C), o Copiar cambio desde el menú contextual de una nota al margen.
• Cada ficha de archivo muestra ahora el tamaño y la fecha de modificación. Si el original se modificó después de la versión revisada, Redline lo indica y ofrece Intercambiar.
• Si un borrador cambia después de comparar, el aviso de exportación ahora ofrece Comparar de nuevo.
• Ahora también en chino tradicional, neerlandés, polaco, turco, sueco e indonesio.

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
• Chaque fiche de fichier affiche la taille et la date de modification du fichier, et Redline vous avertit si l'original semble plus récent que la version révisée
• Exportez un PDF redline avec une page de garde (noms de fichiers, empreintes SHA-256, date et totaux), le texte annoté et une liste numérotée des modifications. Avant l'export, Redline vérifie que les deux fichiers sont toujours ceux qu'il a comparés

Disponible en anglais, allemand, espagnol, français, italien, néerlandais, suédois, polonais, turc, indonésien, vietnamien, japonais, coréen, portugais (Brésil), chinois simplifié et chinois traditionnel ; les PDF exportés sont en anglais.

Tout fonctionne sur votre Mac : pas de compte, pas d'envoi de fichiers, pas d'accès au réseau.

Redline compare le texte. Il ne compare ni la mise en forme, ni les images, ni les tableaux en tant que tels, ni les commentaires ou les modifications suivies présents dans les fichiers ; les PDF sans couche de texte nécessitent d'abord une reconnaissance OCR. C'est une aide à la lecture, pas un conseil juridique.

**Keywords:** modifications,versions,juridique,avocat,révision,différences,brouillon,accord,PDF,DOCX

**What's New (1.0.3):**

• Rechercher dans les modifications (⌘F) : saisissez un mot comme « indemnisation » pour ne lister que les modifications qui le contiennent. ⌘] et ⌘[ parcourent les résultats ; les numéros de modification restent les mêmes.
• Copier une modification : Comparer › Copier la modification sélectionnée (⌥⌘C), ou Copier la modification depuis le menu contextuel d'une note en marge.
• Chaque fiche de fichier affiche désormais la taille et la date de modification. Si l'original a été modifié après la version révisée, Redline le signale et propose Permuter.
• Si un brouillon change après la comparaison, l'alerte d'export propose désormais Comparer à nouveau.
• Désormais aussi en chinois traditionnel, néerlandais, polonais, turc, suédois et indonésien.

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
• Ogni scheda file mostra la dimensione e la data di modifica del file, e Redline avvisa se l'Originale sembra più recente della versione revisionata
• Esporta un PDF redline con copertina (nomi dei file, impronte SHA-256, data e conteggi), il testo con le modifiche evidenziate e un elenco numerato delle modifiche. Prima dell'esportazione, Redline verifica che entrambi i file siano ancora quelli confrontati

Disponibile in inglese, tedesco, spagnolo, francese, italiano, olandese, svedese, polacco, turco, indonesiano, vietnamita, giapponese, coreano, portoghese brasiliano, cinese semplificato e cinese tradizionale; i PDF esportati sono in inglese.

Tutto funziona sul tuo Mac: nessun account, nessun caricamento, nessun accesso alla rete.

Redline confronta il testo. Non confronta formattazione, immagini, tabelle come tali, commenti o revisioni tracciate all'interno dei file, e i PDF senza livello di testo richiedono prima un OCR. È uno strumento di lettura, non una consulenza legale.

**Keywords:** contratto,modifiche,versioni,legale,avvocato,revisione,differenze,bozza,PDF,DOCX

**What's New (1.0.3):**

• Cerca nelle modifiche (⌘F): digita una parola come «indennizzo» per elencare solo le modifiche che la contengono. ⌘] e ⌘[ scorrono le corrispondenze; i numeri delle modifiche restano gli stessi.
• Copia una modifica: Confronta › Copia modifica selezionata (⌥⌘C), oppure Copia modifica dal menu contestuale di una nota a margine.
• Ogni scheda file mostra ora dimensione e data di modifica. Se l'Originale è stato modificato dopo la versione revisionata, Redline lo segnala e offre Scambia.
• Se una bozza cambia dopo il confronto, l'avviso di esportazione ora offre Confronta di nuovo.
• Ora disponibile anche in cinese tradizionale, olandese, polacco, turco, svedese e indonesiano.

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
• 各ファイルカードにファイルサイズと更新日を表示します。原本が修正版より新しい場合は、Redline が警告します
• 表紙（ファイル名、SHA-256 フィンガープリント、日付と件数）、赤入れされた本文、番号付きの変更一覧を含む赤入れ PDF を書き出せます。書き出す前に、Redline は比較した 2 つのファイルが変わっていないことを確認します

英語、ドイツ語、スペイン語、フランス語、イタリア語、オランダ語、スウェーデン語、ポーランド語、トルコ語、インドネシア語、ベトナム語、日本語、韓国語、ポルトガル語（ブラジル）、簡体字中国語、繁体字中国語に対応しています。書き出した PDF は英語です。

すべて Mac の中で処理されます。アカウント、アップロード、ネットワークアクセスはありません。

Redline はテキストを比較します。書式、画像、表としての表、コメント、ファイル内の変更履歴は比較しません。テキストレイヤーのない PDF には先に OCR が必要です。これは読解の補助であり、法的助言ではありません。

**Keywords:** 法務,弁護士,版,変更履歴,改訂,草稿,文書,法律,PDF,DOCX

**What's New (1.0.3):**

• 変更内容を検索（⌘F）：「補償」などの語を入力すると、その語を含む変更だけを一覧表示します。⌘] と ⌘[ で一致箇所を移動でき、変更番号は変わりません。
• 1 件の変更をコピー：比較 › 選択した変更をコピー（⌥⌘C）、または余白メモのショートカットメニューから「変更をコピー」。
• 各ファイルカードにファイルサイズと更新日を表示するようになりました。原本が修正版より後に更新されている場合は Redline が知らせ、入れ替えを提案します。
• 比較後に草稿が変わった場合、書き出し時の警告に「再比較」が表示されるようになりました。
• 繁体字中国語、オランダ語、ポーランド語、トルコ語、スウェーデン語、インドネシア語にも対応しました。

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
• 각 파일 카드에 파일 크기와 수정 날짜가 표시되며, 원본이 수정본보다 최신으로 보이면 Redline이 경고합니다
• 표지(파일 이름, SHA-256 지문, 날짜와 개수), 표시된 본문, 번호가 매겨진 변경 목록을 포함한 레드라인 PDF를 내보냅니다. 내보내기 전에 Redline은 두 파일이 비교했던 그대로인지 확인합니다

영어, 독일어, 스페인어, 프랑스어, 이탈리아어, 네덜란드어, 스웨덴어, 폴란드어, 터키어, 인도네시아어, 베트남어, 일본어, 한국어, 포르투갈어(브라질), 중국어 간체, 중국어 번체로 제공됩니다. 내보낸 PDF는 영어입니다.

모든 작업은 Mac에서 이루어집니다. 계정, 업로드, 네트워크 접근이 없습니다.

Redline은 텍스트를 비교합니다. 서식, 이미지, 표 구조, 댓글, 파일 내부의 변경 내용 추적은 비교하지 않으며, 텍스트 레이어가 없는 PDF는 먼저 OCR이 필요합니다. 읽기 보조 도구이며 법률 자문이 아닙니다.

**Keywords:** 법무,변호사,변경,버전,검토,차이,초안,개정,PDF,DOCX

**What's New (1.0.3):**

• 변경 내용에서 검색(⌘F): '면책'과 같은 단어를 입력하면 그 단어가 포함된 변경만 나열합니다. ⌘]와 ⌘[로 일치 항목을 이동하며, 변경 번호는 그대로 유지됩니다.
• 변경 하나 복사: 비교 › 선택한 변경 복사(⌥⌘C), 또는 여백 메모의 바로 가기 메뉴에서 변경 복사.
• 각 파일 카드에 이제 파일 크기와 수정 날짜가 표시됩니다. 원본이 수정본보다 나중에 수정되었으면 Redline이 알려 주고 교체를 제안합니다.
• 비교한 뒤 초안이 바뀌면 내보내기 경고에서 다시 비교를 제안합니다.
• 이제 중국어 번체, 네덜란드어, 폴란드어, 터키어, 스웨덴어, 인도네시아어도 지원합니다.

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
• Cada ficha de arquivo mostra o tamanho e a data de modificação do arquivo, e o Redline avisa se o Original parece mais recente que o Revisado
• Exporte um PDF de redline com capa (nomes dos arquivos, impressões SHA-256, data e totais), o texto marcado e uma lista numerada de alterações. Antes de exportar, o Redline verifica se os dois arquivos ainda são os que foram comparados

Disponível em inglês, alemão, espanhol, francês, italiano, holandês, sueco, polonês, turco, indonésio, vietnamita, japonês, coreano, português (Brasil), chinês simplificado e chinês tradicional; os PDFs exportados ficam em inglês.

Tudo roda no seu Mac: sem conta, sem envio de arquivos e sem acesso à rede.

O Redline compara texto. Ele não compara formatação, imagens, tabelas como tabelas, comentários ou controle de alterações dentro dos arquivos, e PDFs sem camada de texto precisam de OCR antes. É um apoio à leitura, não aconselhamento jurídico.

**Keywords:** contrato,versões,jurídico,advogado,alterações,revisão,minuta,diferenças,DOCX,PDF

**What's New (1.0.3):**

• Pesquise nas alterações (⌘F): digite uma palavra como "indenização" para listar apenas as alterações que a contêm. ⌘] e ⌘[ percorrem as ocorrências; os números das alterações continuam os mesmos.
• Copie uma alteração: Comparar › Copiar alteração selecionada (⌥⌘C), ou Copiar alteração pelo menu de atalho de uma nota na margem.
• Cada ficha de arquivo agora mostra o tamanho e a data de modificação. Se o Original foi modificado depois do Revisado, o Redline avisa e oferece Trocar.
• Se uma minuta mudar depois da comparação, o alerta de exportação agora oferece Comparar novamente.
• Agora também em chinês tradicional, holandês, polonês, turco, sueco e indonésio.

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
• 每个文件卡片显示文件大小和修改日期；如果原件看起来比修订版更新，Redline 会提示
• 导出带封面的修订 PDF，封面包含文件名、SHA-256 指纹、日期和数量统计，并附带标注文本和带编号的修改列表。导出前，Redline 会检查两个文件是否仍是对比时的文件

支持英语、德语、西班牙语、法语、意大利语、荷兰语、瑞典语、波兰语、土耳其语、印度尼西亚语、越南语、日语、韩语、葡萄牙语（巴西）、简体中文和繁体中文。导出的 PDF 为英文。

所有处理都在您的 Mac 上完成：无需账户，不上传，不访问网络。

Redline 只对比文本。它不对比格式、图片、表格结构、批注或文件内的修订标记；没有文本层的 PDF 需要先进行 OCR。它是阅读辅助工具，不是法律建议。

**Keywords:** 法务,律师,修订,版本,变更,差异,草稿,修改,PDF,DOCX

**What's New (1.0.3):**

• 搜索修改（⌘F）：输入“赔偿”等词语，即可只列出包含该词的修改。使用 ⌘] 和 ⌘[ 逐个查看匹配项，修改编号保持不变。
• 复制一条修改：比较 › 复制所选修改（⌥⌘C），或从批注的快捷菜单中复制修改。
• 每个文件卡片现在显示文件大小和修改日期。如果原件的修改时间晚于修订版，Redline 会提示并提供“交换”选项。
• 对比后如果草稿发生变化，导出提示现在提供“重新对比”。
• 现已支持繁体中文、荷兰语、波兰语、土耳其语、瑞典语和印度尼西亚语。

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
• Mỗi thẻ tệp hiển thị kích thước và ngày sửa đổi của tệp; Redline cảnh báo nếu Bản gốc có vẻ mới hơn Bản đã chỉnh sửa
• Xuất PDF redline với trang bìa (tên tệp, dấu vân tay SHA-256, ngày và số lượng), văn bản đã đánh dấu và danh sách thay đổi có đánh số. Trước khi xuất, Redline kiểm tra xem hai tệp vẫn là các tệp đã được so sánh

Có sẵn bằng tiếng Anh, Đức, Tây Ban Nha, Pháp, Ý, Hà Lan, Thụy Điển, Ba Lan, Thổ Nhĩ Kỳ, Indonesia, tiếng Việt, Nhật, Hàn, Bồ Đào Nha (Brazil), tiếng Trung giản thể và tiếng Trung phồn thể; các PDF đã xuất bằng tiếng Anh.

Mọi thứ chạy trên Mac của bạn: không cần tài khoản, không tải lên, không truy cập mạng.

Redline so sánh văn bản. Không so sánh định dạng, hình ảnh, bảng dưới dạng bảng, nhận xét hoặc theo dõi thay đổi bên trong tệp; PDF không có lớp văn bản cần OCR trước. Đây là công cụ hỗ trợ đọc, không phải tư vấn pháp lý.

**Keywords:** hợp đồng,pháp lý,luật sư,phiên bản,thay đổi,bản nháp,đối chiếu,PDF,DOCX

**What's New (1.0.3):**

• Tìm trong thay đổi (⌘F): nhập một từ như "bồi thường" để chỉ liệt kê các thay đổi có chứa từ đó. ⌘] và ⌘[ để chuyển qua các kết quả; số thay đổi giữ nguyên.
• Sao chép một thay đổi: So sánh › Sao chép thay đổi đang chọn (⌥⌘C), hoặc Sao chép thay đổi từ menu tắt của ghi chú lề.
• Mỗi thẻ tệp giờ hiển thị kích thước và ngày sửa đổi. Nếu Bản gốc được sửa sau Bản đã chỉnh sửa, Redline sẽ báo và đề nghị Hoán đổi.
• Nếu bản nháp thay đổi sau khi so sánh, cảnh báo xuất tệp giờ đề nghị So sánh lại.
• Giờ cũng có tiếng Trung phồn thể, Hà Lan, Ba Lan, Thổ Nhĩ Kỳ, Thụy Điển và Indonesia.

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
• 每個檔案卡片顯示檔案大小與修改日期；若原件的修改時間晚於修訂版，Redline 會提示
• 匯出帶封面的修訂 PDF，封面包含檔案名稱、SHA-256 指紋、日期與數量統計，並附帶標註文字和帶編號的修改清單。匯出前，Redline 會檢查兩個檔案是否仍是比對時的檔案

支援英文、德文、西班牙文、法文、義大利文、荷蘭文、瑞典文、波蘭文、土耳其文、印尼文、越南文、日文、韓文、葡萄牙文（巴西）、簡體中文和繁體中文。匯出的 PDF 為英文。

所有處理都在您的 Mac 上完成：無需帳戶、不上傳、不連線網路。

Redline 只比對文字。它不比對格式、圖片、表格結構、註解或檔案內的修訂追蹤；沒有文字層的 PDF 需要先進行 OCR。它是閱讀輔助工具，不是法律建議。

**Keywords:** 合約,法務,律師,修訂,版本,變更,差異,草稿,PDF,DOCX

**What's New (1.0.3):**

• 搜尋修改（⌘F）：輸入「賠償」等字詞，即可只列出包含該字詞的修改。使用 ⌘] 和 ⌘[ 逐一查看符合項目，修改編號保持不變。
• 複製單一修改：比較 › 拷貝所選修改（⌥⌘C），或從註解的快捷選單選擇「拷貝修改」。
• 每個檔案卡片現在顯示檔案大小與修改日期。若原件的修改時間晚於修訂版，Redline 會提示並提供「交換」。
• 若草稿在比對後有變動，匯出提示現在提供「重新比較」。
• 現已另支援荷蘭文、波蘭文、土耳其文、瑞典文與印尼文，以及繁體中文介面。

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
• Elke bestandskaart toont de bestandsgrootte en wijzigingsdatum, en Redline waarschuwt als het Origineel nieuwer lijkt dan de Herziene versie
• Exporteer een redline-PDF met voorblad (bestandsnamen, SHA-256-vingerafdrukken, datum en aantallen), de gemarkeerde tekst en een genummerde lijst met wijzigingen. Voor het exporteren controleert Redline of beide bestanden nog dezelfde zijn als die zijn vergeleken

Beschikbaar in het Engels, Duits, Spaans, Frans, Italiaans, Nederlands, Zweeds, Pools, Turks, Indonesisch, Vietnamees, Japans, Koreaans, Braziliaans Portugees, en vereenvoudigd en traditioneel Chinees; geëxporteerde PDF's zijn in het Engels.

Alles draait op uw Mac: geen account, geen upload, geen netwerktoegang.

Redline vergelijkt tekst. Het vergelijkt geen opmaak, afbeeldingen, tabellen als tabellen, opmerkingen of wijzigingen die in de bestanden zijn bijgehouden, en pdf's zonder tekstlaag hebben eerst OCR nodig. Het is een leeshulp, geen juridisch advies.

**Keywords:** contract,wijzigingen,versies,advocaat,juridisch,herziening,concept,verschillen,PDF,DOCX

**What's New (1.0.3):**

• Zoek in wijzigingen (⌘F): typ een woord zoals "vrijwaring" om alleen de wijzigingen met dat woord te tonen. ⌘] en ⌘[ lopen door de treffers; de wijzigingsnummers blijven gelijk.
• Kopieer één wijziging: Vergelijken › Geselecteerde wijziging kopiëren (⌥⌘C), of Wijziging kopiëren via het snelmenu van een kantnotitie.
• Elke bestandskaart toont nu de bestandsgrootte en wijzigingsdatum. Als het Origineel na de Herziene versie is gewijzigd, zegt Redline dat en biedt Wisselen aan.
• Als een concept verandert nadat u hebt vergeleken, biedt de exportwaarschuwing nu Opnieuw vergelijken aan.
• Nu ook in traditioneel Chinees, Nederlands, Pools, Turks, Zweeds en Indonesisch.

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
• Każda karta pliku pokazuje rozmiar i datę modyfikacji pliku, a Redline ostrzega, jeśli Oryginał wygląda na nowszy niż Wersja poprawiona
• Wyeksportuj PDF redline z okładką (nazwy plików, odciski SHA-256, data i liczby), oznaczonym tekstem i ponumerowaną listą zmian. Przed eksportem Redline sprawdza, czy oba pliki to nadal te, które porównano

Dostępne w językach: angielskim, niemieckim, hiszpańskim, francuskim, włoskim, niderlandzkim, szwedzkim, polskim, tureckim, indonezyjskim, wietnamskim, japońskim, koreańskim, portugalskim (brazylijskim) oraz chińskim uproszczonym i tradycyjnym; eksportowane PDF-y są po angielsku.

Wszystko działa na Twoim Macu: bez konta, bez wysyłania plików i bez dostępu do sieci.

Redline porównuje tekst. Nie porównuje formatowania, obrazów, tabel jako tabel, komentarzy ani śledzenia zmian w plikach, a PDF-y bez warstwy tekstowej wymagają najpierw OCR. To narzędzie pomocnicze do czytania, a nie porada prawna.

**Keywords:** umowa,zmiany,wersje,prawnik,prawny,redakcja,projekt,różnice,DOCX,PDF

**What's New (1.0.3):**

• Szukaj w zmianach (⌘F): wpisz słowo, np. „odszkodowanie”, aby pokazać tylko zmiany, które je zawierają. ⌘] i ⌘[ przechodzą między trafieniami; numery zmian pozostają bez zmian.
• Kopiuj jedną zmianę: Porównaj › Kopiuj wybraną zmianę (⌥⌘C) lub Kopiuj zmianę z menu skrótów notatki na marginesie.
• Każda karta pliku pokazuje teraz rozmiar i datę modyfikacji. Jeśli Oryginał został zmodyfikowany po Wersji poprawionej, Redline o tym informuje i proponuje Zamień.
• Jeśli projekt zmieni się po porównaniu, alert eksportu proponuje teraz Porównaj ponownie.
• Teraz także w chińskim tradycyjnym, niderlandzkim, tureckim, szwedzkim i indonezyjskim.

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
• Her dosya kartı dosyanın boyutunu ve değiştirilme tarihini gösterir; Orijinal, Revize edilmiş sürümden daha yeni görünüyorsa Redline uyarır
• Kapak sayfası (dosya adları, SHA-256 parmak izleri, tarih ve sayılar), işaretlenmiş metin ve numaralı değişiklik listesi içeren bir redline PDF dışa aktarın. Dışa aktarmadan önce Redline, iki dosyanın karşılaştırılanlarla aynı olduğunu denetler

Şu dillerde kullanılabilir: İngilizce, Almanca, İspanyolca, Fransızca, İtalyanca, Hollandaca, İsveççe, Lehçe, Türkçe, Endonezyaca, Vietnamca, Japonca, Korece, Brezilya Portekizcesi ile basitleştirilmiş ve geleneksel Çince; dışa aktarılan PDF'ler İngilizcedir.

Her şey Mac'inizde çalışır: hesap yok, yükleme yok, ağ erişimi yok.

Redline metni karşılaştırır. Biçimlendirmeyi, görselleri, tabloları tablo olarak, yorumları veya dosyaların içindeki izlenen değişiklikleri karşılaştırmaz; metin katmanı olmayan PDF'ler için önce OCR gerekir. Bu bir okuma yardımcısıdır, hukuki tavsiye değildir.

**Keywords:** sözleşme,değişiklik,sürüm,avukat,hukuki,revizyon,taslak,fark,PDF,DOCX

**What's New (1.0.3):**

• Değişikliklerde arayın (⌘F): yalnızca bu kelimeyi içeren değişiklikleri listelemek için "tazminat" gibi bir kelime yazın. ⌘] ve ⌘[ ile eşleşmeler arasında gezinin; değişiklik numaraları aynı kalır.
• Tek bir değişiklik kopyalayın: Karşılaştır › Seçili Değişikliği Kopyala (⌥⌘C) veya kenar notunun kısayol menüsünden Değişikliği Kopyala.
• Her dosya kartı artık boyutunu ve değiştirilme tarihini gösterir. Orijinal, Revize edilmiş sürümden sonra değiştirildiyse Redline bunu belirtir ve Yer Değiştir seçeneğini sunar.
• Karşılaştırmadan sonra bir taslak değişirse dışa aktarma uyarısı artık Yeniden Karşılaştır seçeneğini sunar.
• Artık geleneksel Çince, Hollandaca, Lehçe, Türkçe, İsveççe ve Endonezyaca da desteklenir.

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
• Varje filkort visar filens storlek och ändringsdatum, och Redline varnar om originalet verkar nyare än den reviderade versionen
• Exportera en redline-PDF med omslagssida (filnamn, SHA-256-fingeravtryck, datum och antal), den markerade texten och en numrerad lista över ändringar. Innan export kontrollerar Redline att båda filerna fortfarande är de som jämfördes

Tillgänglig på engelska, tyska, spanska, franska, italienska, nederländska, svenska, polska, turkiska, indonesiska, vietnamesiska, japanska, koreanska, brasiliansk portugisiska samt förenklad och traditionell kinesiska; exporterade PDF-filer är på engelska.

Allt körs på din Mac: inget konto, ingen uppladdning, ingen nätverksåtkomst.

Redline jämför text. Det jämför inte formatering, bilder, tabeller som tabeller, kommentarer eller spårade ändringar i filerna, och PDF-filer utan textlager behöver OCR först. Det är ett läshjälpmedel, inte juridisk rådgivning.

**Keywords:** avtal,ändringar,versioner,advokat,juridik,granskning,utkast,skillnader,PDF,DOCX

**What's New (1.0.3):**

• Sök i ändringar (⌘F): skriv ett ord som "skadeslöshet" för att bara lista ändringar som innehåller det. ⌘] och ⌘[ bläddrar bland träffarna; ändringsnumren är oförändrade.
• Kopiera en ändring: Jämför › Kopiera vald ändring (⌥⌘C), eller Kopiera ändring från en marginalanteckningens snabbmeny.
• Varje filkort visar nu filstorlek och ändringsdatum. Om originalet ändrades efter den reviderade versionen säger Redline till och erbjuder Byt.
• Om ett utkast ändras efter jämförelsen erbjuder exportvarningen nu Jämför igen.
• Nu även på traditionell kinesiska, nederländska, polska, turkiska, svenska och indonesiska.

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
• Setiap kartu file menampilkan ukuran dan tanggal modifikasi file, dan Redline memperingatkan jika Asli tampak lebih baru daripada Revisi
• Ekspor PDF redline dengan halaman sampul (nama file, sidik jari SHA-256, tanggal, dan jumlah), teks yang ditandai, dan daftar perubahan bernomor. Sebelum mengekspor, Redline memeriksa bahwa kedua file masih sama dengan yang dibandingkan

Tersedia dalam bahasa Inggris, Jerman, Spanyol, Prancis, Italia, Belanda, Swedia, Polandia, Turki, Indonesia, Vietnam, Jepang, Korea, Portugis Brasil, serta Mandarin sederhana dan tradisional; PDF yang diekspor berbahasa Inggris.

Semuanya berjalan di Mac Anda: tanpa akun, tanpa unggah, tanpa akses jaringan.

Redline membandingkan teks. Redline tidak membandingkan format, gambar, tabel sebagai tabel, komentar, atau perubahan terlacak di dalam file, dan PDF tanpa lapisan teks memerlukan OCR terlebih dahulu. Ini adalah alat bantu membaca, bukan nasihat hukum.

**Keywords:** kontrak,perubahan,versi,pengacara,hukum,revisi,draf,perbedaan,PDF,DOCX

**What's New (1.0.3):**

• Cari dalam perubahan (⌘F): ketik kata seperti "ganti rugi" untuk hanya menampilkan perubahan yang memuatnya. ⌘] dan ⌘[ melangkah melalui hasil; nomor perubahan tetap sama.
• Salin satu perubahan: Bandingkan › Salin Perubahan yang Dipilih (⌥⌘C), atau Salin Perubahan dari menu pintas catatan margin.
• Setiap kartu file kini menampilkan ukuran dan tanggal modifikasi. Jika Asli diubah setelah Revisi, Redline memberi tahu dan menawarkan Tukar.
• Jika draf berubah setelah Anda membandingkannya, peringatan ekspor kini menawarkan Bandingkan Lagi.
• Kini juga tersedia dalam Mandarin tradisional, Belanda, Polandia, Turki, Swedia, dan Indonesia.
