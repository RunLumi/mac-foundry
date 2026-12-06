# Reference design

Native macOS, clear hierarchy, system typography and controls, toolbar and keyboard shortcuts. Respect dark mode, reduced motion, VoiceOver and window resizing. Prefer native file dialogs. Avoid custom chrome without a specific benefit.

Define product-specific workflow, states (empty, progress, cancel, error, complete), accessibility labels, shortcut map, and visual assets before shipping. The scaffold uses a basic file-picker and first-page PDF OCR example; replace it with the actual product UX.

Inherits [root DESIGN.md](../../DESIGN.md). Reference is an internal smoke-test station, not a market-ready app; its purpose is to demonstrate native file selection, state transitions, local processing, accessibility and export integration without imposing one branded layout on other products.
