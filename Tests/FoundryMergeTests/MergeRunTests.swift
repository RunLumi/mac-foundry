import Testing
import Foundation
import PDFKit
import FoundryCore
@testable import FoundryMerge

private func plan(_ rows: [[String]] = SyntheticForms.people, settings: MergeSettings,
                  template: FormTemplate? = nil, unmap: [String] = []) throws -> MergePlan {
    let template = try template ?? TemplateInspector.inspect(try SyntheticForms.templateData())
    var mapping = FieldMapping.automatic(fields: template.fields, headers: SyntheticForms.headers)
    for field in unmap { mapping = mapping.assigning(nil, to: field) }
    return MergePlan(template: template, table: SyntheticForms.table(rows), mapping: mapping, settings: settings)
}

private func values(_ doc: PDFDocument) -> [String: String] {
    var result: [String: String] = [:]
    for (name, widgets) in FormFiller.widgets(in: doc) {
        result[name] = widgets.compactMap(\.widgetStringValue).first { $0 != "Off" && !$0.isEmpty } ?? widgets.first?.widgetStringValue ?? ""
    }
    return result
}

@Test func writesOneEditableOutputPerRowWithTheRightValues() async throws {
    let folder = try SyntheticForms.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let merge = try plan(settings: MergeSettings(namePattern: "{Last Name} - {First Name}"), unmap: ["Contact"])
    let summary = try await MergeEngine.run(merge, into: folder)
    #expect(summary.succeededCount == 4 && summary.failedCount == 0 && !summary.wasCancelled)
    #expect(try SyntheticForms.pdfs(in: folder) == ["Dijkstra - Edsger.pdf", "Hopper - Grace.pdf", "Lovelace - Ada.pdf", "Turing - Alan.pdf"])
    let ada = try #require(PDFDocument(url: folder.appendingPathComponent("Lovelace - Ada.pdf")))
    let adaValues = values(ada)
    #expect(adaValues["First Name"] == "Ada" && adaValues["Last Name"] == "Lovelace" && adaValues["Amount"] == "120.50")
    #expect(adaValues["Member"] == "Yes" && adaValues["Plan"] == "Pro")
    #expect(Flattener.widgetCount(ada) == 8) // still editable: 7 fields, the radio has 2 widgets
    #expect(SyntheticForms.darkness(ada, in: SyntheticForms.memberBox) > 0.05) // the tick survives reopening
    let alan = values(try #require(PDFDocument(url: folder.appendingPathComponent("Turing - Alan.pdf"))))
    #expect(alan["Member"] == "Off" && alan["Plan"] == "Basic" && alan["Amount"] == "99")
    let edsger = try #require(PDFDocument(url: folder.appendingPathComponent("Dijkstra - Edsger.pdf")))
    let edsgerBox = SyntheticForms.darkness(edsger, in: SyntheticForms.memberBox)
    let edsgerInner = SyntheticForms.darkness(edsger, in: SyntheticForms.memberBox.insetBy(dx: 4, dy: 4))
    let edsgerState = FormFiller.widgets(in: edsger)["Member"]?.map { "\($0.widgetStringValue ?? "nil")/\($0.buttonWidgetState.rawValue)" } ?? []
    #expect(values(edsger)["Plan"] == "")
    #expect(edsgerBox < 0.05, "unticked box darkness \(edsgerBox), inner \(edsgerInner), widgets \(edsgerState)")
}

@Test func flattenLeavesNoWidgetsAndKeepsTheText() async throws {
    let folder = try SyntheticForms.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let summary = try await MergeEngine.run(try plan(settings: MergeSettings(flatten: true, namePattern: "{first_name}")), into: folder)
    #expect(summary.succeededCount == 4 && summary.flattened)
    let ada = try #require(PDFDocument(url: folder.appendingPathComponent("Ada.pdf")))
    #expect(ada.pageCount == 2 && Flattener.widgetCount(ada) == 0)
    let page1 = ada.page(at: 0)?.string ?? "", page2 = ada.page(at: 1)?.string ?? ""
    #expect(page1.contains("Ada") && page1.contains("Lovelace") && page1.contains("Pro"))
    #expect(page1.contains("SYNTHETIC MEMBER ENROLMENT")) // the template's own content survives
    #expect(page2.contains("120.50"))
    #expect(SyntheticForms.darkness(ada, in: SyntheticForms.memberBox) > 0.05)
    #expect(SyntheticForms.darkness(ada, in: SyntheticForms.contactEmail) > SyntheticForms.darkness(ada, in: SyntheticForms.contactPhone))
    let alan = try #require(PDFDocument(url: folder.appendingPathComponent("Alan.pdf")))
    #expect(SyntheticForms.darkness(alan, in: SyntheticForms.contactPhone) > SyntheticForms.darkness(alan, in: SyntheticForms.contactEmail))
}

@Test func drawingFallbackAlsoFlattens() throws {
    let merge = try plan(settings: MergeSettings(flatten: true))
    let doc = try FormFiller.filledDocument(merge.template, values: merge.resolve(row: 1).values)
    let drawn = try #require(PDFDocument(data: try Flattener.drawFlattened(doc)))
    #expect(drawn.pageCount == 2 && Flattener.widgetCount(drawn) == 0)
    #expect((drawn.page(at: 0)?.string ?? "").contains("Lovelace") && (drawn.page(at: 1)?.string ?? "").contains("120.50"))
    #expect(SyntheticForms.darkness(drawn, in: SyntheticForms.memberBox) > 0.05)
}

/// Records the PDFKit behaviour behind `FormField.keepsStateWhenEditable`. If a future macOS fixes it,
/// this test fails and the editable-mode restriction can be revisited.
@Test func editableRoundTripMatchesPDFKitBehaviour() throws {
    let template = try TemplateInspector.inspect(RawAcroForm.data())
    let filled = try FormFiller.filledDocument(template, values: ["Member": .checkbox(true), "Pay": .radio("Card")])
    let inMemory = values(filled)
    #expect(inMemory["Member"] == "Ja" && inMemory["Pay"] == "Card") // selection applied, first widget last-safe
    let reopened = try #require(PDFDocument(data: try FormFiller.output(filled, flatten: false)))
    let reopenedBox = SyntheticForms.darkness(reopened, in: CGRect(x: 50, y: 650, width: 20, height: 20))
    let reopenedInner = SyntheticForms.darkness(reopened, in: CGRect(x: 54, y: 654, width: 12, height: 12))
    let reopenedState = FormFiller.widgets(in: reopened)["Member"]?.map { "\($0.widgetStringValue ?? "nil")/\($0.buttonWidgetState.rawValue)" } ?? []
    #expect(reopenedBox < 0.05, "reopened box darkness \(reopenedBox), inner \(reopenedInner), widgets \(reopenedState)")
    let flattened = try #require(PDFDocument(data: try FormFiller.output(filled, flatten: true)))
    #expect(SyntheticForms.darkness(flattened, in: CGRect(x: 50, y: 650, width: 20, height: 20)) > 0.05)
    #expect(SyntheticForms.darkness(flattened, in: CGRect(x: 50, y: 550, width: 20, height: 20)) > 0.05)
    #expect(SyntheticForms.darkness(flattened, in: CGRect(x: 90, y: 550, width: 20, height: 20)) < 0.05)
}

@Test func neverOverwritesAnExistingFile() async throws {
    let folder = try SyntheticForms.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let existing = folder.appendingPathComponent("Lovelace.pdf")
    try Data("keep me".utf8).write(to: existing)
    let rows = [SyntheticForms.people[0], SyntheticForms.people[0]]
    let summary = try await MergeEngine.run(try plan(rows, settings: MergeSettings(flatten: true, namePattern: "{Last Name}")), into: folder)
    #expect(try Data(contentsOf: existing) == Data("keep me".utf8))
    #expect(summary.results.map(\.outcome) == [.written(fileName: "Lovelace (2).pdf"), .written(fileName: "Lovelace (2) (2).pdf")])
    #expect(try SyntheticForms.pdfs(in: folder) == ["Lovelace (2) (2).pdf", "Lovelace (2).pdf", "Lovelace.pdf"])
    let stray = try FileManager.default.contentsOfDirectory(atPath: folder.path).filter { $0.hasPrefix(".") }
    #expect(stray.isEmpty)
}

@Test func cancellationStopsBetweenRows() async throws {
    let folder = try SyntheticForms.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let rows = Array(repeating: SyntheticForms.people[1], count: 10)
    let merge = try plan(rows, settings: MergeSettings(flatten: true))
    let summary = try await Task {
        try await MergeEngine.run(merge, into: folder) { progress in
            if progress.completed == 3 { withUnsafeCurrentTask { $0?.cancel() } }
        }
    }.value
    #expect(summary.wasCancelled && summary.succeededCount == 3 && summary.notRunCount == 7)
    #expect(try SyntheticForms.pdfs(in: folder) == ["Row 1.pdf", "Row 2.pdf", "Row 3.pdf"])
    #expect(summary.headline == "3 of 10 rows written · 7 not run (cancelled)")
}

@Test func combinedPDFHasEveryRowsPagesAndNoFields() async throws {
    let folder = try SyntheticForms.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let merge = try plan(settings: MergeSettings(output: .combinedPDF, combinedFileName: "Enrolments: Q4"))
    let summary = try await MergeEngine.run(merge, into: folder)
    let combined = try #require(summary.combinedFile)
    #expect(combined.lastPathComponent == "Enrolments- Q4.pdf" && summary.flattened)
    let doc = try #require(PDFDocument(url: combined))
    #expect(doc.pageCount == 4 * merge.template.pageCount && Flattener.widgetCount(doc) == 0)
    #expect((doc.page(at: 2)?.string ?? "").contains("Turing") && (doc.page(at: 7)?.string ?? "").contains("7"))
    #expect(summary.results.map(\.outcome.detail) == ["pages 1–2", "pages 3–4", "pages 5–6", "pages 7–8"])
    #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path) == ["Enrolments- Q4.pdf"])
}

@Test func cancelledCombinedRunPublishesNothing() async throws {
    let folder = try SyntheticForms.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let merge = try plan(Array(repeating: SyntheticForms.people[0], count: 6), settings: MergeSettings(output: .combinedPDF))
    let summary = try await Task {
        try await MergeEngine.run(merge, into: folder) { progress in
            if progress.completed == 2 { withUnsafeCurrentTask { $0?.cancel() } }
        }
    }.value
    #expect(summary.wasCancelled && summary.combinedFile == nil && summary.notRunCount == 6)
    #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path).isEmpty)
}

@Test func refusesToRunWithUnresolvedProblems() async throws {
    let folder = try SyntheticForms.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let bad = [["Ada", "Lovelace", "1", "maybe", "Pro", "", ""]]
    await #expect(throws: MergeError.notReady(errors: 1)) {
        try await MergeEngine.run(try plan(bad, settings: MergeSettings(flatten: true)), into: folder)
    }
    #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path).isEmpty)
}

@Test func templateBytesAreUnchanged() async throws {
    let folder = try SyntheticForms.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let templateURL = folder.appendingPathComponent("template.pdf")
    try SyntheticForms.templateData().write(to: templateURL)
    let before = try SyntheticForms.digest(templateURL)
    let template = try TemplateInspector.load(templateURL)
    let output = folder.appendingPathComponent("out")
    try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
    _ = try await MergeEngine.run(try plan(settings: MergeSettings(flatten: true), template: template), into: output)
    _ = try await MergeEngine.run(try plan(settings: MergeSettings(), template: template, unmap: ["Contact"]), into: output)
    _ = try MergeEngine.preview(try plan(settings: MergeSettings(), template: template), row: 1)
    #expect(try SyntheticForms.digest(templateURL) == before)
    #expect(try SyntheticForms.pdfs(in: output).count == 8)
}

@Test func logExportsOneLinePerRow() async throws {
    let folder = try SyntheticForms.folder()
    defer { try? FileManager.default.removeItem(at: folder) }
    let summary = try await MergeEngine.run(try plan(settings: MergeSettings(flatten: true, namePattern: "{Last Name}, {first_name}")), into: folder)
    let log = try CSVTable.parse(summary.logCSV())
    #expect(log.headers == ["Row", "Status", "Detail"])
    #expect(log.rows.first == ["1", "written", "Lovelace, Ada.pdf"])
    #expect(log.rows.count == 4 && log.rows.allSatisfy { $0[1] == "written" })
}

@Test func previewRendersTheExactOutputForOneRow() throws {
    let merge = try plan(settings: MergeSettings(flatten: true))
    let doc = try #require(PDFDocument(data: try MergeEngine.preview(merge, row: 3)))
    #expect((doc.page(at: 0)?.string ?? "").contains("Hopper") && Flattener.widgetCount(doc) == 0)
}

/// Writes the synthetic demo set used in strategy/validation/pdf-mail-merge.md:
/// `FOUNDRY_DEMO_OUTPUT=<folder> swift test --filter demoFormMerge`.
@Test func demoFormMerge() async throws {
    let first = ["Ada", "Alan", "Grace", "Edsger", "Barbara", "Donald", "Frances", "John", "Katherine", "Ken",
                 "Margaret", "Niklaus", "Radia", "Tim", "Hedy", "Claude", "Sophie", "Dennis", "Annie", "Vint"]
    let last = ["Lovelace", "Turing", "Hopper", "Dijkstra", "Liskov", "Knuth", "Allen", "Backus", "Johnson", "Thompson",
                "Hamilton", "Wirth", "Perlman", "Berners-Lee", "Lamarr", "Shannon", "Wilson", "Ritchie", "Easley", "Cerf"]
    let plans = ["Basic", "Pro", "Team"], contact = ["Email", "Phone"]
    let rows: [[String]] = (0..<20).map { (i: Int) -> [String] in
        let amount = String(format: "%.2f", Double(40 + i * 17) / 2)
        let member = i % 3 == 0 ? "no" : "yes"
        return [first[i], last[i], amount, member, plans[i % 3], contact[i % 2], "synthetic person \(i + 1)"]
    }
    let template = try TemplateInspector.inspect(try SyntheticForms.templateData())
    let flat = try plan(rows, settings: MergeSettings(flatten: true, namePattern: "{Last Name} - {First Name}"), template: template)
    #expect(flat.validate().canMerge)
    guard let out = ProcessInfo.processInfo.environment["FOUNDRY_DEMO_OUTPUT"] else { return }
    let root = URL(fileURLWithPath: out)
    let separate = root.appendingPathComponent("flattened"), combined = root.appendingPathComponent("combined")
    for folder in [separate, combined] { try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true) }
    try template.data.write(to: root.appendingPathComponent("Synthetic enrolment form (template).pdf"))
    try CSVTable.encode(headers: SyntheticForms.headers, rows: rows).write(to: root.appendingPathComponent("synthetic-members.csv"), atomically: true, encoding: .utf8)
    let summary = try await MergeEngine.run(flat, into: separate)
    try summary.logCSV().write(to: separate.appendingPathComponent("merge-log.csv"), atomically: true, encoding: .utf8)
    let all = MergePlan(template: template, table: flat.table, mapping: flat.mapping,
                        settings: MergeSettings(output: .combinedPDF, combinedFileName: "All members (synthetic)"))
    _ = try await MergeEngine.run(all, into: combined)
    #expect(summary.succeededCount == 20)
}
