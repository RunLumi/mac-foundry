# ShareReady for Mac — Mac App Store listing draft

**Status:** English (US) copy and primary category synced to App Store Connect on 2026-12-08; no build attached; not submitted.
**Locale:** en-US.  
**Source:** [PRODUCT.md](PRODUCT.md) and [DESIGN.md](DESIGN.md).  
**Primary App Store category:** Utilities (`UTILITIES`), mapped from `LSApplicationCategoryType` and read back on 2026-12-08.
**Age rating:** 4+ (`FOUR_PLUS` read back from ASC on 2026-12-08); draft declaration, review before submission.
**Name check:** Authenticated App Store Connect readback on 2026-12-08 matched the en-US name, subtitle, description, support URL and privacy URL to this draft.

## Customer-facing copy

**App name (18/30 characters):** ShareReady for Mac

**Subtitle (24/30 characters):** Compress to a byte limit

**Promotional text:** Not set. No current promotion is approved.

**Description (508/4000 characters):**

Create a JPEG, image-only PDF, or compressed video that attempts to meet a chosen byte limit.

Review the output's measured size before saving a separate file. JPEG and video encoding are lossy. PDF pages are images, so text, links, forms, signatures, metadata, and accessibility structure are not preserved. A preview helps you inspect the result but does not prove visual fidelity.

Source files are not overwritten. Temporary video previews are removed on normal close; force-quit cleanup is not verified.


## Support and privacy URLs

- **Support URL:** https://cjs.vn/mac-app-support/
- **Privacy policy URL:** https://cjs.vn/mac-app-privacy/
- Both public pages returned HTTP 200 on 2026-12-07. The source pages are in cjs.vn commit `b2fffb04ad4f4b56c083c3d3ba953cb1375553fc`. This verifies page availability; it does not verify the current App Store Connect record.

## Fields still open

**Keywords (100-byte field):** Not ready. Apple Ads popularity and trademark/competitor checks are incomplete. Do not upload candidate terms as final keywords.

**Unranked candidate terms for research only:** image compression, PDF compression, video compression, file size limit, JPEG

**Primary category:** Not approved. Confirm the category in App Store Connect and align it with the Xcode category.

**Price and availability:** Not approved. The price in PRODUCT.md is a hypothesis, not a release decision.

**Screenshots and previews:** Not captured. Use actual candidate-build screens after native QA; concept art is not a product screenshot.

**Privacy labels and age rating:** Not completed against the exact candidate build. Privacy label answer since 2026-12-19 (TelemetryKit): Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID); not used to track. See [docs/TELEMETRY.md](../../docs/TELEMETRY.md).

**App Review notes:** Not ready. Add verified, app-specific test steps and limitations before submission.

This draft records copy only. It does not authorize publication.

## Next version (0.1.1) — localized listing drafts (not native-reviewed)

Drafted by the mac-improve run 20261216-0140-ShareReady. Not pushed to App Store Connect; 0.1.0 is in review. Translations are machine-drafted and must be checked by a native speaker before upload.

Updated by mac-improve run 20261220-1039-ShareReady: What's New gains the new Image-station features, and nl-NL, pl, sv and tr drafts were added.

Counts: name and subtitle in characters (limit 30); promotional text in characters (limit 170); keywords in UTF-8 bytes (limit 100); description and What's New in characters (description limit 4000).

### en-US

- **Name** (18/30): ShareReady for Mac
- **Subtitle** (24/30): Compress to a byte limit
- **Promotional text** (155/170): Fit an image, image-only PDF, or video under a chosen byte limit, review the result and measured size, then save a separate file. Originals stay unchanged.
- **Keywords** (86/100 bytes): compress image,compress PDF,compress video,file size limit,JPEG,resize photo,share,Mac
- **Description** (769/4000):

  Create a JPEG, image-only PDF, or compressed MP4 that attempts to fit a chosen byte limit.

  Review the output's measured size before saving a separate file. JPEG and video encoding are lossy. PDF pages become images, so text, links, forms, signatures, metadata, and accessibility structure are not preserved. A preview helps you inspect the result but does not prove visual fidelity.

  Source files are never overwritten. Temporary video previews are removed on normal close; interrupted-preview cleanup is tested with synthetic fixtures, not force-quit behavior. No account or cloud service; your files are never uploaded. Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings.

- **What's New** (635/4000):

  - ShareReady menu switches between Image (⌘1), PDF (⌘2) and Video (⌘3) stations.
  - Localized host chrome, review explanations, recovery notices and readback summaries in 13 languages.
  - Accessible labels for compressed image/video previews and the read-only PDF page preview.
  - The PDF review gate and video playback check remain explicit; no automated fidelity claim.
  - Drop an image onto the Image station to choose it.
  - Set a custom size limit in KB or MB, in addition to the presets.
  - The result shows how much smaller the new file is, and ⌘Return fits, ⌘S saves.
  - Saved files are named after the original, for example "Holiday-shareready.jpg".

### de-DE

- **Name** (18/30): ShareReady for Mac
- **Subtitle** (27/30): Auf Byte-Limit komprimieren
- **Promotional text** (169/170): Bild, reines Bild-PDF oder Video an ein gewähltes Byte-Limit anpassen, Ergebnis und gemessene Größe prüfen und als separate Datei sichern. Originale bleiben unverändert.
- **Keywords** (99/100 bytes): Bild komprimieren,PDF komprimieren,Video komprimieren,Dateigröße,JPEG,Foto verkleinern,teilen,Mac
- **Description** (851/4000):

  Erstellt ein JPEG, ein reines Bild-PDF oder ein komprimiertes MP4, das ein gewähltes Byte-Limit anstrebt.

  Prüfen Sie die gemessene Größe der Ausgabe, bevor Sie eine separate Datei sichern. JPEG- und Videokodierung sind verlustbehaftet. PDF-Seiten werden Bilder; Text, Links, Formulare, Signaturen, Metadaten und Barrierefreiheitsstruktur bleiben nicht erhalten. Eine Vorschau hilft beim Prüfen, belegt aber keine Bildtreue.

  Quelldateien werden nie überschrieben. Temporäre Videovorschauen werden beim normalen Schließen entfernt; die Bereinigung unterbrochener Vorschauen ist mit synthetischen Fixtures getestet, nicht mit Force-Quit. Kein Konto und kein Cloud-Dienst. Sendet anonyme Nutzungsstatistiken (App-Starts, Sitzungsdauer) an unseren eigenen Server. Nicht mit Ihnen verknüpft, nicht zum Tracking verwendet. In den Einstellungen abschaltbar.

- **What's New** (707/4000):

  - ShareReady-Menü wechselt zwischen Bild (⌘1), PDF (⌘2) und Video (⌘3).
  - Lokalisierte Oberfläche, Prüferklärungen, Wiederherstellungshinweise und Rücklese-Zusammenfassungen in neun Sprachen.
  - Barrierefreie Beschriftungen für Bild-/Videovorschau und die schreibgeschützte PDF-Seitenvorschau.
  - PDF-Prüfbestätigung und Videowiedergabe bleiben ausdrücklich; keine automatische Treue-Zusage.
  - Ziehen Sie ein Bild auf die Bild-Station, um es auszuwählen.
  - Legen Sie neben den Voreinstellungen eine eigene Größenbegrenzung in KB oder MB fest.
  - Das Ergebnis zeigt, wie viel kleiner die neue Datei ist; ⌘Return passt an, ⌘S sichert.
  - Gespeicherte Dateien tragen den Namen des Originals, zum Beispiel „Holiday-shareready.jpg“.

### es-ES

- **Name** (18/30): ShareReady for Mac
- **Subtitle** (29/30): Comprime a un límite de bytes
- **Promotional text** (163/170): Ajuste una imagen, PDF solo de imágenes o vídeo a un límite de bytes, revise el resultado y el tamaño medido y guarde un archivo aparte. Los originales no cambian.
- **Keywords** (98/100 bytes): comprimir imagen,comprimir PDF,comprimir vídeo,límite de tamaño,JPEG,reducir foto,compartir,Mac
- **Description** (898/4000):

  Crea un JPEG, un PDF solo de imágenes o un MP4 comprimido que intenta ajustarse a un límite de bytes elegido.

  Revise el tamaño medido de la salida antes de guardar un archivo separado. La codificación JPEG y de vídeo es con pérdida. Las páginas del PDF se convierten en imágenes, por lo que no se conservan texto, enlaces, formularios, firmas, metadatos ni estructura de accesibilidad. La vista previa ayuda a inspeccionar, pero no demuestra fidelidad visual.

  Los archivos originales nunca se sobrescriben. Las vistas previas temporales de vídeo se eliminan al cerrar normalmente; la limpieza de vistas interrumpidas se prueba con fixtures sintéticos, no con cierre forzado. Sin cuenta ni servicio en la nube. Envía estadísticas de uso anónimas (aperturas de la app, duración de la sesión) a nuestro propio servidor. No vinculadas a usted ni usadas para rastrearle. Puede desactivarlo en Ajustes.

- **What's New** (710/4000):

  - El menú ShareReady cambia entre Imagen (⌘1), PDF (⌘2) y Vídeo (⌘3).
  - Interfaz, explicaciones de revisión, avisos de recuperación y lecturas localizadas en nueve idiomas.
  - Etiquetas accesibles para la vista previa de imagen/vídeo y la vista de páginas PDF de solo lectura.
  - La confirmación de revisión PDF y la reproducción de vídeo siguen siendo explícitas; sin promesa automática de fidelidad.
  - Arrastre una imagen a la estación de imagen para elegirla.
  - Defina un límite de tamaño personalizado en KB o MB, además de los preajustes.
  - El resultado muestra cuánto más pequeño es el archivo nuevo; ⌘Return ajusta y ⌘S guarda.
  - Los archivos guardados llevan el nombre del original, por ejemplo «Holiday-shareready.jpg».

### fr-FR

- **Name** (18/30): ShareReady for Mac
- **Subtitle** (23/30): Compresser à une limite
- **Promotional text** (155/170): Adaptez image, PDF image uniquement ou vidéo à une limite d’octets, vérifiez résultat et taille, puis enregistrez un fichier distinct. Originaux inchangés.
- **Keywords** (96/100 bytes): compresser image,compresser PDF,compresser vidéo,limite taille,JPEG,réduire photo,partager,Mac
- **Description** (890/4000):

  Crée un JPEG, un PDF composé uniquement d’images ou un MP4 compressé qui tente de respecter une limite d’octets choisie.

  Vérifiez la taille mesurée de la sortie avant d’enregistrer un fichier séparé. L’encodage JPEG et vidéo est avec perte. Les pages PDF deviennent des images : texte, liens, formulaires, signatures, métadonnées et structure d’accessibilité ne sont pas conservés. Un aperçu aide à inspecter sans prouver la fidélité visuelle.

  Les fichiers source ne sont jamais écrasés. Les aperçus vidéo temporaires sont supprimés à la fermeture normale ; le nettoyage des aperçus interrompus est testé avec des fixtures synthétiques, pas avec un arrêt forcé. Aucun compte ni service cloud. Envoie des statistiques d’utilisation anonymes (ouvertures de l’app, durée des sessions) à notre propre serveur. Non associées à vous, non utilisées pour le suivi. Désactivable dans les Réglages.

- **What's New** (714/4000):

  - Le menu ShareReady passe entre Image (⌘1), PDF (⌘2) et Vidéo (⌘3).
  - Interface, explications de vérification, avis de récupération et résumés de relecture localisés en neuf langues.
  - Libellés accessibles pour les aperçus image/vidéo et l’aperçu PDF en lecture seule.
  - La confirmation de vérification PDF et la lecture vidéo restent explicites ; aucune promesse automatique de fidélité.
  - Déposez une image sur la station Image pour la choisir.
  - Définissez une limite de taille personnalisée en Ko ou Mo, en plus des préréglages.
  - Le résultat indique de combien le nouveau fichier est plus petit ; ⌘Retour ajuste, ⌘S enregistre.
  - Les fichiers enregistrés portent le nom de l’original, par exemple « Holiday-shareready.jpg ».

### it

- **Name** (18/30): ShareReady for Mac
- **Subtitle** (28/30): Comprimi a un limite di byte
- **Promotional text** (167/170): Adatta immagine, PDF solo immagini o video a un limite di byte, controlla risultato e dimensione misurata, poi salva un file separato. Gli originali restano invariati.
- **Keywords** (94/100 bytes): comprimi immagine,comprimi PDF,comprimi video,limite dimensione,JPEG,riduci foto,condividi,Mac
- **Description** (856/4000):

  Crea un JPEG, un PDF solo immagini o un MP4 compresso che tenta di rispettare un limite di byte scelto.

  Controlla la dimensione misurata dell’output prima di salvare un file separato. La codifica JPEG e video è con perdita. Le pagine PDF diventano immagini, quindi testo, link, moduli, firme, metadati e struttura di accessibilità non vengono conservati. L’anteprima aiuta a ispezionare ma non prova la fedeltà visiva.

  I file originali non vengono mai sovrascritti. Le anteprime video temporanee vengono rimosse alla chiusura normale; la pulizia delle anteprime interrotte è testata con fixture sintetiche, non con chiusura forzata. Nessun account né servizio cloud. Invia statistiche di utilizzo anonime (aperture dell’app, durata delle sessioni) al nostro server. Non collegate a te, non usate per il tracciamento. Puoi disattivarle nelle Impostazioni.

- **What's New** (669/4000):

  - Il menu ShareReady passa tra Immagine (⌘1), PDF (⌘2) e Video (⌘3).
  - Interfaccia, spiegazioni di revisione, avvisi di recupero e riepiloghi localizzati in nove lingue.
  - Etichette accessibili per anteprime immagine/video e anteprima PDF di sola lettura.
  - Conferma revisione PDF e riproduzione video restano esplicite; nessuna promessa automatica di fedeltà.
  - Trascina un’immagine sulla stazione Immagine per sceglierla.
  - Imposta un limite di dimensione personalizzato in KB o MB, oltre alle preimpostazioni.
  - Il risultato mostra di quanto è più piccolo il nuovo file; ⌘Invio adatta, ⌘S salva.
  - I file salvati prendono il nome dell’originale, ad esempio «Holiday-shareready.jpg».

### ja

- **Name** (18/30): ShareReady for Mac
- **Subtitle** (12/30): バイト上限に合わせて圧縮
- **Promotional text** (67/170): 画像、画像のみの PDF、動画を選んだバイト上限に収め、結果と計測サイズを確認して別ファイルとして保存。元のファイルは変更されません。
- **Keywords** (90/100 bytes): 画像 圧縮,PDF 圧縮,動画 圧縮,ファイルサイズ,JPEG,写真 縮小,共有,Mac
- **Description** (387/4000):

  選択したバイト上限に収めるよう JPEG、画像のみの PDF、または圧縮 MP4 を作成します。

  別ファイルとして保存する前に、出力の計測サイズを確認してください。JPEG と動画のエンコードは非可逆です。PDF のページは画像になるため、テキスト、リンク、フォーム、署名、メタデータ、アクセシビリティ構造は保持されません。プレビューは確認に役立ちますが、視覚的な忠実さを証明しません。

  元のファイルは上書きされません。一時的な動画プレビューは通常終了時に削除されます。中断されたプレビューのクリーンアップは合成フィクスチャでテストされ、強制終了動作は未確認です。アカウントやクラウドサービスはありません。匿名の使用状況統計（アプリの起動、セッションの長さ）を当社のサーバへ送信します。あなた個人とは結び付けられず、トラッキングには使用されません。設定でオフにできます。

- **What's New** (340/4000):

  - ShareReady メニューで画像（⌘1）、PDF（⌘2）、動画（⌘3）を切り替え。
  - ホスト UI、確認説明、復旧通知、読み戻し概要を 9 言語でローカライズ。
  - 圧縮画像・動画プレビューと読み取り専用 PDF ページプレビューにアクセシブルなラベルを追加。
  - PDF 確認ゲートと動画再生確認は明示的なまま。自動的な忠実度保証はありません。
  - 画像を画像ステーションにドラッグして選択します。
  - プリセットに加えて、KB または MB 単位で独自のサイズ上限を設定できます。
  - 結果には新しいファイルがどれだけ小さくなったかが表示され、⌘Return で収め、⌘S で保存します。
  - 保存されるファイルは元のファイル名が付きます（例: 「Holiday-shareready.jpg」）。

### ko

- **Name** (18/30): ShareReady for Mac
- **Subtitle** (13/30): 바이트 한도에 맞게 압축
- **Promotional text** (85/170): 이미지, 이미지 전용 PDF 또는 동영상을 선택한 바이트 한도에 맞추고 결과와 측정 크기를 확인한 뒤 별도 파일로 저장하세요. 원본은 변경되지 않습니다.
- **Keywords** (98/100 bytes): 이미지 압축,PDF 압축,동영상 압축,파일 크기 제한,JPEG,사진 줄이기,공유,Mac
- **Description** (405/4000):

  선택한 바이트 한도에 맞도록 JPEG, 이미지 전용 PDF 또는 압축 MP4를 만듭니다.

  별도 파일로 저장하기 전에 출력의 측정 크기를 확인하세요. JPEG 및 동영상 인코딩은 손실입니다. PDF 페이지는 이미지가 되므로 텍스트, 링크, 양식, 서명, 메타데이터 및 접근성 구조는 보존되지 않습니다. 미리보기는 확인에 도움이 되지만 시각적 충실도를 증명하지 않습니다.

  원본 파일은 덮어쓰지 않습니다. 임시 동영상 미리보기는 정상 종료 시 제거됩니다. 중단된 미리보기 정리는 합성 픽스처로 테스트되었으며 강제 종료 동작은 검증되지 않았습니다. 계정이나 클라우드 서비스가 없습니다. 익명 사용 통계(앱 실행, 세션 길이)를 자체 서버로 보냅니다. 사용자와 연결되지 않으며 추적에 사용되지 않습니다. 설정에서 끌 수 있습니다.

- **What's New** (368/4000):

  - ShareReady 메뉴에서 이미지(⌘1), PDF(⌘2), 동영상(⌘3) 전환.
  - 호스트 UI, 검토 설명, 복구 알림 및 다시 읽기 요약을 9개 언어로 현지화.
  - 압축 이미지/동영상 미리보기와 읽기 전용 PDF 페이지 미리보기에 접근성 레이블 추가.
  - PDF 검토 확인 단계와 동영상 재생 확인은 그대로 명시적이며 자동 충실도 보증은 없습니다.
  - 이미지를 이미지 스테이션에 끌어다 놓아 선택하세요.
  - 프리셋 외에 KB 또는 MB 단위로 사용자 지정 크기 한도를 설정할 수 있습니다.
  - 결과에는 새 파일이 얼마나 작아졌는지 표시되며, ⌘Return으로 맞추고 ⌘S로 저장합니다.
  - 저장된 파일은 원본 이름을 따릅니다(예: "Holiday-shareready.jpg").

### pt-BR

- **Name** (18/30): ShareReady for Mac
- **Subtitle** (29/30): Comprima a um limite de bytes
- **Promotional text** (159/170): Ajuste imagem, PDF somente de imagens ou vídeo a um limite de bytes, revise o resultado e o tamanho medido e salve um arquivo separado. Os originais não mudam.
- **Keywords** (100/100 bytes): comprimir imagem,comprimir PDF,comprimir vídeo,limite de tamanho,JPEG,reduzir foto,compartilhar,Mac
- **Description** (884/4000):

  Crie um JPEG, um PDF somente de imagens ou um MP4 comprimido que tenta caber em um limite de bytes escolhido.

  Revise o tamanho medido da saída antes de salvar um arquivo separado. A codificação JPEG e de vídeo é com perdas. As páginas do PDF viram imagens, portanto texto, links, formulários, assinaturas, metadados e estrutura de acessibilidade não são preservados. A pré-visualização ajuda a inspecionar, mas não prova fidelidade visual.

  Os arquivos originais nunca são sobrescritos. Pré-visualizações temporárias de vídeo são removidas ao fechar normalmente; a limpeza de pré-visualizações interrompidas é testada com fixtures sintéticas, não com encerramento forçado. Sem conta ou serviço em nuvem. Envia estatísticas de uso anônimas (aberturas do app, duração das sessões) para o nosso próprio servidor. Não vinculadas a você, não usadas para rastreamento. Desative em Ajustes.

- **What's New** (703/4000):

  - O menu ShareReady alterna entre Imagem (⌘1), PDF (⌘2) e Vídeo (⌘3).
  - Interface, explicações de revisão, avisos de recuperação e resumos de leitura localizados em nove idiomas.
  - Rótulos acessíveis para pré-visualizações de imagem/vídeo e visualização de páginas PDF somente leitura.
  - A confirmação de revisão do PDF e a reprodução de vídeo continuam explícitas; nenhuma promessa automática de fidelidade.
  - Arraste uma imagem para a estação Imagem para escolhê-la.
  - Defina um limite de tamanho personalizado em KB ou MB, além das predefinições.
  - O resultado mostra quanto menor ficou o novo arquivo; ⌘Return ajusta e ⌘S salva.
  - Os arquivos salvos recebem o nome do original, por exemplo “Holiday-shareready.jpg”.

### vi

- **Name** (18/30): ShareReady for Mac
- **Subtitle** (21/30): Nén đến giới hạn byte
- **Promotional text** (135/170): Đưa ảnh, PDF chỉ ảnh hoặc video vào giới hạn byte đã chọn, xem kết quả và kích thước đo được rồi lưu tệp riêng. Tệp gốc không thay đổi.
- **Keywords** (90/100 bytes): nén ảnh,nén PDF,nén video,giới hạn kích thước,JPEG,giảm ảnh,chia sẻ,Mac
- **Description** (746/4000):

  Tạo JPEG, PDF chỉ ảnh hoặc MP4 đã nén cố gắng vừa giới hạn byte đã chọn.

  Xem kích thước đo được của đầu ra trước khi lưu tệp riêng. Mã hóa JPEG và video có tổn hao. Các trang PDF trở thành ảnh nên văn bản, liên kết, biểu mẫu, chữ ký, siêu dữ liệu và cấu trúc trợ năng không được giữ lại. Bản xem trước giúp kiểm tra nhưng không chứng minh độ trung thực thị giác.

  Tệp gốc không bao giờ bị ghi đè. Bản xem trước video tạm được xóa khi đóng bình thường; dọn bản xem trước bị gián đoạn được thử với dữ liệu tổng hợp, không phải buộc thoát. Không có tài khoản hay dịch vụ đám mây. Gửi thống kê sử dụng ẩn danh (số lần mở ứng dụng, thời lượng phiên) đến máy chủ của chúng tôi. Không liên kết với bạn, không dùng để theo dõi. Có thể tắt trong Cài đặt.

- **What's New** (594/4000):

  - Menu ShareReady chuyển giữa Ảnh (⌘1), PDF (⌘2) và Video (⌘3).
  - Giao diện, giải thích xem lại, thông báo khôi phục và tóm tắt đọc lại được bản địa hóa bằng chín ngôn ngữ.
  - Nhãn trợ năng cho xem trước ảnh/video và xem trước trang PDF chỉ đọc.
  - Bước xác nhận xem lại PDF và kiểm tra phát video vẫn rõ ràng; không tuyên bố tự động về độ trung thực.
  - Kéo ảnh vào trạm Ảnh để chọn.
  - Đặt giới hạn kích thước tùy chỉnh theo KB hoặc MB, ngoài các mức có sẵn.
  - Kết quả hiển thị tệp mới nhỏ hơn bao nhiêu; ⌘Return để vừa giới hạn, ⌘S để lưu.
  - Tệp đã lưu được đặt tên theo tệp gốc, ví dụ "Holiday-shareready.jpg".

### zh-Hans

- **Name** (18/30): ShareReady for Mac
- **Subtitle** (9/30): 压缩到指定字节上限
- **Promotional text** (51/170): 将图像、纯图像 PDF 或视频压缩到所选字节上限，检查结果和测得大小，再存储单独文件。原文件保持不变。
- **Keywords** (84/100 bytes): 压缩图片,压缩 PDF,压缩视频,文件大小限制,JPEG,缩小照片,分享,Mac
- **Description** (242/4000):

  创建尝试满足所选字节上限的 JPEG、纯图像 PDF 或压缩 MP4。

  存储单独文件前，请检查输出的测得大小。JPEG 和视频编码是有损的。PDF 页面会变成图像，因此不保留文本、链接、表单、签名、元数据和无障碍结构。预览有助于检查，但不能证明视觉保真度。

  源文件绝不会被覆盖。临时视频预览会在正常关闭时删除；中断预览清理使用合成夹具测试，未验证强制退出行为。没有账户或云服务。向我们自己的服务器发送匿名使用统计（应用打开次数、会话时长）。不与你关联，不用于跟踪。可在设置中关闭。

- **What's New** (255/4000):

  - ShareReady 菜单可在图像（⌘1）、PDF（⌘2）和视频（⌘3）之间切换。
  - 界面、检查说明、恢复通知和回读摘要在九种语言中本地化。
  - 为压缩图像/视频预览和只读 PDF 页面预览添加无障碍标签。
  - PDF 检查确认和视频播放检查仍为显式步骤；不提供自动保真度保证。
  - 将图像拖到图像工作区即可选择。
  - 除预设外，还可以用 KB 或 MB 设置自定义大小上限。
  - 结果会显示新文件缩小了多少；⌘Return 适配上限，⌘S 存储。
  - 保存的文件以原文件名命名，例如 “Holiday-shareready.jpg”。

### nl-NL

- **Name** (18/30): ShareReady for Mac
- **Subtitle** (26/30): Comprimeren tot bytelimiet
- **Promotional text** (159/170): Pas afbeelding, beeld-pdf of video aan een bytelimiet aan. Controleer resultaat en gemeten grootte en sla een apart bestand op. Originelen blijven ongewijzigd.
- **Keywords** (93/100 bytes): afbeelding comprimeren,pdf comprimeren,video comprimeren,bestandsgrootte,JPEG,foto verkleinen
- **Description** (925/4000):

  Maakt een JPEG, een beeld-pdf of een gecomprimeerde MP4 die probeert binnen een gekozen bytelimiet te blijven.

  Controleer de gemeten grootte van de uitvoer voordat u een apart bestand opslaat. JPEG- en videocodering is verliesgevend. PDF-pagina's worden afbeeldingen, dus tekst, links, formulieren, handtekeningen, metadata en toegankelijkheidsstructuur blijven niet behouden. Een voorbeeld helpt u het resultaat te controleren, maar bewijst geen visuele getrouwheid.

  Bronbestanden worden nooit overschreven. Tijdelijke videovoorbeelden worden bij normaal sluiten verwijderd; het opruimen van onderbroken voorbeelden is getest met synthetische fixtures, niet met geforceerd sluiten. Geen account of clouddienst; uw bestanden worden nooit geüpload. Verstuurt anonieme gebruiksstatistieken (app-starts, sessieduur) naar onze eigen server. Niet aan u gekoppeld en niet gebruikt voor tracking. Uit te schakelen in Instellingen.

- **What's New** (727/4000):

  - Het ShareReady-menu schakelt tussen de stations Afbeelding (⌘1), PDF (⌘2) en Video (⌘3).
  - Lokalisatie van de interface, verificatie-uitleg, herstelmeldingen en leessamenvattingen in negen talen.
  - Toegankelijke labels voor voorbeelden van gecomprimeerde afbeeldingen/video en de alleen-lezen PDF-paginavoorbeeld.
  - De PDF-controlestap en de videocontrole blijven expliciet; geen automatische getrouwheidsclaim.
  - Sleep een afbeelding naar het Afbeelding-station om die te kiezen.
  - Stel naast de voorinstellingen een eigen groottelimiet in KB of MB in.
  - Het resultaat toont hoeveel kleiner het nieuwe bestand is; ⌘Return past aan, ⌘S bewaart.
  - Opgeslagen bestanden krijgen de naam van het origineel, bijvoorbeeld „Holiday-shareready.jpg“.

### pl

- **Name** (18/30): ShareReady for Mac
- **Subtitle** (26/30): Kompresja do limitu bajtów
- **Promotional text** (150/170): Dopasuj obraz, PDF z samymi obrazami lub wideo do wybranego limitu bajtów, sprawdź wynik i zmierzony rozmiar, zapisz osobny plik. Oryginały bez zmian.
- **Keywords** (96/100 bytes): kompresja obrazu,kompresja PDF,kompresja wideo,limit rozmiaru pliku,JPEG,zmniejsz zdjęcie,bajty
- **Description** (884/4000):

  Tworzy JPEG, PDF zawierający tylko obrazy lub skompresowany MP4, który próbuje zmieścić się w wybranym limicie bajtów.

  Przed zapisaniem osobnego pliku sprawdź zmierzony rozmiar wyniku. Kodowanie JPEG i wideo jest stratne. Strony PDF stają się obrazami, dlatego tekst, linki, formularze, podpisy, metadane i struktura dostępności nie są zachowywane. Podgląd pomaga ocenić wynik, ale nie dowodzi wierności wizualnej.

  Pliki źródłowe nigdy nie są nadpisywane. Tymczasowe podglądy wideo są usuwane przy normalnym zamknięciu; czyszczenie przerwanych podglądów jest testowane na syntetycznych fixture, a nie przy wymuszonym zamknięciu. Bez konta i usługi w chmurze; Twoje pliki nigdy nie są wysyłane. Wysyła anonimowe statystyki użycia (uruchomienia aplikacji, długość sesji) na nasz własny serwer. Nie są powiązane z Tobą ani wykorzystywane do śledzenia. Można je wyłączyć w Ustawieniach.

- **What's New** (704/4000):

  - Menu ShareReady przełącza między stanowiskami Obraz (⌘1), PDF (⌘2) i Wideo (⌘3).
  - Zlokalizowany interfejs, wyjaśnienia przeglądu, komunikaty o odzyskiwaniu i podsumowania odczytu w dziewięciu językach.
  - Etykiety dostępności dla podglądów skompresowanych obrazów i wideo oraz podglądu stron PDF tylko do odczytu.
  - Bramka przeglądu PDF i sprawdzenie odtwarzania wideo pozostają jawne; bez automatycznego twierdzenia o wierności.
  - Przeciągnij obraz na stanowisko Obraz, aby go wybrać.
  - Ustaw własny limit rozmiaru w KB lub MB, oprócz gotowych ustawień.
  - Wynik pokazuje, o ile mniejszy jest nowy plik; ⌘Return dopasowuje, ⌘S zapisuje.
  - Zapisane pliki nazywają się jak oryginał, na przykład „Holiday-shareready.jpg”.

### sv

- **Name** (18/30): ShareReady for Mac
- **Subtitle** (25/30): Komprimera till bytegräns
- **Promotional text** (158/170): Anpassa bild, PDF med enbart bilder eller video till en vald bytegräns, granska resultat och uppmätt storlek och spara en separat fil. Originalen ändras inte.
- **Keywords** (97/100 bytes): komprimera bild,komprimera PDF,komprimera video,filstorleksgräns,JPEG,minska foto,storleksgräns
- **Description** (855/4000):

  Skapar en JPEG, en PDF med enbart bilder eller en komprimerad MP4 som försöker rymmas inom en vald bytegräns.

  Granska den uppmätta storleken på resultatet innan du sparar en separat fil. JPEG- och videokodning är förlustbehaftad. PDF-sidor blir bilder, så text, länkar, formulär, signaturer, metadata och tillgänglighetsstruktur bevaras inte. En förhandsvisning hjälper dig att granska resultatet men bevisar inte visuell trohet.

  Källfiler skrivs aldrig över. Tillfälliga videoförhandsvisningar tas bort vid normal avslutning; rensning av avbrutna förhandsvisningar är testad med syntetiska fixtures, inte med tvångsavslut. Inget konto eller molntjänst; dina filer laddas aldrig upp. Skickar anonym användningsstatistik (appstarter, sessionslängd) till vår egen server. Inte kopplad till dig och inte använd för spårning. Kan stängas av i Inställningar.

- **What's New** (717/4000):

  - Menyn ShareReady växlar mellan stationerna Bild (⌘1), PDF (⌘2) och Video (⌘3).
  - Lokaliserat gränssnitt, granskningsförklaringar, återställningsmeddelanden och läsningssammanfattningar på nio språk.
  - Tillgänglighetsetiketter för förhandsvisningar av komprimerade bilder och video samt skrivskyddad PDF-sidförhandsvisning.
  - PDF-granskningssteget och kontrollen av videouppspelning är fortsatt explicita; ingen automatisk påstådd trohet.
  - Dra en bild till Bild-stationen för att välja den.
  - Ställ in en egen storleksgräns i KB eller MB, utöver förinställningarna.
  - Resultatet visar hur mycket mindre den nya filen är; ⌘Return anpassar, ⌘S sparar.
  - Sparade filer får namn efter originalet, till exempel ”Holiday-shareready.jpg”.

### tr

- **Name** (18/30): ShareReady for Mac
- **Subtitle** (22/30): Bayt sınırına sıkıştır
- **Promotional text** (141/170): Görsel, görsel PDF veya videoyu seçilen bayt sınırına uydurun; sonucu ve ölçülen boyutu inceleyin, ayrı dosya kaydedin. Orijinaller değişmez.
- **Keywords** (94/100 bytes): görsel sıkıştır,PDF sıkıştır,video sıkıştır,dosya boyutu,JPEG,fotoğraf küçült
- **Description** (829/4000):

  Seçilen bir bayt sınırına sığmaya çalışan bir JPEG, görsel PDF veya sıkıştırılmış bir MP4 oluşturur.

  Ayrı bir dosya kaydetmeden önce çıktının ölçülen boyutunu inceleyin. JPEG ve video kodlaması kayıplıdır. PDF sayfaları görsele dönüştüğü için metin, bağlantılar, formlar, imzalar, meta veriler ve erişilebilirlik yapısı korunmaz. Önizleme sonucu incelemenize yardımcı olur, ancak görsel doğruluğu kanıtlamaz.

  Kaynak dosyalar asla üzerine yazılmaz. Geçici video önizlemeleri normal kapatmada silinir; yarım kalan önizlemelerin temizliği sentetik test verileriyle sınanmıştır, zorla kapatmayla değil. Hesap veya bulut hizmeti yoktur; dosyalarınız asla yüklenmez. Anonim kullanım istatistikleri (uygulama açılışları, oturum süresi) kendi sunucumuza gönderilir. Size bağlanmaz ve izleme için kullanılmaz. Ayarlar’dan kapatılabilir.

- **What's New** (696/4000):

  - ShareReady menüsü Görsel (⌘1), PDF (⌘2) ve Video (⌘3) istasyonları arasında geçiş yapar.
  - Uygulama arayüzü, inceleme açıklamaları, kurtarma bildirimleri ve geri okuma özetleri dokuz dilde yerelleştirildi.
  - Sıkıştırılmış görsel ve video önizlemeleri ile salt okunur PDF sayfa önizlemesi için erişilebilir etiketler.
  - PDF inceleme onayı ve video oynatma kontrolü açık kalır; otomatik doğruluk iddiası yoktur.
  - Seçmek için bir görseli Görsel istasyonuna sürükleyin.
  - Hazır ayarların yanına KB veya MB cinsinden özel bir boyut sınırı belirleyin.
  - Sonuç, yeni dosyanın ne kadar küçüldüğünü gösterir; ⌘Return sığdırır, ⌘S kaydeder.
  - Kaydedilen dosyalar orijinalin adını alır, örneğin „Holiday-shareready.jpg“.
