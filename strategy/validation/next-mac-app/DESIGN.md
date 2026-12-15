# Photo Delivery Checker · DESIGN

Design specification for the candidate described in the [market brief](2026-12-08.md). The existing demo checks generated JPEGs. This document specifies the proposed native app. It inherits the [Mac Foundry design standard](../../../DESIGN.md) and [security contract](../../../docs/SECURITY.md).

## The delivery desk

An event or editorial photographer opens the final JPEG folder just before handoff. They need to know which files need attention and what to correct. Use the visual grammar of a photo proofing desk: a quiet list of files, a large image, and the client’s credit instructions beside what is embedded in the file.

The signature interaction is **Next issue**. Move straight from a missing caption to the next file carrying the wrong credit. Keep the image in view and align **In file** with **Expected** so the photographer can see the mismatch without opening another panel. The same action works from the toolbar, menu, and keyboard.

## Window and layout

Use a native resizable SwiftUI window, 1200 × 780 pt by default and 820 × 560 pt minimum. Treat the values as starting sizes for native review.

```text
Choose Folder    Scan / Rescan                       Next Issue    Export Report
Client delivery / Finals               Credit required · Studio / Photographer
─────────────────────────────────────────────────────────────────────────────────
Issues  /  All Files        Selected photograph                 Caption & credit
                            ┌───────────────────────┐
01-entrance.jpg  Caption    │                       │           Caption
07-stage.jpg     Credit     │       JPEG preview    │           In file: Missing
12-exit.jpg      Unchecked  │                       │           Credit line
                            └───────────────────────┘           In file: Other Studio
                                                                Expected: Studio / Photographer
─────────────────────────────────────────────────────────────────────────────────
Scan coverage and current state                                  Folder last checked
```

- **File list, 270–320 pt.** Default to issues after a completed scan. Show one row per file with a filename, the first issue, and an accessible summary of any remaining findings. Keep order stable during scanning and filtering. Preserve selection when it remains visible.
- **Preview, flexible width.** This is the largest surface. Fit the selected photo without cropping. Use a neutral surround, a clear filename, and a bounded thumbnail loaded on demand. Show a file-specific explanation if a preview fails.
- **Inspector, 300–340 pt.** Align the three checks vertically: caption, credit line, copyright notice. Set the expected credit in a labeled field above the results with a one-line example. At narrow widths, put the same inspector below the preview and keep the file list and primary actions available.
- **Toolbar and menus.** Use native controls, short verb labels, and system symbols. `⌘O` opens a folder, arrow keys review the list, and `⌥↓` goes to the next issue. Verify the shortcut against system settings and provide a visible menu equivalent. Use a standard save panel for reports.

## Visual language

| Role | Light | Dark |
|---|---|---|
| Main surface | `#F7F6F2` | `#222420` |
| Preview surround | `#ECEAE2` | `#2C2F29` |
| Primary text on main surface | `#252822` | `#F2F1E9` |
| Secondary text on main surface | `#545950` | `#B4B8AE` |
| Olive accent on main surface | `#42603D` | `#ACBF91` |

Use native system sans throughout. Start at 22 pt semibold for the folder title, 13 pt for rows and findings, and 12 pt for supporting copy. Use monospaced digits for counts. Base spacing on 4 pt steps, with 20 pt window gutters, 16 pt pane padding and native separators. Use olive for focus and selection details. Pair every status with readable text and a symbol. Keep photo colors and native system alerts distinct from the app palette. Use native press and focus feedback and a short selection transition that respects Reduce Motion. Leave the photo still as the user compares fields.

Icon direction: a photographic mount with one clipped corner and two aligned caption rules. Before selecting the final asset, compare that silhouette against an annotated contact frame and a film-edge mark at actual Dock sizes.

## Interface states

| State | What the photographer sees |
|---|---|
| Empty | “Choose a folder of final JPEGs.” Place the folder action beside the expected-credit setup. Support drag and drop and the native picker. |
| Scanning | Show files checked and total when known, with **Cancel**. Keep checked rows usable and label the batch **Partial** until the scan completes. |
| Findings | Show the specific metadata value or **Missing**, and the expected credit beside the embedded credit. Use **Unable to check** for unreadable files or ambiguous metadata. |
| No findings | “No issues in the JPEGs checked.” Show counts for checked, skipped and unreadable files so coverage remains visible. |
| Cancelled or denied | Retain the inspected rows with a **Partial** label or offer **Choose Folder Again** when access failed. Put the explanation next to the affected action. |
| Folder or rule changes | Mark the affected results **Scan again**. Require a fresh scan for a current report. |

JPEGs stay read-only. Keep file paths, previews and metadata in memory for the session. Specify report contents before saving, include scan coverage and per-file findings, and use relative paths for portability. Plainly distinguish a present copyright field from a judgment about rights. Keep reporting and keyboard functions usable offline.

## Review on the actual build

Use the six synthetic cases from [PhotoCreditDemo.swift](PhotoCreditDemo.swift) for the first walkthrough. In a 60-second review, find the missing caption, inspect the wrong credit using **Next issue**, identify the unreadable file, and export a report whose rows and totals match the audit. Check original hashes and independently read the report.

Capture empty, populated, partial and error states at default and minimum sizes, in light and dark appearances. Check long Unicode filenames, Full Keyboard Access, VoiceOver, Increase Contrast and Reduce Motion. Measure rendered text contrast at 4.5:1 and meaningful non-text indicators at 3:1 where applicable. Record the build, fixture and results alongside the screenshots. Visual and runtime acceptance are pending.
