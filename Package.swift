// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MacFoundry",
    defaultLocalization: "en",
    platforms: [.macOS(.v15)],
    products: [
        .library(name: "FoundryCore", targets: ["FoundryCore"]),
        .library(name: "FoundryUI", targets: ["FoundryUI"]),
        .library(name: "FoundryDocuments", targets: ["FoundryDocuments"]),
        .library(name: "FoundryCommerce", targets: ["FoundryCommerce"]),
        .library(name: "FoundryAI", targets: ["FoundryAI"]),
        .library(name: "FoundryCompare", targets: ["FoundryCompare"]),
        .library(name: "FoundryMerge", targets: ["FoundryMerge"]),
        .library(name: "FoundryInvoice", targets: ["FoundryInvoice"]),
        .library(name: "FoundryFonts", targets: ["FoundryFonts"]),
        // First-party usage telemetry, on by default with a Settings switch. Every app links it; see docs/TELEMETRY.md.
        .library(name: "TelemetryKit", targets: ["TelemetryKit"])
    ],
    targets: [
        .target(name: "FoundryCore"),
        .target(name: "FoundryUI", dependencies: ["FoundryCore"]),
        .target(name: "FoundryDocuments", dependencies: ["FoundryCore"]),
        .target(name: "FoundryCommerce"),
        .target(name: "FoundryAI"),
        .target(name: "FoundryCompare", dependencies: ["FoundryCore"]),
        .target(name: "FoundryMerge", dependencies: ["FoundryCore"]),
        .target(name: "FoundryInvoice", dependencies: ["FoundryCore"]),
        .target(name: "FoundryFonts", dependencies: ["FoundryCore"]),
        .target(name: "TelemetryKit", resources: [.process("Resources")]),
        .testTarget(name: "FoundryCoreTests", dependencies: ["FoundryCore"]),
        .testTarget(name: "FoundryDocumentsTests", dependencies: ["FoundryDocuments"]),
        .testTarget(name: "FoundryUITests", dependencies: ["FoundryUI"]),
        .testTarget(name: "FoundryAITests", dependencies: ["FoundryAI"]),
        .testTarget(name: "FoundryCommerceTests", dependencies: ["FoundryCommerce"]),
        .testTarget(name: "FoundryCompareTests", dependencies: ["FoundryCompare"]),
        .testTarget(name: "FoundryMergeTests", dependencies: ["FoundryMerge"]),
        .testTarget(name: "FoundryInvoiceTests", dependencies: ["FoundryInvoice"]),
        .testTarget(name: "FoundryFontsTests", dependencies: ["FoundryFonts"]),
        .testTarget(name: "TelemetryKitTests", dependencies: ["TelemetryKit"])
    ],
    swiftLanguageModes: [.v6]
)
