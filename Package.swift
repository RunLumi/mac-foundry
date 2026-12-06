// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MacFoundry",
    platforms: [.macOS(.v15)],
    products: [
        .library(name: "FoundryCore", targets: ["FoundryCore"]),
        .library(name: "FoundryUI", targets: ["FoundryUI"]),
        .library(name: "FoundryDocuments", targets: ["FoundryDocuments"]),
        .library(name: "FoundryCommerce", targets: ["FoundryCommerce"]),
        .library(name: "FoundryAI", targets: ["FoundryAI"])
    ],
    targets: [
        .target(name: "FoundryCore"),
        .target(name: "FoundryUI", dependencies: ["FoundryCore"]),
        .target(name: "FoundryDocuments", dependencies: ["FoundryCore"]),
        .target(name: "FoundryCommerce"),
        .target(name: "FoundryAI"),
        .testTarget(name: "FoundryCoreTests", dependencies: ["FoundryCore"]),
        .testTarget(name: "FoundryDocumentsTests", dependencies: ["FoundryDocuments"])
    ],
    swiftLanguageModes: [.v6]
)
