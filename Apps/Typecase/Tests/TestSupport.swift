import Foundation
import XCTest
@testable import Typecase
import FoundryFonts

/// Shared fixtures: system fonts are copied into temporary folders (nothing is committed), and every
/// model reads and writes a throwaway store through `FOUNDRY_STORE_DIR`.
enum Fixtures {
    static let supplemental = URL(fileURLWithPath: "/System/Library/Fonts/Supplemental")
    /// Single-face TrueType file (PostScript name AndaleMono).
    static let ttf = supplemental.appendingPathComponent("Andale Mono.ttf")
    /// TrueType collection with two faces.
    static let ttc = supplemental.appendingPathComponent("Baghdad.ttc")

    static func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("typecase-unit-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    @discardableResult
    static func copy(_ source: URL, to folder: URL, as name: String) throws -> URL {
        let target = folder.appendingPathComponent(name)
        try FileManager.default.copyItem(at: source, to: target)
        return target
    }

    /// Synthetic metadata record; no file behind it.
    static func face(_ family: String, _ style: String = "Regular", path: String? = nil, sha: String = "aa") -> FontFace {
        let ps = (family + "-" + style).replacingOccurrences(of: " ", with: "")
        return FontFace(filePath: path ?? "/fonts/\(ps).otf", faceIndex: 0, familyName: family, styleName: style,
                        fullName: "\(family) \(style)", postScriptName: ps, fileSize: 10, sha256: sha)
    }
}

@MainActor
class ModelTestCase: XCTestCase {
    var store: URL!
    var work: URL!
    private var created: [URL] = []

    override func setUp() async throws {
        store = try Fixtures.folder()
        work = try Fixtures.folder()
        setenv("FOUNDRY_STORE_DIR", store.path, 1)
    }

    override func tearDown() async throws {
        for model in models { model.stopAccess() }
        models = []
        unsetenv("FOUNDRY_STORE_DIR")
        try? FileManager.default.removeItem(at: store)
        try? FileManager.default.removeItem(at: work)
    }

    private var models: [LibraryModel] = []

    /// A model whose activator is process-scoped, so nothing registered here outlives the test run.
    func makeModel() -> LibraryModel {
        let model = LibraryModel()
        model.activator = FontActivator(scope: .process)
        models.append(model)
        return model
    }

    var storeFile: URL { store.appendingPathComponent("Typecase/library.json") }

    func waitForScan(_ model: LibraryModel, file: StaticString = #filePath, line: UInt = #line) async throws {
        let deadline = Date().addingTimeInterval(30)
        while model.scanning {
            if Date() > deadline { XCTFail("scan did not finish", file: file, line: line); return }
            try await Task.sleep(for: .milliseconds(20))
        }
    }

    /// A model that has scanned a folder holding one single-face font and one two-face collection.
    func scannedModel() async throws -> (LibraryModel, folder: URL, single: URL, collection: URL) {
        let folder = work.appendingPathComponent("fonts", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let single = try Fixtures.copy(Fixtures.ttf, to: folder, as: "Project Andale.ttf")
        let collection = try Fixtures.copy(Fixtures.ttc, to: folder, as: "Collection.ttc")
        let model = makeModel()
        model.addSources([folder])
        try await waitForScan(model)
        return (model, folder, single, collection)
    }
}
