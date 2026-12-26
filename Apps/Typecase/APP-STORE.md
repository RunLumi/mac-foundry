# Typecase: App Store Connect listing (draft)

| Field | Value |
|---|---|
| Name (≤30) | Typecase: Fonts & Licences |
| Subtitle (≤30) | Project fonts, licence records |
| Bundle ID | com.runlumi.typecase |
| Primary / secondary category | Graphics & Design / Productivity |
| Price | $49.99 one-time (founder approved 2026-12-08; was the hypothesis in PRODUCT.md / the validation brief) |
| Age rating | 4+ |
| App Privacy | Data Not Linked to You: Usage Data (Product Interaction), Identifiers (Device ID). Not used to track. Since 2026-12-19 (TelemetryKit); see [docs/TELEMETRY.md](../../docs/TELEMETRY.md). |
| Export compliance | `ITSAppUsesNonExemptEncryption = NO` |
| Support URL / Privacy policy URL | https://cjs.vn/mac-app-support / https://cjs.vn/mac-app-privacy |
| Copyright | 2026 Cloudjet Solutions Pte. Ltd. |

## Promotional text (≤170)
Turn on the right fonts for each project and keep a record of which licences cover which client. Export a coverage report for a client handoff.

## Description
Typecase keeps your font library and your font licences in one place.

• Add folders of fonts; Typecase finds OpenType, TrueType and collection files and shows every face
• Spot conflicts, duplicates and clashes with fonts already installed
• Group fonts into projects and turn a project's fonts on or off for your session
• Record licences: vendor, families, type, seats, licensee, covered clients and a link to the EULA or receipt
• A coverage check for each project: Covered, Not covered or Unknown, with the reason
• Export a client handoff report as PDF and CSV

Typecase only reads your font files; it never moves, copies or edits them. No account, no cloud; your fonts never leave your Mac. Sends anonymous usage statistics (app opens, session length) to our own server. Not linked to you, not used for tracking. Turn it off in Settings.

Licence tracking is record-keeping, not legal advice. Typecase does not read or interpret EULAs.

## Keywords (≤100)
font,fonts,manager,typography,licence,license,designer,agency,activate,typeface,otf,ttf

## Review notes
No sign-in. Add Fonts or Folders… and choose any folder of fonts (for example /System/Library/Fonts/Supplemental), create a New Project, drag fonts onto it and activate it for the login session.

## Screenshots
`screenshots/1.png` (1440×900): the real window with synthetic data, made with the Debug snapshot hook and `scripts/compose_screenshot.swift`.

## Next version (1.0.1) — localized listing drafts (not native-reviewed)

Drafted by the mac-improve run 20261216-0200-Typecase. Not pushed to App Store Connect; 1.0 is in review. Translations are machine-drafted and must be checked by a native speaker before upload.

Counts: subtitle (limit 30), promotional text (limit 170), keywords (UTF-8 bytes, limit 100), description and What's New (limit 4000).

### What's New (next version)

- Library menu: Add Selection to Project adds the selected fonts to any project from the keyboard.
- Clearer add messages say how many fonts were new and how many were already in the project.
- The licence status label is localized for VoiceOver in all nine languages.

### en-US

- **Subtitle** (30/30): Project fonts, licence records
- **Promotional text** (41/170): Track project fonts and licence coverage.
- **Keywords** (70/100 bytes): font manager,font licence,project fonts,font activation,typography,Mac
- **Description** (143/4000): Manage project font sets and licence records with a per-project coverage check and PDF or CSV handoff report. Record-keeping, not legal advice.
- **What's New** (93/4000): Localized UI and menus in nine languages; accessibility labels added; source files unchanged.

### de-DE

- **Subtitle** (27/30): Projekt-Schriften, Lizenzen
- **Promotional text** (48/170): Projekt-Schriften und Lizenzabdeckung verwalten.
- **Keywords** (45/100 bytes): Schriftverwaltung,Schriftlizenzen,Projekt,Mac
- **Description** (139/4000): Projekt-Schriftsätze und Lizenzdatensätze mit Prüfung pro Projekt und PDF- oder CSV-Bericht verwalten. Dokumentation, keine Rechtsberatung.
- **What's New** (114/4000): Oberfläche und Menüs in neun Sprachen lokalisiert; barrierefreie Beschriftungen ergänzt; Quelldateien unverändert.

### es-ES

- **Subtitle** (19/30): Fuentes y licencias
- **Promotional text** (41/170): Gestione fuentes y licencias de proyecto.
- **Keywords** (45/100 bytes): gestor fuentes,licencias fuentes,proyecto,Mac
- **Description** (139/4000): Gestione conjuntos de fuentes y registros de licencias con comprobación por proyecto e informe PDF o CSV. Registro, no asesoramiento legal.
- **What's New** (116/4000): Interfaz y menús localizados en nueve idiomas; etiquetas de accesibilidad añadidas; archivos originales sin cambios.

### fr-FR

- **Subtitle** (19/30): Polices et licences
- **Promotional text** (36/170): Gérez polices et licences de projet.
- **Keywords** (40/100 bytes): gestionnaire polices,licences,projet,Mac
- **Description** (129/4000): Gérez les jeux de polices et les licences avec un contrôle par projet et un rapport PDF ou CSV. Archivage, pas conseil juridique.
- **What's New** (109/4000): Interface et menus localisés en neuf langues ; libellés d’accessibilité ajoutés ; fichiers sources inchangés.

### it

- **Subtitle** (26/30): Font e licenze di progetto
- **Promotional text** (36/170): Gestisci font e licenze di progetto.
- **Keywords** (38/100 bytes): gestore font,licenze font,progetto,Mac
- **Description** (115/4000): Gestisci set di font e licenze con controllo per progetto e report PDF o CSV. Registrazione, non consulenza legale.
- **What's New** (108/4000): Interfaccia e menu localizzati in nove lingue; etichette di accessibilità aggiunte; file sorgente invariati.

### ja

- **Subtitle** (17/30): プロジェクトのフォントとライセンス
- **Promotional text** (21/170): プロジェクトのフォントとライセンスを管理。
- **Keywords** (57/100 bytes): フォント管理,ライセンス,プロジェクト,Mac
- **Description** (80/4000): プロジェクトのフォントセットとライセンス記録を管理し、プロジェクトごとの確認と PDF または CSV レポートを提供します。記録であり法的助言ではありません。
- **What's New** (52/4000): UI とメニューを 9 言語でローカライズ。アクセシビリティラベルを追加。元のファイルは変更されません。

### ko

- **Subtitle** (13/30): 프로젝트 글꼴과 라이선스
- **Promotional text** (21/170): 프로젝트 글꼴과 라이선스를 관리하세요.
- **Keywords** (43/100 bytes): 글꼴 관리,라이선스,프로젝트,Mac
- **Description** (77/4000): 프로젝트 글꼴 세트와 라이선스 기록을 관리하고 프로젝트별 확인과 PDF 또는 CSV 보고서를 제공합니다. 기록일 뿐 법률 자문이 아닙니다.
- **What's New** (58/4000): UI와 메뉴를 9개 언어로 현지화했습니다. 접근성 레이블을 추가했습니다. 원본 파일은 변경되지 않습니다.

### pt-BR

- **Subtitle** (28/30): Fontes e licenças de projeto
- **Promotional text** (39/170): Gerencie fontes e licenças por projeto.
- **Keywords** (40/100 bytes): gerenciador fontes,licenças,projeto,Mac
- **Description** (130/4000): Gerencie conjuntos de fontes e licenças com verificação por projeto e relatório PDF ou CSV. Registro, não aconselhamento jurídico.
- **What's New** (117/4000): Interface e menus localizados em nove idiomas; rótulos de acessibilidade adicionados; arquivos originais inalterados.

### vi

- **Subtitle** (28/30): Phông chữ và giấy phép dự án
- **Promotional text** (31/170): Quản lý phông chữ và giấy phép.
- **Keywords** (49/100 bytes): quản lý phông chữ,giấy phép,dự án,Mac
- **Description** (125/4000): Quản lý bộ phông chữ và hồ sơ giấy phép với kiểm tra theo dự án và báo cáo PDF hoặc CSV. Ghi nhận, không phải tư vấn pháp lý.
- **What's New** (98/4000): Giao diện và menu được bản địa hóa bằng chín ngôn ngữ; thêm nhãn trợ năng; tệp gốc không thay đổi.

### zh-Hans

- **Subtitle** (7/30): 项目字体与许可
- **Promotional text** (12/170): 管理项目字体和许可记录。
- **Keywords** (36/100 bytes): 字体管理,字体许可,项目,Mac
- **Description** (54/4000): 管理项目字体集和许可记录，提供按项目的覆盖检查以及 PDF 或 CSV 交接报告。仅为记录，不构成法律建议。
- **What's New** (28/4000): 界面和菜单支持九种语言；添加无障碍标签；源文件保持不变。
