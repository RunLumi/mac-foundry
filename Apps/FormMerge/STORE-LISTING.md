# Form Merge — localized Mac App Store listing drafts

**Status:** drafts for the next version after 1.0. English rewritten 2027-01-01; the translations were last updated 2026-12-17 by the mac-improve run, are machine-drafted and not reviewed by native speakers. Form Merge 1.0 (build 2) is live in the Mac App Store; nothing here has been pushed to App Store Connect. Its listing text is not the same as [APP-STORE.md](APP-STORE.md): the live page says "no network access", which is right for 1.0 and must go when a version with usage statistics ships.
**Translations:** machine-drafted by the mac-improve run (first drafted 2026-12-14, updated 2026-12-17) and **not reviewed by native speakers**. Review them before pushing.
**Rules kept:**
- Names and subtitles are ≤ 30 characters.
- Keywords are ≤ 100 bytes in UTF-8 (CJK characters count 3 bytes), with no competitor or trademark names.
- No compliance, accuracy or legal claims. Each locale keeps the limitations paragraph (no XFA, no scripts, no signatures).
- The shared engine's check messages are still English in every language. The app's own interface is translated.
- The listings now cover 16 locales: en-US plus 15 translations (the six new ones were added 2026-12-17).

## en-US (next version)

Rewritten on 2027-01-01. Not pushed to App Store Connect. It uses no spelling that is wrong in the UK, Australia or Canada, so it can serve those stores too.

- **Name** (unchanged, 26/30): Form Merge: PDF Mail Merge
- **Subtitle** (29/30): Batch fill PDF forms from CSV
- **Promotional text** (150/170): One fillable PDF and one spreadsheet in, one finished PDF per row out. Every row is checked before a file is written, and your files stay on your Mac.
- **Keywords** (100/100 bytes): spreadsheet,certificate,autofill,filler,fillable,bulk,generate,template,acroform,documents,rows,data
- **Description** (1606/4000):

  You have a fillable PDF and a list of people. Form Merge fills the form once for every row of the list, so you don't retype each name by hand.

  HOW IT WORKS
  • Open the fillable PDF and a CSV file, or drop them on the window
  • Columns are matched to form fields by name, and you can change any match
  • Look at the exact result for any row before you export
  • Get one PDF per row, or all rows in one combined PDF

  MISTAKES SHOW UP BEFORE THE FILES DO
  • Every row is checked first: checkbox and choice values the form doesn't accept, and text too long for its field. Blank cells are left blank, not reported
  • Jump straight to the next row with a problem, or leave those rows out
  • Search the rows, or show only the ones with problems
  • If the form or the spreadsheet changed after you opened it, Form Merge stops and asks you to reload

  FILES YOU CAN FIND AGAIN
  • Name each PDF from your columns, e.g. "{Last name} enrolment"
  • Existing files are never overwritten
  • Keep the fields editable, or flatten them
  • Save a CSV log of what was written

  WHAT IT DOES NOT DO
  Form Merge works with standard AcroForm PDFs, with up to 200 pages and 5,000 rows at a time. It does not support XFA (dynamic) forms, run form scripts, recalculate calculated fields, apply signatures or send email. Forms with radio buttons, and some checkboxes, can only be exported flattened. Export Numbers or Excel sheets as CSV first.

  PRIVATE
  No account, and your files are never uploaded. Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings.

- **What's New:**
  - Drop a fillable PDF or a CSV on the window to open it.
  - Jump between rows with problems: ⌥⌘] and ⌥⌘[.
  - Show the Mapping, Rows, Check and Results trays with ⌘1–⌘4. Show or hide the trays with ⌥⌘I.
  - Before merging, Form Merge checks that the template and the spreadsheet haven't changed since you opened them. File ▸ Reload Inputs (⌘R) reads them again.
  - The row label is easier to read in Dark Mode, and VoiceOver reads it out.
  - The app is now available in German, Spanish, French, Italian, Japanese, Korean, Portuguese (Brazil), Vietnamese and Simplified Chinese.
  - Search the Rows tray by any value or row number, and filter it to All, Problems or Excluded rows.
  - The Rows tray follows the proof as you step through rows, and marks the current row with a symbol, not just color.
  - Merge ▸ Copy Row Values (⇧⌘C) copies the row on the proof, with its problems, as plain text.
  - Insert Column: pick a column (or the row number) to add to the file name pattern.
  - The interface now also comes in Traditional Chinese, Dutch, Polish, Turkish, Swedish and Indonesian.

### Search review, English (2027-01-01)

| Point | Finding |
|---|---|
| Primary search | "pdf mail merge", for people who have an official PDF form and a list |
| Why the keywords change | The field recorded in [APP-STORE.md](APP-STORE.md) repeats "mail merge", "pdf", "form", "fill" and "csv", which the name and subtitle already hold. The new field has no such repeats |
| Why the subtitle changes | "Batch" moves up from the keywords and says that many forms are filled at once |
| Positions, "pdf mail merge" | US 60, UK 34, Australia 34, Canada 40. They move between readings: the same hour also gave US 56 and UK 16 |
| Positions, "mail merge" | US 17, UK 12, Australia 8, Canada 11 |
| Positions, "fill pdf forms" | Not among the first results in any of the four (69 to 77 apps returned) |
| Method | Apple's public search, Mac apps, first 100 asked for. This is not the ranking inside the App Store app |
| Volumes | Unknown |
| Alternatives seen | Mail Merge Pro was third or fifth for "mail merge" in the US and UK at the same price as Form Merge. Its features were not compared |
| Offline | Not claimed: the signed build has not been tested disconnected |
| Not known | Whether the new text brings more buyers |

Read the same searches again two weeks after the version with this text is live.

**Wrong claim found in the live text.** The live page, [APP-STORE.md](APP-STORE.md) and the translations below say that missing values are checked. The code does not do that: a blank cell is accepted and leaves the field blank (`ValueResolver` in `Sources/FoundryMerge/FieldMapping.swift`); only a missing column is an error. The English text above no longer says it. Correct the live text and the translations with the next version, or add a check for blank cells.

The translations below still have the old keywords and short descriptions.

## de-DE
- **Name:** Form Merge: PDF-Serienbrief
- **Subtitle:** PDF-Formulare aus CSV füllen
- **Promotional text:** Füllen Sie ein ausfüllbares PDF aus einer Tabelle: ein fertiges PDF pro Zeile, geprüft, bevor eine Datei geschrieben wird. Alles auf Ihrem Mac.
- **Keywords:** serienbrief,pdf formular,ausfüllen,csv,tabelle,stapel,urkunde,acroform,massen,serien
- **Description:**
  Form Merge füllt ein vorhandenes ausfüllbares PDF-Formular mit den Zeilen einer CSV-Datei.

  • Spalten werden über den Namen den Formularfeldern zugeordnet; jede Zuordnung lässt sich ändern
  • Jede Zeile wird zuerst geprüft: fehlende Werte, nicht zulässige Kontrollkästchen- und Auswahlwerte, zu langer Text
  • Vorschau des genauen Ergebnisses jeder Zeile vor dem Export
  • Ein PDF pro Zeile, bearbeitbar oder reduziert, oder ein kombiniertes PDF
  • Dateinamen aus Ihren Spalten; vorhandene Dateien werden nie überschrieben
  • Fortschritt, jederzeit abbrechen, und ein CSV-Protokoll

  Kein Konto, kein Upload. Sendet anonyme Nutzungsstatistiken (App-Starts, Sitzungsdauer) an unseren eigenen Server. Nicht mit Ihnen verknüpft, nicht zum Tracking verwendet. In den Einstellungen abschaltbar.

  Form Merge unterstützt Standard-AcroForm-PDFs. XFA-Formulare (dynamisch), Formularskripte, berechnete Felder, Signaturen und E-Mail-Versand werden nicht unterstützt. Exportieren Sie Numbers- oder Excel-Tabellen zuerst als CSV.
- **What's New:** PDF oder CSV auf das Fenster ziehen. Mit ⌥⌘] und ⌥⌘[ zu Zeilen mit Problemen springen. Bereiche mit ⌘1–⌘4 öffnen. Vor dem Zusammenführen prüft Form Merge, ob sich Vorlage oder Tabelle geändert haben; Ablage ▸ Eingaben neu laden (⌘R). Besser lesbare Zeilenmarke im dunklen Modus, mit VoiceOver. Jetzt auf Deutsch. Zeilen-Tray nach Wert oder Zeilennummer durchsuchen und nach Alle, Probleme oder Ausgeschlossene filtern. Der Tray folgt der Vorschau beim Blättern und markiert die aktuelle Zeile mit einem Symbol, nicht nur mit Farbe. Zusammenführen ▸ Zeilenwerte kopieren (⇧⌘C) kopiert die Zeile mit ihren Problemen als Klartext. Spalte einfügen: Spalte oder Zeilennummer ins Dateinamenmuster. Jetzt auch auf Traditionell-Chinesisch, Niederländisch, Polnisch, Türkisch, Schwedisch und Indonesisch.

## fr-FR
- **Name:** Form Merge : publipostage PDF
- **Subtitle:** Remplir des PDF depuis un CSV
- **Promotional text:** Remplissez un PDF à champs depuis un tableur : un PDF terminé par ligne, vérifié avant l’écriture du moindre fichier. Tout se passe sur votre Mac.
- **Keywords:** publipostage,formulaire pdf,remplir,csv,tableur,lot,certificat,acroform,masse,fusion
- **Description:**
  Form Merge remplit un formulaire PDF à champs existant avec les lignes d’un fichier CSV.

  • Les colonnes sont associées aux champs par leur nom, et chaque association peut être modifiée
  • Chaque ligne est d’abord vérifiée : valeurs manquantes, cases à cocher et choix non acceptés, texte trop long
  • Aperçu du résultat exact de chaque ligne avant l’export
  • Un PDF par ligne, modifiable ou aplati, ou un seul PDF combiné
  • Noms de fichiers tirés de vos colonnes ; un fichier existant n’est jamais remplacé
  • Progression, annulation à tout moment et journal CSV

  Aucun compte, aucun envoi. Envoie des statistiques d’utilisation anonymes (ouvertures de l’app, durée des sessions) à notre propre serveur. Non associées à vous, non utilisées pour le suivi. Désactivable dans les Réglages.

  Form Merge fonctionne avec les PDF AcroForm standard. Il ne prend pas en charge les formulaires XFA (dynamiques), n’exécute pas les scripts, ne recalcule pas les champs calculés, n’applique pas de signature et n’envoie pas d’e-mail. Exportez d’abord vos feuilles Numbers ou Excel en CSV.
- **What's New:** Glissez un PDF ou un CSV sur la fenêtre. Passez d’une ligne à problème à l’autre avec ⌥⌘] et ⌥⌘[. Ouvrez les panneaux avec ⌘1–⌘4. Avant de fusionner, Form Merge vérifie que le modèle et le tableur n’ont pas changé ; Fichier ▸ Recharger les entrées (⌘R). Étiquette de ligne plus lisible en mode sombre, lue par VoiceOver. Désormais en français. Filtrez le tiroir des lignes par valeur ou numéro de ligne, en affichant toutes les lignes, celles à problème ou les lignes exclues. Le tiroir suit l’aperçu quand vous parcourez les lignes et marque la ligne active d’un symbole, pas seulement d’une couleur. Fusionner ▸ Copier les valeurs de la ligne (⇧⌘C) copie la ligne et ses problèmes en texte brut. Insérer une colonne ajoute une colonne ou le numéro de ligne au modèle de nom de fichier. Désormais aussi en chinois traditionnel, néerlandais, polonais, turc, suédois et indonésien.

## es-ES
- **Name:** Form Merge: PDF en serie
- **Subtitle:** Rellena formularios PDF de CSV
- **Promotional text:** Rellena un PDF con campos desde una hoja de cálculo: un PDF terminado por fila, revisado antes de escribir ningún archivo. Todo en tu Mac.
- **Keywords:** combinar correspondencia,formulario pdf,rellenar,csv,hoja de cálculo,lote,certificado,acroform
- **Description:**
  Form Merge rellena un formulario PDF con campos existente con las filas de un archivo CSV.

  • Las columnas se asignan a los campos por su nombre, y puedes cambiar cualquier asignación
  • Cada fila se revisa primero: valores que faltan, casillas y opciones que el formulario no acepta y texto demasiado largo
  • Vista previa del resultado exacto de cada fila antes de exportar
  • Un PDF por fila, editable o acoplado, o un único PDF combinado
  • Nombres de archivo a partir de tus columnas; nunca se sobrescribe un archivo existente
  • Progreso, cancelación en cualquier momento y un registro CSV

  Sin cuenta, sin subidas. Envía estadísticas de uso anónimas (aperturas de la app, duración de la sesión) a nuestro propio servidor. No vinculadas a ti ni usadas para rastrearte. Puedes desactivarlo en Ajustes.

  Form Merge funciona con PDF AcroForm estándar. No admite formularios XFA (dinámicos), no ejecuta scripts, no recalcula campos calculados, no aplica firmas ni envía correo. Exporta primero tus hojas de Numbers o Excel como CSV.
- **What's New:** Arrastra un PDF o un CSV a la ventana. Salta entre filas con problemas con ⌥⌘] y ⌥⌘[. Abre los paneles con ⌘1–⌘4. Antes de combinar, Form Merge comprueba que la plantilla y la hoja no hayan cambiado; Archivo ▸ Volver a cargar entradas (⌘R). Etiqueta de fila más legible en modo oscuro y leída por VoiceOver. Ahora en español. Busca y filtra la bandeja de filas por cualquier valor o número de fila, y muestra todas, las que tienen problemas o las excluidas. La bandeja sigue la vista previa al avanzar por las filas y marca la fila actual con un símbolo, no solo con color. Combinar ▸ Copiar valores de la fila (⇧⌘C) copia la fila con sus problemas como texto sin formato. Insertar columna añade una columna o el número de fila al patrón del nombre de archivo. Ahora también en chino tradicional, neerlandés, polaco, turco, sueco e indonesio.

## it
- **Name:** Form Merge: stampa unione PDF
- **Subtitle:** Compila moduli PDF da un CSV
- **Promotional text:** Compila un PDF con campi da un foglio di calcolo: un PDF finito per riga, controllato prima di scrivere qualsiasi file. Tutto sul tuo Mac.
- **Keywords:** stampa unione,modulo pdf,compilare,csv,foglio di calcolo,batch,certificato,acroform,massa
- **Description:**
  Form Merge compila un modulo PDF con campi esistente con le righe di un file CSV.

  • Le colonne vengono associate ai campi per nome, e puoi cambiare ogni associazione
  • Ogni riga viene controllata prima: valori mancanti, caselle e scelte non accettate dal modulo, testo troppo lungo
  • Anteprima del risultato esatto di ogni riga prima dell’esportazione
  • Un PDF per riga, modificabile o appiattito, oppure un unico PDF combinato
  • Nomi dei file dalle tue colonne; un file esistente non viene mai sovrascritto
  • Avanzamento, annullamento in qualsiasi momento e registro CSV

  Nessun account, nessun caricamento. Invia statistiche di utilizzo anonime (aperture dell’app, durata delle sessioni) al nostro server. Non collegate a te, non usate per il tracciamento. Puoi disattivarle nelle Impostazioni.

  Form Merge funziona con i PDF AcroForm standard. Non supporta i moduli XFA (dinamici), non esegue script, non ricalcola i campi calcolati, non applica firme e non invia e-mail. Esporta prima i fogli di Numbers o Excel in CSV.
- **What's New:** Trascina un PDF o un CSV sulla finestra. Passa tra le righe con problemi con ⌥⌘] e ⌥⌘[. Apri i pannelli con ⌘1–⌘4. Prima di unire, Form Merge controlla che modello e foglio non siano cambiati; File ▸ Ricarica input (⌘R). Etichetta di riga più leggibile in modalità scura e letta da VoiceOver. Ora in italiano. Cerca e filtra il pannello Righe per qualsiasi valore o numero di riga, mostrando tutte le righe, quelle con problemi o quelle escluse. Il pannello segue l’anteprima mentre scorri le righe e contrassegna la riga corrente con un simbolo, non solo con il colore. Unisci ▸ Copia valori riga (⇧⌘C) copia la riga con i suoi problemi come testo semplice. Inserisci colonna aggiunge una colonna o il numero di riga al modello del nome file. Ora anche in cinese tradizionale, olandese, polacco, turco, svedese e indonesiano.

## ja
- **Name:** Form Merge: PDF差し込み印刷
- **Subtitle:** CSVからPDFフォームに一括入力
- **Promotional text:** 入力可能なPDFにスプレッドシートから入力。1行ごとに1つのPDFを作成し、書き出す前にすべての行をチェックします。処理はすべてMac上で行われます。
- **Keywords:** 差し込み印刷,PDFフォーム,一括入力,CSV,表計算,証明書,申請書,AcroForm
- **Description:**
  Form Merge は、既存の入力可能なPDFフォームにCSVファイルの各行を入力します。

  • 列は名前でフィールドに自動で対応付けられ、どの対応も変更できます
  • 書き出す前に各行をチェック：値の欠落、フォームが受け付けないチェックボックスや選択肢の値、長すぎるテキスト
  • 書き出す前に、どの行も実際の結果をプレビュー
  • 1行ごとに1つのPDF（編集可能またはフラット化）、または1つの結合PDF
  • 列からファイル名を作成。既存のファイルは上書きしません
  • 進行状況の表示、いつでもキャンセル、CSVログ

  アカウント不要、アップロードなし。匿名の使用状況統計（アプリの起動、セッションの長さ）を当社のサーバへ送信します。あなた個人とは結び付けられず、トラッキングには使用されません。設定でオフにできます。

  Form Merge は標準的な AcroForm PDF に対応しています。XFA（ダイナミック）フォーム、フォームのスクリプト、計算フィールドの再計算、署名、メール送信には対応していません。Numbers や Excel の表は先に CSV で書き出してください。
- **What's New:** PDFやCSVをウインドウにドロップして開けるようになりました。⌥⌘] と ⌥⌘[ で問題のある行に移動できます。⌘1〜⌘4 でトレイを表示。結合の前に、テンプレートと表が開いた後に変更されていないかを確認します（ファイル ▸ 入力を再読み込み ⌘R）。ダークモードで行ラベルが読みやすくなり、VoiceOver で読み上げられます。日本語に対応しました。行トレイは値や行番号で検索でき、すべて・問題あり・除外済みの行で絞り込めます。行トレイは行を移動するとプレビューに追従し、現在の行を色だけでなく記号でも示します。結合 ▸ 行の値をコピー（⇧⌘C）は、問題を含む行をプレーンテキストでコピーします。列を挿入で、列または行番号をファイル名のパターンに追加できます。繁体字中国語、オランダ語、ポーランド語、トルコ語、スウェーデン語、インドネシア語にも対応しました。

## ko
- **Name:** Form Merge: PDF 편지 병합
- **Subtitle:** CSV로 PDF 양식 일괄 작성
- **Promotional text:** 스프레드시트로 작성 가능한 PDF를 채웁니다. 행마다 완성된 PDF 하나를 만들고, 파일을 쓰기 전에 모든 행을 확인합니다. 모든 작업은 Mac에서 이루어집니다.
- **Keywords:** 편지 병합,PDF 양식,일괄 작성,CSV,스프레드시트,증명서,AcroForm
- **Description:**
  Form Merge는 기존의 작성 가능한 PDF 양식을 CSV 파일의 각 행으로 채웁니다.

  • 열은 이름으로 양식 필드에 연결되며, 모든 연결을 바꿀 수 있습니다
  • 먼저 모든 행을 확인합니다: 빠진 값, 양식이 받지 않는 체크박스·선택 값, 너무 긴 텍스트
  • 내보내기 전에 각 행의 정확한 결과를 미리 보기
  • 행마다 PDF 하나(편집 가능 또는 평면화), 또는 하나로 합친 PDF
  • 열 값으로 파일 이름 만들기; 기존 파일은 절대 덮어쓰지 않습니다
  • 진행 상황, 언제든 취소, CSV 기록

  계정이나 업로드가 없습니다. 익명 사용 통계(앱 실행, 세션 길이)를 자체 서버로 보냅니다. 사용자와 연결되지 않으며 추적에 사용되지 않습니다. 설정에서 끌 수 있습니다.

  Form Merge는 표준 AcroForm PDF에서 작동합니다. XFA(동적) 양식, 양식 스크립트, 계산 필드 재계산, 서명 적용, 이메일 발송은 지원하지 않습니다. Numbers나 Excel 시트는 먼저 CSV로 내보내세요.
- **What's New:** PDF나 CSV를 윈도우에 끌어다 놓아 열 수 있습니다. ⌥⌘] 및 ⌥⌘[로 문제가 있는 행으로 이동합니다. ⌘1–⌘4로 트레이를 엽니다. 병합하기 전에 템플릿과 스프레드시트가 바뀌지 않았는지 확인합니다(파일 ▸ 입력 다시 읽기 ⌘R). 다크 모드에서 행 라벨이 더 잘 보이고 VoiceOver가 읽어 줍니다. 이제 한국어를 지원합니다. 행 트레이에서 값이나 행 번호로 검색하고, 전체·문제 있는 행·제외된 행으로 필터링할 수 있습니다. 행 트레이는 행을 넘기면 미리 보기를 따라가며, 현재 행을 색뿐 아니라 기호로도 표시합니다. 병합 ▸ 행 값 복사(⇧⌘C)는 문제와 함께 행을 일반 텍스트로 복사합니다. 열 삽입으로 열 또는 행 번호를 파일 이름 패턴에 추가합니다. 번체 중국어, 네덜란드어, 폴란드어, 터키어, 스웨덴어, 인도네시아어도 지원합니다.

## pt-BR
- **Name:** Form Merge: mala direta PDF
- **Subtitle:** Preencha PDFs a partir de CSV
- **Promotional text:** Preencha um PDF com campos a partir de uma planilha: um PDF pronto por linha, verificado antes de qualquer arquivo ser gravado. Tudo no seu Mac.
- **Keywords:** mala direta,formulário pdf,preencher,csv,planilha,lote,certificado,acroform,em massa
- **Description:**
  O Form Merge preenche um formulário PDF com campos existente com as linhas de um arquivo CSV.

  • As colunas são associadas aos campos pelo nome, e você pode alterar qualquer associação
  • Cada linha é verificada antes: valores ausentes, caixas de seleção e opções que o formulário não aceita e texto longo demais
  • Pré-visualização do resultado exato de cada linha antes de exportar
  • Um PDF por linha, editável ou achatado, ou um único PDF combinado
  • Nomes de arquivo a partir das suas colunas; um arquivo existente nunca é substituído
  • Progresso, cancelamento a qualquer momento e um registro em CSV

  Sem conta, sem envio de arquivos. Envia estatísticas de uso anônimas (aberturas do app, duração das sessões) para o nosso próprio servidor. Não vinculadas a você, não usadas para rastreamento. Desative em Ajustes.

  O Form Merge funciona com PDFs AcroForm padrão. Não oferece suporte a formulários XFA (dinâmicos), não executa scripts, não recalcula campos calculados, não aplica assinaturas e não envia e-mails. Exporte antes suas planilhas do Numbers ou do Excel como CSV.
- **What's New:** Arraste um PDF ou um CSV para a janela. Vá para as linhas com problemas com ⌥⌘] e ⌥⌘[. Abra os painéis com ⌘1–⌘4. Antes de mesclar, o Form Merge verifica se o modelo e a planilha mudaram; Arquivo ▸ Recarregar entradas (⌘R). Rótulo da linha mais legível no modo escuro e lido pelo VoiceOver. Agora em português. Pesquise a bandeja de Linhas por qualquer valor ou número de linha e filtre por Todas, Problemas ou Excluídas. A bandeja acompanha a pré-visualização ao avançar entre linhas e marca a linha atual com um símbolo, não apenas com cor. Mesclar ▸ Copiar valores da linha (⇧⌘C) copia a linha, com seus problemas, como texto simples. Inserir coluna adiciona uma coluna ou o número da linha ao padrão do nome de arquivo. Agora também em chinês tradicional, holandês, polonês, turco, sueco e indonésio.

## vi
- **Name:** Form Merge: trộn thư PDF
- **Subtitle:** Điền biểu mẫu PDF từ tệp CSV
- **Promotional text:** Điền một tệp PDF có trường từ bảng tính: mỗi dòng một PDF hoàn chỉnh, được kiểm tra trước khi ghi bất kỳ tệp nào. Mọi thứ chạy trên máy Mac của bạn.
- **Keywords:** trộn thư,biểu mẫu pdf,điền,csv,bảng tính,hàng loạt,chứng chỉ,acroform
- **Description:**
  Form Merge điền một biểu mẫu PDF có trường sẵn có bằng các dòng của tệp CSV.

  • Cột được ghép với trường theo tên, và bạn có thể đổi bất kỳ cách ghép nào
  • Mỗi dòng được kiểm tra trước: giá trị bị thiếu, giá trị ô đánh dấu và lựa chọn mà biểu mẫu không chấp nhận, văn bản quá dài
  • Xem trước kết quả chính xác của từng dòng trước khi xuất
  • Mỗi dòng một PDF, có thể sửa hoặc đã làm phẳng, hoặc một PDF gộp
  • Tên tệp lấy từ các cột của bạn; không bao giờ ghi đè tệp đã có
  • Hiển thị tiến độ, hủy bất cứ lúc nào và nhật ký CSV

  Không tài khoản, không tải lên. Gửi thống kê sử dụng ẩn danh (số lần mở ứng dụng, thời lượng phiên) đến máy chủ của chúng tôi. Không liên kết với bạn, không dùng để theo dõi. Có thể tắt trong Cài đặt.

  Form Merge hoạt động với PDF AcroForm tiêu chuẩn. Ứng dụng không hỗ trợ biểu mẫu XFA (động), không chạy script, không tính lại trường tính toán, không áp dụng chữ ký và không gửi email. Hãy xuất bảng Numbers hoặc Excel sang CSV trước.
- **What's New:** Kéo một PDF hoặc CSV vào cửa sổ để mở. Chuyển giữa các dòng có vấn đề bằng ⌥⌘] và ⌥⌘[. Mở các khay bằng ⌘1–⌘4. Trước khi trộn, Form Merge kiểm tra mẫu và bảng tính có thay đổi kể từ khi mở không; Tệp ▸ Tải lại đầu vào (⌘R). Nhãn dòng dễ đọc hơn ở Chế độ tối và được VoiceOver đọc. Nay có tiếng Việt. Tìm và lọc khay Hàng theo mọi giá trị hoặc số hàng, rồi chọn xem Tất cả, Có vấn đề hoặc Đã loại trừ. Khay Hàng theo dõi bản xem trước khi bạn chuyển hàng và đánh dấu hàng hiện tại bằng biểu tượng, không chỉ bằng màu. Trộn ▸ Sao chép giá trị hàng (⇧⌘C) sao chép hàng cùng các vấn đề dưới dạng văn bản thuần. Chèn cột thêm cột hoặc số hàng vào mẫu tên tệp. Nay còn có tiếng Trung phồn thể, Hà Lan, Ba Lan, Thổ Nhĩ Kỳ, Thụy Điển và Indonesia.

## zh-Hans
- **Name:** Form Merge：PDF 邮件合并
- **Subtitle:** 用 CSV 批量填写 PDF 表单
- **Promotional text:** 用电子表格填写可填写的 PDF：每行生成一份完成的 PDF，写入任何文件前先检查每一行。全部在你的 Mac 上完成。
- **Keywords:** 邮件合并,PDF表单,批量填写,CSV,电子表格,证书,AcroForm
- **Description:**
  Form Merge 用 CSV 文件的各行填写现有的可填写 PDF 表单。

  • 按名称将列匹配到表单字段，任何匹配都可以更改
  • 先检查每一行：缺少的值、表单不接受的复选框和选项值、过长的文本
  • 导出前预览任意一行的确切结果
  • 每行一个 PDF（可编辑或拼合），或一个合并的 PDF
  • 用你的列生成文件名；绝不覆盖已有文件
  • 显示进度，随时取消，并导出 CSV 日志

  无需账户，不上传。向我们自己的服务器发送匿名使用统计（应用打开次数、会话时长）。不与你关联，不用于跟踪。可在设置中关闭。

  Form Merge 支持标准 AcroForm PDF。不支持 XFA（动态）表单，不运行表单脚本，不重新计算计算字段，不应用签名，也不发送邮件。请先将 Numbers 或 Excel 表格导出为 CSV。
- **What's New:** 可将 PDF 或 CSV 拖到窗口中打开。用 ⌥⌘] 和 ⌥⌘[ 在有问题的行之间跳转。用 ⌘1–⌘4 打开各个托盘。合并前，Form Merge 会检查模板和表格在打开后是否有改动（文件 ▸ 重新读取输入 ⌘R）。深色模式下行标签更易读，并由 VoiceOver 朗读。现已支持简体中文。可在“行”托盘中按任意值或行号搜索，并筛选显示全部、有问题或已排除的行。逐行浏览时，托盘会跟随预览，并用符号（而不仅是颜色）标出当前行。合并 ▸ 复制行值（⇧⌘C）以纯文本复制预览中的行及其问题。插入列可将某一列或行号加入文件名模板。现已支持繁体中文、荷兰语、波兰语、土耳其语、瑞典语和印度尼西亚语。

## zh-Hant
- **Name:** Form Merge：PDF 郵件合併
- **Subtitle:** 用 CSV 批次填寫 PDF 表單
- **Promotional text:** 用試算表填寫可填寫的 PDF：每列產生一份完成的 PDF，寫入任何檔案前先檢查每一列。全部在你的 Mac 上完成。
- **Keywords:** 郵件合併,PDF表單,批次填寫,CSV,試算表,證書,AcroForm
- **Description:**
  Form Merge 用 CSV 檔案的每一列填寫現有的可填寫 PDF 表單。

  • 依名稱將欄位對應到表單欄位，每項對應都可以更改
  • 先檢查每一列：缺少的值、表單不接受的核取方塊與選項值，以及過長的文字
  • 匯出前預覽任一列的確切結果
  • 每列一個 PDF（可編輯或扁平化），或一個合併的 PDF
  • 用你的欄位產生檔名，例如「{姓氏} 報名」；既有檔案絕不覆寫
  • 顯示進度、隨時取消，並匯出 CSV 紀錄

  無需帳號，不上傳。向我們自己的伺服器傳送匿名使用統計（App 開啟次數、工作階段長度）。不會與你連結，也不用於追蹤。可在設定中關閉。

  Form Merge 適用於標準 AcroForm PDF。不支援 XFA（動態）表單、不執行表單腳本、不重新計算計算欄位、不套用簽名，也不寄送電子郵件。請先將 Numbers 或 Excel 試算表匯出為 CSV。
- **What's New:** 介面已支援德文、西班牙文、法文、義大利文、日文、韓文、葡萄牙文（巴西）、越南文與簡體中文，本次新增繁體中文、荷蘭文、波蘭文、土耳其文、瑞典文與印尼文。將 PDF 或 CSV 拖到視窗即可開啟。用 ⌥⌘] 與 ⌥⌘[ 跳到有問題的列。⌘1–⌘4 顯示對應、列、檢查與結果托盤；⌥⌘I 顯示或隱藏托盤。合併前，Form Merge 會檢查範本與試算表自開啟後是否有變動；檔案 ▸ 重新載入輸入（⌘R）可重新讀取。深色模式下列標籤更易讀，並由 VoiceOver 朗讀。可依任意值或列號搜尋列托盤，並篩選全部、有問題或已排除的列；托盤會隨預覽逐列跟進，並以符號標出目前列。合併 ▸ 複製列值（⇧⌘C）以純文字複製預覽中的列及其問題。插入欄位可將欄位或列號加入檔名範本。

## nl-NL
- **Name:** Form Merge: PDF-mailmerge
- **Subtitle:** PDF-formulieren vullen uit CSV
- **Promotional text:** Vul een invulbare pdf met een spreadsheet: één afgewerkte pdf per rij, gecontroleerd voordat er één bestand wordt geschreven. Alles blijft op je Mac.
- **Keywords:** mailmerge,pdf formulier,invullen,csv,spreadsheet,batch,certificaat,acroform,massa,bulk
- **Description:**
  Form Merge vult een bestaand invulbaar PDF-formulier met de rijen uit een CSV-bestand.

  • Kolommen worden op naam aan de velden gekoppeld, en je kunt elke koppeling wijzigen
  • Elke rij wordt eerst gecontroleerd: ontbrekende waarden, selectievakjes en keuzes die het formulier niet accepteert, en tekst die te lang is
  • Bekijk het exacte resultaat van elke rij voordat je exporteert
  • Eén PDF per rij, bewerkbaar of geplat, of één gecombineerde PDF
  • Bestandsnamen uit je kolommen; bestaande bestanden worden nooit overschreven
  • Voortgang, op elk moment annuleren, en een CSV-logboek van wat is geschreven

  Geen account, geen upload. Stuurt anonieme gebruiksstatistieken (het openen van de app, sessieduur) naar onze eigen server. Niet aan jou gekoppeld, niet gebruikt om je te volgen. Uit te zetten in Instellingen.

  Form Merge werkt met standaard AcroForm-PDF's. XFA-formulieren (dynamisch), formulierscripts, herberekening van berekende velden, handtekeningen en het verzenden van e-mail worden niet ondersteund. Exporteer Numbers- of Excel-bladen eerst als CSV.
- **What's New:** Sleep een PDF of CSV op het venster om het te openen. Spring met ⌥⌘] en ⌥⌘[ naar rijen met problemen. ⌘1–⌘4 opent de panelen Koppelen, Rijen, Controle en Resultaten; ⌥⌘I toont of verbergt ze. Vóór het samenvoegen controleert Form Merge of sjabloon en spreadsheet sinds het openen zijn gewijzigd; Archief ▸ Invoer opnieuw laden (⌘R) leest ze opnieuw in. Het rijlabel is beter leesbaar in de donkere modus en wordt door VoiceOver voorgelezen. Zoek in het paneel Rijen op een waarde of rijnummer en filter op Alle, Problemen of Uitgesloten. Het paneel volgt de voorvertoning als je door rijen bladert en markeert de huidige rij met een symbool, niet alleen met kleur. Bewerk ▸ Rijwaarden kopiëren (⇧⌘C) kopieert de rij met haar problemen als platte tekst. Kolom invoegen voegt een kolom of rijnummer toe aan het patroon voor bestandsnamen. De interface is nu ook beschikbaar in Traditioneel Chinees, Nederlands, Pools, Turks, Zweeds en Indonesisch, en eerder in het Duits, Spaans, Frans, Italiaans, Japans, Koreaans, Portugees (Brazilië), Vietnamees en Vereenvoudigd Chinees.

## pl
- **Name:** Form Merge: druk seryjny PDF
- **Subtitle:** Wypełnianie PDF z pliku CSV
- **Promotional text:** Wypełniaj formularze PDF danymi z arkusza: jeden gotowy PDF na wiersz, sprawdzony przed zapisem jakiegokolwiek pliku. Wszystko na Twoim Macu.
- **Keywords:** druk seryjny,formularz pdf,wypełnij,csv,arkusz,partia,certyfikat,acroform,masowo
- **Description:**
  Form Merge wypełnia istniejący formularz PDF z polami wierszami z pliku CSV.

  • Kolumny są dopasowywane do pól po nazwie, a każde dopasowanie można zmienić
  • Każdy wiersz jest najpierw sprawdzany: brakujące wartości, wartości pól wyboru i opcji, których formularz nie przyjmuje, oraz zbyt długi tekst
  • Podgląd dokładnego wyniku dla dowolnego wiersza przed eksportem
  • Jeden PDF na wiersz, edytowalny lub spłaszczony, albo jeden zbiorczy PDF
  • Nazwy plików z Twoich kolumn; istniejące pliki nigdy nie są nadpisywane
  • Postęp, anulowanie w dowolnym momencie i dziennik CSV zapisanych plików

  Bez konta, bez przesyłania plików. Wysyła anonimowe statystyki użycia (uruchomienia aplikacji, długość sesji) na nasz własny serwer. Niepowiązane z Tobą, nieużywane do śledzenia. Można to wyłączyć w Ustawieniach.

  Form Merge obsługuje standardowe formularze AcroForm w formacie PDF. Nie obsługuje formularzy XFA (dynamicznych), nie uruchamia skryptów formularzy, nie przelicza pól obliczeniowych, nie nakłada podpisów i nie wysyła e-maili. Najpierw wyeksportuj arkusze Numbers lub Excel do CSV.
- **What's New:** Przeciągnij PDF lub CSV na okno, aby je otworzyć. Przechodź do wierszy z problemami klawiszami ⌥⌘] i ⌥⌘[. ⌘1–⌘4 pokazuje panele Mapowanie, Wiersze, Kontrola i Wyniki; ⌥⌘I pokazuje lub ukrywa panele. Przed scaleniem Form Merge sprawdza, czy szablon i arkusz nie zmieniły się od otwarcia; Plik ▸ Wczytaj ponownie dane wejściowe (⌘R). Etykieta wiersza jest czytelniejsza w trybie ciemnym i czytana przez VoiceOver. W panelu Wiersze wyszukasz dowolną wartość lub numer wiersza i filtrujesz: Wszystkie, Problemy lub Wykluczone. Panel podąża za podglądem, gdy przechodzisz między wierszami, i oznacza bieżący wiersz symbolem, nie tylko kolorem. Edycja ▸ Kopiuj wartości wiersza (⇧⌘C) kopiuje wiersz z problemami jako zwykły tekst. Wstaw kolumnę dodaje kolumnę lub numer wiersza do wzorca nazwy pliku. Interfejs jest dostępny także po chińsku tradycyjnym, niderlandzku, polsku, turecku, szwedzku i indonezyjsku; wcześniej po niemiecku, hiszpańsku, francusku, włosku, japońsku, koreańsku, portugalsku (brazylijskim), wietnamsku i chińsku uproszczonym.

## tr
- **Name:** Form Merge: PDF birleştirme
- **Subtitle:** PDF formlarını CSV'den doldur
- **Promotional text:** Bir tablodaki verilerle PDF formlarını doldurun: her satır için bir tamamlanmış PDF, hiçbir dosya yazılmadan önce kontrol edilir. Her şey Mac'inizde çalışır.
- **Keywords:** toplu yazışma,pdf form,doldur,csv,tablo,toplu,sertifika,acroform,seri
- **Description:**
  Form Merge, mevcut doldurulabilir bir PDF formunu CSV dosyasındaki satırlarla doldurur.

  • Sütunlar alan adlarına göre form alanlarıyla eşleştirilir ve her eşleşme değiştirilebilir
  • Her satır önce kontrol edilir: eksik değerler, formun kabul etmediği onay kutusu ve seçenek değerleri ile çok uzun metin
  • Dışa aktarmadan önce herhangi bir satırın tam sonucunu önizleyin
  • Satır başına bir PDF, düzenlenebilir ya da düzleştirilmiş, veya tek bir birleşik PDF
  • Dosya adları sütunlarınızdan oluşturulur; mevcut dosyaların üzerine asla yazılmaz
  • İlerleme, istediğiniz zaman iptal etme ve yazılan dosyaların CSV günlüğü

  Hesap yok, yükleme yok. Anonim kullanım istatistiklerini (uygulama açılışları, oturum süresi) kendi sunucumuza gönderir. Sizinle ilişkilendirilmez, izleme için kullanılmaz. Ayarlar’dan kapatabilirsiniz.

  Form Merge standart AcroForm PDF'lerle çalışır. XFA (dinamik) formları desteklemez; form betiklerini çalıştırmaz, hesaplanan alanları yeniden hesaplamaz, imza uygulamaz ve e-posta göndermez. Önce Numbers veya Excel tablolarını CSV olarak dışa aktarın.
- **What's New:** PDF'yi veya CSV'yi pencereye sürükleyerek açın. ⌥⌘] ve ⌥⌘[ ile sorunlu satırlara geçin. ⌘1–⌘4 Eşleme, Satırlar, Kontrol ve Sonuçlar panellerini açar; ⌥⌘I panelleri gösterir veya gizler. Birleştirmeden önce Form Merge, şablon ve tablonun açıldıktan sonra değişip değişmediğini denetler; Dosya ▸ Girdileri Yeniden Yükle (⌘R) bunları yeniden okur. Satır etiketi karanlık modda daha okunaklı ve VoiceOver tarafından okunur. Satırlar panelinde herhangi bir değer veya satır numarasını arayıp Tümü, Sorunlar veya Hariç tutulanlar olarak filtreleyebilirsiniz. Panel, satırlar arasında gezinirken önizlemeyi izler ve geçerli satırı yalnızca renkle değil simgeyle de işaretler. Düzenle ▸ Satır Değerlerini Kopyala (⇧⌘C) satırı sorunlarıyla birlikte düz metin olarak kopyalar. Sütun Ekle, dosya adı desenine bir sütun veya satır numarası ekler. Arayüz artık Geleneksel Çince, Hollandaca, Lehçe, Türkçe, İsveççe ve Endonezyaca da kullanılabiliyor; daha önce Almanca, İspanyolca, Fransızca, İtalyanca, Japonca, Korece, Portekizce (Brezilya), Vietnamca ve Basitleştirilmiş Çince de vardı.

## sv
- **Name:** Form Merge: PDF-utskick
- **Subtitle:** Fyll i PDF-formulär från CSV
- **Promotional text:** Fyll i ett PDF-formulär från ett kalkylblad: en färdig PDF per rad, kontrollerad innan någon fil sparas. Allt körs på din Mac.
- **Keywords:** brevutskick,pdf formulär,fyll i,csv,kalkylblad,batch,certifikat,acroform,massutskick
- **Description:**
  Form Merge fyller i ett befintligt ifyllbart PDF-formulär med raderna i en CSV-fil.

  • Kolumner matchas mot formulärfält efter namn, och du kan ändra varje matchning
  • Varje rad kontrolleras först: saknade värden, kryssrutor och val som formuläret inte godtar samt för lång text
  • Förhandsgranska exakt resultat för valfri rad innan du exporterar
  • En PDF per rad, redigerbar eller plattad, eller en sammanslagen PDF
  • Filnamn från dina kolumner; befintliga filer skrivs aldrig över
  • Förlopp, avbryt när som helst och en CSV-logg över vad som skrevs

  Inget konto, ingen uppladdning. Skickar anonym användningsstatistik (appstarter, sessionslängd) till vår egen server. Inte kopplad till dig och används inte för spårning. Kan stängas av i Inställningar.

  Form Merge fungerar med vanliga AcroForm-PDF-filer. Det stöder inte XFA-formulär (dynamiska), kör inte formulärskript, räknar inte om beräknade fält, tillämpar inte signaturer och skickar inte e-post. Exportera Numbers- eller Excel-blad som CSV först.
- **What's New:** Dra en PDF eller CSV till fönstret för att öppna den. Hoppa till rader med problem med ⌥⌘] och ⌥⌘[. ⌘1–⌘4 visar panelerna Mappning, Rader, Kontroll och Resultat; ⌥⌘I visar eller döljer dem. Före sammanslagning kontrollerar Form Merge att mallen och kalkylbladet inte har ändrats sedan du öppnade dem; Arkiv ▸ Läs in indata igen (⌘R). Radetiketten är lättare att läsa i mörkt läge och läses upp av VoiceOver. Sök i panelen Rader efter valfritt värde eller radnummer och filtrera på Alla, Problem eller Exkluderade. Panelen följer förhandsvisningen när du går mellan rader och markerar aktuell rad med en symbol, inte bara med färg. Redigera ▸ Kopiera radvärden (⇧⌘C) kopierar raden med dess problem som oformaterad text. Infoga kolumn lägger till en kolumn eller radnumret i mönstret för filnamn. Gränssnittet finns nu även på traditionell kinesiska, nederländska, polska, turkiska, svenska och indonesiska, och tidigare på tyska, spanska, franska, italienska, japanska, koreanska, portugisiska (Brasilien), vietnamesiska och förenklad kinesiska.

## id
- **Name:** Form Merge: PDF surat massal
- **Subtitle:** Isi formulir PDF dari CSV
- **Promotional text:** Isi PDF berformulir dari spreadsheet: satu PDF jadi per baris, diperiksa sebelum satu file pun ditulis. Semuanya berjalan di Mac Anda.
- **Keywords:** surat massal,formulir pdf,isi,csv,spreadsheet,batch,sertifikat,acroform,massal,gabung
- **Description:**
  Form Merge mengisi formulir PDF yang sudah ada dan dapat diisi dengan baris dari file CSV.

  • Kolom dicocokkan dengan kolom formulir berdasarkan nama, dan Anda dapat mengubah setiap pencocokan
  • Setiap baris diperiksa lebih dulu: nilai yang hilang, nilai kotak centang dan pilihan yang tidak diterima formulir, serta teks yang terlalu panjang
  • Pratinjau hasil persis untuk baris mana pun sebelum mengekspor
  • Satu PDF per baris, dapat diedit atau diratakan, atau satu PDF gabungan
  • Nama file dari kolom Anda; file yang sudah ada tidak pernah ditimpa
  • Kemajuan, batalkan kapan saja, dan log CSV tentang apa yang ditulis

  Tanpa akun, tanpa unggahan. Mengirim statistik penggunaan anonim (pembukaan app, lama sesi) ke server kami sendiri. Tidak ditautkan ke Anda, tidak digunakan untuk pelacakan. Nonaktifkan di Pengaturan.

  Form Merge bekerja dengan PDF AcroForm standar. Aplikasi ini tidak mendukung formulir XFA (dinamis), tidak menjalankan skrip formulir, tidak menghitung ulang kolom terhitung, tidak menerapkan tanda tangan, dan tidak mengirim email. Ekspor lembar Numbers atau Excel ke CSV terlebih dahulu.
- **What's New:** Seret PDF atau CSV ke jendela untuk membukanya. Lompat ke baris bermasalah dengan ⌥⌘] dan ⌥⌘[. ⌘1–⌘4 menampilkan panel Pemetaan, Baris, Periksa, dan Hasil; ⌥⌘I menampilkan atau menyembunyikan panel. Sebelum menggabungkan, Form Merge memeriksa apakah templat dan spreadsheet berubah sejak dibuka; File ▸ Muat Ulang Input (⌘R) membacanya kembali. Label baris lebih mudah dibaca dalam Mode Gelap dan dibacakan oleh VoiceOver. Di panel Baris, cari nilai atau nomor baris apa pun dan filter ke Semua, Bermasalah, atau Dikecualikan. Panel mengikuti pratinjau saat Anda berpindah baris dan menandai baris saat ini dengan simbol, tidak hanya warna. Edit ▸ Salin Nilai Baris (⇧⌘C) menyalin baris beserta masalahnya sebagai teks biasa. Sisipkan Kolom memilih kolom atau nomor baris untuk ditambahkan ke pola nama file. Antarmuka kini juga tersedia dalam Mandarin Tradisional, Belanda, Polandia, Turki, Swedia, dan Indonesia; sebelumnya tersedia dalam Jerman, Spanyol, Prancis, Italia, Jepang, Korea, Portugis (Brasil), Vietnam, dan Tionghoa Sederhana.
