# Architecture

## Baseline

Use latest stable installed Xcode, Swift 6 language mode, macOS 15 deployment floor. Do not force customers onto the newest OS for basic workflows. Apple Silicon is the performance target; verify Intel support per product or explicitly restrict distribution. Pin exact Xcode and XcodeGen versions in CI once a green run proves compatibility; never use beta toolchains for production by default.

SwiftUI for app shell, commands, settings, navigation, accessibility; AppKit for NSDocument, advanced windowing, drag and drop, printing and hardware. Observation (@Observable) and structured concurrency; actor-isolate mutable engines. Keep business logic independent of UI. Use Swift Testing and XCTest for UI and integration.

## Dependency direction

Apps -> FoundryUI, FoundryDocuments, FoundryCommerce, FoundryAI -> FoundryCore where needed. Every app also links TelemetryKit, a standalone module with no Foundry dependency; it is the only shared module that uses `URLSession` (see [TELEMETRY.md](TELEMETRY.md)). Modules must not depend on app targets or each other unnecessarily. Do not turn this into a mega-framework. Each app owns its model and storage schema. Use SwiftData only for appropriate local structured records; SQLite when migrations or large indexed datasets require explicit control. File-based documents remain files; use scoped access and bookmarks where warranted.

| Capability | Native framework / policy | State |
|---|---|---|
| File selection and scoped access | Foundation, UniformTypeIdentifiers, NSOpenPanel | baseline |
| PDF inspection / raster | PDFKit, CoreGraphics | first-page sample |
| OCR | Vision | first-page sample |
| Imaging/color | Core Image, ImageIO, ColorSync | per-app |
| Audio capture | AVFoundation, ScreenCaptureKit, explicit consent | planned |
| Local speech | SpeechAnalyzer on supported OS, local alternatives after benchmarks | planned |
| Local generation | Foundation Models on supported devices/OS; opt-in MLX Swift alternative | interface only |
| Billing | StoreKit 2; direct vendor adapter only if required | entitlement query only |
| Logging | OSLog, redact all sensitive data | policy |
| Usage telemetry | TelemetryKit, URLSession to our own server; allowlisted lifecycle events, off switch in Settings | all apps |
| Credentials | Keychain; no shared secrets | policy |
| Distribution | Xcode archive, App Store or Developer ID notarization | manual gate |

Apple Foundation Models requires runtime availability (including compatible hardware, enabled Apple Intelligence and model readiness); use #available checks and explicit unavailable states. Do not auto-upload data. Benchmark task-specific accuracy, memory, latency, language coverage and license terms before adding model assets.

## UX

A native Mac app is not a mobile layout on a large screen. Keyboard shortcuts, menu commands, undo where safe, resizable windows, VoiceOver, full keyboard access, dark/light appearance, large-file responsiveness, clear progress and error recovery. Use system styles; adopt newer material APIs conditionally. Each product has its own DESIGN.md and assets.

## Performance and testing

Measure 50/95th percentile latency, peak memory, accuracy and export correctness on representative synthetic files and entry-level supported Macs. Avoid loading large files into Data when streaming is possible; bound concurrency, use autorelease pools around batch rendering where necessary, and cancel cooperatively. No speed promises without benchmarks.

## References

- https://developer.apple.com/xcode/
- https://developer.apple.com/documentation/swiftui
- https://developer.apple.com/documentation/vision
- https://developer.apple.com/documentation/pdfkit
- https://developer.apple.com/documentation/foundationmodels
- https://developer.apple.com/documentation/speech
- https://developer.apple.com/documentation/storekit
- https://github.com/yonaskolb/XcodeGen
