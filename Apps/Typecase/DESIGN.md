# Typecase design

Inherits the [Mac Foundry design standard](../../DESIGN.md) and [security contract](../../docs/SECURITY.md). This file defines what is specific to Typecase. It describes the target and what this demo build implements; it does not certify accessibility or visual quality, which have not been tested by hand.

## Identity brief

- **User and moment:** a designer or studio font owner, mid-project or at handoff, with a large personal font library and a client deadline. Consequence of failure: the wrong font is active in a layout, or a client file ships with a font the studio is not licensed to use for that client.
- **Job:** turn a messy font folder into project-specific sets, activate exactly those, and prove which licences cover which client. Tangible output: the client handoff report (PDF/CSV).
- **Emotional promise:** orderly, exact, unpretentious.
- **Working metaphor: the letterpress type case and cabinet.** The library is the case (every face, set in its own type); projects are drawers you fill and pull out (activate); the composing stick is where you set your specimen line. The metaphor organises the task: what is in the case, what is in which drawer, what is in use. It is not decorative skeuomorphism: no wood textures, no fake brass.
- **Signature interaction:** the project coverage ledger. Open a drawer and every font in it is listed as Covered, Not covered or Unknown for that drawer's client and intended use, with the reason and licence reference; export it as the handoff report.
- **Visual fingerprint:** printer's-ink magenta as the only brand accent (sidebar drawer icons, composing-stick cursor, drop highlight); a warm paper tint behind the composing stick; specimens set in each face. Icon concept (not drawn yet): a single type-case compartment holding a sort ("a").
- **Anti-reference:** a generic asset manager or dashboard with cards and charts; a font store; anything that looks like a compliance certificate.

## Layout

`NavigationSplitView` with a native inspector. Default 1240 × 780, minimum 900 × 560.

```
[ Add Fonts ] [ search ]                                   [ Inspector ]
┌──────────────────┬───────────────────────────────────┬────────────────┐
│ Type case        │ composing stick: specimen · size  │ face or licence│
│  All Fonts  1,240│ filters: family style project lic │ specimen Aa    │
│  Problems      12│ Table: specimen | family | style  │ names, traits  │
│ Project drawers  │        | PostScript | file        │ file, SHA-256  │
│  ▣ Northwind  ◉ │                                   │ projects+status│
│  ▢ In-house   ○ │ (drawer view: coverage ledger,    │ system check   │
│ Records          │  activation results)              │                │
│  Licences       9│                                   │                │
└──────────────────┴───────────────────────────────────┴────────────────┘
[ 812 of 2,140 files scanned · Stop ]          [ 1 project active ]
```

- Specimens render from each file via CoreText descriptors (`CTFontManagerCreateFontDescriptorsFromURL` → `CTFontCreateWithFontDescriptor` → `Font`), so previewing never activates a font.
- Status always uses symbol + word + colour: Covered (seal, green), Not covered (octagon, red), Unknown (diamond, orange). The brand accent is never used for status.
- Activation is truthful per file: the drawer shows each file's CoreText result and, on request, which file actually answers to each PostScript name.

## Commands

New Project (⌘N), Add Fonts or Folders (⌘O), Rescan Library (⌘R), Stop Scan (⌘.), Add to Project (context menu), Library ▸ Add Selection to Project (menu, lists projects, enabled when fonts are selected), drag rows onto a drawer, Export PDF / Export CSV in the drawer, New Licence, Edit (double-click a licence).

## Notices shown in the app

- Licences: "Licence tracking is record-keeping, not legal advice…" (ledger, editor, inspector, report).
- Activation: fonts stay registered for the login session until deactivated or logout, quitting does not deactivate them, and an installed font with the same PostScript name may still win.

## Not yet done

App icon, manual VoiceOver/Full Keyboard Access pass, contrast measurement of the accent, dark-mode and small-window screenshots, Reduce Motion/Transparency checks. Moving rows between drawers is drag or context menu; Add to Project has a menu path (Library ▸ Add Selection to Project) but no single-key shortcut.

**Implementation update (mac-improve 20261216-0200):** the type-case shell is localized in de, es, fr, it, ja, ko, pt-BR, vi and zh-Hans (81 keys): window commands, sidebar, status, toolbar, filter/table labels, empty states, project drawer headings, licence ledger headings/notice and inspector basics, plus VoiceOver specimen/remove strings. Engine/store errors, `CoverageStatus`/licence/activation labels, detailed licence editor fields and the long activation notice remain English. AppIcon assets were already present and unchanged. No runtime UI review, accessibility audit or walkthrough ran because the console screen was locked during this run; dark mode, Increase Contrast, VoiceOver, minimum-size localized layouts, hardware activation and legal/domain review remain unverified. No visual or runtime acceptance is claimed.
