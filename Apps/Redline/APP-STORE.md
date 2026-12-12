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
• Copy a numbered change list as plain text (⇧⌘C) for email or chat
• Export a redline PDF with a cover page (file names, SHA-256 fingerprints, date and counts), the marked-up text and a numbered list of changes. Before exporting, Redline checks that both files are still the ones it compared

Everything runs on your Mac: no account, no upload, no network access.

Redline compares text. It does not compare formatting, images, tables as tables, comments or tracked changes inside the files, and PDFs without a text layer need OCR first. It is a reading aid, not legal advice.

## Keywords (≤100)
compare,diff,redline,contract,pdf,word,docx,changes,lawyer,legal,blackline,versions,review

## What's New (1.0.1)
• Drop both drafts at once, or choose them together with File › Choose Both Versions… (⌥⌘O).
• Compare › Copy Change List (⇧⌘C) copies the numbered changes as plain text.
• The status line shows which change you're on, and VoiceOver announces each change as you step through.
• With Reduce Motion on, jumping to a change no longer animates.
• Export checks that both files are unchanged since you compared them.

## Review notes
No sign-in, no network. Create two short text files (for example "The fee is 10. Payment within thirty days." and "The fee is 12. Payment within forty-five days."), drag both onto the window at once (or File › Choose Both Versions…), then Compare (⌘R). Step with ⌘] / ⌘[, choose Compare › Copy Change List, then Export Redline PDF… (⌘E).

## Screenshots
`screenshots/1.png` (1440×900): the real window with synthetic data, made with the Debug snapshot hook and `scripts/compose_screenshot.swift`.
